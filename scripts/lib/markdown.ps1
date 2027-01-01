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
# language tag, nearest heading, and body lines with list indentation removed. Info is the
# rest of the fence line: a `kickass excerpt` is a part of an example file, not a program.
function Get-CodeBlocks([IO.FileInfo]$File, [string]$repoRoot) {
    $relative = [IO.Path]::GetRelativePath($repoRoot, $File.FullName).Replace('\', '/')
    $lines = @(Get-Content -LiteralPath $File.FullName)
    $heading = ''
    $open = $null
    for ($i = 0; $i -lt $lines.Count; $i++) {
        $line = $lines[$i]
        if ($line -match '^(\s*)(```|~~~)\s*([\w+-]*)\s*(.*)$') {
            if ($null -eq $open) {
                $open = @{ Start = $i + 1; Indent = $matches[1].Length; Lang = $matches[3].ToLowerInvariant(); Info = $matches[4].Trim(); Body = [System.Collections.Generic.List[string]]::new() }
            }
            else {
                [pscustomobject]@{
                    File = $relative; Line = $open.Start; Lang = $open.Lang; Info = $open.Info; Heading = $heading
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

# The example files (examples/**/*.asm) that a page links to.
function Get-LinkedExamples([IO.FileInfo]$File) {
    $text = Get-ContentWithoutFences (Get-Content -LiteralPath $File.FullName -Raw)
    foreach ($target in @([regex]::Matches($text, '\]\(([^)#:]+\.asm)\)') | ForEach-Object { $_.Groups[1].Value } | Select-Object -Unique)) {
        $full = [IO.Path]::GetFullPath((Join-Path $File.DirectoryName $target))
        if ($full -match '[\\/]examples[\\/]' -and (Test-Path -LiteralPath $full)) { Get-Item -LiteralPath $full }
    }
}

# An example file as one code block, so the scripts can test it like a block on a page.
# Folder is where the files that it imports stand.
function Get-ExampleBlock([IO.FileInfo]$File, [string]$repoRoot) {
    [pscustomobject]@{
        File = [IO.Path]::GetRelativePath($repoRoot, $File.FullName).Replace('\', '/'); Line = 0; Lang = 'kickass'; Info = ''
        Heading = ''; Body = @(Get-Content -LiteralPath $File.FullName); Folder = $File.DirectoryName
    }
}

# The programs to test: the blocks of these pages and the example files they link to. Without
# pages: the whole corpus and every example file. An .asm file may stand in the list itself.
function Get-Programs([string[]]$Path, [string]$repoRoot) {
    if ($Path) {
        $files = @($Path | ForEach-Object { Get-Item -LiteralPath $_ })
        $pages = @($files | Where-Object Extension -eq '.md')
        $examples = @($files | Where-Object Extension -eq '.asm') + @($pages | ForEach-Object { Get-LinkedExamples $_ })
    }
    else {
        $pages = @(Get-CorpusMarkdownFiles $repoRoot | Sort-Object FullName)
        $examples = @(Get-ChildItem -LiteralPath (Join-Path $repoRoot 'examples') -Recurse -Filter '*.asm' -File)
    }
    foreach ($page in $pages) { Get-CodeBlocks $page $repoRoot | Where-Object Info -ne 'excerpt' }
    foreach ($example in @($examples | Sort-Object FullName -Unique)) { Get-ExampleBlock $example $repoRoot }
}
