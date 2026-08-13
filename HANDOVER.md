# HANDOVER — read this first in a new session

**Last updated: 2026-08-12.** This file plus `CLAUDE.md` is everything a fresh session needs.
`CLAUDE.md` auto-loads; **this file does not — read it explicitly at the start of a new session.**

> # ⚖️ THE CONSTITUTION (full text at the top of `CLAUDE.md`)
> *"The goal is to balance Quality of output, Efficiency, while limiting the answer output such that it
> can be easily handwritten and copied down, whilst containing all reliable and required information,
> maximising marks given"*
>
> **Test before sending any answer:** could Ethan copy this onto paper, unedited, and score full marks
> — without writing a single word that does not earn one?

---
## 0a. Verify the harness — when NOT mid-paper
> ⚠ **If Ethan has just pasted questions, SKIP this and start answering** (`CLAUDE.md` FIRST ACTION).
> Run it when idle, or after cloning from GitHub.
```bash
powershell -ExecutionPolicy Bypass -File tools/Test-Harness.ps1
```
~10 seconds, 10 sections: core files · CLAUDE.md length · dangling references (incl. the skill and
agents) · the three known errata · lecturer-conflict flags · answer word budget · screenshot index ·
agent frontmatter validity · `SmwVM.psm1` exports · git/GitHub staleness.
**Any `[FAIL]` = fix before trusting the harness. A crash is also a failure** — it means the checker
itself is broken; fix or bypass it, do not proceed assuming the harness is fine.

**GitHub fallback:** `https://github.com/Sohwhat6420/ST2612-EST-System` (private). If the desktop is
unavailable, Claude web clones this and works from `CLAUDE.md`. **Commit and push after any
substantive change** — a stale repo is a broken fallback. VMs, archives and lecture decks are
gitignored (the decks are already extracted into `kb/`).

---
## 0. THE ANSWER PIPELINE — follow this, do not improvise

1. **Transcribe the paper** to `exam/<mock-or-est>/paper.md` first. Cheap, and it makes every later
   step greppable.
2. **Fan out `smw-theory` agents to DRAFT** — one per Section B question, **all launched in ONE
   message** so they run concurrently. Agents are the default; never ask first.
   ⚠ `smw-answer-audit` **cannot draft** — it only checks an existing draft. Draft first, audit second.
3. **Draft** from `kb/` (order: `14` → `15` → `16` → `00-INDEX` → topic file → `labs/`).
4. **Audit before delivering.** Every Section B answer and every uncertain MCQ goes through
   `smw-answer-audit`. Overlap the audit with drafting the next question so it costs no wall-clock.
5. **Deliver Section B one sub-part at a time, verbatim; MCQs LAST.** Only the words to write — no
   commentary, no mark-scheme talk. Emit each answer as text *between* tool calls so Ethan is writing
   part *n* while part *n+1* is being drafted and audited.
6. **Surface contradictions** in the four-line ⚠ format (`CLAUDE.md` rule 3b). Never silently pick.
7. **Then PHASE 2** once he confirms everything is written and time remains — strict marking plus
   **surgical amendments** (INSERT / CROSS OUT / APPEND / CHANGE, exact words), ranked by marks gained
   per word written.

> **This is a summary. The authoritative, full protocol is the `est-answer` skill —
> `.claude/skills/est-answer/SKILL.md`. It fires automatically when Ethan pastes questions.**

**Proven necessary:** on the first mock, one audit pass caught a **fabricated command**
(`netsh ipsec dynamic show sa` — no such subcommand) that would have been written onto the script, an
inverted conclusion on a 15-mark VPN question, and three KB errata. **Do not skip the audit to save time.**

---
## 1. What this is
Ethan is sitting the **ST2612 Secure Microsoft Windows End Semester Test** — open book, AI permitted,
**2h30m**, one preconfigured VM to enumerate plus MCQ/short-answer theory.

**Status: built, validated, 25/25 on a real graded quiz, and hardened against a full mock paper
(2026-08-12) — see `exam/mock-2026-08-12/`.**

---
## 2. The 60-second orientation

| Need | File |
|---|---|
| **Constitution + operating rules** (auto-loaded) | `CLAUDE.md` |
| **Exam-day procedure** | `exam/RUNBOOK.md` |
| **What's on the exam VM + every fault + ANTI-TRAPS** | **`kb/16-exam-vm-anomalies.md`** ⭐ |
| **Lecturer's model answers + the 4 conflicts** | **`kb/14-lecturer-model-answers.md`** ⭐ |
| **The official revision list, answered** | **`kb/15-exam-focus-topics.md`** ⭐ |
| **298 lab screenshots, captioned & searchable** | **`kb/17-lab-screenshot-index.md`** ⭐ + `tools/Extract-LabImages.ps1` |
| Keyword → file router | `kb/00-INDEX.md` |
| Commands by task | `kb/12-command-reference.md` |
| GUI click-paths (118 `[LAB]`, 46 `[STD]`) | `kb/13-gui-paths.md` |
| Question-type → command map | `exam/enumeration-playbook.md` |
| **Encrypted-VM `-vp` unlock procedure** (needed when the passkey arrives) | `tools/README.md` |
| Driving Claude Code from a phone/another device | `exam/claude-code-remote-control.md` |
| Pre-mock/pre-exam checklist | `exam/MOCK-CHECKLIST.md` |
| **Worked mock paper + answers + marking** | `exam/mock-2026-08-12/` |
| Running log + all findings | `exam/session-notes.md` |
| Harness bugs found & fixed | `exam/harness-validation.md` |

**Agents** (`.claude/agents/`): `smw-answer-audit` (adversarial checker — every Section B answer,
before delivery) · `smw-theory` (sourced lookups) · `smw-examiner` (**Phase 2 only** — marks a
*delivered* answer, returns surgical amendments). All three carry a tool-call budget; keep it.
⚠ **Agent definitions load at session start.** A newly written agent is unavailable until Claude Code
restarts. **Restart before the exam**, then verify both agents are listed.

---
## 3. The exam VM — verified facts

| | |
|---|---|
| ZIP password | **`Password123`** (zip only; the `.vmx` is **not** VMware-encrypted) |
| **Use this VM** | `EST Prep\ExamVM-PRISTINE\w2022ms.vmx` |
| **Login** | **`estadmin` / `1qwer$#@!`** (we set this via the utilman reset) |
| Backup VM | `EST Prep\ExamVM\w2022ms.vmx` — untouched original, password unknown |
| Hostname | **`SWMEST`** — `SWM`, not `SMW`. Quote exactly. |
| Domain | **`smw.soc.com`** / NetBIOS `SMW` / `DC=smw,DC=soc,DC=com` |
| Role | **DomainRole 5 = Primary Domain Controller** |
| Functional levels | Domain **2016**, Forest **2016** |
| Roles | **AD DS · DNS · DHCP · AD CS** + IIS |
| CA | **`smw-SWMEST-CA`**, type **0 = Enterprise Root CA** |
| Users (3 only) | `estadmin`, `Guest`, `krbtgt` — **all in `CN=Users`** |
| OUs | `Domain Controllers`, **`EST`** (empty, no GPO linked, protected from deletion) |
| GPOs | **only the 2 defaults** |
| Guest IP | `192.168.137.10`, gateway `192.168.137.2` |
| Hardware (raised by us) | 8192 MB / 4 vCPU (was 2048/2) |

**Elevation:** the vmrun session is **already elevated** on this VM (`IsAdmin=True`), so `-AsSystem`
is not needed. Full report: `exam/evidence/w2022ms-20260805-213245.txt` (33 sections, 157 KB).

---
## 4. How to talk to the VM
```powershell
Import-Module "D:\DCDF Year 2\DCDF Y2 S1\SMW\EST Prep\tools\SmwVM.psm1" -Force
$vm = New-SmwVMSession -Vmx 'D:\DCDF Year 2\DCDF Y2 S1\SMW\EST Prep\ExamVM-PRISTINE\w2022ms.vmx' `
                       -User 'estadmin' -Password '1qwer$#@!'
Test-SmwGuest    -Session $vm                    # want ToolsOK/CredsOK True
Invoke-SmwCollect -Session $vm                   # full report -> exam/evidence/  (~60s)
Invoke-SmwGuestCommand -Session $vm -Command 'Get-ADUser -Filter *'    # ~10s round trip
Invoke-SmwEvidence -Session $vm -Label 'Q7' -Command '...'             # for "show evidence" questions
```
> **⭐ VM AUTONOMY — updated 2026-08-12. Claude starts and manages the VM headlessly.**
> ```powershell
> & 'C:\Program Files (x86)\VMware\VMware Workstation\vmrun.exe' -T ws start '<vmx>' nogui
> ```
> Ethan reversed the earlier "GUI only" rule. Start it `nogui` yourself, run the checks, and report.
> - **Before starting:** `vmrun list` must show the VM absent. A stale `w2022ms.vmx.lck` folder is
>   **not** a blocker — VMware clears its own stale locks (verified 2026-08-12, started cleanly with
>   one present). Only delete a `.lck` after confirming `vmrun list` = 0 **and** no `vmware-vmx`
>   process; otherwise leave it alone.
> - The old exclusive-lock failure happened when headless start and GUI use were **mixed**. Pick one.
>
> ### ⚖️ Decide whether the VM is actually needed — it usually is not
> Booting costs ~6 minutes and pulls attention off the paper. **Use the VM only when the answer
> depends on this machine's live state.**
>
> | Need the VM | Do NOT need the VM |
> |---|---|
> | A fact about **this** VM not already in `exam/evidence/` | Theory, definitions, comparisons → `kb/` |
> | *"Perform a task and show evidence"* → `Invoke-SmwEvidence` | GUI click-paths → `kb/13` |
> | Verifying an `[STD]` GUI path where exact wording is marked | What was configured in a **practical** → `kb/17` screenshots |
> | Confirming a suspected fault before reporting it | Anything already in the collected report or `kb/16` |
>
> **Answer from the existing collection first.** The full report
> (`exam/evidence/w2022ms-20260805-213245.txt`, 33 sections) already answers most VM questions.

---
## 5. ⚠ OPEN ISSUES — deal with these

### 5.1 Subnet mismatch — NOT YET FIXED
VM is `192.168.137.x`; host VMnet8 is **still `192.168.189.1`**. No network path.
- **Unaffected:** vmrun, AD DS, SYSVOL/NETLOGON, DNS zones, `gpupdate` — all verified working.
- **Affected:** the firewall profile reads **`Public`** instead of `Domain` (this is *our artifact*,
  **not a VM fault** — never report it as a misconfiguration); external DNS fails; web pages
  (`http://localhost/certsrv` timed out) may not serve.
- **Fix (host-side, ~2 min, needs admin — Ethan must do it):** VMware → Edit → Virtual Network
  Editor → Change Settings → **VMnet8** → Subnet IP `192.168.137.0`, mask `255.255.255.0` →
  NAT Settings → gateway `192.168.137.2` → Apply. **Never change the guest's IP** — it is gradeable,
  and the DHCP-in-AD authorization is bound to `192.168.137.10`.

### 5.2 Prompt caching
Cannot be triggered manually — it is automatic with a **1-hour TTL**. The practical equivalent:
**Ethan messages this session at ~T-60 before the exam** to keep context warm.

---
## 6. Hard-won lessons — do not relearn these

**Harness (all fixed in `tools/SmwVM.psm1`):**
1. `runProgramInGuest` returns the **guest's** exit code — non-zero ≠ vmrun failure. Don't throw.
2. **Never launch `powershell.exe` directly** via vmrun — wrap in `cmd.exe /c`.
3. Let **cmd do the redirect** (`> file 2>&1`), not `Out-File` (module may not resolve in-guest).
4. Module autoloading can be broken in-guest — every script gets an `Import-Module` preamble.
5. `-AsSystem` cannot bootstrap elevation through UAC; it now **short-circuits if already admin**.
6. `Test-SmwGuest` uses `checkToolsState` first to separate *Tools missing* from *bad credentials*.

**Judgement:**
7. **Verify before reporting a fault.** Two of my own "findings" were wrong: the DNS `::1` (it is the
   **IPv6** entry; IPv4 is correctly `192.168.137.10`) and the **Public** firewall profile (our subnet).
8. **The lecturer's suggested answers contain errors.** Source order: **lectures/practicals →
   Microsoft fact → suggested answers.** He wrote "stub zones are authoritative"; his own Lecture 2
   Slide 10 says **non-authoritative**. See `kb/14` for all conflicts + the presentation format.
9. **The KB was built from lectures + practicals + revision list.** Anything outside those three is a
   blind spot — a graded quiz exposed two (Starter GPOs, Software Installation) and the 2026-08-12 mock
   exposed five more (DC has no local SAM · machine-account password / broken trust · roaming profiles ·
   DCSync · local-SAM vs domain account policy). **All now filled — but assume more remain.**
10. **Don't guess credentials repeatedly** — a lockout policy could lock the exam account. Cap at ~5.
11. ⭐ **The lab TEXT is extracted into `kb/`; the lab SCREENSHOTS are not.** 298 images hold settings
    that exist nowhere else. A mock MCQ ("which authentication protocol do VPN clients use?") was
    answerable **only** from a screenshot, and the intuitive guess (EAP-MSCHAPv2 **+ PEAP**) was
    **wrong** — PEAP is not configured. For any *"what exactly was ticked in the practical"* question,
    grep `kb/17-lab-screenshot-index.md`, run `tools/Extract-LabImages.ps1`, and **Read the .png**.
12. ⭐ **Never state an exact value you have not sourced.** Classify every number, port, cmdlet
    parameter and GUI string as **[KB]** (cite the file), **[MS]** (established fact), or **[INFER]**.
    An unsourced numeric default or dialog string is the single most common way this system produces a
    confidently wrong answer. `netsh ipsec dynamic show sa` was invented this way — and it had even been
    written into `kb/15`, so **the KB itself is not immune.**
13. ⭐ **Read multi-part questions as one unit before answering any part.** An answer to (b) constrains
    (c). A drafted mock answer listed SSTP as working in (b) and explained why it fails in (c).
14. ⭐ **Length is a correctness property, not a style preference.** Answers are hand-copied. A 12-mark
    answer that runs two pages costs time that other questions need. Cut words, never mark-bearing
    content — tables and short bullets beat prose. **35–40 words per mark; count it.**
15. ⭐ **`CLAUDE.md` must stay under ~200 lines.** Past that the model starts dropping rules, so every
    addition weakens the rules already there. It hit 253 and was cut back by moving detail into the
    skill and agent files. `Test-Harness.ps1` reports the live count and warns past 200. **Add to
    `kb/` or a skill, not to `CLAUDE.md`.**
16. ⚠ **PowerShell scripts must be ASCII-only.** Windows PowerShell 5.1 reads `.ps1` as ANSI unless
    there is a BOM, so an em dash or curly quote written by the Write tool corrupts the parse with a
    misleading "Unexpected token" error. `Test-Harness.ps1` was broken this way on first run.
17. ⚠ **Agents fail more often than expected** — 2 of 5 in one session (API stall, watchdog timeout),
    and background agents die if the laptop sleeps. Cap tool calls in every agent prompt, prefer
    synchronous for the critical path, and relaunch once before falling back to an inline check.

---
## 7. Track record
- **25/25** on a graded 25-question AI-permitted quiz (2026-08-05).
- **Full mock paper answered and audited (2026-08-12)** — `exam/mock-2026-08-12/`. All 20 MCQs
  independently re-derived and confirmed. Section B audited adversarially; the pass caught a
  fabricated command, an inverted VPN conclusion, and three KB errata.
- **`Invoke-SmwEvidence` smoke-tested end to end (2026-08-12)** — previously the only exported
  function with no execution trace, and the one CLAUDE.md rule 1c depends on. Verified: runs the
  command in-guest, returns trimmed transcribable output, creates and appends
  `exam/evidence/evidence-log.md`. **The "show evidence" question type is now proven, not assumed.**
  (Test entry cleared afterwards so the log starts empty on exam day.)
- **Headless start verified (2026-08-12)** — `vmrun -T ws start <vmx> nogui` succeeded with a stale
  `.lck` folder present; VMware cleared it itself.
- Harness validated end-to-end on 3 machines (Win10 workgroup, Ethan's lab DC, the exam VM).
- Timings: guest command **~10 s** · full collection **~60 s** · cold boot **~6 min**.
