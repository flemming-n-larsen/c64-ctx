# Shared Markdown helpers for scripts/audit.ps1 and scripts/generate-routes.ps1.
# Both scripts MUST dot-source this file rather than carrying their own copies,
# so the front-matter parser cannot fork between validation and generation.

function Get-ContentWithoutFences([string]$content) {
    $insideFence = $false
    $kept = foreach ($line in ($content -split "`r?`n")) {
        if ($line -match '^\s*(```|~~~)') {
            $insideFence = -not $insideFence
            continue
        }
        if (-not $insideFence) { $line }
    }
    return $kept -join "`n"
}

function Get-FrontMatter([string]$content) {
    $metadata = @{}
    $lines = $content -split "`r?`n"
    if ($lines.Count -eq 0 -or $lines[0] -ne '---') { return $metadata }
    for ($i = 1; $i -lt $lines.Count -and $lines[$i] -ne '---'; $i++) {
        if ($lines[$i] -match '^([A-Za-z0-9_-]+):\s*(.*)$') {
            $metadata[$matches[1]] = $matches[2].Trim()
        }
    }
    return $metadata
}

function Get-CanonicalDomain([string]$relativePath) {
    $directory = [IO.Path]::GetDirectoryName($relativePath).Replace('\', '/')
    if ([string]::IsNullOrWhiteSpace($directory)) { return 'root' }
    return $directory
}

# Front-matter values are stored raw; strip the optional surrounding quotes.
function Get-FrontMatterString([hashtable]$metadata, [string]$key) {
    if (-not $metadata.ContainsKey($key)) { return '' }
    $value = $metadata[$key].Trim()
    if ($value.Length -ge 2 -and $value.StartsWith('"') -and $value.EndsWith('"')) {
        $value = $value.Substring(1, $value.Length - 2)
    }
    return $value
}

# keywords MUST be YAML flow style ([a, b, c]); the line-by-line parser above
# cannot see block lists, so a block list would silently read as empty.
function Get-FrontMatterList([hashtable]$metadata, [string]$key) {
    $value = Get-FrontMatterString $metadata $key
    if ([string]::IsNullOrWhiteSpace($value)) { return @() }
    if (-not ($value.StartsWith('[') -and $value.EndsWith(']'))) { return @() }
    $inner = $value.Substring(1, $value.Length - 2)
    if ([string]::IsNullOrWhiteSpace($inner)) { return @() }
    return @($inner -split ',' | ForEach-Object { $_.Trim().Trim('"').Trim("'") } | Where-Object { $_ })
}

# Sort by a string key using ordinal comparison.
#
# Sort-Object is culture-sensitive, which makes generated output depend on the
# machine's locale: Danish collation sorts "aa" as "å" after z, so $01AA and XAA
# land in a different position than they do on a CI runner. Generated artifacts
# MUST be byte-identical everywhere or the drift check fails on Linux while
# passing on the author's machine.
# Note: the two-array [Array]::Sort(keys, items, comparer) overload silently
# sorts a copy when the arrays have different element types, leaving the input
# untouched. Comparing through a Comparison delegate avoids that trap.
function Get-SortedOrdinal([object[]]$Items, [scriptblock]$KeySelector) {
    if (-not $Items -or $Items.Count -eq 0) { return @() }
    $list = [System.Collections.Generic.List[object]]::new()
    foreach ($item in $Items) { $list.Add($item) }
    $comparison = [Comparison[object]] {
        param($a, $b)
        [string]::CompareOrdinal([string](& $KeySelector $a), [string](& $KeySelector $b))
    }
    $list.Sort($comparison)
    return $list.ToArray()
}

function Get-CorpusMarkdownFiles([string]$repoRoot) {
    return Get-ChildItem -LiteralPath $repoRoot -Recurse -Filter '*.md' -File |
        Where-Object { $_.FullName -notmatch '[\\/](\.git|\.junie|\.idea)[\\/]' }
}

# Every fenced code block in a file: path, 1-based line of the opening fence,
# language tag, nearest heading, and body lines with list indentation removed.
function Get-CodeBlocks([IO.FileInfo]$File, [string]$repoRoot) {
    $relative = [IO.Path]::GetRelativePath($repoRoot, $File.FullName).Replace('\', '/')
    $lines = @(Get-Content -LiteralPath $File.FullName)
    $heading = ''
    $open = $null
    for ($i = 0; $i -lt $lines.Count; $i++) {
        $line = $lines[$i]
        if ($line -match '^(\s*)(```|~~~)\s*([\w+-]*)') {
            if ($null -eq $open) {
                $open = @{ Start = $i + 1; Indent = $matches[1].Length; Lang = $matches[3].ToLowerInvariant(); Body = [System.Collections.Generic.List[string]]::new() }
            }
            else {
                [pscustomobject]@{
                    File = $relative; Line = $open.Start; Lang = $open.Lang; Heading = $heading
                    Body = $open.Body.ToArray()
                }
                $open = $null
            }
            continue
        }
        if ($null -ne $open) {
            # Strip the list-item indentation that belongs to Markdown, not to the code.
            $strip = [Math]::Min($open.Indent, $line.Length - $line.TrimStart(' ').Length)
            $open.Body.Add($line.Substring($strip))
        }
        elseif ($line -match '^#{2,6}\s+(.*)$') { $heading = $matches[1] }
    }
    if ($null -ne $open) { throw "${relative}:$($open.Start): unterminated code fence" }
}
