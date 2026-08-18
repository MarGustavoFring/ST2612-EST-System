# Session Notes — running log

> Fill this in live during the mock and the real EST. It survives context resets.

---
# PRE-EXAM STATE (as of 2026-08-04) — read this first after any reset

## Exam VM — established facts
| Fact | Value |
|---|---|
| ZIP password | **`Password123`** ✅ |
| **⭐ USE THIS VM** | **`…\ExamVM-PRISTINE\w2022ms.vmx`** — login **`estadmin` / `1qwer$#@!`**, `Elevated=True` *(superseded the line below on 2026-08-05)* |
| ~~Primary VM~~ | ~~`…\ExamVM\w2022ms.vmx`~~ — **password unknown, do not attach to it.** Held in reserve as the untouched original |
| VMware encryption | **None** — zip password was the only lock |
| Display name / OS | **`SMWEST`** / Windows Server 2022 (`windows2019srvnext-64`) |
| Hardware (raised) | **8192 MB / 4 vCPU** (was 2048/2); original vmx at `w2022ms.vmx.orig-backup` |
| **Guest IP** | **192.168.137.10** |
| VMware Tools | **running** ✅ |
| **Windows credentials** | ✅ **`estadmin` / `1qwer$#@!`** on `ExamVM-PRISTINE` (set via the utilman reset). *Was UNKNOWN — resolved 2026-08-05.* |

## ✅ ACCOUNTS ON THE EXAM VM (discovered 2026-08-04 via SYSTEM prompt, `net user`)
```
estadmin        Guest        krbtgt
```
- **`estadmin`** = the administrator account (the default admin was renamed, per Practical 1).
- **`krbtgt` present ⇒ this VM IS A DOMAIN CONTROLLER.** These are *domain* accounts, not local ones.
  `net user` on a DC therefore operates against AD, so it can still reset the password.

| VM | Status |
|---|---|
| ⭐ **`ExamVM-PRISTINE`** | **USE THIS ONE.** `estadmin` / **`1qwer$#@!`** — access confirmed, `Elevated=True`, Utilman restored + verified (signature Valid), `.bak` deleted, fully enumerated. |
| `ExamVM` | **Untouched original.** Keep in reserve in case the real password is issued at exam time. `estadmin`/`Password123` and `/password123` both **rejected** (Ethan confirmed manually). |

> Both copies came from the same zip and are byte-identical originals, so resetting the primary would
> cause the same side effects for no benefit. Standardise on PRISTINE.

---
# ⭐ EXAM VM — ENUMERATED FACTS (2026-08-05, `exam/evidence/w2022ms-20260805-213245.txt`)

| Fact | Value |
|---|---|
| **Hostname** | **`SWMEST`** — note `SWM`, not `SMW`. Quote it **exactly**. |
| **Domain / NetBIOS** | **`smw.soc.com`** / `SMW` · DN `DC=smw,DC=soc,DC=com` |
| **DomainRole** | **5 = Primary Domain Controller** |
| **Functional levels** | Domain **Windows2016Domain** · Forest **Windows2016Forest** |
| **Roles installed** | **AD DS · DNS · DHCP · AD CS** (+ RSAT AD/ADCS/DHCP/DNS tools, Centralized SSL Cert Support) |
| **CA** | **`smw-SWMEST-CA`** · CA type **0 = Enterprise Root CA** · cert Valid |
| **IIS** | Default Web Site, **Started**, binding `http *:80:`, path `%SystemDrive%\inetpub\wwwroot` |
| **OUs** | `Domain Controllers`, **`EST`** |
| **Users (3 only)** | `estadmin` (admin, AdminCount=1), `Guest` (disabled), `krbtgt` (disabled) |
| **GPOs** | **Only the 2 defaults.** Default Domain Policy → domain root; Default Domain Controllers Policy → DC OU |
| **DNS zones** | `smw.soc.com` + `_msdcs.smw.soc.com` — both **AD-integrated**, `DynamicUpdate = Secure` |
| **IP** | `192.168.137.10` / GW `192.168.137.2` |

## 🔎 ANOMALIES — verified live 2026-08-05. Full playbook in **`kb/16-exam-vm-anomalies.md`**.

**1. DHCP installed, running and AUTHORISED in AD — but ZERO scopes and zero server options.**
   It will never lease an address. `Get-DhcpServerv4Scope` returns nothing;
   `Get-DhcpServerInDC` → `192.168.137.10 swmest.smw.soc.com`.

**2. The `EST` OU is EMPTY, has NO GPO linked, and is the ONLY OU with
   `ProtectedFromAccidentalDeletion = True`** (Domain Controllers is False). The revision list
   explicitly names *"Protecting Organisational Unit (OU)"* — expect a question on it.

**~~3. DNS client points at `::1`~~ — ❌ THIS WAS MY ERROR. The DNS config is CORRECT.**
   `Get-DnsClientServerAddress` shows Ethernet0 **IPv4 (family 2) = `192.168.137.10`** — the DC
   pointing at itself, exactly right. The `::1` is only the **IPv6 (family 23)** entry, which is
   normal Microsoft default on a DC. **Do not "fix" it.**
   *Lesson: always confirm with `-AddressFamily IPv4` before calling DNS misconfigured.*

### ❌ Rejected (wrong USERNAME, not necessarily wrong password — do not re-try)
`Administrator`, `dcadmin`, `locadmin` × `Password123`, `1qwer$#@!`
> All five failed because the account is **`estadmin`**. Stopped at five to protect against a CIS
> lockout policy (Practical 3-8 teaches applying one).
> **Primary VM working password, once known → ______________________**

## 🚨 Subnet mismatch (unresolved)
Exam VM is **192.168.137.10**; host VMnet8 NAT is **192.168.189.0/24**. **No network path.**
`vmrun` still works (Tools backdoor/VMCI, not the network) so enumeration is fine, but ping/IIS/
nslookup-from-host and the VM's own internet access all fail.
**Fix before the exam — never change the guest's IP.**
⚠ **The "move the exam VM to VMnet2" plan was WRONG and is withdrawn** — VMware Workstation supports
**only one NAT network**, so VMnet2 cannot provide NAT (corrected in `exam/RUNBOOK.md`). The only
working fix is to **re-subnet VMnet8 itself** to `192.168.137.0/24` via Virtual Network Editor
(~2 min, needs admin, Ethan must do it). That does break his practice DC at `192.168.189.77` — an
accepted trade, since the exam VM is what matters on the day.

## Open decisions awaiting Ethan
- [ ] **Fix the subnet** — re-subnet **VMnet8** to `192.168.137.0/24`, gateway `192.168.137.2`.
      *Not urgent:* vmrun, AD DS, SYSVOL, DNS zones and `gpupdate` all work without it. Only
      host↔guest networking (ping, IIS, external DNS) is affected.
- [x] ~~Ask lecturer whether the Windows login password is issued at exam time~~ — moot; resolved by
      the utilman reset.
- [x] ~~utilman.exe swap on `ExamVM-PRISTINE`~~ — **done 2026-08-05**, gave `estadmin` / `1qwer$#@!`.

---

## Access method that worked
- [ ] Path A — `vmrun` automation (`Test-SmwGuest` → CredsOK True)
- [ ] Path B — Ethan runs `Collect-SMW.ps1` manually
- [ ] Path C — paste-back loop

VMX path:
Guest username / password:
Elevation working (`-AsSystem`)? :

## VM facts established
| Fact | Value | Evidence (file + line) |
|---|---|---|
| Hostname | | |
| DomainRole | | |
| Domain / forest | | |
| Functional level | | |
| IP / mask / GW / DNS | | |
| Roles installed | | |
| OUs | | |
| Users | | |
| Groups | | |
| Domain Admins | | |
| Password policy | | |
| GPOs + links | | |
| DNS zones | | |
| DHCP scope | | |
| Shares | | |
| Other | | |

## Questions answered
| # | Question | Answer given | Confidence | Source |
|---|---|---|---|---|

## Open / unresolved

## Graded quiz — 2026-08-05 (25 MCQ, AI-permitted) → ✅ **25/25 FULL MARKS**
First real validation of the system. 23/25 answered directly from the KB. **Two genuine gaps found and since filled** in `kb/05`:
- **Starter GPOs** — was absent entirely (only a passing mention in `kb/13`)
- **Software Installation by GPO** — was absent entirely (zero mentions anywhere)

Both now documented with deployment methods, paths and answer shapes. `kb/00-INDEX.md` gained a
**Group Policy scoping trap** line: Security Filtering (group) vs WMI Filtering (OS) vs Starter GPOs
(template) vs Software Installation (app deploy) vs Enforced vs Block Inheritance.

**Lesson:** the KB was built from lectures + practicals + the revision list. Anything examinable that
sits *outside* those three sources is a blind spot. If more quiz questions appear, check the answer
exists in `kb/` and fill it if not.

## Friction log — what slowed us down
> Anything that cost more than ~30 seconds. Feed these back into the system after the mock.

### Mock EST — 2026-08-12 (full paper: 20 MCQ + 3 structured questions)

| Issue | Cost | Fix applied |
|---|---|---|
| **Read four large `kb/` files end-to-end on the main thread before producing any answer.** The `smw-theory` agent existed to do exactly this off-thread and was not used. | ~10 min before the first answer | Agents are now the **default** (`CLAUDE.md`), and the `est-answer` skill mandates fanning out drafting agents on arrival. |
| **`CLAUDE.md` said "do not read `_source`"** — true for the text, but the practical **screenshots** hold settings that exist nowhere in `kb/`. MCQ 20 was unanswerable from the KB and the intuitive guess (EAP-MSCHAPv2 **+ PEAP**) was **wrong**. | Nearly cost 2 marks | Built `tools/Extract-LabImages.ps1` + **`kb/17-lab-screenshot-index.md`** (298 captioned images). Rule amended. |
| **Answers were delivered in batches**, not one at a time — unusable while hand-writing. | Rework | `est-answer` skill: one sub-part per delivery, MCQs last, answer text only. |
| **Answers were far too long** — Q2(b) hit 62 words/mark on a question saying "briefly". Section B totalled ~2,500 words ≈ 2 h of writing in a 2.5 h paper. | Would not have finished the paper | **35–40 words/mark** standard in `CLAUDE.md`; audit agent counts and enforces it. |
| **A fabricated command reached a draft answer** — `netsh ipsec dynamic show sa` does not exist (real: `show mmsas` / `show qmsas`). It had been copied from **`kb/15`**, so the KB itself was wrong. | Would have been written onto the script | Fixed in `kb/09` + `kb/15`. `[KB]/[MS]/[INFER]` provenance discipline added to both agents. |
| **Same-day KB additions were cited as independent evidence** — circular. | Weakened two answers' evidence base | Anti-circular-citation rule added to `smw-answer-audit`; primary sources (`_source/` practicals) now preferred. |
| **New agent definitions are not available until Claude Code restarts** — `smw-answer-audit` had to run via `general-purpose` with the checklist pasted inline. | ~1 long prompt per audit | Documented in `CLAUDE.md` + `HANDOVER.md`: **create agents the day before, never during the exam.** |
| **Paper's practical numbering ≠ the lab documents'** (it called the IPsec lab "Practical 4"; it is 5 Part 1). | Momentary doubt | Content→number mapping table in `CLAUDE.md`. |
| **`exam/RUNBOOK.md` was stale in 5 places** — wrong VM path, wrong username, told us to retry known-rejected credentials against a lockout cap, `Start-SmwVM`, `-AsSystem`. | Would have failed on exam morning | Rewritten. |
| **`kb/03` and `kb/05` stated the two lecturer-conflict facts flatly**, with no ⚠ — following the index gave the *inverted* Enforced-vs-Enforced answer. | Silent mark loss | ⚠ pointers added at the point of use, in `kb/03`, `kb/05` and `qa-bank`. |

**Outcome:** all 20 MCQs confirmed correct by an independent re-derivation. Section B audited
adversarially; 4 shipped defects caught and corrected. Full record in `exam/mock-2026-08-12/`.

---
## 2026-08-18 — Section A of the EST paper checked (20 MCQs)
Ethan supplied his own letters and asked for a check. Two `smw-answer-audit` passes (Q1–10, Q11–20)
returned **0 wrong letters**. Paper transcribed to `exam/est-2026-08-18/paper.md`; provenance and
confidence in `exam/est-2026-08-18/answers.md`; letters in `ANSWERS.md`.
Previous paper's `ANSWERS.md` archived to `exam/mock-2026-08-12/answers-final.md`.

**Only medium-confidence answer: Q18** (`netsh ipsec static show all` vs `dynamic`) — ~70% for
`static`, because the course teaches `static show gpoassignedpolicy` for GPO-assigned policy. The
counter-case ([MS], not in kb): the `static` store defaults to *local*, so `dynamic` reads what is
actually in force. **New unlogged ambiguity — worth resolving live** with an elevated
`netsh ipsec static show all` vs `netsh ipsec dynamic show all` on a domain member with a GPO policy.

**Three KB gaps found:** BPA "Exclude Result" absent from `kb/15` Topic 1 · default Advanced Sharing
ACE (Everyone = Read) absent from `kb/13`/`kb/04` · Q18 ambiguity not in `kb/14`.
