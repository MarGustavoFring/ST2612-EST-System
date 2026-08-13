# EST Runbook

**2h30m · one VM (expected: a single Domain Controller) · MCQ + short answer · internet available · installing tools permitted.**

The exam VM is **downloaded in advance but encrypted**; the passkey arrives **~10 minutes before the test**. Everything that can be done before the passkey arrives should already be done.

> 2h30m is generous relative to a 45-second collection run. **Thoroughness is affordable — sloppiness is not.** Collect once, completely, then answer from evidence.
>
> **Do not hardcode.** The VM may not match the lab baseline, or even the mock. `Collect-SMW.ps1` detects `DomainRole` and adapts; trust that over any assumption.

---
## ✅ VERIFIED exam VM facts (extracted 2026-08-04)

| | |
|---|---|
| **ZIP password** | **`Password123`** |
| **⭐ USE THIS VM** | **`EST Prep\ExamVM-PRISTINE\w2022ms.vmx`** — login **`estadmin` / `1qwer$#@!`**, already `Elevated=True` |
| Backup | `EST Prep\ExamVM\w2022ms.vmx` — untouched original, **password unknown, do not attach to it** |
| **Extraction time** | **155 s** (~2.5 min) |
| **VMware encryption** | **NONE** — the zip password was the only lock, no `-VmPassword` needed |
| **Display name** | **`SMWEST`** — ⚠ this is the **VMware display name only**. The **Windows hostname is `SWMEST`** (`SWM`, not `SMW`). **Never write `SMWEST` as the hostname in an answer.** |
| **Guest OS** | `windows2019srvnext-64` = **Windows Server 2022** |
| **Hardware** | **2 vCPU, 2048 MB RAM**, firmware **EFI**, NIC **NAT** |
| **Windows credentials** | see the boot log below — **record them here → ______________** |

> **RAM/CPU raised to 8192 MB / 4 vCPU** (was 2048/2). Backup of the original at
> `ExamVM\w2022ms.vmx.orig-backup`. Host has 31.4 GB / 22 logical CPUs, so this is comfortable.

## 🚨 SUBNET MISMATCH — the exam VM is NOT on your NAT network

| | |
|---|---|
| **Exam VM static IP** | **192.168.137.10** (built in the lecturer's environment) |
| **Your VMnet8 NAT subnet** | **192.168.189.0/24** (gateway `.2`, host `.1`) |

**They do not match, so there is NO network path between host and exam VM.** Confirmed: a scan of
ports 53/88/135/389/445/636/3268/3389/80/443 returned nothing, and anonymous LDAP failed — not
because the services are down, but because the packets never arrive.

**What still works:** `vmrun` guest operations, because they travel over the **VMware Tools backdoor
channel (VMCI)**, not the network. Enumeration and the collector are unaffected.

**What breaks:** anything network-dependent — pinging the VM from the host, browsing its IIS site,
`nslookup` against it from outside, and the VM's own internet/gateway access (its gateway
`192.168.137.2` does not exist here). Expect DNS forwarder lookups inside the VM to be slow or fail.

### ⚠ The "move it to VMnet2" idea does NOT work — corrected 2026-08-05
`netmap.conf` shows **VMnet8 is the only NAT network** (`network8.name = "NAT"`); VMnet1/2 are
host-only. A host-only network has **no NAT gateway**, so the VM's configured gateway
`192.168.137.2` would still not exist and the profile would stay **Public**. VMware Workstation
supports **only one NAT network**.

### ✅ The only real fix: re-subnet VMnet8 to `192.168.137.0/24`
Requires **administrator** (the Virtual Network Editor self-elevates). Claude's shell is not
elevated, so **Ethan must do this**:

> 1. VMware Workstation → **Edit → Virtual Network Editor**
> 2. Click **Change Settings** (accept the UAC prompt — the list becomes editable)
> 3. Select **VMnet8** (Type = **NAT**)
> 4. Set **Subnet IP** = `192.168.137.0`, **Subnet mask** = `255.255.255.0`
> 5. Click **NAT Settings…** and confirm **Gateway IP** now reads **`192.168.137.2`** — this is the
>    address the exam VM is statically configured to use. Correct it there if it differs.
> 6. **Apply → OK**, then reboot the exam VM (or `ipconfig /renew` — it is static, so a reboot is cleaner)

**Verify afterwards** — the profile should flip from Public to Domain:
```powershell
Invoke-SmwGuestCommand -Session $vm -Command 'Get-NetConnectionProfile | Select Name,NetworkCategory,IPv4Connectivity'
# want: NetworkCategory = DomainAuthenticated, IPv4Connectivity = Internet (or LocalNetwork)
```

**Trade-off:** this breaks Ethan's own practice VMs, which are on `192.168.189.x` (his lab DC is
static `192.168.189.77`). Acceptable — the real exam VM matters more, and it is **reversible in 30
seconds** by setting VMnet8's Subnet IP back to `192.168.189.0`.

**Never** change the guest's IP address to match the host — that edits configuration the exam may ask
about.

---
## Original pre-extraction notes (from the zip listing, 2026-08-02)

`SMW2627S1EST.zip` — 7.5 GB, **ZipCrypto** encrypted (so `unzip` *and* 7-Zip both work; no AES issue).

| | |
|---|---|
| VM name | **`w2022ms`** — same base image as the lab DC, i.e. **Windows Server 2022** |
| Contents | `w2022ms.vmx`, `w2022ms.vmdk` (**14.7 GB**), `.nvram`, `.vmxf`, `.vmsd`, logs, `caches/` |
| Layout | **Files sit at the ARCHIVE ROOT** — extract into a dedicated folder or they scatter |
| Space needed | ~16 GB to extract, + the 7.5 GB zip = **~24 GB**. (472 GB free — fine.) |
| Password | ZIP password only, given **in class**. Whether the `.vmx` is *additionally* VMware-encrypted is auto-checked on extract. |

## Step 1 — when the lecturer gives the zip password (in class)

```powershell
Import-Module "D:\DCDF Year 2\DCDF Y2 S1\SMW\EST Prep\tools\SmwVM.psm1" -Force
Initialize-SmwExamVM -Password '<password from lecturer>'
```
Extracts to `EST Prep\ExamVM\`, verifies the `.vmx`, reports whether VMware encryption is also in
play, and prints the exact next commands. A wrong password **fails in seconds**, not after 14 GB.

Then boot and verify — this is the whole point of the in-class dry run.
⚠ **Ethan starts the VM from the VMware GUI. Do NOT use `Start-SmwVM`** — starting it headless caused a
*"Failed to get exclusive lock"* when he then tried the GUI. Attach to the already-running VM:
```powershell
$vm = New-SmwVMSession -Vmx 'D:\...\EST Prep\ExamVM-PRISTINE\w2022ms.vmx' `
                       -User 'estadmin' -Password '1qwer$#@!'
Test-SmwGuest -Session $vm          # want ToolsOK=True, CredsOK=True
Invoke-SmwCollect -Session $vm      # check the header says Elevated=True (no -AsSystem needed)
```
**If the username is rejected**, `Test-SmwGuest` says so explicitly (it separates "Tools missing" from
"bad credentials"). ⚠ **On the current exam VM, `dcadmin`, `Administrator`, `locadmin` and two others
were already tried and REJECTED** (`exam/session-notes.md`) — do not burn the budget re-trying them.
**Cap credential guesses at ~5 total**: a lockout policy could lock the exam account.
For a *new* VM on the day, note the working username here → ______________________

## Step 2 — the night before the exam

1. **Leave the VM extracted.** Don't re-extract on the day.
2. **Check free disk and RAM.** Close everything else; the VM wants its full footprint plus swap.
3. **Pre-load this project** in Claude Code so `CLAUDE.md` and the knowledge base are in context.
4. **Warm the harness** — `Import-Module ... -Force` and `Get-SmwRunningVM` once.
5. **Boot the VM and log in, leave it sitting at the desktop.** See the note below on why.

---
## Should the VM be booted and logged in beforehand? — **Yes.**

Three concrete reasons, in order of importance:

1. **The one-click elevated fallback requires an interactive session.** If `vmrun` turns out
   unelevated on the exam VM, the fix is `Invoke-SmwCollectElevated`, which raises a **UAC prompt on
   the VM's screen**. No logged-in session → no prompt → that fallback is unavailable. This alone
   settles it.
2. **Saves ~6 minutes.** Cold boot to VMware Tools responding was measured at ~374 s.
3. **GUI answers are instant.** Exam questions may ask for a GUI path or evidence; having the
   desktop already up means opening a console takes seconds.

Being logged in is **not** a modification to the VM — it's the normal state of a machine in use, and
it changes no configuration the questions could ask about. `vmrun` itself works either way (the DC
test connected without anyone ever logging in interactively), so this is purely about speed and
keeping the elevated fallback available.

**Do:** boot it, log in, leave it at the desktop, and leave VMware Workstation open.
**Don't:** change any settings, install anything, or run `gpupdate` — the VM's state may be graded.

---
## T-10: passkey arrives

> **Power the VM on FIRST, before anything else.** A cold boot to VMware Tools responding was
> measured at **~6 minutes** on a test guest. That can eat most of the 10-minute window on its own.
> Start it, then import the module and read the paper while it boots.

```powershell
Import-Module "D:\DCDF Year 2\DCDF Y2 S1\SMW\EST Prep\tools\SmwVM.psm1" -Force

$vmx = '<path to exam .vmx>'
$vm  = New-SmwVMSession -Vmx $vmx `
        -User '<guest user>' -Password '<guest password>' `
        -VmPassword '<PASSKEY>'

Start-SmwVM       -Session $vm            # decrypts and powers on
Wait-SmwGuestReady -Session $vm            # blocks until VMware Tools answers
Test-SmwGuest     -Session $vm            # need CredsOK = True
```

- If the passkey is only for VMware's own unlock prompt and `Start-SmwVM` still fails, **unlock it in the VMware GUI once** — then `vmrun` will work against the running VM for the rest of the session.
- If `Wait-SmwGuestReady` times out → VMware Tools is not running → **fall back to Path B** immediately, don't debug.

**Then, immediately:**
```powershell
Invoke-SmwCollect -Session $vm               # ~25-45 s, lands in exam/evidence/
```
⚠ **Do NOT add `-AsSystem` if the session is already elevated** (it is on the current exam VM —
`Elevated=True`). It cannot bootstrap elevation through UAC and errors in ~5 s. Only if the collector
header reports `Elevated=False` do you need `Invoke-SmwCollectElevated` (then click **Yes** on the
VM's screen).

**If `-AsSystem` errors within ~5 seconds**, UAC in the guest is filtering the token and a SYSTEM
task cannot be created. Do not debug it — immediately do:
```powershell
Invoke-SmwCollect -Session $vm               # non-elevated; still gets most of what you need
```
…and if a question needs elevated data (`netsh ipsec`, computer-scope `gpresult /v`, SACLs), run
`Collect-SMW.ps1` **manually from an elevated PowerShell inside the VM** (Fallback B).

**Always check the report header for `Elevated=True/False`** so you know whether an empty IPsec or
policy section means "nothing configured" or "we couldn't see it".

While it runs, read the question paper.

If the collector reports the ActiveDirectory module is missing (only relevant if the VM turns out *not* to be a DC):
```powershell
Install-SmwRSAT -Session $vm      # permitted — but state it if asked what you changed
```

---
## Fallback ladder — switch fast, don't debug

| | Condition | Action |
|---|---|---|
| **A** | `Test-SmwGuest` → `CredsOK = True` | `Invoke-SmwCollect -Session $vm`. Full automation. (Add `-AsSystem` **only** if the header says `Elevated=False`; better, use `Invoke-SmwCollectElevated`.) |
| **B** | Tools missing, but you can get a file into the VM (shared folder / drag-drop) | Copy `tools\guest\Collect-SMW.ps1` in. Run in an **elevated** PowerShell inside the VM:<br>`powershell -ExecutionPolicy Bypass -File C:\Collect-SMW.ps1`<br>Copy `C:\SMW-ENUM.txt` back out. |
| **C** | No file transfer at all | Claude gives one batched command block at a time; you paste output back. Always `| Out-File C:\o.txt` for long output. |

**Do not spend more than 2 minutes on a failing path.** Drop down the ladder.

---
## During the exam

> **0. The answering pipeline is the `est-answer` skill — it fires automatically the moment Ethan
> pastes questions.** Section B one sub-part at a time in paper order, **MCQs last**, every Section B
> answer through **`smw-answer-audit`** before delivery (non-negotiable — one audit pass on the mock
> caught a fabricated command), **35–40 words per mark**, verbatim output only. Full protocol:
> `.claude/skills/est-answer/SKILL.md`.

1. **Log the access method and every VM fact** into `exam/session-notes.md` as you go.
2. **VM questions** → answer only from `exam/evidence/`. If the evidence isn't there, run one targeted command (see the *Question-type → command map* in `enumeration-playbook.md`).
3. **Theory questions** → `kb/00-INDEX.md` → the topic file. Or spawn the `smw-theory` agent to keep the main context clean.
4. **GUI-path questions** → `kb/13-gui-paths.md`. `[LAB]` paths are verbatim from the practicals — quote them. `[STD]` paths should be verified live if the exact wording is being marked.
4b. **"Do X and show evidence" questions** → `Invoke-SmwEvidence -Session $vm -Label '<Qn>' -Command '<cmd>'`. Answer with **three** parts: the command, the *shortest* output that proves it (you may be writing this by hand), and the equivalent GUI path.
5. **Batch every request to the VM.** Ten things at once, never one.
6. If answers are **handwritten**, ask for the short form — the answer sentence plus the key values, not the full essay.

---
## Guardrails

- **Read-only on the VM** unless explicitly told otherwise — the VM's state may itself be graded.
- **Never invent a VM fact.** No hostname, IP, group membership, GPO name or policy value goes into an answer unless it appeared in collected output. The lab baseline in `CLAUDE.md` is a *hint about where to look*, not a fact about the exam VM.
- **Never present a reconstructed GUI path as verified.** Say which it is.
- If something is genuinely unknown, say so and state what command would settle it.

---
## Post-mock review (do this straight after the mock EST)

Fill in the **Friction log** at the bottom of `exam/session-notes.md`: anything that cost more than ~30 seconds, and the fix. Then feed those back into this system before the real EST — new commands into `kb/12`, new GUI paths into `kb/13`, new question patterns into `exam/enumeration-playbook.md`, collector gaps into `tools/guest/Collect-SMW.ps1`.
