---
name: smw-vm-enum
description: Enumerate a VMware guest VM for the ST2612 Secure Microsoft Windows EST — drive vmrun to run commands inside the guest, collect a full AD/Windows configuration report, and answer questions from the evidence. Use whenever the task involves inspecting the exam VM, running a command inside a VM, finding out what is configured on a Windows/AD machine, or gathering evidence to answer a question about the provided virtual machine.
---

# SMW VM Enumeration

Get facts out of the exam VM fast and answer from evidence, never from memory.

## Step 1 — Establish how commands reach the guest

Try these in order and stop at the first that works. Record the winner in `exam/session-notes.md` so you don't re-test.

### Path A — vmrun automation (best; zero manual work)
```powershell
Import-Module "D:\DCDF Year 2\DCDF Y2 S1\SMW\EST Prep\tools\SmwVM.psm1" -Force
Get-SmwRunningVM                                   # what's powered on
$vm = New-SmwVMSession -Vmx '<path.vmx>' -User '<guest user>' -Password '<pw>'
Test-SmwGuest -Session $vm                         # confirms Tools + credentials
```
`Test-SmwGuest` returning `CredsOK = True` means full automation is available. Requires **VMware Tools running in the guest** and **valid guest credentials**.

If the VM is not running: `Start-SmwVM -Session $vm; Wait-SmwGuestReady -Session $vm`

### Path B — user runs one script, you read the output
Ask Ethan to run this in an **elevated PowerShell inside the VM**, with the folder shared to the host or the file copied out:
```
powershell -ExecutionPolicy Bypass -File C:\Collect-SMW.ps1
```
(`tools/guest/Collect-SMW.ps1` — get it into the VM via VMware shared folders, drag-and-drop, or a mapped drive.)

### Path C — paste-back loop
Give Ethan **one copy-pasteable block** at a time and have him paste the output back. Batch aggressively: never ask for one command when ten will do. Always append `| Out-File C:\o.txt` for long output and have him paste the file.

## Step 2 — Collect

**Automated:**
```powershell
Invoke-SmwCollect -Session $vm -AsSystem      # -Quick for speed, -Deep for file sweeps
```
Writes a timestamped report to `exam/evidence/` plus `gpresult` and `gporeport` HTML when applicable.

**Manual:** `Collect-SMW.ps1` writes `C:\SMW-ENUM.txt` (+ HTML siblings).

The collector auto-detects DC vs member server vs client from `Win32_ComputerSystem.DomainRole` and only runs relevant sections.

## Step 3 — Read the evidence, don't re-run

The report has `=== SECTION ===` banners. **Grep it rather than reading the whole file** — these reports run to thousands of lines:
```
Grep pattern="=== " path=exam/evidence/<report>.txt        # section map first
Grep pattern="Domain Admins" -A 10 path=<report>
```
Read only the sections a question needs.

## Step 4 — Targeted follow-ups

Consult `exam/enumeration-playbook.md` → the **"Question-type → command map"** table. Run one extra command per unanswered question:
```powershell
Invoke-SmwGuestCommand -Session $vm -Command 'Get-ADGroupMember "Domain Admins" | Select Name'
```

**If `Get-AD*` is unavailable** (member server / client without RSAT):
```powershell
Install-SmwRSAT -Session $vm      # permitted; reports before/after state. Tell Ethan you did it.
```
Fallbacks that need no module: `net user /domain`, `net group /domain`, `nltest`, `dsquery`,
`[System.DirectoryServices.ActiveDirectory.Domain]::GetCurrentDomain()`.

## Step 5 — "Perform a task and show evidence" questions

The exam may ask Ethan to *do* something and prove it — by **writing down the output** or **describing the GUI path**. Use:
```powershell
Invoke-SmwEvidence -Session $vm -Label 'Q7 domain admins' `
  -Command 'Get-ADGroupMember "Domain Admins" | Select-Object -Expand Name'
```
This returns trimmed, transcribable output and appends the command+output pair to
`exam/evidence/evidence-log.md`, so every answer is traceable.

Then give Ethan **all three** of:
1. **The command** he ran (or should say he ran)
2. **The output to write down** — the shortest form that still proves the answer. If the raw output is 40 lines, tell him which 3 lines matter. Answers may be **handwritten**.
3. **The equivalent GUI path** from `kb/13-gui-paths.md`, flagged `[LAB]` or `[STD]`.

Prefer commands whose output is short and self-evidently the answer:
`Select-Object -ExpandProperty Name`, `Measure-Object | Select Count`, `Format-List` on one object.

## Rules

- **Answer from collected output.** Quote the exact line as evidence. If the evidence is absent, say so and go get it — never infer a hostname, IP, group membership, or policy value.
- **Elevation matters.** `netsh ipsec`, computer-scope `gpresult /v`, SACLs and some registry keys silently return empty without admin. Use `-AsSystem` or confirm the guest account is an administrator.
- **`Get-AD*` needs the ActiveDirectory module.** On a client/member server: `Install-WindowsFeature RSAT-AD-PowerShell` (Server) or `Add-WindowsCapability -Online -Name Rsat.ActiveDirectory.DS-LDS.Tools~~~~0.0.1.0` (Win10/11). Fallbacks that always work: `net user /domain`, `net group /domain`, `nltest`, `dsquery`, and `[System.DirectoryServices.ActiveDirectory.Domain]::GetCurrentDomain()`.
- **Read-only by default.** Do not change VM configuration unless Ethan explicitly asks — the exam may be graded on the VM's state.
- **Log every finding** to `exam/session-notes.md` as you go, so a context reset loses nothing.

## Theory questions
Not a VM question? Use the `smw-theory` agent or grep `kb/` directly via `kb/00-INDEX.md`.
