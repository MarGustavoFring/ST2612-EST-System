# Harness Validation — live test log

**Date:** 2026-07-31
**Test guest:** Windows 10 Enterprise, build 10240 (PowerShell 5.0), standalone workgroup,
`DESKTOP-A6FC7NP`, unencrypted VMX. Deliberately an *old, awkward* guest — a good stress case.
**Result:** automation path **works end to end**, after four real bugs were found and fixed.

---
## Verified working
| Capability | Status | Timing |
|---|---|---|
| `vmrun` discovery | ✅ | instant |
| VM power-on | ✅ | — |
| VMware Tools handshake (cold boot) | ✅ | **~374 s (6.2 min)** |
| Guest credential auth (`Test-SmwGuest`) | ✅ ToolsOK/CredsOK True | ~5 s |
| `copyFileFromHostToGuest` | ✅ | ~2 s |
| `copyFileFromGuestToHost` | ✅ | ~2 s |
| Run arbitrary PowerShell in guest, get output back | ✅ | **~11 s** round trip |
| Full `Invoke-SmwCollect -Quick` | ✅ 39 KB report, all sections | **~24 s** (16 s in guest) |
| Correct role auto-detection | ✅ `DomainRole 0 = Standalone Workstation` | — |
| `-AsSystem` elevation | ❌ **not possible on this guest** — fails fast in 5 s | — |

---
## Bugs found and fixed

### 1. Non-zero guest exit treated as a vmrun failure
`runProgramInGuest` propagates the **guest program's** exit code. A PowerShell script that emits any
error record exits 1, so the harness threw and **discarded output that had been written correctly**.
**Fix:** `-AllowNonZero` switch on `Invoke-Vmrun`, used for all `runProgramInGuest` calls.

### 2. `vmrun` cannot launch `powershell.exe` directly
Handing `powershell.exe` to `runProgramInGuest` failed with *"Guest program exited with non-zero exit
code: 1"* and **nothing executed**, while `cmd.exe` worked perfectly — and PowerShell invoked *from*
cmd behaved normally.
**Fix:** always launch as `cmd.exe /c powershell.exe ...`.

### 3. `Out-File` unavailable in the guest session
Redirecting output with `| Out-File` inside the guest threw `CommandNotFoundException`.
**Fix:** let **cmd** perform the redirect (`> file 2>&1`) — a shell primitive that cannot fail this
way. The collector's final write also switched from `Out-File` to `[IO.File]::WriteAllText`.

### 4. Module autoloading broken in the vmrun session
`Get-CimInstance` (CimCmdlets) and `Out-File`/`Select-Object` (Utility) all threw
`CommandNotFoundException`, despite `$env:PSModulePath` being correct, FullLanguage mode, and the
modules present on disk. Core cmdlets resolved; everything else did not.
**Fix:** every guest script now gets a preamble setting `$PSModuleAutoLoadingPreference = 'All'` and
explicitly importing Management, Utility, Security and CimCmdlets. Same preamble added to
`Collect-SMW.ps1` itself.

### 5. (robustness) `Get-LocalUser` absent on pre-1607 Windows
Not a harness bug — `Microsoft.PowerShell.LocalAccounts` only exists from Windows 10 1607 / Server
2016. **Fix:** collector falls back to `Win32_UserAccount` / `Win32_Group` / `net localgroup`.

### 6. `-AsSystem` hung for 400 s+ instead of failing
Creating a `/RU SYSTEM` scheduled task **itself requires an elevated token**, so it cannot bootstrap
elevation through UAC — chicken-and-egg. The old code polled for an output file that would never
appear.
**Fix:** verify the task exists immediately after creation; if not, **throw in ~5 s** with the three
concrete alternatives.

---
## Standing limitations (know these before the exam)

1. **Elevation is not guaranteed.** `vmrun` runs non-elevated. `-AsSystem` only works if UAC is
   **disabled in the guest** (plausible on a lab image — test it on the exam VM). Otherwise run
   `Collect-SMW.ps1` manually from an elevated PowerShell inside the VM.
   Affected data: `netsh ipsec`, computer-scope `gpresult /v`, SACLs, some registry keys.
   **The report header always states `Elevated=True/False`.**
2. **Cold boot ≈ 6 minutes.** Power the VM on the moment the passkey arrives.
3. **The encrypted-VM (`-vp`) path is implemented but untested** — no encrypted VM was available.
   Test it the moment the real exam VM is in hand.
4. The test guest was a **standalone workstation**, so the AD/DNS/DHCP/GPO branches of the collector
   were correctly *skipped*, not exercised. They should be validated against a DC — ideally at the
   mock EST.

---
---
# TEST 2 — Windows Server 2022 Domain Controller (2026-07-31)

**Guest:** `w2022ms.vmx` → `WIN2K22STD`, Windows Server 2022 Standard Evaluation, PowerShell 5.1.20348.
**Domain:** `smw.org` (NetBIOS `SMW`) — **note: NOT `smw.soc.com`**, which vindicates the
never-hardcode rule. DomainRole correctly detected as **5 = Primary Domain Controller**.
**Credentials:** `dcadmin` / `1qwer$#@!` (**not** `dcadmin1`).
**Result:** ✅ **complete success — all 31 sections, including every DC branch.**

| Metric | Value |
|---|---|
| Total round trip (stage → run → retrieve) | **57 s** (43 s inside the guest) |
| Report size | **151 KB**, 31 sections |
| Companion HTML | `gpresult.html` 474 KB + `gporeport.html` 292 KB, both retrieved |
| **`Elevated=True`** | ✅ **yes — via plain vmrun, no `-AsSystem` needed** |

## The important discovery: elevation is NOT a problem on a DC
On the Windows 10 workgroup guest, vmrun got a UAC-filtered token and elevated data was
unavailable. On this **Server 2022 DC authenticating as a domain admin, the vmrun session was
already fully elevated.** Proof from the report:
- `netsh ipsec static show gpoassignedpolicy` → real output (*"No currently assigned Policy"* —
  correct; Practical 5 ends by un-assigning it)
- `gpresult /r /v` → **COMPUTER SETTINGS** section present with applied GPOs
- Both require elevation and both worked.

**Implication for the exam:** the exam VM is expected to be a single DC, so **full zero-click
automation will most likely work**. Keep `Invoke-SmwCollectElevated` (one UAC click) as the
fallback, and always confirm via the `Elevated=` line in the report header.

## DC branches verified against real data
| Section | Sample of what came back |
|---|---|
| **AD Domain / Forest** | `DomainMode=Windows2016Domain`, `ForestMode=Windows2012Forest`, DomainSID, all **5 FSMO roles** on `win2k22std.smw.org` |
| **AD OUs** | `Domain Controllers`, **`salesOU`** (the Practical 1 OU) with creation timestamps |
| **AD Users** | **USER COUNT: 6** — `dcadmin` (display name still `locadmin`), `Guest`, `krbtgt`, `Mgr1`, `Staff1`, `User1`, with AdminCount, PasswordLastSet, enabled state |
| **AD Privileged Groups** | Domain/Enterprise/Schema Admins, Administrators (nested groups shown), Group Policy Creator Owners — all resolved |
| **Password & Lockout Policy** | Complexity=True, MinLength=7, MaxAge=42d, History=24, **LockoutThreshold=0 (Never)** |
| **Group Policy** | Both default GPOs + **per-container link table** with `order=`, `enforced=`, `enabled=`, `InheritanceBlocked=` for domain root, Domain Controllers OU and salesOU |
| **DNS** | 3 AD-integrated zones (`smw.org`, `_msdcs.smw.org`, `TrustAnchors`), `DynamicUpdate=Secure`, SRV/CNAME/A records incl. the `_ldap._tcp.dc` locator records |
| **DHCP** | Scope `192.168.189.0/24`, range `.200–.220`, 8-day lease, **Active** |

Every section the exam is likely to ask about returned correct, complete, quotable data.

---
## Still to validate
- [ ] `-vp` encrypted-VM start (needs the real exam VM — the only genuinely untested path)
- [x] ~~DC branch~~ — **validated 2026-07-31, fully working**
- [ ] `Install-SmwRSAT` on a guest lacking the AD module (low risk; DC has it natively)
- [ ] `Invoke-SmwEvidence` end-to-end
- [ ] `Invoke-SmwCollectElevated` one-click UAC flow (only needed if a guest turns out unelevated)
