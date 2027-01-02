param(
    [switch]$CheckExternal
)

$ErrorActionPreference = 'Stop'
$repoRoot = Split-Path $PSScriptRoot -Parent
. (Join-Path $PSScriptRoot 'lib/markdown.ps1')
$allowedSources = @(
    '6502.org',
    'assembler-docs',
    'c64ref',
    'codebase64.net',
    'commodore-manual',
    'cross-domain',
    'hvsc',
    'mixed',
    'tool-docs'
)
$orphanAllowList = @('tasks/raster-interrupt.md')
# Generated routing artifacts link every page by construction. Their links MUST
# NOT count toward reachability, or the orphan check below becomes vacuous: it
# has to keep measuring hand-authored and domain-index reachability.
$generatedRoutingFiles = @('ROUTE.md', 'SYMBOLS.md')
$errors = [System.Collections.Generic.List[string]]::new()
# Site -> trust level, from the table in sources/README.md.
$sourceTrust = @{}
$sourceIndex = Get-Content -LiteralPath (Join-Path $repoRoot 'sources/README.md') -Raw
foreach ($m in [regex]::Matches($sourceIndex, '(?m)^\| `([^`]+\.[^`]+)` \| `(primary|check|unreliable)` \|')) {
    $sourceTrust[$m.Groups[1].Value] = $m.Groups[2].Value
}
# Everybody whose site is cited MUST be credited in ATTRIBUTION.md.
$attribution = Get-Content -LiteralPath (Join-Path $repoRoot 'ATTRIBUTION.md') -Raw
$warnings = [System.Collections.Generic.List[string]]::new()
$linkedFiles = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)
$externalUrls = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)

function Add-AuditError([string]$message) {
    $errors.Add($message)
}


$markdownFiles = Get-CorpusMarkdownFiles $repoRoot

foreach ($file in $markdownFiles) {
    $relative = [IO.Path]::GetRelativePath($repoRoot, $file.FullName).Replace('\', '/')
    $content = Get-Content -LiteralPath $file.FullName -Raw
    if ($null -eq $content) { $content = '' }
    $scanContent = Get-ContentWithoutFences $content

    if ($relative -notin @('README.md', 'ATTRIBUTION.md', 'PLAN.md', 'CONTRIBUTING.md', '.github/pull_request_template.md', 'TOPICS.md')) {
        $metadata = Get-FrontMatter $content
        if (-not $metadata.ContainsKey('type')) { Add-AuditError "${relative}: missing front-matter type" }
        if (-not $metadata.ContainsKey('domain')) { Add-AuditError "${relative}: missing front-matter domain" }

        if ($metadata.ContainsKey('domain')) {
            $expectedDomain = Get-CanonicalDomain $relative
            if ($metadata['domain'] -ne $expectedDomain) {
                Add-AuditError "${relative}: domain '$($metadata['domain'])' does not match '$expectedDomain'"
            }
        }

        if ($metadata['type'] -eq 'reference') {
            if (-not $metadata.ContainsKey('granularity')) {
                Add-AuditError "${relative}: reference is missing granularity"
            }
            if ($content -notmatch '(?m)^## sources\s*$') {
                Add-AuditError "${relative}: reference is missing ## sources"
            }

            # summary and keywords drive the generated routing layer, so a page
            # missing either is unreachable by the one-hop search path.
            $summary = Get-FrontMatterString $metadata 'summary'
            if ([string]::IsNullOrWhiteSpace($summary)) {
                Add-AuditError "${relative}: reference is missing front-matter summary"
            }
            elseif ($summary.Length -gt 100) {
                Add-AuditError "${relative}: summary is $($summary.Length) chars, limit is 100"
            }
            elseif ($summary -match '\]\(') {
                Add-AuditError "${relative}: summary MUST NOT contain a Markdown link"
            }

            # ## sources means provenance. A page carrying a `source` identifier
            # or citing an upstream article MUST show at least one upstream URL
            # there, so attribution stays checkable rather than merely present.
            if ($metadata.ContainsKey('source') -and $metadata['source'] -notin @('cross-domain', 'mixed')) {
                $sourcesBody = ''
                if ($content -match '(?ms)^## sources\s*$(.*?)(?=^## |\z)') { $sourcesBody = $matches[1] }
                if ($sourcesBody -notmatch 'https?://') {
                    Add-AuditError "${relative}: declares source '$($metadata['source'])' but ## sources cites no upstream URL"
                }
            }

            # Each cited site needs a trust level, so weak sources stay visible.
            if ($content -match '(?ms)^## sources\s*$(.*?)(?=^## |\z)') {
                $levels = foreach ($m in [regex]::Matches($matches[1], 'https?://([^/\s)>`]+)(/[^/\s)>`]+/[^/\s)>`]+)?')) {
                    $site = $m.Groups[1].Value
                    if ($site -eq 'github.com') { $site += $m.Groups[2].Value }
                    if ($sourceTrust.ContainsKey($site)) { $sourceTrust[$site] }
                    else { Add-AuditError "${relative}: source '$site' has no trust level in sources/README.md" }
                    if (-not $attribution.Contains("//$site", [StringComparison]::OrdinalIgnoreCase)) {
                        Add-AuditError "${relative}: source '$site' is not credited in ATTRIBUTION.md"
                    }
                }
                if ($metadata['verified'] -eq 'source' -and $levels -notcontains 'primary') {
                    Add-AuditError "${relative}: verified: source needs a source rated primary"
                }
            }

            # A target already cited in ## sources MUST NOT be repeated in
            # ## links; the two sections answer different questions.
            $linksBody = ''
            if ($content -match '(?ms)^## links\s*$(.*?)(?=^## |\z)') { $linksBody = $matches[1] }
            $sourcesBody2 = ''
            if ($content -match '(?ms)^## sources\s*$(.*?)(?=^## |\z)') { $sourcesBody2 = $matches[1] }
            if ($linksBody -and $sourcesBody2) {
                $sourceTargets = @([regex]::Matches($sourcesBody2, '\]\(([^)]+)\)') | ForEach-Object { $_.Groups[1].Value })
                foreach ($m in [regex]::Matches($linksBody, '\]\(([^)]+)\)')) {
                    if ($sourceTargets -contains $m.Groups[1].Value) {
                        Add-AuditError "${relative}: '$($m.Groups[1].Value)' appears in both ## links and ## sources"
                    }
                }
            }

            # The generic pointer to this repo's own source index is routing
            # boilerplate, not attribution; AGENTS.md says when to consult it.
            if ($content -match '(?m)^-\s*(local route|provenance|Provenance|source route|attribution)?\s*:?\s*\[[^\]]*\]\(\.\./sources/README\.md\)\s*$') {
                Add-AuditError "${relative}: bare sources/README.md pointer is boilerplate; cite the actual upstream instead"
            }

            # A reader sees a color, not a number: every color code has its color field.
            foreach ($m in [regex]::Matches($content, '`#([0-9A-Fa-f]{6})`')) {
                $field = "](../images/rgb-$($m.Groups[1].Value.ToLowerInvariant()).png)"
                $after = $content.Substring($m.Index + $m.Length)
                if ($content.Substring(0, $m.Index).EndsWith("$field ") -or ($after -match '^ !\[[^\]]+(\]\([^)]+\))' -and $matches[1] -eq $field)) { continue }
                Add-AuditError "${relative}: color code $($m.Value) needs its color field; see STYLE.md ## pictures"
            }

            # `verified` is a claim about the page, so the audit checks that the
            # evidence it promises is at least present. Whether the evidence
            # holds is decided by scripts/test-vice.ps1 and scripts/test-sources.ps1.
            if ($metadata.ContainsKey('verified')) {
                if ($metadata['verified'] -notin @('vice', 'source', 'pages', 'links')) {
                    Add-AuditError "${relative}: verified MUST be 'vice', 'source', 'pages', 'links' or absent"
                }
                if ($metadata['verified'] -eq 'links' -and $content -notmatch '(?m)^## verification\s*^- Checked: .*\b20\d\d-\d\d-\d\d') {
                    Add-AuditError "${relative}: verified: links needs '- Checked:' with a date in ## verification"
                }
                # A page that only collects facts from other pages is as good as those pages.
                if ($metadata['verified'] -eq 'pages') {
                    foreach ($row in [regex]::Matches($content, '(?m)^\|(?! *:?-).*\|\s*$\n(?!\| *:?-)')) {
                        $targets = @([regex]::Matches($row.Value, '\]\(([^)#:]+\.md)'))
                        $bad = @($targets | Where-Object {
                            $path = Join-Path $file.DirectoryName $_.Groups[1].Value
                            -not (Test-Path $path) -or (Get-Content -Raw $path) -notmatch '(?m)^verified: (vice|source)'
                        })
                        if ($targets.Count -eq 0 -or $bad.Count -gt 0) {
                            Add-AuditError "${relative}: row without a link to a tested page: $($row.Value.Trim())"
                        }
                    }
                }
                $measured = @(@(Get-CodeBlocks $file $repoRoot) + @(Get-LinkedExamples $file | ForEach-Object { Get-ExampleBlock $_ $repoRoot }) | Where-Object { $_.Lang -eq 'kickass' -and ($_.Body -join "`n") -match '//!\s*(pal|ntsc):' })
                # BASIC examples are typed by scripts/test-basic.ps1: a listing with its screen, or a table of them.
                $typed = $content -match '(?ms)^```basic[^\n]*$.*?^```\s*^```screen\s*$' -or $content -match '(?m)^\|.*\| typed \| shown \|\s*$'
                if ($metadata['verified'] -eq 'vice' -and $measured.Count -eq 0 -and -not $typed) {
                    Add-AuditError "${relative}: verified page has no kickass block and no example file with //! claims, and no BASIC example with its screen"
                }
                # These domains are about what is seen on the screen, so a tested page shows it.
                if ($metadata['verified'] -eq 'vice' -and $metadata['domain'] -in @('effects', 'display-modes', 'sprites', 'graphics') -and $content -notmatch '!\[[^\]]+\]\(\.\./images/') {
                    Add-AuditError "${relative}: tested visual page has no picture; see STYLE.md ## pictures"
                }
                if ($metadata['verified'] -eq 'source' -and $content -notmatch '(?ms)^## sources\s*$.*https?://') {
                    Add-AuditError "${relative}: verified: source needs the primary source URL in ## sources"
                }
                if ($content -notmatch '(?m)^## verification\s*$') {
                    Add-AuditError "${relative}: verified page is missing ## verification"
                }
                if ($content -match '(?m)^## unverified\s*$') {
                    Add-AuditError "${relative}: verified page MUST NOT have ## unverified"
                }
            }

            if (-not $metadata.ContainsKey('keywords')) {
                Add-AuditError "${relative}: reference is missing front-matter keywords"
            }
            else {
                $rawKeywords = Get-FrontMatterString $metadata 'keywords'
                if (-not ($rawKeywords.StartsWith('[') -and $rawKeywords.EndsWith(']'))) {
                    # The front-matter parser reads line by line, so a YAML block
                    # list would silently produce zero keywords.
                    Add-AuditError "${relative}: keywords MUST use flow style [a, b, c]"
                }
                else {
                    $keywords = Get-FrontMatterList $metadata 'keywords'
                    if ($keywords.Count -lt 2 -or $keywords.Count -gt 8) {
                        Add-AuditError "${relative}: keywords has $($keywords.Count) entries, allowed range is 2-8"
                    }
                    foreach ($keyword in $keywords) {
                        if ($keyword.Length -gt 30) {
                            Add-AuditError "${relative}: keyword '$keyword' is over 30 chars"
                        }
                    }
                }
            }
        }

        if ($file.Name -eq 'README.md' -and ($metadata.ContainsKey('summary') -or $metadata.ContainsKey('keywords'))) {
            Add-AuditError "${relative}: index MUST NOT declare summary or keywords; they belong on leaf pages"
        }

        if ($metadata.ContainsKey('source') -and $metadata['source'] -notin $allowedSources) {
            Add-AuditError "${relative}: unknown source identifier '$($metadata['source'])'"
        }
    }

    # People read the pages too: a title and a few lines under it come before the first section.
    if ($relative -notin $generatedRoutingFiles -and $scanContent -notmatch '(?ms)\A(---\s.*?^---\s+)?# \S[^\r\n]*\s+(?!#)\S') {
        Add-AuditError "${relative}: needs a '# Title' and an introduction after the front matter; see STYLE.md ## writing-rules"
    }

    # Pages show short code only; whole programs are files in examples/.
    foreach ($long in Get-CodeBlocks $file $repoRoot | Where-Object { $_.Lang -eq 'kickass' -and $_.Body.Count -gt 50 }) {
        Add-AuditError "${relative}:$($long.Line): code of $($long.Body.Count) lines, limit is 50; see STYLE.md ## example-files"
    }

    # An excerpt is a copy of lines in an example file, so it must be the same. `// ...` stands for
    # lines left out, and the `//!` directives are only in the file.
    $excerpts = @(Get-CodeBlocks $file $repoRoot | Where-Object Info -eq 'excerpt')
    if ($excerpts) {
        $plain = { param($lines) "`n" + ((@($lines) | ForEach-Object { ($_ -replace '\s*//!.*$').TrimEnd() } | Where-Object { $_ }) -join "`n") + "`n" }
        $programs = @(Get-LinkedExamples $file | ForEach-Object { & $plain (Get-Content -LiteralPath $_.FullName) })
        foreach ($excerpt in $excerpts) {
            foreach ($part in (($excerpt.Body -join "`n") -split '(?m)^// \.\.\.$')) {
                if (-not $part.Trim()) { continue }
                $wanted = & $plain ($part -split "`n")
                if (-not @($programs | Where-Object { $_.Contains($wanted) })) {
                    Add-AuditError "${relative}:$($excerpt.Line): excerpt is not in the example file that the page links to"
                }
            }
        }
    }

    if ($scanContent -match '(?m)^\|[^\r\n]*\|\s*planned(?: seed)?\s*\|') {
        Add-AuditError "${relative}: stale planned coverage status"
    }

    # These tables restated their sibling ## routes and ## related rows; the
    # rule stops them growing back.
    if ($scanContent -match '(?m)^## source-coverage\s*$') {
        Add-AuditError "${relative}: ## source-coverage is retired; the pages stand in ## pages and ## related"
    }

    # Links inside a generated block are produced from front matter, so they
    # prove nothing about hand-authored reachability. Their spans are recorded
    # here and excluded from $linkedFiles below, while still being validated.
    $generatedSpans = foreach ($block in [regex]::Matches($scanContent, '(?s)<!-- GENERATED:routes -->.*?<!-- /GENERATED:routes -->')) {
        @{ Start = $block.Index; End = $block.Index + $block.Length }
    }

    # Pictures are checked like other links. Inline code is blanked: a link in it is an example.
    $linkContent = [regex]::Replace($scanContent, '(`+)[^\r\n]*?\1', { param($code) ' ' * $code.Length })
    foreach ($match in [regex]::Matches($linkContent, '\[[^\]]*\]\(([^)]+)\)')) {
        $target = $match.Groups[1].Value.Trim()
        $inGeneratedBlock = $false
        foreach ($span in $generatedSpans) {
            if ($match.Index -ge $span.Start -and $match.Index -lt $span.End) { $inGeneratedBlock = $true; break }
        }
        if ($target -match '^(https?://|mailto:|#)') { continue }
        $pathPart = [uri]::UnescapeDataString(($target -split '#')[0])
        if ([string]::IsNullOrWhiteSpace($pathPart)) { continue }
        $resolved = [IO.Path]::GetFullPath((Join-Path $file.DirectoryName $pathPart))
        if (-not (Test-Path -LiteralPath $resolved)) {
            Add-AuditError "${relative}: broken local link '$target'"
            continue
        }
        if ($relative -notin $generatedRoutingFiles -and -not $inGeneratedBlock) {
            [void]$linkedFiles.Add($resolved)
        }
    }

    foreach ($match in [regex]::Matches($scanContent, 'https?://[^\s)>]+')) {
        $url = ($match.Value -split '\]\(')[0].TrimEnd('.', ',', ';')
        [void]$externalUrls.Add($url)
    }
}

foreach ($file in $markdownFiles) {
    $relative = [IO.Path]::GetRelativePath($repoRoot, $file.FullName).Replace('\', '/')
    if (($file.FullName -replace '\\', '/') -like '*/.github/*') { continue }
    if ($file.Name -in @('README.md', 'QUICK-ROUTE.md', 'AGENTS.md', 'STYLE.md', 'ATTRIBUTION.md', 'PLAN.md', 'CONTRIBUTING.md', '.github/pull_request_template.md', 'TOPICS.md')) { continue }
    if ($relative -in $orphanAllowList) { continue }
    if (-not $linkedFiles.Contains($file.FullName)) {
        Add-AuditError "${relative}: factual page has no inbound local link"
    }
}

foreach ($example in Get-ChildItem -LiteralPath (Join-Path $repoRoot 'examples') -Recurse -File | Where-Object Extension -ne '.md') {
    $name = [IO.Path]::GetRelativePath($repoRoot, $example.FullName).Replace('\', '/')
    if ($example.Extension -in @('.asm', '.py')) {
        if (-not $linkedFiles.Contains($example.FullName)) { Add-AuditError "${name}: no page links to this example" }
    }
    elseif (-not (Get-ChildItem -LiteralPath $example.DirectoryName -Filter '*.asm' | Select-String -SimpleMatch $example.Name -List)) {
        Add-AuditError "${name}: no example in its folder reads this data file"
    }
}

# Every reference page MUST appear exactly once in ROUTE.md. This catches
# generator bugs that would silently drop a page out of the search path.
$routePath = Join-Path $repoRoot 'ROUTE.md'
if (Test-Path -LiteralPath $routePath) {
    $routeContent = Get-Content -LiteralPath $routePath -Raw
    foreach ($file in $markdownFiles) {
        $relative = [IO.Path]::GetRelativePath($repoRoot, $file.FullName).Replace('\', '/')
        if ($file.Name -eq 'README.md' -or $relative -in @('QUICK-ROUTE.md', 'AGENTS.md', 'STYLE.md', 'ATTRIBUTION.md', 'PLAN.md', 'CONTRIBUTING.md', '.github/pull_request_template.md', 'TOPICS.md', 'ROUTE.md', 'SYMBOLS.md')) { continue }
        $occurrences = ([regex]::Matches($routeContent, '\(' + [regex]::Escape($relative) + '\)')).Count
        if ($occurrences -ne 1) {
            Add-AuditError "${relative}: appears $occurrences times in ROUTE.md, expected exactly 1"
        }
    }
}
else {
    Add-AuditError 'ROUTE.md: missing; run scripts/generate-routes.ps1'
}

# The drift check is what makes the generated layer trustworthy: if the
# committed artifacts do not match what the current front matter produces,
# the build fails rather than serving a stale index.
& (Join-Path $PSScriptRoot 'generate-routes.ps1') -Check *> $null
if ($LASTEXITCODE -ne 0) {
    Add-AuditError 'generated routing layer is stale; run scripts/generate-routes.ps1'
}

if ($CheckExternal) {
    # The owner wants no automated requests to CSDb: its links are counted, never requested.
    $checkedUrls = @($externalUrls | Where-Object { $_ -notmatch '^https?://([\w-]+\.)*csdb\.dk(/|$)' })
    Write-Host "Checking $($checkedUrls.Count) external URLs; $($externalUrls.Count - $checkedUrls.Count) CSDb links are not requested..."
    $urlResults = $checkedUrls | ForEach-Object -Parallel {
        $url = $_

        # Hosts that answer slowly or not at all to HEAD from hosted runners.
        $slowHost = $url -match '^https://kodiak64\.co\.uk/'
        $timeoutSec = if ($slowHost) { 60 } else { 20 }
        $attempts = 3
        $result = $null

        for ($attempt = 1; $attempt -le $attempts; $attempt++) {
            try {
                if ($url -match '^https://codebase64\.net/') {
                    $response = Invoke-WebRequest -Uri $url -Method Get -MaximumRedirection 8 -TimeoutSec $timeoutSec -SkipHttpErrorCheck -UserAgent 'c64-ctx-source-audit'
                    $missingTopic = $response.Content -match '(?i)this topic does not exist|topic does not exist yet|page does not exist'
                    $result = [pscustomobject]@{ Url = $url; Status = [int]$response.StatusCode; Error = $(if ($missingTopic) { 'DokuWiki topic does not exist' } else { '' }) }
                }
                elseif ($slowHost) {
                    # Check the page body directly with a timeout that accommodates it.
                    $response = Invoke-WebRequest -Uri $url -Method Get -MaximumRedirection 8 -TimeoutSec $timeoutSec -SkipHttpErrorCheck -UserAgent 'c64-ctx-source-audit'
                    $result = [pscustomobject]@{ Url = $url; Status = [int]$response.StatusCode; Error = '' }
                }
                else {
                    $response = Invoke-WebRequest -Uri $url -Method Head -MaximumRedirection 8 -TimeoutSec $timeoutSec -SkipHttpErrorCheck -UserAgent 'c64-ctx-source-audit'
                    if ([int]$response.StatusCode -eq 405) { throw 'HEAD not supported' }
                    $result = [pscustomobject]@{ Url = $url; Status = [int]$response.StatusCode; Error = '' }
                }
            }
            catch {
                try {
                    $response = Invoke-WebRequest -Uri $url -Method Get -MaximumRedirection 8 -TimeoutSec $timeoutSec -SkipHttpErrorCheck -UserAgent 'c64-ctx-source-audit'
                    $result = [pscustomobject]@{ Url = $url; Status = [int]$response.StatusCode; Error = '' }
                }
                catch {
                    $result = [pscustomobject]@{ Url = $url; Status = 0; Error = $_.Exception.Message }
                }
            }

            # Transient failures (timeouts, resets, 5xx) are worth another try;
            # a clean 4xx is a real broken link and should not be retried.
            $transient = $result.Status -eq 0 -or $result.Status -ge 500
            if (-not $transient) { break }
            if ($attempt -lt $attempts) { Start-Sleep -Seconds (2 * $attempt) }
        }

        $result
    } -ThrottleLimit 16

    foreach ($result in $urlResults) {
        if (-not [string]::IsNullOrWhiteSpace($result.Error)) {
            # A host that cannot be reached after retries makes availability
            # unknowable; it is not evidence that the documented URL is broken.
            # Preserve hard failures for responses that were actually received.
            if ($result.Status -eq 0) {
                $warnings.Add("external URL could not be reached: $($result.Url) ($($result.Error))")
            }
            else {
                Add-AuditError "external URL failed: $($result.Url) ($($result.Error))"
            }
        }
        elseif ($result.Status -ge 500) {
            # A server-side failure is likewise an availability issue.  Keep it
            # visible without treating a temporary upstream outage as a bad link.
            $warnings.Add("external URL returned transient HTTP $($result.Status): $($result.Url)")
        }
        elseif ($result.Status -in 401, 403, 429) {
            # The site is there, but refuses scripts.
            $warnings.Add("external URL refuses scripts, HTTP $($result.Status): $($result.Url)")
        }
        elseif ($result.Status -ge 400) {
            Add-AuditError "external URL returned HTTP $($result.Status): $($result.Url)"
        }
    }
}

if ($warnings.Count -gt 0) {
    Write-Host 'Warnings:' -ForegroundColor Yellow
    $warnings | ForEach-Object { Write-Host "  - $_" -ForegroundColor Yellow }
}

if ($errors.Count -gt 0) {
    Write-Host "Audit failed with $($errors.Count) error(s):" -ForegroundColor Red
    $errors | ForEach-Object { Write-Host "  - $_" -ForegroundColor Red }
    exit 1
}

Write-Host "Audit passed: $($markdownFiles.Count) Markdown files, $($externalUrls.Count) external URLs indexed."
