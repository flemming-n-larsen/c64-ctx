#requires -Version 7
<#
.SYNOPSIS
Type the BASIC examples of the corpus into a C64 in VICE and compare the screen with the page.

.DESCRIPTION
Two things on a page are tested:

1. A code block with the fence tag `basic` that is followed by one with the tag `screen`.
   The lines are typed as they stand, by the keyboard buffer, so they also pass the tokenizer.
   If every line has a number, `RUN` is typed after them. Lines after `RUN` are
   typed while the program runs, as answers to INPUT or GET.
2. A table with the columns `typed` and `shown`. Every row is one test on a fresh machine.
   Each code span is one line; several are separated by <br>.

The text on the screen after the line `RUN` (without one: after the first line typed without a number) must be
exactly the expected text. Empty lines and `READY.` at the end are left out, unless the expected
text ends with `READY.`. If the program clears the screen, the whole screen is compared.

An empty formatted disk is in drive 8 when the typed text holds `,8` or `,F`. `basic cycles=N`
after the fence gives the program N more cycles. `{pi}`, `{up}`, `{left}`, `{clr}` and
`{shift-o}` are keys that are not ASCII; on the screen they are `{pi}`, `{up}` and `{left}`.

Local only; not run in CI.
#>
param(
    [string]$X64sc = $(if ($env:VICE_X64SC) { $env:VICE_X64SC } else { 'C:\Tools\GTK3VICE-3.11-win64\bin\x64sc.exe' }),
    [string[]]$Path,
    # Print what is on the screen of every test.
    [switch]$Show,
    [int]$Parallel = 12
)

$ErrorActionPreference = 'Stop'
$repoRoot = Split-Path $PSScriptRoot -Parent
. (Join-Path $PSScriptRoot 'lib/markdown.ps1')
if (-not (Test-Path -LiteralPath $X64sc)) {
    Write-Host "Not found: '$X64sc'. Pass -X64sc or set VICE_X64SC." -ForegroundColor Red
    exit 2
}

function Get-Spans([string]$cell) {
    @([regex]::Matches($cell.Replace('\|', '|'), '(`+)(.+?)\1') | ForEach-Object { $_.Groups[2].Value })
}

$files = if ($Path) { $Path | ForEach-Object { Get-Item -LiteralPath $_ } } else { Get-CorpusMarkdownFiles $repoRoot | Sort-Object FullName }
$tests = [System.Collections.Generic.List[object]]::new()
foreach ($file in $files) {
    $lines = @(Get-Content -LiteralPath $file.FullName)
    $blocks = @(Get-CodeBlocks $file $repoRoot)
    for ($i = 0; $i + 1 -lt $blocks.Count; $i++) {
        if ($blocks[$i].Lang -ne 'basic' -or $blocks[$i + 1].Lang -ne 'screen') { continue }
        $more = if ($lines[$blocks[$i].Line - 1] -match 'cycles=(\d+)') { [int]$matches[1] } else { 0 }
        $tests.Add([pscustomobject]@{ Where = "$($blocks[$i].File):$($blocks[$i].Line)"; Typed = $blocks[$i].Body; Shown = $blocks[$i + 1].Body; More = $more })
    }
    $typed = $shown = -1
    for ($n = 0; $n -lt $lines.Count; $n++) {
        if ($lines[$n] -notmatch '^\|(.*)\|\s*$') { $typed = -1; continue }
        $cells = @($matches[1] -split '(?<!\\)\|' | ForEach-Object { $_.Trim() })
        if ($typed -lt 0) {
            $typed = [array]::IndexOf($cells, 'typed'); $shown = [array]::IndexOf($cells, 'shown')
            if ($typed -lt 0 -or $shown -lt 0) { $typed = 99 }
            continue
        }
        if ($typed -ge $cells.Count) { continue }
        $spans = Get-Spans $cells[$typed]
        if (-not $spans) { continue }
        $name = "$([IO.Path]::GetRelativePath($repoRoot, $file.FullName).Replace('\', '/')):$($n + 1)"
        $tests.Add([pscustomobject]@{ Where = $name; Typed = $spans; Shown = @(Get-Spans $cells[$shown]); More = 0 })
    }
}

$work = Join-Path ([IO.Path]::GetTempPath()) "c64ctx-basic-$([guid]::NewGuid().ToString('n'))"
[void](New-Item -ItemType Directory -Path $work)
try {
    $results = $tests | ForEach-Object -ThrottleLimit $Parallel -Parallel {
        $test = $_
        $dir = Join-Path $using:work ([guid]::NewGuid().ToString('n'))
        [void](New-Item -ItemType Directory -Path $dir)
        $typed = @($test.Typed | Where-Object { $_ -ne '' })
        $direct = @($typed | Where-Object { $_ -notmatch '^\s*\d' })
        if (-not $direct) { $typed += 'RUN'; $direct = @('RUN') }

        # The screen editor takes 80 characters per line and drops the rest.
        $long = @($typed | Where-Object { ($_ -replace '\{(pi|up|left|clr|shift-.)\}', '?').Length -gt 80 })
        if ($long) { return [pscustomobject]@{ Where = $test.Where; Typed = $typed -join ' / '; Actual = "longer than 80 characters: $($long[0])"; Expected = $test.Shown -join "`n" } }

        # VICE reads the text as ASCII: small letters are the keys without SHIFT.
        $keys = ($typed -join "`r").ToLowerInvariant().Replace('\', '\\').Replace("`r", '\x0d') + '\x0d'
        $keys = [regex]::Replace($keys, '\{shift-([a-z])\}', { param($match) '\x{0:x2}' -f (128 + [int][char]$match.Groups[1].Value.ToUpperInvariant()) })
        $keys = $keys.Replace('{pi}', '\xde').Replace('{up}', '^').Replace('{left}', '_').Replace('{clr}', '\x93')
        Set-Content -LiteralPath (Join-Path $dir 'mon') -Value 'trace exec $ea31', 'command 1 "save \"screen.bin\" 0 0400 07e7"'
        $start = [Diagnostics.ProcessStartInfo]::new($using:X64sc)
        $start.WorkingDirectory = $dir
        $start.UseShellExecute = $false
        $start.RedirectStandardOutput = $start.RedirectStandardError = $true
        $arguments = @('-default', '-silent', '-warp', '-pal', '-limitcycles', "$(9000000 + 40000 * $keys.Length + $test.More)",
            '-moncommands', 'mon', '-monlog', '-monlogname', 'mon.log', '-keybuf', $keys)
        if ($keys -match ',(8|f)') {
            & (Join-Path (Split-Path $using:X64sc -Parent) 'c1541.exe') -format 'test,01' d64 (Join-Path $dir 'disk.d64') *> $null
            $arguments += '-drive8truedrive', '-drive8type', '1541', '-8', 'disk.d64'
        }
        foreach ($argument in $arguments) { $start.ArgumentList.Add($argument) }
        $process = [Diagnostics.Process]::Start($start)
        $output = $process.StandardOutput.ReadToEndAsync(); $errors = $process.StandardError.ReadToEndAsync()
        $process.WaitForExit(); [void]$output.Result; [void]$errors.Result

        $screen = @()
        $file = Join-Path $dir 'screen.bin'
        if (Test-Path -LiteralPath $file) {
            $bytes = [IO.File]::ReadAllBytes($file)
            $screen = foreach ($row in 0..24) {
                (-join (0..39 | ForEach-Object {
                    $code = $bytes[2 + 40 * $row + $_] -band 127
                    if ($code -eq 30) { '{up}' } elseif ($code -eq 31) { '{left}' } elseif ($code -eq 94) { '{pi}' }
                    elseif ($code -lt 32) { [string][char](64 + $code) } elseif ($code -lt 64) { [string][char]$code } else { '?' }
                })).TrimEnd()
            }
        }
        $echo = if ($typed -contains 'RUN') { 'RUN' } else { $direct[0].TrimEnd() }
        $echo = $echo -replace '\{\w+\}|\{shift-.\}', '?'   # one place on the screen
        $from = 0
        # A long line takes two rows on the screen; look for the last one of it.
        $tail = $echo.Substring(40 * [Math]::Floor(($echo.Length - 1) / 40)).TrimEnd()
        for ($i = 0; $i -lt $screen.Count; $i++) { if (($screen[$i] -replace '\{\w+\}', '?') -eq $tail) { $from = $i + 1; break } }
        $actual = [System.Collections.Generic.List[string]]::new()
        $screen | Select-Object -Skip $from | ForEach-Object { $actual.Add($_) }
        $expected = [System.Collections.Generic.List[string]]::new()
        $test.Shown | ForEach-Object { $expected.Add($_.TrimEnd()) }
        foreach ($text in $actual, $expected) {
            while ($text.Count -and -not $text[0]) { $text.RemoveAt(0) }
            while ($text.Count -and -not $text[-1]) { $text.RemoveAt($text.Count - 1) }
        }
        if ($actual.Count -and $actual[-1] -eq 'READY.' -and -not ($expected.Count -and $expected[-1] -eq 'READY.')) {
            $actual.RemoveAt($actual.Count - 1)
            while ($actual.Count -and -not $actual[-1]) { $actual.RemoveAt($actual.Count - 1) }
        }
        [pscustomobject]@{ Where = $test.Where; Typed = $typed -join ' / '; Actual = $actual -join "`n"; Expected = $expected -join "`n" }
    }
}
finally { Remove-Item -LiteralPath $work -Recurse -Force }

$failures = 0
foreach ($result in $results | Sort-Object { $_.Where -replace ':\d+$' }, { [int]($_.Where -replace '.*:') }) {
    if ($result.Actual -ceq $result.Expected) { Write-Host "PASS $($result.Where)  $($result.Typed)" }
    else {
        $failures++
        Write-Host "FAIL $($result.Where)  $($result.Typed)`n--- page`n$($result.Expected)`n--- C64" -ForegroundColor Red
        Write-Host $result.Actual
    }
    if ($Show) { Write-Host $result.Actual }
}
Write-Host "`n$($tests.Count) BASIC example(s), $failures failure(s)."
if ($failures) { exit 1 }
exit 0
