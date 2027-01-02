#requires -Version 7
<#
.SYNOPSIS
Run every measured Kick Assembler program in VICE and compare the measurement with what the page claims.

.DESCRIPTION
A code block or a file in examples/ takes part when it contains `//!` directives. A directive belongs to the
nearest label at or above it and states where VICE must find that label:

    stable:                 //! pal: line=102 cycle=3
    irq1:                   //! pal: line=100 cycle=9-15 hits>=500
                            //! ntsc: line=100 cycle=9-15
    //! run: cycles=40000000
    //! image: pal=0123456789abcdef

The block is assembled as written and autostarted in x64sc with an exec tracepoint on
each label. Every hit logs the raster line and cycle the VICE monitor reports. A claim
passes only if the lowest and highest observed line and cycle equal the stated ones and
the hit count reaches `hits>=` (default 100). `line=` and `cycle=` are decimal; `cycle=`
may be left out when only the line matters.

`image:` stands under a label that runs once per frame, after the picture is drawn. It holds
the first 16 hex digits of the SHA-256 of the pixels at the last hit, and locks a picture that
was checked when the claim was written. A picture that alternates between a few frames lists
them all, separated by commas. The block is then run again, one frame longer each time, until
every listed picture has been seen; a picture that is not listed fails.

`run: cycles=N sid=6581,8580` runs the block once with each SID model; without it the SID is a
6581. `image: pal=<hash> sid=8580` holds the picture for one of them.

`disk: empty` puts a newly formatted disk in drive 8, a 1541 with true drive emulation.
`disk: name.d64` is for a source that makes a disk image of that name: the image is put in drive 8,
and its first program is loaded and run. `insert: name.d64` stands under a label: when the program gets
there, this other image from the same source takes the place of the disk in the drive.
`also: name.tap name.t64` runs the block again from each of these files, which hold the same program and
stand in the folder of the example.

`cartridge: 8` starts the block as a cartridge instead of a program: 8 KB from $8000. `16` is 16 KB
from $8000, and `ultimax` is 8 KB from $8000 and 8 KB from $E000. `cartridge: name.crt` is for a source that
writes a cartridge file of that name, with banks.

`port1: mouse` or `port2: mouse` connects a 1351 mouse that nobody moves; `paddles` the same with paddles.
`vic: 8565` uses the newer PAL chip instead of the 6569.
`reu: 512` connects a REU with that many KB: 128, 256, 512 or 16384.
`midi: passport` connects a MIDI interface without instruments: sequential, passport, datel, namesoft or maplin.
With more than one name, separated by commas, the block runs once with each.

One VICE run is made per video standard named in the block. Runs use `-default`, so the
user's VICE settings are neither read nor written. Colors are those of colors/palette.md. Local only; not run in CI.
#>
param(
    [string]$X64sc = $(if ($env:VICE_X64SC) { $env:VICE_X64SC } else { 'C:\Tools\GTK3VICE-3.11-win64\bin\x64sc.exe' }),
    [string]$KickAss = $(if ($env:KICKASS_JAR) { $env:KICKASS_JAR } else { 'C:\Tools\KickAssembler\KickAss.jar' }),
    [string]$MinimumVice = '3.11',
    # Test only these Markdown files, with the example files they link to, or these .asm files.
    [string[]]$Path
)

$ErrorActionPreference = 'Stop'
$repoRoot = Split-Path $PSScriptRoot -Parent
. (Join-Path $PSScriptRoot 'lib/markdown.ps1')
. (Join-Path $PSScriptRoot 'lib/pictures.ps1')

foreach ($tool in $X64sc, $KickAss) {
    if (-not (Test-Path -LiteralPath $tool)) {
        Write-Host "Not found: '$tool'. Pass -X64sc / -KickAss or set VICE_X64SC / KICKASS_JAR." -ForegroundColor Red
        exit 2
    }
}

$work = Join-Path ([IO.Path]::GetTempPath()) "c64ctx-vice-$([guid]::NewGuid().ToString('n'))"
[void](New-Item -ItemType Directory -Path $work)
$palette = Get-PaletteArguments $repoRoot

function Invoke-X64sc([string[]]$Arguments, [string]$StdoutPath) {
    # x64sc is a GUI program: its output is only visible when redirected to a file.
    # VICE drops an empty monitor.log in its working directory, so keep that out of the repo.
    $process = Start-Process -FilePath $X64sc -ArgumentList $Arguments -WorkingDirectory $work -PassThru -Wait `
        -RedirectStandardOutput $StdoutPath -RedirectStandardError "$StdoutPath.err"
    return $process.ExitCode
}

[void](Invoke-X64sc @('--version') (Join-Path $work 'version.txt'))
$versionText = Get-Content -LiteralPath (Join-Path $work 'version.txt') -Raw
if ($versionText -notmatch 'VICE (\d+\.\d+)') {
    Write-Host "Could not read the VICE version from '$X64sc'." -ForegroundColor Red
    exit 2
}
$viceVersion = $matches[1]
if ([version]$viceVersion -lt [version]$MinimumVice) {
    Write-Host "VICE $viceVersion is older than $MinimumVice." -ForegroundColor Red
    exit 2
}

function ConvertTo-Range([string]$text) {
    if ($text -notmatch '^(\d+)(?:-(\d+))?$') { throw "bad range '$text'" }
    $low = [int]$matches[1]
    $high = if ($matches[2]) { [int]$matches[2] } else { $low }
    return @{ Min = $low; Max = $high }
}

# Returns @{ Cycles; Claims = list of @{ Label; Standard; Line; Cycle; MinHits; SourceLine } }
function Get-Directives($Block) {
    $spec = @{ Cycles = 40000000; Sids = @('6581'); Disk = $false; Cartridge = $null; Options = @(); Images = @{}; Inserts = @(); Files = @(''); Midis = @(''); Claims = [System.Collections.Generic.List[object]]::new() }
    $label = $null
    for ($i = 0; $i -lt $Block.Body.Count; $i++) {
        $text = $Block.Body[$i]
        if ($text -match '^\s*([A-Za-z_]\w*):') { $label = $matches[1] }
        if ($text -notmatch '//!\s*(.+?)\s*$') { continue }
        $directive = $matches[1]
        $where = "$($Block.File):$($Block.Line + $i + 1)"
        if ($directive -match '^run:\s*cycles=(\d+)(?:\s+sid=((?:6581|8580)(?:,(?:6581|8580))*))?$') {
            $spec.Cycles = [int]$matches[1]
            if ($matches[2]) { $spec.Sids = $matches[2] -split ',' }
            continue
        }
        if ($directive -match '^also:((?:\s+[\w-]+\.(?:p00|t64|tap))+)$') { $spec.Files += -split $matches[1]; continue }
        if ($directive -eq 'disk: empty') { $spec.Disk = $true; continue }
        if ($directive -match '^disk:\s*([\w-]+\.d64)$') { $spec.Disk = $matches[1]; continue }
        if ($directive -match '^insert:\s*([\w-]+\.d64)$') {
            if (-not $label) { throw "${where}: insert: has no label above it" }
            $spec.Inserts += @{ Label = $label; Disk = $matches[1] }
            continue
        }
        if ($directive -match '^cartridge:\s*(8|16|ultimax|[\w-]+\.crt)$') { $spec.Cartridge = $matches[1]; continue }
        if ($directive -match '^vic:\s*(8565|6569)$') { $spec.Options += '-VICIImodel', $matches[1]; continue }
        if ($directive -match '^reu:\s*(128|256|512|16384)$') { $spec.Options += '-reu', '-reusize', $matches[1]; continue }
        if ($directive -match '^midi: ((?:sequential|passport|datel|namesoft|maplin)(?:,(?:sequential|passport|datel|namesoft|maplin))*)$') { $spec.Midis = $matches[1] -split ','; continue }
        if ($directive -match '^port([12]):\s*(mouse|paddles)$') {
            $spec.Options += "-controlport$($matches[1])device", @{ mouse = '3'; paddles = '2' }[$matches[2]]
            continue
        }
        if ($directive -match '^image:\s*(pal|ntsc)=([0-9a-f]{16}(?:,[0-9a-f]{16})*)(?:\s+sid=(6581|8580))?$') {
            if (-not $label) { throw "${where}: image: has no label above it" }
            $spec.Images[$matches[1] + $matches[3]] = @{ Hash = $matches[2] -split ','; Where = $where; Label = $label }
            continue
        }
        if ($directive -match '^(picture|zoom|blend):') { continue }   # scripts/pictures.ps1
        if ($directive -notmatch '^(pal|ntsc):\s*(.+)$') { throw "${where}: unknown directive '//! $directive'" }
        if (-not $label) { throw "${where}: directive has no label above it" }
        $claim = @{ Label = $label; Standard = $matches[1]; Line = $null; Cycle = $null; MinHits = 100; Where = $where }
        foreach ($token in ($matches[2] -split '\s+')) {
            if ($token -match '^line=(.+)$') { $claim.Line = ConvertTo-Range $matches[1] }
            elseif ($token -match '^cycle=(.+)$') { $claim.Cycle = ConvertTo-Range $matches[1] }
            elseif ($token -match '^hits>=(\d+)$') { $claim.MinHits = [int]$matches[1] }
            else { throw "${where}: unknown token '$token'" }
        }
        if (-not $claim.Line) { throw "${where}: a claim needs line=" }
        $spec.Claims.Add($claim)
    }
    return $spec
}

function Format-Range($range) {
    if ($range.Min -eq $range.Max) { return "$($range.Min)" }
    return "$($range.Min)-$($range.Max)"
}

$blocks = @(Get-Programs $Path $repoRoot) | Where-Object { ($_.Body -join "`n") -match '//!' }

$failures = 0
$claimCount = 0
try {
    foreach ($block in $blocks) {
        $spec = Get-Directives $block
        if ($spec.Claims.Count -eq 0) { throw "$($block.File):$($block.Line): block has //! but no claims" }

        $dir = Join-Path $work ([guid]::NewGuid().ToString('n'))
        [void](New-Item -ItemType Directory -Path $dir)
        $source = Join-Path $dir 'block.asm'
        $program = Join-Path $dir 'block.prg'
        Set-Content -LiteralPath $source -Value $block.Body
        $assembly = (& java -jar $KickAss $source -o $program -vicesymbols -libdir (Join-Path $PSScriptRoot 'lib') -libdir ($block.Folder ?? $dir) 2>&1) -join "`n"
        if ($LASTEXITCODE -ne 0) {
            Write-Host "FAIL $($block.File):$($block.Line)  does not assemble" -ForegroundColor Red
            $failures++
            continue
        }
        $start = $spec.Disk -is [string] ? @('-autostart', (Join-Path $dir $spec.Disk)) : @('-autostartprgmode', '1', $program)
        if ($spec.Cartridge -like '*.crt') { $start = @('-cartcrt', (Join-Path $dir $spec.Cartridge)) }
        elseif ($spec.Cartridge) {
            # A cartridge image is the memory from $8000 on, without a load address.
            $prg = [IO.File]::ReadAllBytes($program)
            $image = [byte[]]::new($(if ($spec.Cartridge -eq '8') { 0x2000 } elseif ($spec.Cartridge -eq '16') { 0x4000 } else { 0x8000 }))
            [Array]::Copy($prg, 2, $image, $prg[0] + 256 * $prg[1] - 0x8000, $prg.Length - 2)
            if ($spec.Cartridge -eq 'ultimax') { $image = [byte[]]($image[0..0x1fff] + $image[0x6000..0x7fff]) }
            $cartridge = Join-Path $dir 'block.bin'
            [IO.File]::WriteAllBytes($cartridge, $image)
            $start = @("-cart$($spec.Cartridge)", $cartridge)
        }
        $addressOf = @{}
        foreach ($line in Get-Content -LiteralPath (Join-Path $dir 'block.vs')) {
            if ($line -match '^al C:([0-9a-fA-F]+) \.(\w+)$') { $addressOf[$matches[2]] = [Convert]::ToInt32($matches[1], 16) }
        }

        foreach ($standard in ($spec.Claims | ForEach-Object { $_.Standard } | Sort-Object -Unique)) { foreach ($sid in $spec.Sids) { foreach ($file in $spec.Files) { foreach ($midi in $spec.Midis) {
            $shown = if ($spec.Sids.Count -gt 1) { "$standard SID $sid" } else { $standard }
            if ($file) { $shown += " $file"; $start = @('-autostart', (Join-Path $block.Folder $file)) }
            $midiOptions = @()
            if ($midi) { $shown += " $midi"; $midiOptions = '-midi', '-miditype', "$([array]::IndexOf(@('sequential', 'passport', 'datel', 'namesoft', 'maplin'), $midi))" }
            $claims = @($spec.Claims | Where-Object { $_.Standard -eq $standard })
            $image = $spec.Images["$standard$sid"] ?? $spec.Images[$standard]
            $labels = @(@($claims | ForEach-Object { $_.Label }) + @(if ($image) { $image.Label }) + @($spec.Inserts | ForEach-Object { $_.Label }) | Sort-Object -Unique)
            $missing = @($labels | Where-Object { -not $addressOf.ContainsKey($_) })
            if ($missing) { throw "$($block.File):$($block.Line): no such label: $($missing -join ', ')" }

            $commands = Join-Path $dir "$standard$sid.mon"
            $log = Join-Path $dir "$standard$sid$file$midi.log"
            $picture = Join-Path $dir "$standard$sid.png"
            Set-Content -LiteralPath $commands -Value @(
                $labels | ForEach-Object { 'trace exec ${0:x4}' -f $addressOf[$_] }
                # Take the picture at the label: when the run ends, VICE may be halfway through a frame.
                if ($image) { 'command {0} "screenshot \"{1}\" 2"' -f ([array]::IndexOf($labels, $image.Label) + 1), $picture.Replace('\', '/') }
                foreach ($insert in $spec.Inserts) { 'command {0} "attach \"{1}\" 8"' -f ([array]::IndexOf($labels, $insert.Label) + 1), (Join-Path $dir $insert.Disk).Replace('\', '/') })
            $arguments = {
                param([int]$Cycles, [string]$Log)
                $drive = @()
                if ($spec.Disk) {
                    $image8 = Join-Path $dir ($spec.Disk -is [string] ? $spec.Disk : 'disk.d64')
                    if ($spec.Disk -isnot [string]) { & (Join-Path (Split-Path $X64sc -Parent) 'c1541.exe') -format 'test,01' d64 $image8 *> $null }
                    $drive = @('-drive8truedrive', '-drive8type', '1541', '-8', $image8)
                }
                @('-default', '-silent', '-warp', "-$standard", '-sidenginemodel', @{ '6581' = 256; '8580' = 257 }[$sid], '-limitcycles', $Cycles) + $drive + $spec.Options + $midiOptions + $palette + @(
                    '-moncommands', $commands, '-monlog', '-monlogname', $Log) + $start
            }
            # About 1 run in 100 with a disk drive hangs in the first LOAD of the KERNAL, also in programs without
            # a fault. Only that, a label that is never reached with a drive, is run once more, and it is shown.
            for ($attempt = 1; $attempt -le 2; $attempt++) {
                [void](Invoke-X64sc (& $arguments $spec.Cycles $log) (Join-Path $dir "$standard$sid.out"))
                if (-not (Test-Path -LiteralPath $log)) { throw "$($block.File): VICE wrote no monitor log for $standard" }

                $hits = @{}
                foreach ($label in $labels) { $hits[$addressOf[$label]] = [System.Collections.Generic.List[object]]::new() }
                foreach ($line in Get-Content -LiteralPath $log) {
                    if ($line -match '^#\d+ \(Trace\s+exec ([0-9a-f]+)\)\s+(\d+)/\$[0-9a-f]+,\s+(\d+)/') {
                        $address = [Convert]::ToInt32($matches[1], 16)
                        if ($hits.ContainsKey($address)) { $hits[$address].Add(@{ Line = [int]$matches[2]; Cycle = [int]$matches[3] }) }
                    }
                }
                if (-not $spec.Disk -or -not @($labels | Where-Object { $hits[$addressOf[$_]].Count -eq 0 })) { break }
                if ($attempt -eq 1) { Write-Host "AGAIN $($block.File):$($block.Line)  a label was not reached; the program with a drive is run once more" -ForegroundColor Yellow }
            }

            if ($image) {
                $claimCount++
                $hash = if (Test-Path -LiteralPath $picture) { Get-ImageHash $picture } else { 'no picture' }
                $frame = if ($standard -eq 'pal') { 19656 } else { 17095 }
                $seen = @($hash)
                for ($extra = 1; $extra -lt 4 * $image.Hash.Count -and $hash -in $image.Hash -and $seen.Count -lt $image.Hash.Count; $extra++) {
                    Remove-Item -LiteralPath $picture
                    [void](Invoke-X64sc (& $arguments ($spec.Cycles + $extra * $frame) (Join-Path $dir 'extra.log')) (Join-Path $dir 'extra.out'))
                    $hash = if (Test-Path -LiteralPath $picture) { Get-ImageHash $picture } else { 'no picture' }
                    if ($hash -notin $seen) { $seen += $hash }
                }
                if ($hash -in $image.Hash -and $seen.Count -eq $image.Hash.Count) { Write-Host "PASS $($image.Where)  image ${shown}: $($seen -join ',')" }
                else {
                    $failures++
                    Write-Host "FAIL $($image.Where)  image ${shown}: claimed $($image.Hash -join ','), got $($seen -join ',')" -ForegroundColor Red
                }
            }

            foreach ($claim in $claims) {
                $claimCount++
                $observed = $hits[$addressOf[$claim.Label]]
                $expected = "line=$(Format-Range $claim.Line)"
                if ($claim.Cycle) { $expected += " cycle=$(Format-Range $claim.Cycle)" }
                $actual = 'no hits'
                $ok = $false
                if ($observed.Count -gt 0) {
                    $lines = $observed | ForEach-Object { $_.Line } | Measure-Object -Minimum -Maximum
                    $cycles = $observed | ForEach-Object { $_.Cycle } | Measure-Object -Minimum -Maximum
                    $actual = "line=$(Format-Range @{ Min = $lines.Minimum; Max = $lines.Maximum })"
                    if ($claim.Cycle) { $actual += " cycle=$(Format-Range @{ Min = $cycles.Minimum; Max = $cycles.Maximum })" }
                    $ok = $actual -eq $expected -and $observed.Count -ge $claim.MinHits
                }
                if ($ok) {
                    Write-Host "PASS $($claim.Where)  $($claim.Label) ${shown}: $actual hits=$($observed.Count)"
                }
                else {
                    $failures++
                    Write-Host "FAIL $($claim.Where)  $($claim.Label) ${shown}: claimed $expected hits>=$($claim.MinHits), measured $actual hits=$($observed.Count)" -ForegroundColor Red
                }
            }
        } } } }
    }
}
finally {
    Remove-Item -LiteralPath $work -Recurse -Force
}

Write-Host "`nVICE $viceVersion x64sc: $($blocks.Count) measured block(s), $claimCount claim(s), $failures failure(s)."
if ($failures) { exit 1 }
exit 0
