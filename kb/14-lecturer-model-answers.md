# 14 — Lecturer's Model Answers (AUTHORITATIVE)
Source: `tutorial1-5_suggested_ans.pptx` — written by the lecturer ("Karl"), May–Jul 2026.

> ## ⚠ SOURCE HIERARCHY — read before using this file
> These suggested answers are a **strong guide, NOT the only source of truth.** They contain at
> least one demonstrable human error (see conflict #1). Weigh sources in this order:
>
> | Rank | Source | Why |
> |---|---|---|
> | **1** | **Lecture slides + practical docs** (`_source/*.pptx`, `*.docx` → `kb/01`–`kb/13`) | The material actually taught and the basis of the paper |
> | **2** | **Established Microsoft / industry fact** | Ground truth; the lecture is normally consistent with it |
> | **3** | **These suggested answers** | Reveal *what he expects to read*, but are hand-written and can contain slips |
>
> **When 1 and 2 agree against 3 → the suggested answer is probably an error. Say so and recommend
> the correct answer.** When 3 merely adds detail or expresses a marking *preference* that doesn't
> contradict 1 or 2 → follow it.
>
> **HOW TO PRESENT A CONFLICT IN THE EXAM** (Ethan's instruction — never silently pick one):
> > **⚠ Contradiction here.**
> > **Write this (recommended):** …the lecturer's answer…
> > **Textbook says:** …the standard answer…
> > **Why:** one line
> > **Confidence:** high/medium — one line
>
> Lead with the recommendation so it can be written down immediately. Default to the lecturer's
> version. Ethan makes the final call.

---
## ⚠ CONFLICTS — places the model answer differs from standard theory or from my earlier answers

### 1. Stub zone authoritative? — ⭐ **LIKELY AN ERROR IN THE SUGGESTED ANSWER**
**The lecturer contradicts his own lecture.**

| Source | Says |
|---|---|
| **Lecture 2, Slide 10** (verbatim) | *"A Stub Zone is a specialized, **non-authoritative** DNS zone that contains only the records necessary to identify the authoritative name servers for another zone."* |
| **Standard DNS theory** | **Non-authoritative** — it holds pointers to the authoritative servers, it cannot answer for the zone |
| Tutorial 2 suggested answer | *"A Stub Zone is **also considered authoritative**…"* |

**Two sources beat one. Recommend NON-authoritative.**

**Safest wording — correct under either marking scheme, because it defines the thing precisely:**
> *"A stub zone contains only the SOA, NS and glue A records that identify the authoritative name
> servers for another zone. Per Lecture 2, it is **non-authoritative** — it holds pointers to the
> authoritative servers rather than the zone data itself."*

Then add his distinguishing point, which is **correct and worth marks either way**:
> *"Unlike a conditional forwarder — which points to specific IP addresses that may or may not be
> authoritative — a stub zone uses NS records to find the authoritative servers, so it keeps working
> if the target domain's internal DNS IP addresses change."*

### Verdict on each conflict (after checking against the lectures)
| # | Conflict | Verdict |
|---|---|---|
| **1** | Stub zone authoritative? | ❌ **Suggested answer is wrong** — lecture + theory both say non-authoritative. **Recommend non-authoritative.** |
| **2** | Enforced vs Enforced | ✅ **Suggested answer is correct** — this is genuine Windows behaviour, and the lecture doesn't address it. Follow it. |
| **3** | Scenario D redundant? | ✅ **Follow the lecturer** — the lecture only *poses* the question; his reasoning (the VPN leaves the firewall→HR leg unprotected) is sound. |
| **4** | Registry ↔ AD | ✅ **Follow the lecturer** — not a factual conflict, a marking preference about what the question asks. |

### 5. ⚠ "…defeat the purpose of PKI **if the Public Key is defined**" — MISSING NEGATION
Tutorial 4 Slide 5 (on what happens if the Public Key field is missing) reads:
> *"It will defeat the purpose of setting up PKI **if the Public Key is defined** in the digital certificate."*

The sentence is **missing a "not"** — it argues the exact opposite of the bullet it belongs to.
Lecture 4 Slide 26 says *"each certificate contains a public key and the name of the subject"*.
**Do NOT copy this sentence.** Write instead:
> *"Without the public key the certificate is useless — the whole purpose of PKI is to distribute an
> authenticated public key so parties can establish confidential channels."*

### 6. Digital signature covers the WHOLE certificate, not just the public key
Tutorial 4 Slide 16: *"a digital signature, which is a hash of the server's **public key** encrypted with the CA's private key"*.
**Five slides earlier** the same deck says *"Without the digital signature, we cannot verify the authenticity of **the content of the certificate**"* — which is correct.
The CA signs a hash of the **entire to-be-signed certificate** (subject, issuer, validity, SAN, extensions *and* public key). Hashing only the public key would leave every other field unprotected.
**Safe phrasing:** *"the CA hashes the certificate's contents and encrypts that hash with its private key; the browser decrypts it with the CA's public key and compares against its own hash of the certificate."*

### 7. Updates are identified by **KB number**, not "a unique CVE"
Tutorial 4 Slide 10: *"each update uses a unique CVE identifier"*.
Practical 4 identifies updates by **KB number** throughout; the lectures never make the CVE claim.
A CVE identifies a **vulnerability**, and one cumulative update routinely remediates **dozens** of CVEs — it is many-to-many, not unique-per-update.
**Safe phrasing:** *"each update is identified by a KB article number and references the CVE(s) it remediates."*

### 8. Encryption Zone definition is unsupported — but answer his way
Tutorial 5 Slide 7: *"Encryption Zone: … trusted systems (including non-domain members) communicate exclusively using cryptographic certificates."*
Domain isolation appears **nowhere in Lecture 5** — only in the tutorial question itself, which frames the Encryption Zone as "requiring digital certificates". Microsoft's actual model: the Encryption Zone is a **subset of the isolated domain** (so members *are* domain members using Kerberos) that additionally **requires all traffic to be encrypted, not merely authenticated**.
**He wrote the certificate framing into his own question, so answer his way**, then add the sentence that is true under both models and cannot lose marks:
> *"…and requires encryption of all traffic, not just authentication."*

### 9. ⚠ Auto-enrolment GPO path — the suggested answer ≠ what the lab actually did
| Source | Path |
|---|---|
| **Practical 4 Part 2, Lab 4-7 (what you DID)** | `Computer Configuration → Policies → Windows Settings → Security Settings → Public Key Policies → **Automatic Certificate Request Settings**` → *New → Automatic Certificate Request…* → **Computer** template |
| Tutorial 4 Slide 15 (suggested answer) | `… → Public Key Policies → **Certificate Services Client – Auto-Enrollment**` |

**Both nodes are real, but they are different mechanisms.** If a question asks **"what path did you use in the lab"**, quote the **practical's** `Automatic Certificate Request Settings`. The suggested answer's node is the modern template-driven one and is **not** what Practical 4-7 performed.

### 10. Terminology trap in Lecture 1 Slide 26 itself
> *"settings in a higher-level container (like an OU) override conflicting settings from a lower-level container (like a Domain)"*

The **effect is correct** (the OU wins), but the **higher/lower labels are backwards** versus normal usage — a domain is normally the *higher* container. Don't let this confuse an LSDOU question: **LSDOU order is Local → Site → Domain → OU, and the OU is applied last so it wins.**

*(Minor: Tutorial 3 Slide 8 says "Refer to Lecture 3 Slide 23" for the Security Compliance Toolkit — SCT is actually on **Slide 22**.)*
*(Minor: Tutorial 3 Slide 5 says intra-site replication is "usually within 5 minutes". Microsoft's default change-notification delay is **15 seconds**, with convergence typically under a minute. His inter-site figures — **180 min default, 15 min minimum, set in Sites and Services** — are exactly right.)*

### 11. BPA and "security" — soft tension, follow the lecturer
*(Logged 2026-08-12 from a mock EST MCQ.)*
`tutorial1_suggested_ans.pptx` slide 7: *"It shows potential configuration issues related to
**compliant, performance, security and stability**."*
But BPA's actual result **Category** enum is Configuration · Pre-deployment · Post-deployment ·
Performance · BPA Prerequisites — **there is no Security category** (`kb/15` §1).
**Not a hard contradiction** — he is describing the *nature* of the issues found, not the `Category`
property. **Answer his way: BPA does identify security misconfigurations.**

### 2. Enforced-vs-Enforced: the EARLIER one wins
> *"GPO Enforced option ensures the GPO will not be overridden by other GPO with a conflicting setting nor blocked by any containers. **The only exception is GPO Enforced option may not override GPO that has applied earlier, and it also has its Enforced option set to on.**"*

So when **two Enforced GPOs conflict, the one applied EARLIEST wins** — i.e. the **highest in the
LSDOU hierarchy** (Site beats Domain beats OU). This **inverts** the normal "last applied wins" rule.
Easy mark to lose; easy mark to gain.

### 3. Lecture 5 Slide 9 (Scenario D) — the IPsec is **NOT** redundant
> *"...the protection of the VPN only covers Alice's PC and the office network. **There is no protection between the firewall/terminal servers to the HR servers.** The IPsec setup is to ensure that there are no unprotected gaps between Alice's PC to the HR servers. Thus, **this setup is not redundant**."*

My earlier answer said "largely redundant". **That is wrong for this exam.** The VPN tunnel
terminates at the office edge; the leg from there to the HR server is unprotected, so end-to-end
transport-mode IPsec closes a real gap.

### 4. Registry ↔ AD relationship — the "difference" answer is explicitly rejected
> *"**Not a very good answer:** The Windows Registry stores configuration settings that apply to a single local computer, while the AD database stores centrally defined directory information..."*
> *"**Accepted answer:** Group Policy Objects stored in Active Directory are retrieved by client systems and many of these policies are applied by **translating them into corresponding Windows Registry settings** on the local machine (overriding the registry settings)."*

The question asks for the **relationship**, not the difference. Lead with the GPO→registry translation.

### 5. DoH is a weak answer for "new 2022 security features"
> *"2022 have DOHS (DNS over https) — **Accepted, but not a good answer.** As DoH only is supported when 2022 acts as a **client**, not as a server."*

Prefer **TLS 1.3 by default** or **Secured-core Server (TPM 2.0)**. Also good: **SMB AES-256**, **SMB over QUIC**.

---
## Tutorial 1 — model answers

**Weightages:** CA1 30%, CA2 20%, EST 30%. **Two** open-book online quizzes, **5% each**.

**Two new security features in Server 2022:** TLS 1.3 enabled by default (affects IIS, WinRM over HTTPS); **Secured-core Server** when hardware meets requirements (TPM 2.0). *(DoH accepted but weak — client-side only.)*

**Server Manager vs WAC — two differences:**
1. **Operational mode** — Server Manager is a *locally installed GUI app*, full local management, *partial* remote. WAC is a *web-based platform* where a browser manages local and remote servers **through the WAC gateway** acting as intermediary; designed for centralised/remote management.
2. **Interface and requirement** — Server Manager is *wizard-based graphical*. WAC **emphasises PowerShell as the underlying engine**; admins may need PowerShell scripts/cmdlets for advanced management and automation.

**Q1A Standard vs Datacenter:**
- Virtualization: **no functional difference**; Standard licence grants **2 VMs**, additional licences add 2 VMs each. Datacenter = **unlimited**. *(Datacenter ≈ **5.7–6× more expensive**.)*
- **Storage Spaces Direct is Datacenter-only.** S2D aggregates local attached storage from multiple servers into a clustered storage pool.

**Q1B Server Core vs Desktop Experience:**
- *Small footprint*: no GUI components → fewer binaries, libraries and services → less disk, memory, CPU.
- *Attack surface*: removing the GUI removes attack vectors (browsers, GUI subsystems); fewer running services = fewer exploitable endpoints; **fewer security updates**, lowering exposure to new vulnerabilities.
- Desktop Experience still useful where graphical tools or legacy applications are needed.

**Q1C Three admin tasks:**
- *Post-installation*: date, time, timezone; network settings; firewall settings; computer name.
- *Add roles/features*: Manage menu → installation type (**role-based or Remote Desktop Services**) → destination server → select roles/features → wizard steps.
- *BPA*: run after initial installation and after role/feature changes. Scans configuration against Microsoft recommendations (updated via Windows Update). Shows issues for **compliance, performance, security, stability**. Run periodically to catch updated recommendations or **unauthorised configuration changes**.

**Q2A:**
- *Directory service role*: central database storing/managing network objects (users, computers, groups, policies), enabling authentication, authorization, resource access, SSO.
- *DC model*: **multi-master**, synchronized copies of the AD database, clients use the **nearest DC** for efficiency.
- *Hierarchy*: **Forest** = top-level container and security boundary · **Domain** = logical unit within a forest with its own AD database and multiple DCs · **OU** = container within a domain for organising objects and applying Group Policy · **Site** = *physical* container defined by network topology (IP subnets), optimises replication and directs users to the nearest DC; **may span multiple domains and OUs, so it doesn't fit neatly in the hierarchical container model**.

**Q2B:**
- *RODC*: for branch offices with limited physical security; read-only copy; prevents local changes; **caches only selected user passwords (typically branch users) or can be set to cache none**, so privileged credentials (Domain Admin) are never stored.
- *FSMO*: prevents conflicts in the multi-master environment by assigning critical operations to a single DC. **Forest-wide: Schema Master, Domain Naming Master. Domain-wide: RID Master, PDC Emulator, Infrastructure Master.**

**Q2C Group Policy:**
- Admin configures settings in GPOs associated with containers (Site, Domain, OU); GPOs stored in the AD database.
- Domain computers **periodically check for and retrieve GPO updates from the DC** per their container memberships, then apply settings locally.
- **Processing order LSDOU**; later-applied settings override earlier ones.
- **Nested OUs are processed from top-level OU down to the closest (child) OU — the closest OU has the highest precedence.**
- Exception: a GPO marked **Enforced** cannot be overridden (see ⚠ CONFLICT #2 for the Enforced-vs-Enforced case).

---
## Tutorial 2 — model answers

**Reverse lookup:** look up the FQDN of a host from a given IP address.

**Why PTR records:**
- One additional layer of **basic** security checking of the authenticity of an incoming packet's source. *(Note: PTR does **not** guarantee authenticity — reverse DNS can be spoofed.)*
- Enhances **network logging visibility** when the FQDN resolves.
- Used in **email spam filtering** — servers may reject or distrust server-to-server connections from IPs without valid reverse DNS.

**Iterative vs recursive:**
- *Efficiency*: **recursive is generally more efficient** — reduces client workload and benefits from caching at the resolver.
- *Security*: iterative reduces reliance on cached responses, slightly reducing cache-poisoning exposure. Recursive **using a customised in-house forwarder** can *enhance* security through **filtering, logging, and DNS sinkhole** techniques (malicious domains redirected to controlled IPs).

**Q1A zones:** Primary = read-write, authoritative. Secondary = read-only copy, **also authoritative**, for fault tolerance/load balancing. Stub = **also authoritative** (⚠ see conflict #1), only SOA + NS + A.

**Q1B AD-integrated zones:** replicate via standard AD replication to all DCs hosting the zone — no primary/secondary zone-transfer configuration, better high availability. **Multi-master** = updates on any AD-integrated DNS server (traditional allows updates only on the primary). Security: domain authentication and access control; **secure dynamic updates use Kerberos**, preventing unauthorised modification and DNS spoofing.

**Q1C:** New Zone Wizard from right-clicking Forward Lookup Zones. Monitoring tab → **simple query** (against local server) or **recursive query** (to other DNS servers). CLI tool = **`nslookup`**.

**Q2A:** Local accounts in **SAM**, machine-only. Domain accounts in AD, domain-wide.
**⚠ Detail worth quoting: "SAM database is using NTLM, and AD database is using Kerberos (with NTLM as a fallback) for user authentication."**
SSO = authenticate once to a DC, receive a **Kerberos ticket** proving identity to all domain-joined resources.

**Q2B:** *User Rights* = tasks on the operating system (**system-level tasks**) e.g. change system time, shut down server. *Permissions* = actions on an object (**object-level actions**) e.g. Read/Write/Modify on a file or folder.
Least privilege: nest users into security groups by job role, assign the **minimum required permissions** to those groups via the folder's ACL. Best practice **AGDLP** — users → Global groups → nested into Domain Local groups → permissions assigned to the Domain Local groups.

**Q2C:** **File and Storage Services** section (Disks / Volumes subsection) manages physical disks and creates volumes. **Windows Server Backup** for regular backups.

**Q2D:** `New-NetIPAddress` (static IP/mask/gateway) · `Set-DnsClientServerAddress` (DNS servers).
**Model answer expects a working sample *with a screenshot*.**
**Related cmdlet the lecturer highlights: `Register-DnsClient`** — pushes updated IP settings to the domain DNS.

---
## Tutorial 3 — model answers

**Enforced:** GPO will not be overridden by a conflicting GPO nor blocked by any container. **Exception: cannot override an Enforced GPO that was applied earlier** (⚠ conflict #2).
**Block inheritance:** a **container** option; the container will not apply GPOs inherited from parent containers. **Cannot block GPOs with Enforced set.**

**Refresh intervals:** domain members **90 min + random 0–30 min**; **domain controllers 5 min**. Configured at
`Computer Configuration → Policies → Administrative Templates → System → Group Policy` →
*Set Group Policy refresh interval for computers* / *…for domain controllers*.

**DC-to-DC replication:**
- **Intra-site**: change-driven, **notification-based**, usually **within 5 minutes**, needs no settings.
- **Inter-site**: default **3 hours (180 minutes)**; **minimum interval 15 minutes**; set in the **Active Directory Sites and Services** snap-in.

**Checking effective GPOs:** `GPRESULT /R /V` at the client, or **RSoP via GPMC** if remote access is configured.

**Four triggers for Computer Configuration to apply:**
1. System reboot
2. Refresh due (90 min + random)
3. User runs **`GPUPDATE`** locally
4. **A user logs on and the GPO has the loopback option turned on** ← *this fourth one was missing from my earlier answer*

**SCT two functions:** provides **baseline configurations**; provides **Policy Analyzer** for configuration checking and auditing.

**CIS Benchmark:** best practices and guidelines for securing systems and applications, developed by the **Center for Internet Security**; helps create a **more resilient operating environment** against threats.

**Q1:** Windows Server chosen for a centralized framework coordinating resource access, users and security. AD stores user/computer accounts centrally on DCs; enables **SSO** — authenticate once and obtain an **encrypted token** proving identity to other domain-joined systems.
Three enhancements: **Secured-core Server** (TPM 2.0 hardware root-of-trust, plus **Secure Boot, VBS, HVCI**) · **SMB AES-256 encryption** · **SMB over QUIC** (VPN-less file sharing, **TLS 1.3 over UDP 443**) · **DNS-over-HTTPS**.

**Q2 — note the trap.** The question names **SCA**, which is a **legacy tool from the 2000/2003 era**, not suitable for modern Windows — but the question asks for its workflow, so give it:
1. Open the **Security Configuration and Analysis** snap-in in MMC, load the template into an **SCA database (`.sdb`)**
2. **Analyze Computer Now** compares current settings against the baseline; results highlight differences
3. Automation via **`secedit.exe`** for scheduled audits
For **domain-joined** systems use **AD-based GPOs** for scalable deployment; identify drift with **Policy Analyzer** (from SCT) on the individual system.
**Final note:** for modern Windows, use **SCT + LGPO tool** — LGPO deploys GPO objects to local policy *and* can detect configuration drift between the GPO object and current settings.

---
## Tutorial 4 — model answers

**Two WSUS sync methods:** **Manual** (Synchronize Now) and **Scheduled**.

**Computer groups advantage:** categorise computers by OS or service for **batch approval** to the same type of computer; or set up selected computers for **pilot test**.

**Risk-evaluation outcomes:**
- **Do nothing** — willing to accept the risk, or the patch is not relevant to the target system
- **Apply a mitigation** as a short-term measure, patch at the next scheduled window
- **Plan to patch ASAP** (may or may not also apply mitigation) — *usually requires ad-hoc approval from higher authority*

**Critical vs Important:** Critical may cause more damage because exploits **may propagate to external parties** — any number and type — so actual damage may exceed expectation. Important damage **occurs internally only**. *Caveat he adds: actual damage depends on affected systems and business impact, so an Important vulnerability can sometimes pose greater risk. Important patches should be addressed with equal diligence.*

**Most important patch testing criterion:** able to **roll back**; able to **restart the system** after applying; **not affecting mission-critical applications**. (Any one accepted.)

**Missing certificate fields:**
| Field | Impact |
|---|---|
| Serial number | **CRL and OCSP cannot work** — the serial is the unique identifier for status checking |
| Subject | Cannot verify the certificate is used by the **rightful party** |
| Public key | Defeats the entire purpose of PKI — distributing authenticated public keys to establish confidential channels |
| Digital signature | Cannot verify the **authenticity of the certificate's content** |
| Expiry date | **(a)** keys face higher risk of successful **brute force**; **(b)** the **CRL grows without bound** and becomes infeasible to maintain |

**CA outage impact:** generally **should not affect** normal operation of an HTTPS site — once issued and installed, TLS handshakes and validation proceed without contacting the issuance server. If the **OCSP responder** is down it may affect the accuracy of status checking, but **OCSP responders usually run on different (and multiple) servers** from the issuing server.

**What end users rely on for trust:** the **Trusted Root Certification Authorities store** maintained by their OS/browser/device. If the chain terminates at a trusted root there, the certificate is accepted. Store contents determined by: **vendor default trust settings**, **organizational policies set by administrators**, and **user-installed roots** (where permitted).

**Q1A WSUS:** centralized "middleman"; **upstream** syncs with Microsoft, **downstream** syncs from upstream (ideal for branch offices); clients get updates from the most appropriate downstream server. Prevents bandwidth saturation (downloaded once, distributed over LAN); centralizes approval/scheduling/monitoring; improves security and administrative control; **mission-critical servers can be isolated from direct Internet access** while still receiving approved updates.

**Q1B:** select **product categories** and **classifications** so only relevant content synchronizes, cutting storage. **Each update uses a unique CVE identifier** to reference the vulnerability remediated.

**Q1C:** enable **"Specify intranet Microsoft update service location"** with the WSUS URL. Use **pilot rings (early adopters)**; organizing rings by **department** helps troubleshoot because business units have different software that interacts with patches differently.
**Note he adds:** GPOs direct clients to WSUS and configure update behaviour; **the deployment rings themselves are implemented using WSUS computer groups**, approving updates for groups in stages.

**Q1D rollback:** set the update to **"Approved for Removal"** — clients uninstall it **provided the hotfix supports uninstallation**. **Hyper-V production checkpoints** use **backup technology inside the guest OS (VSS)** to create **data-consistent snapshots without saving running program state**, causing fewer problems on restore than standard checkpoints.
**Note:** for **physical/bare-metal** servers, options are limited — manual uninstall or restore from backup/system image.

**Q2A:** Enterprise root CA = top of the trust chain, first CA deployed, **only CA with a self-signed certificate**, integrated into AD for automatic distribution. Subordinate issuing CA sits below and does the **"grunt work"** of fulfilling requests and issuing certificates; its certificate is **signed by the root**.
Offline root: protects the root from **network-based attacks**. If an online subordinate is compromised, **bring the root back online to issue new subordinate certificates without rebuilding the entire PKI**, because the root keys stayed safe.

**Q2B auto-enrollment:** feature of AD CS + Group Policy allowing computers/users to receive and renew certificates automatically. Policy at
`Computer Configuration (or User Configuration) → Policies → Windows Settings → Security Settings → Public Key Policies → Certificate Services Client – Auto-Enrollment`.
Templates define policies/rules (encryption strength, validity period); grant target computers **Read, Enroll, and Autoenroll** on the template; the GPO **"flips the switch"**. Computers then generate key pairs, request certificates, and renew before expiry.
**Note: certificate templates only work in an Enterprise CA environment.**

**Q2C PKI:** a framework of **hardware, software, policies, procedures and CAs** managing digital certificates, binding a verified identity to a public key through a digitally signed certificate.
Proving identity: the server presents its certificate in the TLS handshake. The **digital signature is a hash of the server's public key encrypted with the CA's private key**. The browser has the CA's public key (trusted root), decrypts the signature, and if the decrypted hash matches a fresh hash of the certificate's public key, the CA verified the server's identity and nothing was modified.
**Note: once identity is verified, browser and server use the trusted public key to complete the TLS handshake and establish a shared symmetric session key.**

---
## Tutorial 5 — model answers

**IKE vs AH authentication:** IKE authenticates **whether the other end is a trusted party** — occurs **only at the initial connection phase**, deciding accept/reject (**peer authentication**). AH authenticates the **integrity and authenticity of each incoming packet** — occurs **for every packet exchanged after the connection is established** (**packet authentication**).

**IPsec filter vs rule (relationship):** each **rule consists of a filter**; the filter defines a specific type of IP traffic by source/destination address, protocol and ports. **The rule is activated only when inbound or outbound traffic matches the filter.**

**IPsec policies vs Group Policies:**
- *Difference*: IPsec policies define **IPsec rules**; Group Policies define **computer or user settings**.
- *Relationship*: IPsec policies are **deployed via the Group Policy distribution channel** — setting an IPsec policy to *Assigned* in a GPO deploys it to systems configured to receive that GPO.

**Not-recommended IPsec usage:** protecting **all intranet traffic** — CPU, bandwidth and connection-time overhead slows the entire network. Also: **defining IPsec rules that involve domain controllers**.

**Helpful IPsec scenarios:**
- Clients to a **legacy server** that has no built-in option to encrypt/decrypt its traffic
- Protecting a **specific point-to-point communication requiring the highest secrecy**

**Slide 9 Scenario D:** ⚠ **NOT redundant** — see conflict #3.

**Q1A:** Network-layer operation, **transparent to applications**. Confidentiality by encrypting packets. Integrity via **cryptographic hash-based authentication (e.g. HMAC)** detecting unauthorised modification. **Data-origin authentication** verifying packets come from an authenticated source. **Anti-replay protection** preventing retransmission of captured packets. Between web server and SQL server it mitigates **eavesdropping on the internal network**.

**Q1B:** Standard firewall rules **allow or deny** traffic by IP, port, protocol or program. **Connection security rules define the authentication and encryption conditions** required to establish a protected IPsec session between endpoints.

**Q1C domain isolation:** builds barriers between trusted and untrusted devices by requiring authenticated connections.
- **Domain Isolation Zone** — trusted domain-joined computers relying on **Kerberos**, typically **blocking inbound connections from untrusted sources**
- **Boundary Zone** — trusted devices configured to **accept inbound connections from both trusted and untrusted sources**
- **Encryption Zone** — highly secure zone where trusted systems (**including non-domain members**) communicate **exclusively using cryptographic certificates** for all traffic

**Q1D SA negotiation:** an SA is a set of **mutually agreed security parameters** — encryption algorithms, authentication methods, cryptographic keys, SA lifetimes.
- **Main Mode (Phase 1)** — securely creates the communication channel, handles initial key exchange, verifies identities. Creates the **IKE SA**, which protects further negotiation traffic.
- **Quick Mode (Phase 2)** — negotiates one or more **IPsec SAs** protecting actual user data; handles subsequent key exchanges; **faster and less resource-intensive**; generates **fresh session keys for AH and/or ESP**.
**Note: SAs must be re-established at a fixed interval (1–24 hours). The IKE SA renewal interval is usually longer than the IPsec SA renewal interval.**

**Q2A NPS/RADIUS:** centralizes **AAA** for distributed network devices. The **VPN server acts as a RADIUS client**, forwarding requests to NPS. NPS validates credentials (**Authentication**), determines permission to connect (**Authorization**), logs session details (**Accounting**). *Note: **RADIUS acts as an authentication proxy to the Domain Controller**.*
**Registration in AD:** grants the NPS server permission to **read user account information including dial-in properties and group memberships**. Without it, NPS cannot access the AD data needed to validate credentials and apply authorization policies, so **authentication requests fail**.
**⚠ Lab-specific note he adds:** *"In our SMW RRAS lab, we are not fully using NPS functions, as we do not register the NPS to the Active Directory. In our case, RRAS will take care of the authentication proxy function. However, NPS still serves the other NPS functions: authorization and accounting."*

**Q2B:** **Network Policies** determine whether a request is granted or denied, using **Conditions** (e.g. membership of a "VPN Users" group) to identify which requests the policy applies to. **Constraints** are restrictions that must be met to obtain a tunnel, or enforced after connection — e.g. an **idle timeout** disconnecting a user after a period of no activity.

**Q2C NAT:** the Remote Access server accepts encrypted connection requests from internet clients and relays them to the internal network (**for VPN, typically restricted to the internal DMZ only**). NAT lets the organization use a **single public IP** while internal resources use **private reserved IPv4 addresses**. NAT **hides internal node addresses** from outside attackers; the NAT router uses **port forwarding (service forwarding)** to send specific incoming requests from the public IP to the internal private IP of the Remote Access server. *Note: **Remote Access Server role and NAT role can coexist on the same interface**.*
