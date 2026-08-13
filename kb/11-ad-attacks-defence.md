# 11 — Attacks on Active Directory & Defences
Source: Lecture 3 (slides 35–36), Lecture 1 (slide 33), Lecture 2 (DNS threats)

## Common Attacks on Active Directory (memorise — high-probability exam question)

| Attack | How it works |
|---|---|
| **Pass-the-Hash (PtH)** | Attackers **steal hashed passwords (NTLM hashes)** from memory or other sources and **use them to authenticate without needing the plaintext password**. |
| **Pass-the-Ticket (PtT)** | Attackers use **stolen Kerberos tickets** to authenticate to services or systems **as if they were the legitimate user**. |
| **Golden Ticket** | Attackers **forge a Kerberos Ticket Granting Ticket (TGT)** to gain unauthorized access to **any service within the domain**. *(Requires the `krbtgt` account hash — total domain compromise.)* |
| **Silver Ticket** | Forging **service tickets (TGS)** to gain unauthorized access to **specific services** within the domain, **without needing to compromise the Domain Controller**. *(Requires the service account's hash.)* |
| **DCOM Attack** | Exploits vulnerabilities in **Distributed Component Object Model** to **remotely execute commands** and gain access to AD resources. |
| **AD Certificate Services Attack** | Attackers exploit vulnerabilities in **AD CS** to **issue fraudulent certificates**, potentially allowing unauthorized access or **man-in-the-middle** attacks. |
| **LDAP Injection** | Exploits weaknesses in **LDAP queries** to **manipulate or extract information from the AD database**. |
| **Kerberoasting** | Attackers **request service tickets for service accounts** and then attempt to **crack these tickets offline** to retrieve **plaintext passwords** for those accounts. |

> These attacks exploit various aspects of AD including **authentication mechanisms, permissions, and service accounts**. Defending against them requires a combination of **strong security practices, regular monitoring, and timely patching of vulnerabilities.**

### ⭐ DCSync — not in the lecture slides, but examinable
*(Added 2026-08-12 — a mock EST MCQ required it and the KB had no entry.)*

**DCSync** abuses the **directory replication** rights (`DS-Replication-Get-Changes` and
`…-Get-Changes-All`, held by Domain Admins/Domain Controllers) to make a DC hand over account secrets
via the **MS-DRSR replication protocol** — **no code runs on the DC and no LSASS dump is needed**.

> **The tell:** if a question says the attacker obtained the hashes of **many domain users including
> Domain Admins and `krbtgt`**, the answer is **DCSync**. Pass-the-Hash *uses* a hash it already has;
> Kerberoasting only yields **service accounts with an SPN** (never `krbtgt` usably); Silver Ticket
> forges a ticket rather than stealing hashes.

**Why it matters:** the `krbtgt` hash it yields is exactly what a **Golden Ticket** needs — DCSync is
usually the step *before* a Golden Ticket.
**Defences:** audit and minimise who holds replication rights, **tiered admin model**, Protected Users,
**rotate `krbtgt` twice**, Defender for Identity (detects the anomalous replication request).

### Quick comparison for exam answers
- **Golden vs Silver Ticket:** Golden = forged **TGT** using the **`krbtgt`** hash → access to **everything**, persists until krbtgt is reset **twice**. Silver = forged **service ticket (TGS)** using a **service account's** hash → access to **one service only**, but stealthier because **it never touches the DC**.
- **PtH vs PtT:** PtH abuses **NTLM** hashes; PtT abuses **Kerberos** tickets.
- **Kerberoasting** works because any authenticated user can request a TGS for **any account with an SPN**, and that ticket is **encrypted with the service account's password hash** — so it can be cracked offline with no lockout risk. **Defence: long random passwords for service accounts, use gMSAs, AES-only encryption, and remove unnecessary SPNs.**

## Defences (map each attack to a control — good exam structure)
| Control | What it stops |
|---|---|
| **Credential Guard** | Virtualization-based security isolates secrets in memory → prevents extraction of **NTLM and Kerberos** credentials (PtH/PtT) |
| **Windows Defender for Identity (MDI)** | Monitors network signals to detect **Golden Ticket, Pass-the-Hash** and other advanced threats **in real time** |
| **Protected Users security group** | Members cannot use NTLM, DES/RC4, or delegation; short TGT lifetime |
| **Tiered admin model / PAWs** | Prevents privileged credentials being exposed on lower-trust workstations |
| **Least privilege + JEA/RBAC** | Limits blast radius of any single compromise |
| **Group Managed Service Accounts (gMSA)** | Automatic 240-char random passwords → defeats Kerberoasting |
| **Regular `krbtgt` password rotation (twice)** | Invalidates Golden Tickets |
| **LAPS** | Randomises local administrator passwords → stops lateral movement via a shared local admin password |
| **RODC** | Limits credential exposure at branch offices |
| **Audit Policy + SACLs, log retention** | Detection and forensics |
| **Timely patching (WSUS)** | Closes the vulnerabilities these attacks chain through |
| **AD Recycle Bin + system state backups** | Recovery after destructive attacks |
| **Physically secure DCs, minimal roles (AD DS + DNS only)** | Reduces attack surface |
| **BitLocker** | Prevents offline extraction of `ntds.dit` from a stolen disk |

## DNS-Related Threats (Lecture 2)
- **DDoS with DNS Amplification** — bogus queries with a **spoofed source IP** trigger a **high volume of replies to the targeted victim**.
- **Cache Poisoning** — the DNS cache / stub zone / forwarder is compromised, causing the DNS to return **incorrect IP addresses**, diverting traffic to the attacker's computer. **Defence: DNSSEC, DNS cache locking, response rate limiting.**
- **Registrar / Domain Hijacking** — changing the registration of a domain **without the original registrant's permission**, by exploiting a vulnerability in the domain registration system or through **social engineering**. **Defence: registrar lock, MFA on the registrar account.**
- **DNS Tunnelling / data exfiltration** — defended by **blocking clients from accessing external DNS directly** (lecture 2 best practice #8).

## General Hardening Summary for Windows Server
1. **Patch promptly** — WSUS/Endpoint Manager, five-stage patch process.
2. **Apply a security baseline** — Microsoft SCT baselines and/or **CIS Benchmarks**, deployed via **GPO** (domain) or **`secpol.msc`/LGPO** (standalone).
3. **Least privilege** — RBAC, JEA, AGDLP group strategy, delegate via OUs rather than granting Domain Admin.
4. **Harden accounts** — rename/disable the default Administrator, strong password policy + **FGPP** for privileged groups, account lockout, **MFA**.
5. **Restrict logon** — **User Rights Assignment**, especially *Allow log on locally* on DCs; *Deny* rights for service accounts.
6. **Reduce surface** — **Server Core**, only necessary roles, Windows Firewall with least-privilege rules.
7. **Encrypt** — BitLocker at rest, TLS 1.3 / SMB AES-256 / IPsec in transit, EFS for individual files.
8. **Audit and monitor** — Audit Policy + SACLs, Event Viewer, log size/retention via GPO, Defender for Identity.
9. **Segment** — IPsec **domain isolation**, VLANs, firewall profiles.
10. **Back up and test recovery** — system state backups (`ntds.dit` + registry), **AD Recycle Bin**, Hyper-V production checkpoints before patching.
11. **Secured-core** — TPM 2.0, UEFI Secure Boot, Credential Guard.
12. **Run BPA and Policy Analyzer regularly** to detect configuration drift.
