<#
.SYNOPSIS
    Self-check for the ST2612 EST harness. Run at the start of any session - especially a cold one, or
    the first run after cloning from GitHub - to confirm the system is intact before it is trusted.

.WHY
    A readiness audit on 2026-08-12 found the exam-day runbook pointing at the wrong VM and the wrong
    username, two lecturer-conflict facts stated flatly with no warning where the index routes you, and
    a fabricated command sitting inside the knowledge base. None of that is visible by reading; all of
    it is checkable. This turns "I think the harness is fine" into evidence.

.NOTE
    ASCII ONLY. Windows PowerShell 5.1 reads .ps1 as ANSI unless there is a BOM, so any non-ASCII
    character here (em dash, arrow, curly quote) corrupts the parse. Do not add them.

.EXAMPLE
    powershell -ExecutionPolicy Bypass -File tools\Test-Harness.ps1
    powershell -ExecutionPolicy Bypass -File tools\Test-Harness.ps1 -Verbose
#>
[CmdletBinding()]
param(
    [string]$Root = (Split-Path $PSScriptRoot -Parent)
)

$ErrorActionPreference = 'Continue'
$script:fail = 0
$script:warn = 0

function Ok      ($m) { Write-Host "  [ OK ] $m" -ForegroundColor Green }
function Warn    ($m) { Write-Host "  [WARN] $m" -ForegroundColor Yellow; $script:warn++ }
function Fail    ($m) { Write-Host "  [FAIL] $m" -ForegroundColor Red;    $script:fail++ }
function Section ($m) { Write-Host ""; Write-Host $m -ForegroundColor Cyan }

Write-Host "ST2612 harness self-check - $Root"

# 1. Required files exist
Section '1. Core files'
$required = @(
    'CLAUDE.md', 'HANDOVER.md', 'ANSWERS.md', 'README.md', '.gitignore',
    'kb/00-INDEX.md', 'kb/13-gui-paths.md', 'kb/14-lecturer-model-answers.md',
    'kb/15-exam-focus-topics.md', 'kb/16-exam-vm-anomalies.md', 'kb/17-lab-screenshot-index.md',
    'exam/RUNBOOK.md', 'exam/qa-bank.md', 'labs/README.md',
    'tools/SmwVM.psm1', 'tools/Extract-LabImages.ps1',
    '.claude/agents/smw-answer-audit.md', '.claude/agents/smw-theory.md',
    '.claude/agents/smw-examiner.md', '.claude/skills/est-answer/SKILL.md'
)
$missing = 0
foreach ($f in $required) {
    if (Test-Path (Join-Path $Root $f)) { Write-Verbose "present: $f" }
    else { Fail "missing: $f"; $missing++ }
}
if ($missing -eq 0) { Ok "all $($required.Count) core files present" }

# 2. CLAUDE.md length - the auto-loaded file must stay short
Section '2. Instruction-file length'
$claudeLines = @(Get-Content (Join-Path $Root 'CLAUDE.md')).Count
if     ($claudeLines -le 200) { Ok   "CLAUDE.md $claudeLines lines (target <= 200)" }
elseif ($claudeLines -le 260) { Warn "CLAUDE.md $claudeLines lines. Past ~200 the model starts dropping rules. Prune, or move detail into kb/." }
else                          { Fail "CLAUDE.md $claudeLines lines. Far too long - rules WILL be ignored." }

# 3. Cross-file references resolve
Section '3. Referenced paths resolve'
$dangling = New-Object System.Collections.Generic.List[string]
# Runtime artifacts: created on first use and gitignored, so absence is normal.
$runtime = @('exam/evidence/evidence-log.md')
foreach ($doc in @('CLAUDE.md','HANDOVER.md','README.md','kb/00-INDEX.md')) {
    $p = Join-Path $Root $doc
    if (-not (Test-Path $p)) { continue }
    $text = Get-Content $p -Raw
    foreach ($m in [regex]::Matches($text, '`((?:kb|exam|labs|tools|\.claude)/[A-Za-z0-9._/\-]+)`')) {
        $rel = $m.Groups[1].Value
        if ($rel -match '[*<>]') { continue }
        # Only check real paths. Bare shorthand like `kb/14` or `kb/01` is prose, not a path -
        # a checkable reference has a file extension or a trailing slash.
        $leaf = Split-Path $rel -Leaf
        if (($leaf -notmatch '\.[A-Za-z0-9]+$') -and ($rel -notmatch '/$')) { continue }
        if ($runtime -contains $rel) { continue }
        if (-not (Test-Path (Join-Path $Root $rel))) { $dangling.Add("$doc -> $rel") }
    }
}
if ($dangling.Count -gt 0) { $dangling | Sort-Object -Unique | ForEach-Object { Fail "dangling reference: $_" } }
else { Ok 'every referenced kb/ exam/ labs/ tools/ .claude/ path exists' }

# 4. Known-bad strings must not reappear.
# Each was a real defect that reached a drafted answer or the KB itself.
Section '4. Known errata have not returned'
$errata = @(
    @{ Pattern = 'netsh ipsec dynamic show sa(\s|$)'; Why = 'no such subcommand - use show mmsas / show qmsas' },
    @{ Pattern = 'Mirrored\.\s*Also match';           Why = 'the checkbox has no "Also" (verified from image10.png)' },
    @{ Pattern = 'ST2612VPN\.soc\.smw\.com';          Why = 'lab typo - certificate subject is ST2612VPN.smw.soc.com' }
)
$erratumHits = 0
$mdFiles = Get-ChildItem $Root -Recurse -Include *.md -File |
           Where-Object { $_.FullName -notmatch '\\(ExamVM|ExamVM-PRISTINE|SMW2627S1EST|caches|\.git)\\' }
foreach ($e in $errata) {
    $hits = $mdFiles | Select-String -Pattern $e.Pattern -ErrorAction SilentlyContinue |
            Where-Object { $_.Line -notmatch 'NO "show sa"|no such subcommand|is a typo|has no "Also"|verified verbatim|Pattern\s*=' }
    foreach ($h in $hits) { Fail "erratum returned in $($h.Filename):$($h.LineNumber) - $($e.Why)"; $erratumHits++ }
}
if ($erratumHits -eq 0) { Ok "none of the $($errata.Count) known errata are present" }

# 5. Lecturer conflicts flagged where kb/00-INDEX routes you
Section '5. Conflict flags at point of use'
$flags = @(
    @{ File = 'kb/03-dns.md';          Needle = 'CONFLICT';  What = 'stub-zone authoritative conflict' },
    @{ File = 'kb/05-group-policy.md'; Needle = 'EXCEPTION'; What = 'Enforced-vs-Enforced earlier-wins rule' }
)
foreach ($f in $flags) {
    $p = Join-Path $Root $f.File
    if ((Test-Path $p) -and (Select-String -Path $p -Pattern $f.Needle -Quiet)) {
        Ok "$($f.File) flags the $($f.What)"
    } else {
        Fail "$($f.File) does NOT flag the $($f.What) - a session following kb/00-INDEX would answer it flat"
    }
}

# 6. ANSWERS.md word budget: 35-40 words per mark
Section '6. Answer length vs marks (target 35-40 w/mark; over 45 is unwritable)'
$ans = Join-Path $Root 'ANSWERS.md'
if (Test-Path $ans) {
    $head = $null; $marks = 0; $words = 0; $seen = 0
    $emit = {
        if ($head -and $marks -gt 0) {
            $wpm = [math]::Round($words / $marks, 1)
            $msg = "{0,-12} {1,4} words / {2,2} marks = {3,5} w/mark" -f $head, $words, $marks, $wpm
            if     ($wpm -gt 45) { Warn "$msg  <- over budget, the paper will not be finished" }
            elseif ($wpm -lt 25) { Warn "$msg  <- thin, check for a missing mark-bearing point" }
            else                 { Ok   $msg }
        }
    }
    foreach ($line in Get-Content $ans) {
        if ($line -match '^##\s+(\S+)\s*\[(\d+)\s*marks?\]') {
            & $emit; $seen++
            $head = $Matches[1]; $marks = [int]$Matches[2]; $words = 0
        }
        elseif ($line -match '^#\s+SECTION A') { & $emit; $head = $null; $marks = 0 }
        elseif ($head) { $words += @($line -split '\s+' | Where-Object { $_ }).Count }
    }
    & $emit
    if ($seen -eq 0) { Warn 'ANSWERS.md has no "## Qx [n marks]" headings - budget not checked' }
} else { Fail 'ANSWERS.md missing' }

# 7. Screenshot index is consistent and extractable
Section '7. Lab screenshot index'
$idx = Join-Path $Root 'kb/17-lab-screenshot-index.md'
if (Test-Path $idx) {
    $n = @(Select-String -Path $idx -Pattern '^\| `image').Count
    # Match the count in "(298 images)", not the "17" in the filename heading.
    $claim = [regex]::Match((Get-Content $idx -TotalCount 1), '(\d+)\s+images').Groups[1].Value
    if ($claim -and ([int]$claim -ne $n)) { Warn "index title claims $claim images but lists $n" }
    else { Ok "$n screenshots indexed" }
    $srcDir = Join-Path $Root '_source'
    if (Test-Path $srcDir) {
        $docx = @(Get-ChildItem $srcDir -Filter *.docx -File).Count
        if ($docx -gt 0) { Ok "$docx source .docx present - screenshots are extractable" }
        else { Fail '_source has no .docx - the screenshot workflow cannot run' }
    } else { Fail '_source/ missing - the screenshot workflow cannot run' }
}

# 8. Git hygiene: is the GitHub fallback current?
Section '8. Git / GitHub fallback'
Push-Location $Root
try {
    if (Test-Path (Join-Path $Root '.git')) {
        $dirty = @(git status --porcelain 2>$null)
        if ($dirty.Count -gt 0) { Warn "$($dirty.Count) uncommitted change(s) - the GitHub copy is STALE. Commit and push or the web fallback is out of date." }
        else { Ok 'working tree clean' }

        $ahead = git rev-list --count '@{u}..HEAD' 2>$null
        if ($LASTEXITCODE -eq 0) {
            if ([int]$ahead -gt 0) { Warn "$ahead commit(s) not pushed" } else { Ok 'in sync with origin' }
        }

        $tracked = @(git ls-files)
        $big = $tracked | Where-Object { (Test-Path $_) -and ((Get-Item $_).Length -gt 50MB) }
        if ($big) { $big | ForEach-Object { Warn "tracked file over 50MB: $_" } }
        else { Ok 'no tracked file over 50MB' }
    } else {
        Warn 'not a git repo - there is no GitHub fallback if this machine is unavailable'
    }
} catch {
    Warn "git checks skipped: $($_.Exception.Message)"
} finally { Pop-Location }

Write-Host ""
if ($script:fail -gt 0) {
    Write-Host "RESULT: $($script:fail) failure(s), $($script:warn) warning(s) - FIX THE FAILURES BEFORE RELYING ON THIS HARNESS" -ForegroundColor Red
    exit 1
} elseif ($script:warn -gt 0) {
    Write-Host "RESULT: clean, with $($script:warn) warning(s)" -ForegroundColor Yellow
    exit 0
} else {
    Write-Host "RESULT: all checks passed" -ForegroundColor Green
    exit 0
}
