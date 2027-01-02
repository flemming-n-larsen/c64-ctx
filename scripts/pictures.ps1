#requires -Version 7
<#
.SYNOPSIS
Check the pictures that the pages show, or take them again from the tested examples.

.DESCRIPTION
Pictures belong to a Kick Assembler program, on a page or in examples/, that scripts/test-vice.ps1 also runs. These
directives stand under the label that carries `image:`, or under a label that runs once
per frame, after the picture is drawn:

    //! picture: images/fli.png                     the whole VICE picture, 384 x 272 on PAL
    //! picture: images/rgbx-2.png frame=2          the second hash of the `image:` line
    //! picture: images/dycp-2.png cycles=9100000   a moving picture, at another run length
    //! picture: images/waves-8580.png sid=8580     with the other SID model
    //! zoom: images/fli-zoom.png from=images/fli.png area=32,35,48,16 scale=8 grid=8x8
    //! blend: images/rgbx-eye.png from=images/rgbx-1.png,images/rgbx-2.png,images/rgbx-3.png

Paths are relative to the repository root. `area` is x,y,width,height in picture pixels.
`grid` draws lines between cells of that size. `blend` is the mean of the pictures.

A color code in the text, `#813338`, is followed by a field in that color. The field is
images/rgb-813338.png; it is made from the code itself and needs no directive.

Without -Update nothing is run: a `picture` whose block has `image:` must have the pixels
that hash stands for, `zoom` and `blend` must equal a new calculation, and other pictures
must exist. With -Update the files are written; pictures are taken in x64sc,
with the colors of colors/palette.md.
#>
param(
    [switch]$Update,
    # Only these Markdown files, with the example files they link to, instead of the whole corpus.
    [string[]]$Path,
    [string]$X64sc = $(if ($env:VICE_X64SC) { $env:VICE_X64SC } else { 'C:\Tools\GTK3VICE-3.11-win64\bin\x64sc.exe' }),
    [string]$KickAss = $(if ($env:KICKASS_JAR) { $env:KICKASS_JAR } else { 'C:\Tools\KickAssembler\KickAss.jar' })
)

$ErrorActionPreference = 'Stop'
$repoRoot = Split-Path $PSScriptRoot -Parent
. (Join-Path $PSScriptRoot 'lib/markdown.ps1')
. (Join-Path $PSScriptRoot 'lib/pictures.ps1')

$files = if ($Path) { $Path | Where-Object { $_ -like '*.md' } | ForEach-Object { Get-Item -LiteralPath $_ } } else { Get-CorpusMarkdownFiles $repoRoot | Sort-Object FullName }
$blocks = @(Get-Programs $Path $repoRoot) | Where-Object { ($_.Body -join "`n") -match '//!\s*(picture|zoom|blend):' }
$failures = [System.Collections.Generic.List[string]]::new()
$count = 0

function Get-PictureSpec($Block) {
    $spec = @{ Run = 40000000; Vic = '6569'; Options = @(); Disk = $false; Hashes = @{}; Pictures = @(); Derived = @(); Inserts = @() }
    $label = $null
    for ($i = 0; $i -lt $Block.Body.Count; $i++) {
        $text = $Block.Body[$i]
        if ($text -match '^\s*([A-Za-z_]\w*):') { $label = $matches[1] }
        if ($text -notmatch '//!\s*(.+?)\s*$') { continue }
        $directive = $matches[1]
        $where = "$($Block.File):$($Block.Line + $i + 1)"
        if ($directive -match '^run:\s*cycles=(\d+)') { $spec.Run = [int]$matches[1] }
        elseif ($directive -match '^vic:\s*(8565|6569)$') { $spec.Vic = $matches[1] }
        elseif ($directive -match '^reu:\s*(128|256|512|16384)$') { $spec.Options += '-reu', '-reusize', $matches[1] }
        elseif ($directive -eq 'disk: empty') { $spec.Disk = $true }
        elseif ($directive -match '^disk:\s*([\w-]+\.d64)$') { $spec.Disk = $matches[1] }
        elseif ($directive -match '^insert:\s*([\w-]+\.d64)$') { $spec.Inserts += @{ Label = $label; Disk = $matches[1] } }
        elseif ($directive -match '^image:\s*pal=(\S+)(?:\s+sid=(\d+))?$') { $spec.Hashes[$label + $matches[2]] = $matches[1] -split ',' }
        elseif ($directive -match '^picture:\s*(images/\S+\.png)(?:\s+frame=(\d+))?(?:\s+cycles=(\d+))?(?:\s+sid=(6581|8580))?$') {
            $spec.Pictures += @{ Sid = $matches[4]; File = $matches[1]; Frame = [int]($matches[2] ?? 1); Cycles = $matches[3]; Label = $label; Where = $where }
        }
        elseif ($directive -match '^zoom:\s*(images/\S+\.png) from=(\S+) area=(\d+),(\d+),(\d+),(\d+) scale=(\d+)(?: grid=(\d+)x(\d+))?$') {
            $spec.Derived += @{ File = $matches[1]; From = $matches[2]; Area = [int[]]($matches[3..6]); Scale = [int]$matches[7]; Grid = [int[]]@(($matches[8] ?? 0), ($matches[9] ?? 0)); Where = $where }
        }
        elseif ($directive -match '^blend:\s*(images/\S+\.png) from=(\S+)$') {
            $spec.Derived += @{ File = $matches[1]; Blend = $matches[2] -split ','; Where = $where }
        }
        elseif ($directive -match '^(picture|zoom|blend):') { throw "${where}: bad directive '//! $directive'" }
    }
    return $spec
}

function Save-ViceScreen($Dir, $Program, [string]$Address, [int]$Cycles, [string]$Target, [string]$Sid, $Disk, $Inserts, $Vic, $Options) {
    $drive = @()
    $start = @('-autostartprgmode', '1', $Program)
    if ($Disk) {
        $image8 = Join-Path $Dir ($Disk -is [string] ? $Disk : 'disk.d64')
        if ($Disk -is [string]) { $start = @('-autostart', $image8) }
        else { & (Join-Path (Split-Path $X64sc -Parent) 'c1541.exe') -format 'test,01' d64 $image8 *> $null }
        $drive = @('-drive8truedrive', '-drive8type', '1541', '-8', $image8)
    }
    $commands = Join-Path $Dir 'shot.mon'
    $lines = @("trace exec `$$Address", ('command 1 "screenshot \"{0}\" 2"' -f $Target.Replace('\', '/')))
    $number = 1
    foreach ($insert in $Inserts) {
        $number++
        $lines += "trace exec `$$($insert.Address)"
        $lines += 'command {0} "attach \"{1}\" 8"' -f $number, (Join-Path $Dir $insert.Disk).Replace('\', '/')
    }
    Set-Content -LiteralPath $commands -Value $lines
    Start-Process -FilePath $X64sc -WorkingDirectory $Dir -Wait -RedirectStandardOutput "$Target.out" -RedirectStandardError "$Target.err" -ArgumentList (@(
        '-default', '-silent', '-warp', '-pal', '-VICIImodel', $Vic, '-sidenginemodel', ($Sid -eq '8580' ? 257 : 256), '-limitcycles', $Cycles) + $drive + $Options + $palette + @('-moncommands', $commands,
        '-monlog', '-monlogname', "$Target.log") + $start)
    if (-not (Test-Path -LiteralPath $Target)) { throw "VICE took no picture for $Program" }
}

$work = Join-Path ([IO.Path]::GetTempPath()) "c64ctx-pictures-$([guid]::NewGuid().ToString('n'))"
[void](New-Item -ItemType Directory -Path $work)
$palette = Get-PaletteArguments $repoRoot
try {
    foreach ($block in $blocks) {
        $spec = Get-PictureSpec $block
        if ($Update -and $spec.Pictures) {
            $dir = Join-Path $work ([guid]::NewGuid().ToString('n'))
            [void](New-Item -ItemType Directory -Path $dir)
            Set-Content -LiteralPath (Join-Path $dir 'block.asm') -Value $block.Body
            $log = (& java -jar $KickAss (Join-Path $dir 'block.asm') -o (Join-Path $dir 'block.prg') -vicesymbols -libdir (Join-Path $PSScriptRoot 'lib') -libdir ($block.Folder ?? $dir) 2>&1) -join "`n"
            if ($LASTEXITCODE -ne 0) { throw "$($block.File):$($block.Line) does not assemble`n$log" }
            $symbols = @{}
            foreach ($line in Get-Content -LiteralPath (Join-Path $dir 'block.vs')) {
                if ($line -match '^al C:([0-9a-fA-F]+) \.(\w+)$') { $symbols[$matches[2]] = $matches[1] }
            }
            foreach ($insert in $spec.Inserts) { $insert.Address = $symbols[$insert.Label] }
            foreach ($picture in $spec.Pictures) {
                $target = Join-Path $repoRoot $picture.File
                [void](New-Item -ItemType Directory -Force -Path (Split-Path $target))
                $wanted = $spec.Hashes[$picture.Label + $picture.Sid]
                # A picture that alternates between frames: try the next frames until the wanted one is there.
                $tries = if ($wanted) { 8 * $wanted.Count } else { 1 }
                $done = $wanted -and (Test-Path -LiteralPath $target) -and (Get-ImageHash $target) -eq $wanted[$picture.Frame - 1]
                for ($try = 0; $try -lt $tries -and -not $done; $try++) {
                    $shot = Join-Path $dir "$([guid]::NewGuid().ToString('n')).png"
                    Save-ViceScreen $dir (Join-Path $dir 'block.prg') $symbols[$picture.Label] ([int]($picture.Cycles ?? $spec.Run) + $try * 19656) $shot $picture.Sid $spec.Disk $spec.Inserts $spec.Vic $spec.Options
                    $done = -not $wanted -or (Get-ImageHash $shot) -eq $wanted[$picture.Frame - 1]
                    if ($done) { Copy-Item -LiteralPath $shot -Destination $target -Force }
                }
                if (-not $done) { $failures.Add("$($picture.Where): frame $($picture.Frame) was not seen in $tries runs") }
            }
        }
        foreach ($picture in $spec.Pictures) {
            $count++
            $target = Join-Path $repoRoot $picture.File
            if (-not (Test-Path -LiteralPath $target)) { $failures.Add("$($picture.Where): $($picture.File) is missing; run scripts/pictures.ps1 -Update"); continue }
            $wanted = $spec.Hashes[$picture.Label + $picture.Sid]
            if ($wanted -and (Get-ImageHash $target) -ne $wanted[$picture.Frame - 1]) {
                $failures.Add("$($picture.Where): $($picture.File) does not show the picture that image: locks")
            }
        }
        foreach ($item in $spec.Derived) {
            $count++
            $target = Join-Path $repoRoot $item.File
            $made = Join-Path $work "$([guid]::NewGuid().ToString('n')).png"
            if ($item.Blend) { Save-Blend ($item.Blend | ForEach-Object { Join-Path $repoRoot $_ }) $made }
            else { Save-Zoom (Join-Path $repoRoot $item.From) $item.Area $item.Scale $item.Grid $made }
            if ($Update) { Copy-Item -LiteralPath $made -Destination $target -Force }
            elseif (-not (Test-Path -LiteralPath $target)) { $failures.Add("$($item.Where): $($item.File) is missing; run scripts/pictures.ps1 -Update") }
            elseif ((Get-ImageHash $target) -ne (Get-ImageHash $made)) { $failures.Add("$($item.Where): $($item.File) is out of date; run scripts/pictures.ps1 -Update") }
        }
    }
    $swatches = @($files | ForEach-Object { [regex]::Matches((Get-Content -LiteralPath $_.FullName -Raw), '\]\(\S*images/rgb-([0-9a-f]{6})\.png\)') } | ForEach-Object { $_.Groups[1].Value } | Sort-Object -Unique)
    foreach ($rgb in $swatches) {
        $count++
        $name = "images/rgb-$rgb.png"
        $target = Join-Path $repoRoot $name
        $made = Join-Path $work "rgb-$rgb.png"
        Save-Swatch $rgb $made
        if ($Update) { Copy-Item -LiteralPath $made -Destination $target -Force }
        elseif (-not (Test-Path -LiteralPath $target)) { $failures.Add("$name is missing; run scripts/pictures.ps1 -Update") }
        elseif ((Get-ImageHash $target) -ne (Get-ImageHash $made)) { $failures.Add("$name does not have the color in its name") }
    }
}
finally {
    Remove-Item -LiteralPath $work -Recurse -Force
}

$failures | ForEach-Object { Write-Host "FAIL $_" -ForegroundColor Red }
Write-Host "$count picture(s), $($failures.Count) failure(s)."
if ($failures.Count) { exit 1 }
exit 0
