#requires -Version 7
<#
.SYNOPSIS
Assemble every 6502 code block in the corpus and every file in examples/ with Kick Assembler.

.DESCRIPTION
Each block is assembled alone and exactly as written: no added origin, symbols or
wrapper. A block passes only if it is a complete Kick Assembler source.

Blocks that are not Kick Assembler by nature (BASIC, shell, diagrams, pages about
another assembler) are skipped, and every skip is counted and can be listed with
-ShowSkipped. A language tag of `asm` or `kickass` always forces assembly.

A block that assembles but contains `;` text is reported as SILENT: `;` separates
statements in Kick Assembler, so a "comment" can turn into real instructions.

Assembling is not proof of behaviour. This script does not run anything in VICE.
#>
[CmdletBinding()]
param(
    [string[]]$Path,                # pages or example files; without it, everything is assembled
    [string]$KickAss = $(if ($env:KICKASS_JAR) { $env:KICKASS_JAR } else { 'C:\Tools\KickAssembler\KickAss.jar' }),
    [string]$MinimumVersion = '5.25',
    [string]$JsonPath,
    [switch]$ShowSkipped,
    [switch]$SummaryOnly
)

$ErrorActionPreference = 'Stop'
$repoRoot = Split-Path $PSScriptRoot -Parent
. (Join-Path $PSScriptRoot 'lib/markdown.ps1')

if (-not (Test-Path -LiteralPath $KickAss)) {
    Write-Host "Kick Assembler not found at '$KickAss'. Pass -KickAss or set KICKASS_JAR." -ForegroundColor Red
    exit 2
}
$banner = (& java -jar $KickAss 2>&1) -join "`n"
if ($banner -notmatch 'Kick Assembler v(\d+\.\d+)') {
    Write-Host "Could not run Kick Assembler (is java on PATH?):`n$banner" -ForegroundColor Red
    exit 2
}
$version = $matches[1]
if ([version]$version -lt [version]$MinimumVersion) {
    Write-Host "Kick Assembler $version is older than $MinimumVersion." -ForegroundColor Red
    exit 2
}

# Pages and headings whose subject is a different assembler.
$otherDialectPaths = '^$'
$otherDialectHeading = '\b(ACME|CA65|cc65|64tass|Buddy|MADS)\b'
$mnemonics = 'adc|and|asl|bcc|bcs|beq|bit|bmi|bne|bpl|brk|bvc|bvs|clc|cld|cli|clv|cmp|cpx|cpy|dec|dex|dey|eor|inc|inx|iny|jmp|jsr|lda|ldx|ldy|lsr|nop|ora|pha|php|pla|plp|rol|ror|rti|rts|sbc|sec|sed|sei|sta|stx|sty|tax|tay|tsx|txa|txs|tya|lax|sax|dcp|isc|slo|rla|sre|rra|anc|alr|arr|sbx'
# Matches an instruction at line start, or after a label / macro-style prefix.
$instructionPattern = "(?i)^\s*([A-Za-z_.!][\w.]*:?\s+)?($mnemonics)(\.[a-z]+)?(\s|$|;|:)"
$directivePattern = '(?i)^\s*([A-Za-z_]\w*:?\s+)?(\*\s*=|\.(pc|byte|word|text|const|var|label|macro|segment|setcpu|export|fill)\b|!\w+|BasicUpstart2)'

function Get-SkipReason($Block) {
    if ($Block.Lang -eq 'kickass') { return $null }
    if ($Block.File -match $otherDialectPaths -or $Block.Heading -match $otherDialectHeading) { return 'other-assembler' }
    if ($Block.Lang -eq 'asm') { return $null }
    if ($Block.Lang -in @('basic', 'screen', 'md', 'yaml', 'text')) { return "lang-$($Block.Lang)" }

    $code = @($Block.Body | Where-Object { $_.Trim() })
    if ($code.Count -eq 0) { return 'empty' }
    if ($code[0] -match '^\s*(\$\s*)?(java|x64sc|acme|ca65|ld65|64tass|bk)\s') { return 'shell-or-monitor' }
    if (@($code | Where-Object { $_ -match '^\s*\d+\s+[A-Z?]' }).Count -eq $code.Count) { return 'basic' }
    if (@($code | Where-Object { $_ -match $instructionPattern -or $_ -match $directivePattern -or $_ -match '^\s*;' }).Count -gt 0) { return $null }
    return 'not-6502-code'
}

# Coarse, static reasons a block cannot be Kick Assembler source. One block can have several.
function Get-Symptoms($Block) {
    $code = @($Block.Body | ForEach-Object { ($_ -replace '//.*$', '') -replace '"[^"]*"', '""' })
    # A `;` in a comment, in text, inside .for ( ; ; ) or before a directive is fine.
    if (($code -replace '//.*', '' -replace '"[^"\n]*"', '' -replace '(?m)\.for\s*\([^\n]*?;[^\n]*?;[^\n]*', '' -replace ';\s*\.[a-z]', '') -match ';') { 'semicolon-comment' }
    if ($code -match "(?i)^(?!\s*($mnemonics)\b)[A-Za-z_]\w*(\s+($mnemonics)\b.*|\s*)$") { 'label-without-colon' }
    if ($code -match '^\s*(!(to|cpu|macro|align|byte|word|source|zone)\b|\.(segment|setcpu|export|proc|endproc)\b)') { 'other-dialect-directive' }
}

# Root documents about the repository itself are not corpus content (same set audit.ps1 exempts).
$corpus = Get-CorpusMarkdownFiles $repoRoot | Sort-Object FullName | Where-Object {
    [IO.Path]::GetRelativePath($repoRoot, $_.FullName) -notin @('README.md', 'ATTRIBUTION.md', 'PLAN.md', 'CONTRIBUTING.md', '.github/pull_request_template.md', 'TOPICS.md', 'STYLE.md')
}
$blocks = @(
    foreach ($file in $corpus) { Get-CodeBlocks $file $repoRoot | Where-Object Info -ne 'excerpt' }   # parts of example files
    foreach ($file in Get-ChildItem -LiteralPath (Join-Path $repoRoot 'examples') -Recurse -Filter '*.asm' -File) { Get-ExampleBlock $file $repoRoot }
)
if ($Path) {
    # A page also stands for the example files it links to.
    $wanted = foreach ($item in $Path) {
        $full = (Resolve-Path -LiteralPath $item -ErrorAction Stop).Path
        [IO.Path]::GetRelativePath($repoRoot, $full).Replace('\', '/')
        if ($full -like '*.md') {
            foreach ($m in [regex]::Matches((Get-Content -LiteralPath $full -Raw), '\]\(([^)#]+\.asm)\)')) {
                $file = Join-Path (Split-Path $full) $m.Groups[1].Value
                [IO.Path]::GetRelativePath($repoRoot, [IO.Path]::GetFullPath($file)).Replace('\', '/')
            }
        }
    }
    $blocks = @($blocks | Where-Object { $_.File.Replace('\', '/') -in $wanted })
    if (-not $blocks) { throw "No code blocks in: $($Path -join ', ')" }
}
$toAssemble = [System.Collections.Generic.List[object]]::new()
$skipped = [System.Collections.Generic.List[object]]::new()
foreach ($block in $blocks) {
    $reason = Get-SkipReason $block
    if ($reason) { $skipped.Add([pscustomobject]@{ File = $block.File; Line = $block.Line; Reason = $reason }) }
    else {
        $block | Add-Member Symptoms @(Get-Symptoms $block)
        $toAssemble.Add($block)
    }
}

$work = Join-Path ([IO.Path]::GetTempPath()) "c64ctx-asm-$([guid]::NewGuid().ToString('n'))"
[void](New-Item -ItemType Directory -Path $work)
try {
    $results = $toAssemble | ForEach-Object -ThrottleLimit ([Environment]::ProcessorCount) -Parallel {
        $block = $_
        $dir = Join-Path $using:work ([guid]::NewGuid().ToString('n'))
        [void](New-Item -ItemType Directory -Path $dir)
        $source = Join-Path $dir 'block.asm'
        Set-Content -LiteralPath $source -Value $block.Body
        $output = (& java -jar $using:KickAss $source -o (Join-Path $dir 'block.prg') -libdir (Join-Path $using:PSScriptRoot 'lib') -libdir ($block.Folder ?? $dir) 2>&1) -join "`n"
        $ok = $LASTEXITCODE -eq 0
        $message = ''
        $errorLine = 0
        if (-not $ok) {
            if ($output -match '\(.*?block\.asm (\d+):\d+\) Error: ([^\r\n]+)') {
                $errorLine = [int]$matches[1]; $message = $matches[2].Trim()
            }
            elseif ($output -match 'Error: ([^\r\n]+)\s+at line (\d+)') {
                $message = $matches[1].Trim(); $errorLine = [int]$matches[2]
            }
            elseif ($output -match 'Error: ([^\r\n]+)') { $message = $matches[1].Trim() }
            else { $message = ($output -split "`n" | Where-Object { $_.Trim() } | Select-Object -Last 1) }
        }
        $status = if (-not $ok) { 'FAIL' } elseif ($block.Symptoms -contains 'semicolon-comment') { 'SILENT' } else { 'PASS' }
        [pscustomobject]@{
            File = $block.File; Line = $block.Line; Status = $status
            SourceLine = $(if ($errorLine) { $block.Line + $errorLine } else { 0 })
            Error = $message; Symptoms = $block.Symptoms
        }
    }
}
finally {
    Remove-Item -LiteralPath $work -Recurse -Force
}
$results = @($results | Sort-Object File, Line)

function Get-Domain([string]$path) {
    $domain = Get-CanonicalDomain $path
    if ($domain -eq 'cpu/6502') { return 'cpu' }
    return $domain
}

if (-not $SummaryOnly) {
    foreach ($r in $results | Where-Object Status -ne 'PASS') {
        $detail = if ($r.Status -eq 'SILENT') { "assembles, but ';' text is compiled as code" } else { "line $($r.SourceLine): $($r.Error)" }
        Write-Host "$($r.Status) $($r.File):$($r.Line)  $detail"
    }
}
if ($ShowSkipped) { $skipped | ForEach-Object { Write-Host "SKIP $($_.File):$($_.Line)  $($_.Reason)" } }

$domains = @($blocks | ForEach-Object { Get-Domain $_.File } | Sort-Object -Unique)
$table = foreach ($domain in $domains) {
    $r = @($results | Where-Object { (Get-Domain $_.File) -eq $domain })
    [pscustomobject]@{
        Domain = $domain
        Blocks = @($blocks | Where-Object { (Get-Domain $_.File) -eq $domain }).Count
        Skipped = @($skipped | Where-Object { (Get-Domain $_.File) -eq $domain }).Count
        Asm = $r.Count
        Pass = @($r | Where-Object Status -eq 'PASS').Count
        Silent = @($r | Where-Object Status -eq 'SILENT').Count
        Fail = @($r | Where-Object Status -eq 'FAIL').Count
    }
}
Write-Host "`nKick Assembler $version"
$table | Format-Table -AutoSize | Out-String | Write-Host
$pass = @($results | Where-Object Status -eq 'PASS').Count
$silent = @($results | Where-Object Status -eq 'SILENT').Count
$fail = @($results | Where-Object Status -eq 'FAIL').Count
Write-Host "Code blocks: $(@($blocks).Count)  skipped: $($skipped.Count)  assembled: $($results.Count)  pass: $pass  silent: $silent  fail: $fail"
Write-Host 'Skip reasons:'
$skipped | Group-Object Reason | Sort-Object Name | ForEach-Object { Write-Host "  $($_.Name): $($_.Count)" }
Write-Host 'Symptoms in failing or silent blocks (a block can have several):'
$results | Where-Object Status -ne 'PASS' | ForEach-Object Symptoms | Group-Object | Sort-Object Count -Descending |
    ForEach-Object { Write-Host "  $($_.Name): $($_.Count)" }

if ($JsonPath) {
    @{ version = $version; results = $results; skipped = $skipped } | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath $JsonPath
}
if ($fail -or $silent) { exit 1 }
exit 0
