# Picture helpers shared by scripts/test-vice.ps1 and scripts/pictures.ps1.
Add-Type -AssemblyName System.Drawing.Common

function Get-PaletteArguments([string]$repoRoot) {
    # x64sc shows exactly the colors in the file: its own color settings are neutral at 1000.
    $table = Get-Content -LiteralPath (Join-Path $repoRoot 'colors/palette.md') | Where-Object { $_ -match '^\| `\$[0-9A-F]` \|' }
    $rows = @($table | ForEach-Object { if ($_ -match '`#([0-9A-F]{2})([0-9A-F]{2})([0-9A-F]{2})`') { "$($matches[1]) $($matches[2]) $($matches[3])" } })
    if ($rows.Count -ne 16) { throw "colors/palette.md: expected 16 colors, found $($rows.Count)" }
    $file = Join-Path $repoRoot 'colors/colodore.vpl'
    $colors = @(Get-Content -LiteralPath $file | Where-Object { $_ -match '^[0-9A-F]' })
    if (Compare-Object $rows $colors -SyncWindow 0) { throw 'colors/colodore.vpl and colors/palette.md have different colors' }
    return @('-VICIIextpal', '-VICIIpalette', $file, '-VICIIsaturation', '1000', '-VICIIcontrast', '1000',
        '-VICIIbrightness', '1000', '-VICIItint', '1000', '-VICIIgamma', '1000')
}

function Read-Pixels([string]$path) {
    $bitmap = [System.Drawing.Bitmap]::new($path)
    try {
        $area = [System.Drawing.Rectangle]::new(0, 0, $bitmap.Width, $bitmap.Height)
        $data = $bitmap.LockBits($area, 'ReadOnly', 'Format32bppArgb')
        $bytes = [byte[]]::new($data.Stride * $data.Height)
        [Runtime.InteropServices.Marshal]::Copy($data.Scan0, $bytes, 0, $bytes.Length)
        $bitmap.UnlockBits($data)
        return @{ Width = $bitmap.Width; Height = $bitmap.Height; Bytes = $bytes }
    }
    finally { $bitmap.Dispose() }
}

function Get-ImageHash([string]$path) {
    # Hash decoded pixels, so PNG compression or metadata cannot change the result.
    $pixels = Read-Pixels $path
    return [Convert]::ToHexString([Security.Cryptography.SHA256]::HashData($pixels.Bytes)).ToLowerInvariant().Substring(0, 16)
}

function Save-Pixels([byte[]]$bytes, [int]$width, [int]$height, [string]$target) {
    $bitmap = [System.Drawing.Bitmap]::new($width, $height, 'Format32bppArgb')
    try {
        $data = $bitmap.LockBits([System.Drawing.Rectangle]::new(0, 0, $width, $height), 'WriteOnly', 'Format32bppArgb')
        [Runtime.InteropServices.Marshal]::Copy($bytes, 0, $data.Scan0, $bytes.Length)
        $bitmap.UnlockBits($data)
        $bitmap.Save($target, [System.Drawing.Imaging.ImageFormat]::Png)
    }
    finally { $bitmap.Dispose() }
}

function Save-Swatch([string]$rgb, [string]$target) {
    # 16 x 16 in one RGB color, with a gray edge so black and white are seen on every background.
    $bytes = [byte[]]::new(16 * 16 * 4)
    $color = [Convert]::FromHexString($rgb)
    for ($i = 0; $i -lt 256; $i++) {
        $x = $i % 16; $y = [Math]::Floor($i / 16)
        $edge = $x -in 0, 15 -or $y -in 0, 15
        for ($c = 0; $c -lt 3; $c++) { $bytes[$i * 4 + $c] = $edge ? 128 : $color[2 - $c] }
        $bytes[$i * 4 + 3] = 255
    }
    Save-Pixels $bytes 16 16 $target
}

function Save-Zoom([string]$source, [int[]]$area, [int]$scale, [int[]]$grid, [string]$target) {
    $in = [System.Drawing.Bitmap]::new($source)
    $out = [System.Drawing.Bitmap]::new($area[2] * $scale, $area[3] * $scale, 'Format32bppArgb')
    $draw = [System.Drawing.Graphics]::FromImage($out)
    try {
        for ($y = 0; $y -lt $area[3]; $y++) {
            for ($x = 0; $x -lt $area[2]; $x++) {
                $brush = [System.Drawing.SolidBrush]::new($in.GetPixel($area[0] + $x, $area[1] + $y))
                $draw.FillRectangle($brush, $x * $scale, $y * $scale, $scale, $scale)
                $brush.Dispose()
            }
        }
        if ($grid[0]) {
            $line = [System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb(255, 128, 128, 128))
            for ($x = $grid[0]; $x -lt $area[2]; $x += $grid[0]) { $draw.FillRectangle($line, $x * $scale, 0, 1, $out.Height) }
            for ($y = $grid[1]; $y -lt $area[3]; $y += $grid[1]) { $draw.FillRectangle($line, 0, $y * $scale, $out.Width, 1) }
            $line.Dispose()
        }
        $out.Save($target, [System.Drawing.Imaging.ImageFormat]::Png)
    }
    finally { $draw.Dispose(); $out.Dispose(); $in.Dispose() }
}

function Save-Blend([string[]]$sources, [string]$target) {
    $frames = @($sources | ForEach-Object { Read-Pixels $_ })
    $bytes = [byte[]]::new($frames[0].Bytes.Length)
    for ($i = 0; $i -lt $bytes.Length; $i++) {
        $sum = 0
        foreach ($frame in $frames) { $sum += $frame.Bytes[$i] }
        $bytes[$i] = [byte][Math]::Floor($sum / $frames.Count)
    }
    Save-Pixels $bytes $frames[0].Width $frames[0].Height $target
}
