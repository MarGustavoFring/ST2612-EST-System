# Mock EST — checklist and what to watch for

The mock is a **test of this system**, not just of you. Treat every stumble as a bug to fix before
the real EST. Log everything in the **Friction log** at the bottom of `session-notes.md`.

---
## Before the mock

- [ ] Zip extracted via `Initialize-SmwExamVM` (do this in the class where the password is given)
- [ ] VM boots, `Test-SmwGuest` shows **ToolsOK=True, CredsOK=True**
- [ ] Working guest username recorded → ______________
- [ ] `Invoke-SmwCollect` runs clean; header shows **`Elevated=True`**
      → if `False`, test `Invoke-SmwCollectElevated` (the one-click UAC route) **now**, not on the day
- [ ] VM booted, logged in, sitting at the desktop; VMware Workstation open
- [ ] Claude Code open in `EST Prep` so `CLAUDE.md` is loaded
- [ ] `Import-Module ...\tools\SmwVM.psm1 -Force` already run once

## First 3 minutes of the mock

```powershell
$vm = New-SmwVMSession -Vmx '<exam vmx>' -User '<user>' -Password '<pw>'
Test-SmwGuest -Session $vm
Invoke-SmwCollect -Session $vm
```
Then **read the whole question paper while it runs.** Don't answer anything yet.

## Answering

| Question type | Route |
|---|---|
| About the VM | Grep the report in `exam/evidence/`. Quote the line. |
| Theory / MCQ | `kb/00-INDEX.md` → topic file. Or the `smw-theory` agent. |
| GUI path | `kb/13-gui-paths.md`. `[LAB]` = quote verbatim; `[STD]` = verify live if wording is marked. |
| "Do X, show evidence" | `Invoke-SmwEvidence -Session $vm -Label 'Qn' -Command '...'` → gives command + output + logs it. |
| Something not collected | One targeted `Invoke-SmwGuestCommand`. Check the question→command map in `enumeration-playbook.md` first. |

**Batch requests.** Ten things in one command, never one at a time.

---
## Things most likely to go wrong (and the fix)

| Symptom | Cause | Fix |
|---|---|---|
| `CredsOK=False`, `ToolsOK=True` | Wrong username | ⚠ **On the current exam VM use `estadmin` / `1qwer$#@!` — `dcadmin`, `Administrator`, `locadmin` and two others were already tried and REJECTED** (`exam/session-notes.md`). For a *new* VM, try `DOMAIN\user` / `user@fqdn` forms. **Cap total guesses at ~5** — a lockout policy could lock the exam account. |
| `ToolsOK=False` | VMware Tools not running | Fall back to the manual collector (Fallback B). Don't debug. |
| `Elevated=False` in the report | UAC filtering the token | `Invoke-SmwCollectElevated` → click **Yes** on the VM's screen |
| `-AsSystem` errors in ~5 s | Same cause | Expected. Use `Invoke-SmwCollectElevated` instead. |
| `Get-AD*` not recognised | Not a DC / no RSAT | `Install-SmwRSAT -Session $vm`, or use `net user /domain` etc. |
| Report section empty | Might be genuinely empty, or blocked by elevation | **Check the `Elevated=` header before concluding "nothing configured".** |
| Everything is slow | Cold boot | Should already be booted — see the pre-mock checklist |

## Hard rules

1. **Never state a VM fact that isn't in collected output.** The lab baseline (`smw.soc.com`, etc.)
   is a hint about where to look. Ethan's own DC turned out to be **`smw.org`** — the documented
   values were wrong.
2. **Read-only on the VM.** No `gpupdate`, no config changes, no installs beyond RSAT if needed.
3. **Say which GUI paths are verified** vs reconstructed.
4. **If unsure, say so** and name the command that would settle it.

---
## Straight after the mock — do this while it's fresh

Fill in the Friction log in `session-notes.md`: anything that cost >30 s, and the fix. Then:

| Finding | Goes into |
|---|---|
| A command we needed but didn't have | `kb/12-command-reference.md` |
| A GUI path we had to look up or guess | `kb/13-gui-paths.md` (tag it `[LAB]` once verified) |
| A question type we weren't ready for | `exam/enumeration-playbook.md` question→command map |
| Something the collector missed | `tools/guest/Collect-SMW.ps1` |
| A theory gap | the relevant `kb/` file |
| A harness bug | `tools/SmwVM.psm1` + `exam/harness-validation.md` |

Also record: **how many questions**, **how long the practical part took**, and **whether answers were
typed or handwritten** — all three change how the real EST should be run.
