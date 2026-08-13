<#
.SYNOPSIS
    Self-check for the ST2612 EST harness. Run at the start of any session - especially a cold one, or
    the first run after cloning from GitHub - to confirm the system is intact before it is trusted.

.WHY
    A readiness audit found the exam-day runbook pointing at the wrong VM and username, two
    lecturer-conflict facts stated flatly where the index routes you, and a fabricated command sitting
    inside the knowledge base. None of that is visible by reading; all of it is checkable.

.NOTE
    ASCII ONLY. Windows PowerShell 5.1 reads .ps1 as ANSI unless there is a BOM, so any non-ASCII
    character (em dash, arrow, curly quote) corrupts the parse. Do not add them.

    $Root is resolved in the BODY, not in a param() default: $PSScriptRoot is empty inside a param
    block under "powershell -File", which crashed every documented invocation of an earlier version.

.EXAMPLE
    powershell -ExecutionPolicy Bypass -File tools\Test-Harness.ps1
    powershell -ExecutionPolicy Bypass -File tools\Test-Harness.ps1 -Verbose
#>
[CmdletBinding()]
param(
    [string]$Root
)

$ErrorActionPreference = 'Continue'
$script:fail = 0
$script:warn = 0

if (-not $Root) {
    $here = $PSScriptRoot
    if (-not $here -and $MyInvocation.MyCommand.Path) { $here = Split-Path $MyInvocation.MyCommand.Path -Parent }
    if (-not $here) { $here = (Get-Location).Path }
    $Root = Split-Path $here -Parent
}
if (-not (Test-Path (Join-Path $Root 'CLAUDE.md'))) {
    Write-Host "[FAIL] '$Root' does not look like the repo root (no CLAUDE.md). Pass -Root explicitly." -ForegroundColor Red
    exit 1
}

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
    if (Test-Path (Join-Path $Root $f)) { Write-Verbose "present: $f" } else { Fail "missing: $f"; $missing++ }
}
if ($missing -eq 0) { Ok "all $($required.Count) core files present" }

# 2. CLAUDE.md length
Section '2. Instruction-file length'
$claudeLines = @(Get-Content (Join-Path $Root 'CLAUDE.md')).Count
if     ($claudeLines -le 200) { Ok   "CLAUDE.md $claudeLines lines (target <= 200)" }
elseif ($claudeLines -le 260) { Warn "CLAUDE.md $claudeLines lines. Past ~200 the model drops rules. Prune, or move detail into kb/ or a skill." }
else                          { Fail "CLAUDE.md $claudeLines lines. Far too long - rules WILL be ignored." }

# 3. Cross-file references resolve - INCLUDING the skill and agents that actually run the exam
Section '3. Referenced paths resolve'
$dangling = New-Object System.Collections.Generic.List[string]
$runtime  = @('exam/evidence/evidence-log.md')     # created on first use, gitignored
$scan = @('CLAUDE.md','HANDOVER.md','README.md','kb/00-INDEX.md',
          '.claude/skills/est-answer/SKILL.md',
          '.claude/agents/smw-answer-audit.md','.claude/agents/smw-theory.md','.claude/agents/smw-examiner.md')
foreach ($doc in $scan) {
    $p = Join-Path $Root $doc
    if (-not (Test-Path $p)) { continue }
    $text = Get-Content $p -Raw
    foreach ($m in [regex]::Matches($text, '`((?:kb|exam|labs|tools|\.claude)/[A-Za-z0-9._/\-]+)`')) {
        $rel = $m.Groups[1].Value
        if ($rel -match '[*<>]') { continue }                      # globs / placeholders
        $leaf = Split-Path $rel -Leaf
        if (($leaf -notmatch '\.[A-Za-z0-9]+$') -and ($rel -notmatch '/$')) { continue }  # prose shorthand
        if ($runtime -contains $rel) { continue }
        if (-not (Test-Path (Join-Path $Root $rel))) { $dangling.Add("$doc -> $rel") }
    }
}
if ($dangling.Count -gt 0) { $dangling | Sort-Object -Unique | ForEach-Object { Fail "dangling reference: $_" } }
else { Ok "no dangling paths across $($scan.Count) instruction files (incl. skill + agents)" }

# 4. Known-bad strings must not reappear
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

# 5. Lecturer conflicts flagged where kb/00-INDEX routes you.
# Checks the GUIDANCE, not just a keyword - an earlier version passed on any stray "CONFLICT".
Section '5. Conflict flags at point of use'
$flags = @(
    @{ File='kb/03-dns.md';          Needles=@('non-authoritative','kb/14'); What='stub-zone conflict + pointer to kb/14' },
    @{ File='kb/05-group-policy.md'; Needles=@('EARLIEST','kb/14');          What='Enforced-vs-Enforced earlier-wins + pointer' },
    @{ File='exam/qa-bank.md';       Needles=@('CONFLICT','EXCEPTION');      What='both conflicts flagged in the answer bank' }
)
foreach ($f in $flags) {
    $p = Join-Path $Root $f.File
    if (-not (Test-Path $p)) { Fail "$($f.File) missing"; continue }
    $body = Get-Content $p -Raw
    $miss = @($f.Needles | Where-Object { $body -notmatch [regex]::Escape($_) })
    if ($miss.Count -eq 0) { Ok "$($f.File) carries the $($f.What)" }
    else { Fail "$($f.File) is missing $($miss -join ', ') - a session following kb/00-INDEX would answer it flat" }
}

# 6. ANSWERS.md word budget. Prose only - fenced code and table pipes are not handwriting-equivalent.
Section '6. Answer length vs marks (prose only; target 35-40 w/mark)'
$ans = Join-Path $Root 'ANSWERS.md'
if (Test-Path $ans) {
    $raw = Get-Content $ans
    $hdr = $raw | Select-Object -First 12 | Where-Object { $_ -match '\*\*Paper:\*\*' }
    if ($hdr) {
        $d = [regex]::Match($hdr, 'Last updated:\*\*\s*([0-9]{4}-[0-9]{2}-[0-9]{2})').Groups[1].Value
        if ($d) {
            $age = ((Get-Date) - [datetime]$d).Days
            if ($age -gt 2) { Warn "ANSWERS.md is $age days old ($d). If this is a NEW paper, ARCHIVE it to exam/<paper>/ and start a clean file - stale answers under matching question numbers are a real hazard." }
            else { Ok "ANSWERS.md dated $d (current)" }
        }
    } else { Warn 'ANSWERS.md has no "**Paper:** ... **Last updated:**" line - cannot tell which paper it belongs to' }

    # Prose and code are counted separately. A "write the PowerShell commands" answer is legitimately
    # code-dominant and has a different words-per-mark profile, so the budget judgement is skipped
    # for those rather than mis-flagging them as thin.
    $head=$null; $marks=0; $words=0; $code=0; $seen=0; $inCode=$false
    $emit = {
        if ($head -and $marks -gt 0) {
            $wpm   = [math]::Round($words / $marks, 1)
            $total = $words + $code
            $msg   = "{0,-12} {1,4} prose + {2,3} code words / {3,2} marks = {4,5} prose w/mark" -f $head, $words, $code, $marks, $wpm
            if ($total -gt 0 -and ($code / $total) -gt 0.30) {
                Ok "$msg  (code-dominant; budget judgement skipped)"
            }
            elseif ($wpm -gt 45) { Warn "$msg  <- over budget; the paper will not be finished" }
            elseif ($wpm -lt 30) { Warn "$msg  <- thin; check for a missing mark-bearing point" }
            else                 { Ok   $msg }
        }
    }
    foreach ($line in $raw) {
        if ($line -match '^\s*```') { $inCode = -not $inCode; continue }
        if ($line -match '^##\s+(\S+)\s*\[(\d+)\s*marks?\]') {
            & $emit; $seen++; $head=$Matches[1]; $marks=[int]$Matches[2]; $words=0; $code=0; continue
        }
        if ($line -match '^#\s+SECTION A') { & $emit; $head=$null; $marks=0; continue }
        if ($head) {
            $n = @($line -split '\s+' | Where-Object { $_ }).Count
            if ($inCode) { $code += $n } else { $words += $n }
        }
    }
    & $emit
    if ($seen -eq 0) { Warn 'ANSWERS.md has no "## Qx [n marks]" headings - budget not checked' }
} else { Fail 'ANSWERS.md missing' }

# 7. Screenshot index consistent and extractable
Section '7. Lab screenshot index'
$idx = Join-Path $Root 'kb/17-lab-screenshot-index.md'
if (Test-Path $idx) {
    $n = @(Select-String -Path $idx -Pattern '^\| `image').Count
    $claim = [regex]::Match((Get-Content $idx -TotalCount 1), '(\d+)\s+images').Groups[1].Value
    if ($claim -and ([int]$claim -ne $n)) { Warn "index title claims $claim images but lists $n" } else { Ok "$n screenshots indexed" }
    $srcDir = Join-Path $Root '_source'
    if (Test-Path $srcDir) {
        $docx = @(Get-ChildItem $srcDir -Filter *.docx -File).Count
        if ($docx -gt 0) { Ok "$docx source .docx present - screenshots are extractable" }
        else { Fail '_source has no .docx - the screenshot workflow cannot run' }
    } else { Fail '_source/ missing - the screenshot workflow cannot run' }
}

# 8. Agents and skill are loadable, and their declared names match what CLAUDE.md invokes
Section '8. Agent / skill definitions'
$defs = @(
    @{ Path='.claude/agents/smw-answer-audit.md'; Name='smw-answer-audit' },
    @{ Path='.claude/agents/smw-theory.md';       Name='smw-theory' },
    @{ Path='.claude/agents/smw-examiner.md';     Name='smw-examiner' },
    @{ Path='.claude/skills/est-answer/SKILL.md'; Name='est-answer' }
)
foreach ($d in $defs) {
    $p = Join-Path $Root $d.Path
    if (-not (Test-Path $p)) { Fail "missing: $($d.Path)"; continue }
    $lines = Get-Content $p
    if ($lines[0].Trim() -ne '---') { Fail "$($d.Path): no YAML frontmatter on line 1"; continue }
    $close = ($lines | Select-Object -Skip 1 | Select-String -Pattern '^---\s*$' | Select-Object -First 1)
    if (-not $close) { Fail "$($d.Path): frontmatter is not closed"; continue }
    $nameLine = $lines | Select-String -Pattern "^name:\s*$([regex]::Escape($d.Name))\s*$" -Quiet
    $descLine = $lines | Select-String -Pattern '^description:\s*\S' -Quiet
    if (-not $nameLine) { Fail "$($d.Path): frontmatter 'name:' does not equal '$($d.Name)' - it will not be invocable by that name" }
    elseif (-not $descLine) { Fail "$($d.Path): frontmatter has no description - it will never auto-trigger" }
    else { Ok "$($d.Name) frontmatter valid" }
}

# 9. The one function CLAUDE.md's "show evidence" rule depends on must actually be exported
Section '9. Harness module'
$psm = Join-Path $Root 'tools/SmwVM.psm1'
if (Test-Path $psm) {
    $body = Get-Content $psm -Raw
    foreach ($fn in @('Invoke-SmwEvidence','Invoke-SmwCollect','New-SmwVMSession','Test-SmwGuest','Invoke-SmwGuestCommand')) {
        if ($body -match "function\s+$fn\b") { Write-Verbose "defined: $fn" } else { Fail "SmwVM.psm1 does not define $fn" }
    }
    # Export-ModuleMember commonly spans several continuation lines - match to the end of the statement.
    $exported = [regex]::Match($body, '(?s)Export-ModuleMember.*?(?=\r?\n\s*\r?\n|\z)').Value
    if ($exported -match 'Invoke-SmwEvidence' -or $exported -match '\*') { Ok 'SmwVM.psm1 defines and exports the required functions' }
    else { Warn 'Invoke-SmwEvidence may not be exported - the "show evidence" question type depends on it' }
} else { Fail 'tools/SmwVM.psm1 missing' }

# 10. Git hygiene: is the GitHub fallback current?
Section '10. Git / GitHub fallback'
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
        $big = @(git ls-files) | Where-Object { (Test-Path $_) -and ((Get-Item $_).Length -gt 50MB) }
        if ($big) { $big | ForEach-Object { Warn "tracked file over 50MB: $_" } } else { Ok 'no tracked file over 50MB' }
    } else { Warn 'not a git repo - there is no GitHub fallback if this machine is unavailable' }
} catch { Warn "git checks skipped: $($_.Exception.Message)" }
finally { Pop-Location }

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
