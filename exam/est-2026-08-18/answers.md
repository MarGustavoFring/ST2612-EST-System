# EST 2026-08-18 — Section A: answers, provenance and confidence

Ethan supplied his own 20 letters; this file records the independent audit of them
(two `smw-answer-audit` passes, Q1–Q10 and Q11–Q20). **Result: 0 wrong letters.**

Classification per rule 2 of `CLAUDE.md`: **[KB]** cited file:line · **[MS]** established Microsoft
fact · **[INFER]** reasoned.

| Q | Ans | Class | Source / note |
|---|---|---|---|
| 1 | b Sysprep | [KB] | `kb/07-patch-management-wsus.md:186`; GUI with **Generalize** ticked `kb/13-gui-paths.md:68` |
| 2 | b Exclude Result | [MS] | **Not in `kb/`.** Microsoft BPA doc: right-click a result → **Exclude Result**. PS: `Set-BpaResult -Exclude $true`. *(Gap logged below.)* |
| 3 | b Security Settings | [KB] | `kb/15-exam-focus-topics.md:236` — Account Policies sit inside Security Settings. (a) is a fake node; the real one is Administrative **Templates** |
| 4 | b Get-ADDomain | [KB] | `kb/15:77`, `kb/02-active-directory.md:100`. (a) wrong twice — forest not domain, and not cmd |
| 5 | c Account | [KB] | `kb/13-gui-paths.md:131` — Account tab holds **Logon Hours…** |
| 6 | c Prompt for approval | [KB] | `kb/04-accounts-groups-permissions.md:95`, `kb/15:47` |
| 7 | c SRV | [KB] | `kb/03-dns.md:87` — `_ldap._tcp.dc._msdcs.<domain>` |
| 8 | a 003 | [KB] | `kb/15:327` (003 Router = default gateway); `kb/15:347` Practical 1 used 003/006/015 |
| 9 | d 192.168.80.2 | [KB]+[MS] | `kb/13:278` and `labs/README.md:8` — VMnet NAT gateway is `x.x.x.2`. 0.0.0.0 unspecified, 127.0.0.1 loopback, .0 network address |
| 10 | c Read | [MS] | **Not in `kb/`** — see risk 1 |
| 11 | a Credential Guard | [KB] | `kb/11-ad-attacks-defence.md:44` — VBS isolates NTLM/Kerberos secrets, stops PtH/PtT |
| 12 | c Golden Ticket | [KB] | `kb/11:10` — forged TGT, any service in the domain; `kb/15:376` |
| 13 | d HKLM | [KB] | `kb/01-windows-server.md:102` — all hardware components |
| 14 | b Security Update | [KB]+[MS] | `kb/15:397`. Trap checked: "broadly released" also fits **Critical Update** (`kb/15:396`) but that is not offered; "Application Update" is not a WSUS classification |
| 15 | b Enrollment | [KB] | `kb/08-pki-certificates.md:82` |
| 16 | b OCSP | [KB] | `kb/08:133` — OCSP Responder returns a signed status per certificate. (c) is a fake expansion (CRL = *List*, and it is a published list, not a lookup service); NDES is enrollment |
| 17 | c Digital Certificate | [KB]+[INFER] | `kb/09-ipsec.md` auth table; `kb/15:551` ranks PSK least secure. The "private key / most secure" framing is not course wording, but certificates are the only private-key option (Kerberos = KDC shared secret; NTLMv2 is not an IPsec auth method) |
| 18 | b `netsh ipsec static show all` | [KB]+[INFER] | **~70% — see risk 2** |
| 19 | b UDP 500 | [KB] | `kb/10-remote-access-vpn-rds.md:37,174` — IKEv2 = UDP 500/4500; only 500 offered |
| 20 | c SSTP | [KB] | `kb/10:36,175` — HTTP/SSL encapsulation on TCP 443 |

---

## Risk 1 — Q10 hinges on the word "advanced"

The practicals never state a default share ACE. `kb/13-gui-paths.md:771` (Practical 2-4, verbatim)
lists only the three levels; `kb/04:151` the same; `kb/17` has no Advanced Sharing Permissions
screenshot. So (c) is [MS], not course fact. Two different defaults exist:

- **Advanced Sharing** (Properties → Sharing → Advanced Sharing → Permissions) → **Everyone = Read** ← the asked case
- **Server Manager → New Share Wizard** (SMB Share – Quick) → **Everyone = Full Control**, security delegated to NTFS

As written the stem says "advanced share", so **(c)**. A reworded stem naming the Server Manager
wizard would flip it to (a).

## Risk 2 — Q18 static vs dynamic (the only medium-confidence answer)

(c) and (d) are eliminated on syntax — the context always precedes the verb:
`netsh ipsec <static|dynamic> show …` (`kb/09-ipsec.md:185-193`, `kb/15:565-579`).

**For (b) static:**
- The single command the course gives for *"which policy is assigned via GPO"* is a **static**
  subcommand — `kb/15:565` `netsh ipsec static show gpoassignedpolicy` *"<-- start here"*; repeated at
  `kb/09:189`, `kb/12-command-reference.md:175`, `kb/13:662`, `exam/enumeration-playbook.md:214`.
- `kb/15:573` — `static show all` = "everything at once", i.e. the superset that contains it.
- `kb/15:582` — `static` = the stored/persistent **configuration**; `dynamic` = what is loaded and
  running now. `kb/15:574` glosses `dynamic show all` as "the ACTIVE runtime state / **current SAs**".
- The stem asks for **policy settings**, not SAs → static.

**Against (b) — [MS], not in `kb/`:** the `static` context has a store setting
(`netsh ipsec static set store location = local | domain | persistent`) that **defaults to local**, so
a strict reading is that `static show all` enumerates the *local* store, while `dynamic show all`
reads the SPD — whatever is actually in force, including a policy pushed by a domain GPO. An examiner
writing from that angle keys **(a)**.

**Decision: write (b).** The primary source does not settle it — `_source/smw_pract5_part1.docx`
only says *"Explore and use netsh command to examine and verify both Server1 and Win 10 workstations
are loaded with the IPsec policy accordingly … must start … as Administrator"*, naming no subcommand.
The course's own consistent mapping (GPO-assigned policy → a `static` subcommand) decides it.

## KB gaps to close after the exam
1. `kb/15` Topic 1 (BPA) — add result exclusion: right-click → **Exclude Result**; re-view via
   Saved Search Queries → Excluded results; `Set-BpaResult -Exclude $true`; exclusions persist across scans.
2. `kb/13` / `kb/04` — record the default Advanced Sharing ACE (Everyone = Read) and contrast it with
   the New Share Wizard (Everyone = Full Control).
3. `kb/14` — log the Q18 static-vs-dynamic ambiguity as a new unresolved point.
