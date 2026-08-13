# Tools — driving the exam VM

## What's here
| File | Purpose |
|---|---|
| `SmwVM.psm1` | Host-side PowerShell module wrapping `vmrun.exe` — run commands inside a guest, copy files both ways, collect a full report |
| `guest/Collect-SMW.ps1` | One-shot enumeration collector, run **inside** the VM |

`vmrun.exe` is at `C:\Program Files (x86)\VMware\VMware Workstation\vmrun.exe` on this machine — confirmed present and working.

---

## Fastest path (fully automated)

```powershell
Import-Module "D:\DCDF Year 2\DCDF Y2 S1\SMW\EST Prep\tools\SmwVM.psm1" -Force

Get-SmwRunningVM                    # what's powered on right now
Find-SmwVM -Root 'D:\' -Filter '*.vmx'   # locate the exam VM if you don't know the path

$vm = New-SmwVMSession -Vmx 'D:\path\to\exam.vmx' -User 'locadmin' -Password '1qwer$#@!'
Test-SmwGuest -Session $vm          # MUST show CredsOK = True

Invoke-SmwCollect -Session $vm -AsSystem
```

### Encrypted VMs (this is how the EST VM is distributed)
The exam VM ships **locked**, with the passkey handed out ~10 minutes before the test. An encrypted
`.vmx` will not start under `vmrun` unless the **VM encryption password** is supplied via the global
**`-vp`** flag — which is entirely separate from the guest OS credentials (`-gu`/`-gp`).

```powershell
Test-SmwVMEncrypted -Vmx 'D:\path\to\exam.vmx'     # Encrypted : True ?

$vm = New-SmwVMSession -Vmx 'D:\path\to\exam.vmx' `
        -User 'locadmin' -Password '1qwer$#@!' `
        -VmPassword '<the passkey>'                # <-- maps to vmrun -vp

Start-SmwVM -Session $vm
Wait-SmwGuestReady -Session $vm
```
Every helper in the module pulls `-vp` from the session automatically via `Get-SmwBaseArgs`, so you
only supply it once. If `vmrun` still refuses, unlock the VM **once in the VMware GUI** — `vmrun` will
then work against the running VM for the remainder of the session.
The report lands in `../exam/evidence/<vmname>-<timestamp>.txt`, with `-gpresult.html` and `-gporeport.html` siblings where applicable.

Ad-hoc commands:
```powershell
Invoke-SmwGuestCommand -Session $vm -Command 'Get-ADUser -Filter * | Select Name,Enabled'
Invoke-SmwGuestCommand -Session $vm -Command 'netsh ipsec static show gpoassignedpolicy' -AsSystem
Copy-SmwFromGuest -Session $vm -GuestPath 'C:\some\file.txt' -HostPath 'D:\out.txt'
```

### What automation requires
1. **VMware Tools installed and running in the guest.** Without it `vmrun` cannot touch the guest at all. Check: `Test-SmwGuest` → if `ToolsOK` is False, Tools is missing/stopped.
2. **Valid guest credentials.** A local or domain account in the guest, ideally a member of **Administrators**.
3. The VM **powered on** (`Start-SmwVM -Session $vm; Wait-SmwGuestReady -Session $vm`).

### Elevation — read this, it is the main limitation

`vmrun runProgramInGuest` launches **non-elevated**. UAC then blocks `netsh ipsec`, computer-scope
`gpresult /v`, SACL reads and some registry keys.

`-AsSystem` attempts to escape this by registering a one-shot `/RU SYSTEM` scheduled task — **but
creating such a task itself requires an already-elevated token.** It is chicken-and-egg, and it was
verified to fail on a standard Windows 10 guest. `-AsSystem` now **fails fast in ~5 seconds** with
guidance rather than hanging.

**What actually works, in order of preference:**
1. **UAC disabled in the guest** (common on lab/exam images) → the vmrun process is already
   elevated, `-AsSystem` succeeds, and full automation works. **Test this first on the exam VM** —
   run `Invoke-SmwCollect -Session $vm` and check the report header for `Elevated=True`.
2. **Run the collector manually from an elevated PowerShell inside the VM** (Fallback B below).
   This is guaranteed elevated and only costs one copy-in and one copy-out.
3. **Accept non-elevated collection** for everything that does not need admin — identity, network,
   roles, local accounts, shares, firewall, AD/DNS/DHCP/GPO queries all work fine unelevated.

The report header always states `Elevated=True/False`, and prints a warning banner when it is
False, so you are never misled about whether a section is trustworthy.

---

## Fallback B — user runs the collector manually
*(Lettering matches `exam/RUNBOOK.md` and the `smw-vm-enum` skill: **A** = vmrun automation,
**B** = manual collector, **C** = paste-back. This file previously called these A and B — fixed.)*
Get `guest/Collect-SMW.ps1` into the VM (VMware shared folder, drag-and-drop, or mapped drive), then in an **elevated** PowerShell inside the VM:
```
powershell -ExecutionPolicy Bypass -File C:\Collect-SMW.ps1
```
Produces `C:\SMW-ENUM.txt` plus `C:\SMW-ENUM-gpresult.html` (and `-gporeport.html` on a DC). Copy those out to the host.

Switches: `-Quick` (baseline only, ~30 s) · `-Deep` (adds exhaustive file sweeps and a `secedit` export) · `-OutFile <path>`.

## Fallback C — paste-back
Give Ethan one batched block at a time; append `| Out-File C:\o.txt` for long output and have him paste the file contents back.

---

## Measured timings
**On the host (Windows 11, as a proxy for a busy machine):**
| Mode | Time | Output |
|---|---|---|
| `-Quick` | ~28 s | ~625 lines |
| default (full) | ~43 s | ~930 lines |
| `-Deep` | +1–3 min | adds recursive file sweep + `secedit` export |

**Verified end-to-end through vmrun against a live Windows 10 guest (2026-07-31):**
| Operation | Time |
|---|---|
| Single `Invoke-SmwGuestCommand` round trip | **~11 s** |
| Full `Invoke-SmwCollect -Quick` (stage → run → retrieve) | **~24 s** (16 s inside the guest) |
| `-AsSystem` failure detection | ~5 s |
| **Cold boot to VMware Tools responding** | **~6 minutes** ← plan for this |

That boot time is the one to respect: it can consume most of the 10-minute pre-exam window on its
own. Power the VM on the instant the passkey arrives, before doing anything else.

> Performance note: two things dominate runtime if written naively — joining every firewall rule to `Get-NetFirewallPortFilter` individually (fixed by indexing the port-filter table once), and unbounded `-Recurse` scans of `C:\Users` (fixed by depth-limiting, with `-Deep` for the exhaustive version). Together those took the full run from **386 s to 43 s**. Don't reintroduce them.

---

## Safety
- The collector is **read-only**. It runs only `Get-*`/`show`/`export` operations and writes to `C:\Windows\Temp`.
- `Invoke-SmwGuestCommand` deletes its temporary script and output files from the guest afterwards.
- Do **not** change VM configuration during the exam unless explicitly asked — the VM's state may be graded.
