#requires -Version 7
<#
.SYNOPSIS
Compare the lookup tables in the corpus with mist64/c64ref, row by row.

.DESCRIPTION
c64ref is used at one pinned commit so a result can be reproduced. It is cloned into
the user's local application data on first use; pass -C64Ref to use another checkout.

Address/symbol tables are checked on every page that has them. The other checks name
their page below. A page marked `verified: source` MUST have at least one comparison
here, otherwise the marker is an error. Local only; not run in CI.

Only table cells are compared. Prose, purpose columns and constraints are not.
#>
param(
    [string]$C64Ref,
    [switch]$ShowPages
)

$ErrorActionPreference = 'Stop'
$repoRoot = Split-Path $PSScriptRoot -Parent
. (Join-Path $PSScriptRoot 'lib/markdown.ps1')
$pinned = 'd9e288a9024d756e3216adc8ad6cba972fcb164e'

if (-not $C64Ref) {
    $C64Ref = Join-Path ([Environment]::GetFolderPath('LocalApplicationData')) "c64-ctx/c64ref-$($pinned.Substring(0, 8))"
    if (-not (Test-Path -LiteralPath (Join-Path $C64Ref '.git'))) {
        [void](New-Item -ItemType Directory -Force -Path $C64Ref)
        & git -C $C64Ref init -q
        & git -C $C64Ref fetch -q --depth 1 https://github.com/mist64/c64ref.git $pinned
        & git -C $C64Ref -c advice.detachedHead=false checkout -q FETCH_HEAD
    }
}
$commit = & git -C $C64Ref rev-parse HEAD
if ($commit -ne $pinned) {
    Write-Host "c64ref at '$C64Ref' is '$commit', expected $pinned." -ForegroundColor Red
    exit 2
}

$failures = [System.Collections.Generic.List[string]]::new()
$compared = @{}

function Read-Source([string]$path) { Get-Content -LiteralPath (Join-Path $C64Ref "src/$path") }

function Test-Value([string]$page, [int]$line, [string]$what, $actual, $expected) {
    $compared[$page] = 1 + [int]$compared[$page]
    if ("$actual" -cne "$expected") { $failures.Add("${page}:$line  ${what}: page has '$actual', c64ref has '$expected'") }
}

# Table rows of a page: line number, nearest heading and cells without backticks.
function Get-TableRows([string]$page) {
    $heading = ''
    $number = 0
    foreach ($line in Get-Content -LiteralPath (Join-Path $repoRoot $page)) {
        $number++
        if ($line -match '^#{2,6}\s+(.*)$') { $heading = $matches[1] }
        elseif ($line -match '^\|(.*)\|\s*$') {
            $cells = @($matches[1] -split '(?<!\\)\|' | ForEach-Object { $_.Trim().Replace('`', '') })
            [pscustomobject]@{ Line = $number; Heading = $heading; Cells = $cells }
        }
    }
}

function Get-Section([string[]]$lines, [string]$name) {
    $inside = $false
    foreach ($line in $lines) {
        if ($line -match '^\[(.+)\]$') { $inside = $matches[1] -eq $name; continue }
        if ($inside -and $line -and $line -notmatch '^#(\s|$)') { $line }
    }
}

# Every fact of a kind has to be on the page, not only the ones it happens to list.
function Test-Complete([string]$page, [string]$what, $expectedKeys, $seen) {
    $missing = @($expectedKeys | Where-Object { -not $seen.ContainsKey($_) })
    Test-Value $page 1 "$what missing from the page" "missing: $($missing -join ' ')".TrimEnd() 'missing:'
}

# --- address/symbol tables, all pages -------------------------------------------------
$symbols = @{}      # symbol -> addresses
function Add-Symbol([string]$name, [int]$address) {
    if (-not $symbols.ContainsKey($name)) { $symbols[$name] = [System.Collections.Generic.List[int]]::new() }
    $symbols[$name].Add($address)
}
foreach ($line in Read-Source 'c64mem/symbols.txt') {
    if ($line -match '^\$([0-9A-F]{4}) (\w+)') { Add-Symbol $matches[2] ([Convert]::ToInt32($matches[1], 16)) }
}
$kernal = @{}
foreach ($line in Read-Source 'kernal/kernal_prg.txt') {
    if ($line -match '^\$([0-9A-F]{4})\s+(\w+)') {
        $kernal[$matches[2]] = [Convert]::ToInt32($matches[1], 16)
        Add-Symbol $matches[2] $kernal[$matches[2]]
    }
}
foreach ($file in Get-CorpusMarkdownFiles $repoRoot | Sort-Object FullName) {
    $page = [IO.Path]::GetRelativePath($repoRoot, $file.FullName).Replace('\', '/')
    if ($page -notmatch '/' -or $page -match 'README\.md$') { continue }
    foreach ($row in Get-TableRows $page) {
        # These are BASIC keywords, not symbols; they are compared with the ROM below.
        if ($page -eq 'basic/routines.md' -and $row.Heading -match '(statements|functions)$') { continue }
        if ($row.Cells.Count -lt 2) { continue }
        $address, $name = $row.Cells[0], $row.Cells[1]
        if ($address -notmatch '^\$[0-9A-Fa-f]{4}') { $address, $name = $name, $address }
        if ($address -notmatch '^\$([0-9A-Fa-f]{4})(-\$[0-9A-Fa-f]{4})?$') { continue }
        $value = [Convert]::ToInt32($matches[1], 16)
        if ($name -cnotmatch '^[A-Z][A-Z0-9]+$' -or -not $symbols.ContainsKey($name)) { continue }
        $known = $symbols[$name]
        # A symbol for a multi-byte field may be listed once per byte (TIME).
        if ($name -eq 'TIME' -and $value -in 0xA1, 0xA2) { $known = @($value) }
        $shown = if ($known -contains $value) { '${0:X4}' -f $value } else { ($known | ForEach-Object { '${0:X4}' -f $_ }) -join ' or ' }
        Test-Value $page $row.Line "address of $name" ('${0:X4}' -f $value) $shown
    }
}
$seen = @{}
foreach ($row in Get-TableRows 'kernal/jump-table.md') { if ($row.Cells.Count -gt 1) { $seen[$row.Cells[1]] = 1 } }
$categories = @{}
foreach ($line in Read-Source 'kernal/generate.py') { if ($line -match "^\s*0x(FF[0-9A-F]{2}): '(\w+)'" -and -not $categories.ContainsKey($matches[1])) { $categories[$matches[1]] = $matches[2] } }
foreach ($row in Get-TableRows 'kernal/jump-table.md') {
    if ($row.Cells[0] -match '^\$(FF[0-9A-F]{2})$') { Test-Value 'kernal/jump-table.md' $row.Line "category of $($row.Cells[1])" $row.Cells[2] $categories[$matches[1]] }
}
Test-Complete 'kernal/jump-table.md' 'KERNAL calls' ($kernal.Keys | Sort-Object) $seen

# --- CPU ------------------------------------------------------------------------------
$cpu = Read-Source '6502/cpu_6502.txt'
$modeNames = @{ '' = 'imp'; 'A' = 'acc'; '#d8' = 'imm'; 'a8' = 'zp'; 'a8,X' = 'zpx'; 'a8,Y' = 'zpy'; 'a16' = 'abs'; 'a16,X' = 'abx'; 'a16,Y' = 'aby'; '(a16)' = 'ind'; '(a8,X)' = 'izx'; '(a8),Y' = 'izy'; 'r8' = 'rel' }
$modeSyntax = @{ '' = ''; 'A' = 'A'; '#d8' = '#$nn'; 'a8' = '$nn'; 'a8,X' = '$nn,X'; 'a8,Y' = '$nn,Y'; 'a16' = '$nnnn'; 'a16,X' = '$nnnn,X'; 'a16,Y' = '$nnnn,Y'; '(a16)' = '($nnnn)'; '(a8,X)' = '($nn,X)'; '(a8),Y' = '($nn),Y'; 'r8' = '$nnnn' }
$modeProse = @{ '' = 'implied'; '#d8' = 'immediate'; 'a8' = 'zero page'; 'a8,X' = 'zero page,X'; 'a16' = 'absolute'; 'a16,X' = 'absolute,X' }
$bytesOf = @{}
foreach ($line in Get-Section $cpu 'addmodes') {
    $f = -split $line
    $key = if ($f[0] -eq '-') { '' } else { $f[0] }
    $bytesOf[$key] = $f[1]
}
$timing = @{}
foreach ($line in Get-Section $cpu 'timing') { $f = -split $line; $timing[$f[0]] = $f[1] }
$operations = @{}
foreach ($line in Get-Section $cpu 'operations') { $f = ($line -replace '\s##.*$', '') -split '\s+', 4; $operations[$f[0]] = @{ Flags = $f[2]; Text = "$($f[3])".Trim(); Alt = ($line -match '\s##\s*(.*)$') ? $matches[1].Trim() : '' } }
$opcodes = @{}
foreach ($line in Get-Section $cpu 'opcodes') {
    if ($line -match '^([0-9A-F]{2})\s+(\*?)(\w+)\s*(\S*)\s*$') { $opcodes[$matches[1]] = @{ Illegal = [bool]$matches[2]; Name = $matches[3]; Mode = $matches[4] } }
}

$page = 'cpu/6502/instruction-set.md'
$seen = @{}
foreach ($row in Get-TableRows $page) {
    if ($row.Heading -ne 'instruction-set' -or $row.Cells.Count -lt 7 -or $row.Cells[2] -notmatch '^\$([0-9A-F]{2})$') { continue }
    $code = $matches[1]; $op = $opcodes[$code]; $seen[$code] = 1
    $base, $extra = $timing[$code] -split '\+', 2
    $notes = switch ($extra) { 'p' { '+p' } 't+p' { '+b' } default { '' } }
    $flags = ($operations[$op.Name].Flags.ToCharArray() | Where-Object { $_ -ne '-' }) -join ','
    if ($op.Name -in 'PLP', 'RTI') { $flags = 'all' }
    elseif ($flags -match '[01]') {
        # c64ref writes a forced flag as its value; the page names the flag.
        $letters = 'NV-BDIZC'
        $flags = (0..7 | Where-Object { $operations[$op.Name].Flags[$_] -ne '-' } | ForEach-Object { $letters[$_] }) -join ','
    }
    if (-not $flags) { $flags = '—' }
    $pageFlags = ($row.Cells[6] -replace '\s*[=(].*$', '')
    Test-Value $page $row.Line "`$$code" "$($row.Cells[0]) $($row.Cells[1]) bytes=$($row.Cells[3]) cycles=$($row.Cells[4])$($row.Cells[5]) flags=$pageFlags" `
        "$($op.Name) $($modeNames[$op.Mode]) bytes=$($bytesOf[$op.Mode]) cycles=$base$notes flags=$flags"
}
Test-Complete $page 'documented opcodes' ($opcodes.Keys | Where-Object { -not $opcodes[$_].Illegal } | Sort-Object) $seen

$page = 'cpu/6502/illegal-opcodes.md'
$seen = @{}
foreach ($row in Get-TableRows $page) {
    if ($row.Heading -eq 'lookup' -and $row.Cells.Count -ge 5 -and $row.Cells[1] -match '\$') {
        $name = $row.Cells[0]
        foreach ($item in $row.Cells[1] -split ',\s+(?=\$)') {
            $code, $syntax = $item -split ' ', 2
            $code = $code.TrimStart('$'); $seen[$code] = 1; $op = $opcodes[$code]
            Test-Value $page $row.Line "`$$code" "$name $syntax".Trim() "$($op.Name) $($modeSyntax[$op.Mode])".Trim()
        }
        if ($name -ne 'NOP') {
            # Undocumented SBC ($EB) is described among the documented mnemonics, which use letters.
            $flags = $operations[$name].Flags -creplace '[NVBDIZC]', '*'; if ($flags -eq '--------') { $flags = 'none' }
            Test-Value $page $row.Line "$name flags" $row.Cells[3] $flags
            Test-Value $page $row.Line "$name operation" $row.Cells[2] $operations[$name].Text
            Test-Value $page $row.Line "$name alt names" $row.Cells[4] $operations[$name].Alt
        }
    }
    elseif ($row.Heading -eq 'nop-variants' -and $row.Cells[0] -match '^\$([0-9A-F]{2})$') {
        $code = $matches[1]; $op = $opcodes[$code]
        Test-Value $page $row.Line "`$$code" "NOP $($row.Cells[1]) $($row.Cells[2]) $($row.Cells[3])" `
            "$($op.Name) $($modeProse[$op.Mode]) $($bytesOf[$op.Mode]) $($timing[$code] -replace '\+p', '+')"
    }
}
Test-Complete $page 'undocumented opcodes' ($opcodes.Keys | Where-Object { $opcodes[$_].Illegal } | Sort-Object) $seen

# Same mapping as scrcode_from_petscii in c64ref's charset/generate.py.
function ConvertTo-ScreenCode([int]$c) {
    if ($c -eq 0xFF) { $c = 0xDE }
    if ($c -lt 0x40) { return $c }
    if ($c -lt 0x60) { return $c - 0x40 }
    if ($c -lt 0x80) { return $c - 0x20 }
    if ($c -lt 0xC0) { return $c - 0x40 }
    return $c - 0x80
}

# --- character set --------------------------------------------------------------------
$chargen = [IO.File]::ReadAllBytes((Join-Path $C64Ref 'src/charset/chargen'))
foreach ($set in @{ Page = 'charset/chargen-primary.md'; Offset = 0; Names = 'C64IPRI.TXT' }, @{ Page = 'charset/chargen-alternate.md'; Offset = 2048; Names = 'C64IALT.TXT' }) {
    $seen = @{}
    $glyphNames = @{}
    foreach ($line in Read-Source "charset/$($set.Names)") { if ($line -match '^0x([0-9A-F]{2})\s+0x\S+\s+# (.*)$') { $glyphNames[[Convert]::ToInt32($matches[1], 16)] = $matches[2].Trim() } }
    foreach ($row in Get-TableRows $set.Page) {
        if ($row.Cells.Count -lt 4 -or $row.Cells[0] -notmatch '^\$([0-9A-F]{2})$') { continue }
        $code = [Convert]::ToInt32($matches[1], 16); $seen[$code] = 1
        $start = $set.Offset + $code * 8
        $petscii = [Convert]::ToInt32($row.Cells[1].TrimStart('$'), 16)
        Test-Value $set.Page $row.Line "screen code of $($row.Cells[1])" (ConvertTo-ScreenCode $petscii) ($code -band 0x7F)
        Test-Value $set.Page $row.Line ('name of ${0:X2}' -f $code) $row.Cells[2] ($code -lt 0x80 ? $glyphNames[$petscii] : '(reverse video)')
        Test-Value $set.Page $row.Line ('glyph ${0:X2}' -f $code) $row.Cells[-1] (($chargen[$start..($start + 7)] | ForEach-Object { '{0:X2}' -f $_ }) -join ' ')
    }
    Test-Complete $set.Page 'screen codes' (0..255) $seen
}

$control = @{}
foreach ($line in Read-Source 'charset/control_codes_c64.txt') { if ($line -match '^([0-9A-F]{2}) (\w+)') { $control[$matches[1]] = $matches[2] } }
foreach ($page in 'charset/control-codes.md', 'charset/petscii.md') {
    $seen = @{}
    foreach ($row in Get-TableRows $page) {
        if ($page -eq 'charset/petscii.md' -and $row.Heading -notmatch 'control codes') { continue }
        if ($row.Cells[0] -notmatch '^\$([0-9A-F]{2})$') { continue }
        $code = $matches[1]; $seen[$code] = 1
        Test-Value $page $row.Line "`$$code" $row.Cells[1] $control[$code]
    }
    if ($page -eq 'charset/control-codes.md') { Test-Complete $page 'control codes' ($control.Keys | Sort-Object) $seen }
}

$keyboard = Read-Source 'charset/keyboard_c64.txt'
$page = 'charset/keyboard-matrix.md'
$caps = @($keyboard | Where-Object { $_ -match '^cap ' } | ForEach-Object { , @(-split ($_ -replace '^cap\s+', '')) })
$capAlias = @{ 'INST/DEL' = 'DEL'; 'CRSR ↔' = '←CRSR→'; 'CRSR ↕' = '↑CRSR↓'; 'RUN/STOP' = 'STOP' }
foreach ($row in Get-TableRows $page) {
    if ($row.Heading -match '8×8 matrix' -and $row.Cells[0] -match '^[0-7]$') {
        $r = [int]$row.Cells[0]
        foreach ($c in 0..7) {
            $cap = $row.Cells[$c + 1]
            if ($capAlias.ContainsKey($cap)) { $cap = $capAlias[$cap] }
            $cap = $cap -replace '^(F\d)/F\d$', '$1' -replace '^(\d) .$', '$1'
            Test-Value $page $row.Line "key row $r col $c" $cap.ToUpperInvariant() $caps[$r][$c].ToUpperInvariant()
        }
    }
}

$tables = @{ 'none' = 'regular'; 'SHIFT' = 'shift'; 'C=' = 'cbm'; 'CTRL' = 'ctrl' }
$modifierKeys = @($keyboard | Where-Object { $_ -match '^mod ' } | ForEach-Object { [Convert]::ToInt32((-split $_)[1], 16) })
$decodeRows = 0
foreach ($row in Get-TableRows $page) {
    if ($row.Heading -notmatch 'decode tables' -or $row.Cells[1] -notmatch '^[0-7]$') { continue }
    $decodeRows++
    $r = [int]$row.Cells[1]
    $source = @($keyboard | Where-Object { $_ -match "^$($tables[$row.Cells[0]])\s+[0-9A-F]{2} " })
    $bytes = @((-split $source[$r]) | Select-Object -Skip 1)
    foreach ($c in 0..7) {
        $expected = if ($modifierKeys -contains ($r * 8 + $c)) { 'mod' } elseif ($bytes[$c] -eq 'FF') { '—' } else { "`$$($bytes[$c])" }
        Test-Value $page $row.Line "$($row.Cells[0]) row $r col $c" $row.Cells[$c + 2] $expected
    }
}
Test-Value $page 1 'decode table rows' $decodeRows 32

$page = 'charset/screen-codes.md'
foreach ($row in Get-TableRows $page) {
    if ($row.Heading -notmatch 'primary set' -or $row.Cells[2] -notmatch '^\$([0-9A-F]{2})(?:-\$([0-9A-F]{2}))?$') { continue }
    $first = ConvertTo-ScreenCode ([Convert]::ToInt32($matches[1], 16))
    $expected = '${0:X2}' -f $first
    if ($matches[2]) { $expected += '-${0:X2}' -f (ConvertTo-ScreenCode ([Convert]::ToInt32($matches[2], 16))) }
    Test-Value $page $row.Line "screen code of PETSCII $($row.Cells[2])" $row.Cells[0] $expected
}

# --- colors ---------------------------------------------------------------------------
$page = 'colors/palette.md'
$luma = @{}
$inModel = $true
foreach ($line in Read-Source 'colors/script.js') {
    if ($line -match '// first revision') { $inModel = $false }
    if ($inModel -and $line -match '^\s*mc\[.*=\s*(\d+);') {
        $value = $matches[1]
        foreach ($m in [regex]::Matches($line, 'mc\[ 0x([0-9a-f]) \]')) { $luma[$m.Groups[1].Value.ToUpper()] = $value }
    }
}
$luma['0'] = '0'
# The 2001 values come as a palette file with VICE.
$vice = if ($env:VICE_X64SC) { Split-Path (Split-Path $env:VICE_X64SC) } else { 'C:\Tools\GTK3VICE-3.11-win64' }
$old = @(Get-Content -LiteralPath (Join-Path $vice 'C64/pepto-pal.vpl') | Where-Object { $_ -match '^\s*[0-9A-Fa-f]{2}\s' } | ForEach-Object { '#' + (((-split $_)[0..2]) -join '').ToUpper() })
$palette = @(Read-Source 'charset/palette_c64.txt' | Where-Object { $_ -match '^[0-9A-F]{6}\s' } | ForEach-Object { , @(-split $_) })
foreach ($row in Get-TableRows $page) {
    if ($row.Cells[0] -notmatch '^\$([0-9A-F])$') { continue }
    Test-Value $page $row.Line "luma of $($row.Cells[0])" $row.Cells[2] $luma[$matches[1]]
    [void]($row.Cells[0] -match '^\$([0-9A-F])$')
    $entry = $palette[[Convert]::ToInt32($matches[1], 16)]
    Test-Value $page $row.Line "color $($row.Cells[0])" "$($row.Cells[1]) $($row.Cells[3] -replace ' !\[.*$')" "$($entry[1]) #$($entry[0])"
    [void]($row.Cells[0] -match '^\$([0-9A-F])$')
    Test-Value $page $row.Line "2001 color $($row.Cells[0])" ($row.Cells[4] -replace ' !\[.*$') $old[[Convert]::ToInt32($matches[1], 16)]
}

# The author's formula: https://www.pepto.de/projects/colorvic/ with brightness 50 and contrast 100.
$angle = @{ '4' = 2; '2' = 4; 'A' = 4; '8' = 5; '9' = 6; '7' = 7; '5' = 10; 'D' = 10; '3' = 12; '6' = 15; 'E' = 15 }
function Get-Colodore([double]$level, $hue, [double]$saturation, [int]$limit = 255) {
    $u = 0; $v = 0
    if ($null -ne $hue) {
        $a = (11.25 + $hue * 22.5) * [Math]::PI / 180
        $u = [Math]::Cos($a) * $saturation * 0.8; $v = [Math]::Sin($a) * $saturation * 0.8
    }
    $y, $u, $v = (8 * $level * 1.2), ($u * 1.2), ($v * 1.2)
    $hex = foreach ($c in ($y + 1.14 * $v), ($y - 0.396 * $u - 0.581 * $v), ($y + 2.029 * $u)) {
        $c = [Math]::Min(255.0, [Math]::Max(0.0, $c))
        $c = 255 * [Math]::Pow([Math]::Pow($c / 255, 2.8), 1 / 2.2)
        '{0:X2}' -f [int][Math]::Min($limit, [Math]::Floor($c + 0.5))
    }
    return '#' + ($hex -join '')
}
$page = 'colors/palettes.md'
$viceColodore = @(Get-Content -LiteralPath (Join-Path $vice 'C64/colodore.vpl') | Where-Object { $_ -match '^\s*[0-9A-Fa-f]{2}\s' } | ForEach-Object { '#' + (((-split $_)[0..2]) -join '').ToUpper() })
foreach ($row in Get-TableRows $page) {
    if ($row.Cells[0] -notmatch '^\$([0-9A-F]) ') { continue }
    $digit = $matches[1]
    $n = [Convert]::ToInt32($digit, 16)
    $level = [double]$luma[$digit]
    $expected = (Get-Colodore $level $angle[$digit] 50), (Get-Colodore $level $angle[$digit] 60 ($n -eq 1 ? 0xF7 : 0xEF)), $viceColodore[$n], $old[$n]
    foreach ($i in 0..3) { Test-Value $page $row.Line "palette $($i + 1), color $digit" ($row.Cells[$i + 1] -replace ' !\[.*$') $expected[$i] }
}
$page = 'colors/luma-clusters.md'
$first = @{ '0' = '0' }
foreach ($line in Read-Source 'colors/script.js') {
    if ($line -match '^\s*fr\[.*=\s*8 \* (\d+);') {
        $value = [string](8 * [int]$matches[1])
        foreach ($m in [regex]::Matches($line, 'fr\[ 0x([0-9a-f]) \]')) { $first[$m.Groups[1].Value.ToUpper()] = $value }
    }
}
foreach ($row in Get-TableRows $page) {
    if ($row.Heading -notmatch '(\d) levels') { continue }
    $table = $matches[1] -eq '9' ? $luma : $first
    if ($row.Cells[0] -notmatch '^\d+$') { continue }
    $expected = @($table.Keys | Where-Object { $table[$_] -eq $row.Cells[0] } | Sort-Object) -join ' '
    $listed = @([regex]::Matches($row.Cells[2], '\(`?\$([0-9A-F])`?\)') | ForEach-Object { $_.Groups[1].Value } | Sort-Object) -join ' '
    Test-Value $page $row.Line "colors of level $($row.Cells[0])" $listed $expected
    foreach ($m in [regex]::Matches($row.Cells[2], '(#[0-9A-F]{6}) COL_\w+ \(\$([0-9A-F])\)')) {
        $digit = $m.Groups[2].Value
        Test-Value $page $row.Line "RGB of color $digit" $m.Groups[1].Value (Get-Colodore ([double]$luma[$digit]) $angle[$digit] 50)
    }
    Test-Value $page $row.Line "gray of level $($row.Cells[0])" ([regex]::Match($row.Cells[1], '#[0-9A-F]{6}').Value) (Get-Colodore ([double]$row.Cells[0]) $null 0)
}

# --- BASIC ROM ------------------------------------------------------------------------
$rom = @{}
$labels = @{}       # label -> address, from Microsoft's source beside the ROM bytes
$pending = @()
foreach ($line in Read-Source 'c64disasm/c64disasm_ms.txt') {
    $text = if ($line.Length -gt 32) { $line.Substring(32) } else { '' }
    $found = if ($text -match '^([A-Z]\w*):') { @($matches[1]) } else { @() }
    if ($line -match '^\.[:,]([0-9A-F]{4}) ((?:[0-9A-F]{2} ?)+)') {
        $address = [Convert]::ToInt32($matches[1], 16); $n = 0
        foreach ($byte in -split $matches[2]) { $rom[$address + $n++] = [Convert]::ToInt32($byte, 16) }
        foreach ($label in $pending + $found) { if (-not $labels.ContainsKey($label)) { $labels[$label] = '$' + $address.ToString('X4') } }
        $pending = @()
    }
    elseif ($line -match '^\s{32}') { $pending += $found }
}
function Get-RomWord([int]$address) { $rom[$address] + 256 * $rom[$address + 1] }
# A list of words; the last letter of each has bit 7 set.
function Get-RomText([int]$address) {
    $text = ''
    do { $byte = $rom[$address++]; $text += [char]($byte -band 127) } while ($byte -lt 128)
    $text
}
$keywords = @(); $address = 0xa09e
foreach ($i in 0..75) { $word = Get-RomText $address; $keywords += $word; $address += $word.Length }

# The tokenizer takes the first keyword whose letters fit; SHIFT ends the comparison, but not on the last letter.
function Get-ShortForm([string]$word) {
    for ($n = 1; $n -lt $word.Length - 1; $n++) {
        $first = $keywords | Where-Object { $_.Length -gt $n + 1 -and $_.StartsWith($word.Substring(0, $n + 1), [StringComparison]::Ordinal) } | Select-Object -First 1
        if ($first -ceq $word) { return $word.Substring(0, $n) + '{shift-' + $word.Substring($n, 1).ToLowerInvariant() + '}' }
    }
    return '—'
}
$page = 'basic/tokens.md'; $seen = @{}
foreach ($row in Get-TableRows $page) {
    if ($row.Cells[0] -notmatch '^\$([0-9A-F]{2})$' -or $row.Cells[0] -eq '$FF') { continue }
    $token = [Convert]::ToInt32($matches[1], 16); $seen[$row.Cells[0]] = $true
    $word = $keywords[$token - 128]
    Test-Value $page $row.Line "decimal of $($row.Cells[0])" $row.Cells[1] $token
    Test-Value $page $row.Line "keyword of $($row.Cells[0])" $row.Cells[2] $word.Replace('^', '{up}')
    Test-Value $page $row.Line "short form of $word" $row.Cells[3] $(if ($word -eq 'PRINT') { '?' } else { Get-ShortForm $word })
}
Test-Complete $page 'tokens' (0x80..0xcb | ForEach-Object { '$' + $_.ToString('X2') }) $seen

$page = 'basic/errors.md'; $seen = @{}
foreach ($row in Get-TableRows $page) {
    if ($row.Heading -ne 'lookup' -or $row.Cells[0] -notmatch '^\d+$') { continue }
    $seen[$row.Cells[0]] = $true
    $message = Get-RomText (Get-RomWord (0xa328 + 2 * ([int]$row.Cells[0] - 1)))
    Test-Value $page $row.Line "message $($row.Cells[0])" $row.Cells[1] ($message -replace "\0.*")
}
Test-Complete $page 'messages' (1..30 | ForEach-Object { "$_" }) $seen

$page = 'basic/vectors.md'
foreach ($row in Get-TableRows $page) {
    if ($row.Cells[0] -match '^\$(03[0-9A-F]{2})$') {
        $expected = Get-RomWord (0xe447 + [Convert]::ToInt32($matches[1], 16) - 0x300)
        Test-Value $page $row.Line "start of $($row.Cells[1])" $row.Cells[2] ('$' + $expected.ToString('X4'))
    }
    elseif ($row.Cells[0] -match '^\$([0-9A-F]{4})$') {
        Test-Value $page $row.Line "decimal of $($row.Cells[0])" $row.Cells[1] ([Convert]::ToInt32($matches[1], 16))
        $known = @($symbols[$row.Cells[2]] | ForEach-Object { '$' + $_.ToString('X4') })
        Test-Value $page $row.Line "address of $($row.Cells[2])" $row.Cells[0] $(if ($row.Cells[0] -in $known) { $row.Cells[0] } else { $known -join '/' })
    }
}

$page = 'basic/routines.md'; $seen = @{}
$romAddress = @{}
foreach ($i in 0..0x22) { $romAddress[$keywords[$i]] = 1 + (Get-RomWord (0xa00c + 2 * $i)) }
foreach ($i in 0..22) { $romAddress[$keywords[0x34 + $i]] = Get-RomWord (0xa052 + 2 * $i) }
foreach ($row in Get-TableRows $page) {
    if ($row.Heading -match 'own commands$' -and $row.Cells[1] -match '^\$') {
        Test-Value $page $row.Line "address of $($row.Cells[0])" $row.Cells[1] $labels[$row.Cells[0]]
    }
    if ($row.Heading -match '(statements|functions)$' -and $row.Cells[1] -match '^\$') {
        for ($i = 0; $i -lt $row.Cells.Count; $i += 2) {
            if (-not $row.Cells[$i]) { continue }
            $seen[$row.Cells[$i]] = $true
            Test-Value $page $row.Line "address of $($row.Cells[$i])" $row.Cells[$i + 1] ('$' + $romAddress[$row.Cells[$i]].ToString('X4'))
        }
    }
}
Test-Complete $page 'keywords' $romAddress.Keys $seen

# --- SID file format ------------------------------------------------------------------
$page = 'music/sid-file-format.md'
$sidHash = '153e14fef37b4e54189425b3c35b035140532a97a554a536238fd4cf0a1a46e7'
$sidFile = Join-Path ([Environment]::GetFolderPath('LocalApplicationData')) "c64-ctx/SID_file_format-$($sidHash.Substring(0, 8)).txt"
if (-not (Test-Path -LiteralPath $sidFile)) {
    Invoke-WebRequest -Uri 'https://www.hvsc.c64.org/download/C64Music/DOCUMENTS/SID_file_format.txt' -OutFile "$sidFile.new"
    if ((Get-FileHash -LiteralPath "$sidFile.new").Hash -eq $sidHash) { Move-Item -LiteralPath "$sidFile.new" -Destination $sidFile }
    else { $failures.Add("${page}:1  HVSC has changed the specification; compare the page with $sidFile.new and lock the new hash") }
}
if (Test-Path -LiteralPath $sidFile) {
    $spec = @(Get-Content -LiteralPath $sidFile -Encoding latin1)
    $fields = @{}; $bits = @{}
    foreach ($line in $spec) {
        if ($line -cmatch "^(\+[0-9A-F]{2})\s+(STRING|WORD|LONGWORD|BYTE)\s+'?<?(\w+)") { $fields["$($matches[1]) $($matches[3])"] = $matches[2] }
        if ($line -match '^(\d+(?:-\d+)?)\s{2,}(\S.*\S)\s*$') { if (-not $bits[$matches[1]]) { $bits[$matches[1]] = $matches[2] } }
    }
    $map = @([regex]::Matches(($spec -join "`n"), '-> (0x3[0-9]) //') | ForEach-Object { $_.Groups[1].Value.Replace('0x', '$') })
    $timer = [regex]::Match(($spec -join ' '), '\(0x(\w{4}) for PAL and 0x(\w{4})\s+for NTSC\)')
    $seen = @{}; $n = 0
    foreach ($row in Get-TableRows $page) {
        if ($row.Heading -eq 'header' -and $row.Cells[0] -match '^\+') {
            $key = "$($row.Cells[0]) $($row.Cells[2])"; $seen[$key] = $true
            Test-Value $page $row.Line "type of $key" $row.Cells[1] $fields[$key]
        }
        if ($row.Heading -eq 'flags' -and $row.Cells[0] -match '^\d') { Test-Value $page $row.Line "flag bits $($row.Cells[0])" $row.Cells[1] $bits[$row.Cells[0]] }
        if ($row.Heading -match '^memory map' -and $row.Cells[1] -match '^\$3') { Test-Value $page $row.Line "memory map row $($n + 1)" $row.Cells[1] $map[$n]; $n++ }
        if ($row.Heading -match '^CIA' -and $row.Cells[0] -in 'PAL', 'NTSC') { Test-Value $page $row.Line "timer $($row.Cells[0])" $row.Cells[1] ('$' + $timer.Groups[$row.Cells[0] -eq 'PAL' ? 1 : 2].Value) }
    }
    foreach ($key in $fields.Keys) { if (-not $seen[$key] -and $key -ne '+16 metadata') { Test-Value $page 1 "header field $key" 'missing' $fields[$key] } }
}

# --- SID Factory II song file ---------------------------------------------------------
$page = 'music/sid-factory-2.md'
$editor = 'c0d58bb91fdc0a39419bd592e1fdbedc70989f40'
$sf2 = @{}
foreach ($name in 'driver/driver_info.h', 'datasources/datasource_sequence.cpp') {
    $file = Join-Path ([Environment]::GetFolderPath('LocalApplicationData')) "c64-ctx/sf2-$($editor.Substring(0, 8))-$(Split-Path $name -Leaf)"
    if (-not (Test-Path -LiteralPath $file)) {
        Invoke-WebRequest -Uri "https://raw.githubusercontent.com/Chordian/sidfactory2/$editor/SIDFactoryII/source/runtime/editor/$name" -OutFile $file
    }
    $sf2[(Split-Path $name -Leaf)] = Get-Content -LiteralPath $file -Raw
}
$blocks = @{}
foreach ($match in [regex]::Matches($sf2['driver_info.h'], '(ID_\w+) = ([1-9]),')) { $blocks[$match.Groups[2].Value] = $match.Groups[1].Value }
$ranges = [regex]::Matches($sf2['datasource_sequence.cpp'], '(?m)^\s*// ([0-9a-f]{2})(?: - ([0-9a-f]{2}))?\s*=') | ForEach-Object {
    '$' + $_.Groups[1].Value.ToUpper() + $(if ($_.Groups[2].Success) { '–$' + $_.Groups[2].Value.ToUpper() })
}
$seen = @{}; $n = 0
foreach ($row in Get-TableRows $page) {
    if ($row.Heading -match 'header blocks$' -and $row.Cells[0] -match '^\d$') {
        $seen[$row.Cells[0]] = $true
        Test-Value $page $row.Line "block $($row.Cells[0])" $row.Cells[1] $blocks[$row.Cells[0]]
    }
    if ($row.Heading -match ' sequence$' -and $row.Cells[0] -match '^\$') { Test-Value $page $row.Line "sequence byte $($n + 1)" $row.Cells[0] @($ranges)[$n]; $n++ }
}
Test-Complete $page 'block' $blocks.Keys $seen
Test-Value $page 1 'number of sequence bytes' $n @($ranges).Count

# --- SID-Wizard song file --------------------------------------------------------------
$page = 'music/sid-wizard.md'
$wizard = '60b50d9f31bd77de24402a89855b93c55901dc16'
$file = Join-Path ([Environment]::GetFolderPath('LocalApplicationData')) "c64-ctx/swm-$($wizard.Substring(0, 8))-SWM-spec.src"
if (-not (Test-Path -LiteralPath $file)) {
    Invoke-WebRequest -Uri "https://raw.githubusercontent.com/anarkiwi/sid-wizard/$wizard/native/sources/SWM-spec.src" -OutFile $file
}
$positions = @{}
foreach ($match in [regex]::Matches((Get-Content -LiteralPath $file -Raw), '(?m)^(\w+)\s*=\s*(\d+)')) { $positions[$match.Groups[1].Value] = '$' + ([int]$match.Groups[2].Value).ToString('X2') }
foreach ($row in Get-TableRows $page) {
    if ($row.Heading -match 'header$' -and $row.Cells[1] -cmatch '^[A-Z_]+$') { Test-Value $page $row.Line $row.Cells[1] $row.Cells[0] $positions[$row.Cells[1]] }
}

# --- markers --------------------------------------------------------------------------
$marked = 0
foreach ($file in Get-CorpusMarkdownFiles $repoRoot) {
    $page = [IO.Path]::GetRelativePath($repoRoot, $file.FullName).Replace('\', '/')
    if ((Get-FrontMatter (Get-Content -LiteralPath $file.FullName -Raw))['verified'] -ne 'source') { continue }
    $marked++
    if (-not $compared[$page]) { $failures.Add("${page}:1  marked 'verified: source' but nothing on it is compared") }
}

if ($ShowPages) { $compared.GetEnumerator() | Sort-Object Name | ForEach-Object { Write-Host ('{0,5}  {1}' -f $_.Value, $_.Name) } }
$failures | ForEach-Object { Write-Host "FAIL $_" -ForegroundColor Red }
$total = ($compared.Values | Measure-Object -Sum).Sum
Write-Host "`nc64ref $($pinned.Substring(0, 8)): $total comparisons on $($compared.Count) pages, $($failures.Count) failure(s); $marked page(s) marked verified: source."
if ($failures.Count) { exit 1 }
exit 0
