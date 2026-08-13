# 06 — Windows Server Security Features, Baselines & CIS Benchmarks
Source: Lecture 3, Practical 3, Tutorial 3

## Why a Server Operating System
- **Resource Sharing** — efficiently share files, databases, printers across a network.
- **Centralised Management** — manage users, applications and network resources centrally; essential for consistency in large organisations.

## Identity and Access Security Features
- **Active Directory (AD)** — core security feature; provides **Single Sign-On (SSO)**.
- **Group Policy** — automatically deploy security settings, software and OS configurations to thousands of computers from a central location.
- **Principle of Least Privilege** — enhanced through **Role-Based Access Control (RBAC)** and **Just Enough Administration (JEA)**.
- **DACLs** — grant or deny specific permissions for files and folders based on user identity.
- **Event Auditing** — **SACLs** allow admins to track and log access to sensitive resources.

## Advanced Threat and Data Protection
- **Microsoft Defender** — built-in real-time protection against malware; automatically stops dangerous processes. **Windows Server 2016 was the first Windows Server OS to include Windows Defender.**
- **Credential Guard** — **virtualization-based security** isolates secrets (e.g. Kerberos tickets, NTLM hashes) in a protected process, preventing credential theft.
- **BitLocker Drive Encryption** — protects **data at rest** by encrypting entire volumes; data stays unreadable if physical disks are stolen. Prevents an intruder from **bypassing ACL file and folder protections** by removing the disk.

## Hardware and Network-Level Security
- **Secured-core Server** — specialised hardware (TPM 2.0, UEFI Secure Boot) protecting against **firmware-level attacks**; ensures the system boots with legitimate code.
- **Default security protocols** — Windows Server 2022 enables **HTTPS and TLS 1.3 by default**.
- **DNS-over-HTTPS (DoH)** — encrypts DNS lookups, protecting against eavesdropping and man-in-the-middle attacks.
- **SMB Encryption** — SMB supports **AES-256**, maximum security for file transfers.
- **Secure Remote Access** — **Always On VPN** and **DirectAccess** provide seamless encrypted tunnels for remote workers.

## Commonly Used Security Features (lecture 3 slide 8)
1. Expanded and evolving **Group Policies** — brings consistent security and management to the server and to connecting clients.
2. **Windows Firewall** — in Windows Firewall and IPsec, settings are **merged for consistency** (Windows Defender Firewall with Advanced Security).
3. **Windows Defender** — scans for viruses, spyware and malware.
4. **User Account Control (UAC)**.
5. **BitLocker Drive Encryption**.

## Windows Firewall Profiles (Practical 1-8)
| Profile | When it applies |
|---|---|
| **Domain** | The computer is connected to a network where it can **authenticate to a domain controller** of the domain it belongs to. Applied automatically; **cannot be chosen manually by the user**. |
| **Private** | A network the **user has designated as private/trusted** (home or small office). Network discovery is normally allowed. |
| **Public** | Default for new/untrusted networks (airports, cafés). Most restrictive; network discovery off. |

- Only **one profile is active per network adapter at a time** (Windows Server 2012+ can apply different profiles per adapter).
- Unique difference Domain vs Private: **Domain is assigned automatically by the Network Location Awareness service after successful DC authentication and cannot be set by the user; Private must be explicitly chosen/trusted by an administrator.**
- **DNS inbound rules:** "DNS (UDP, Incoming)" and "DNS (TCP, Incoming)" — DNS runs on **port 53 (UDP for queries, TCP for zone transfers / large responses)**. By default there is **no restriction on which client IP may connect** (Remote IP = Any) unless scoped.
- **Ping rule:** *File and Printer Sharing (Echo Request – ICMPv4-In)* must be enabled to allow other systems to ping the server. (Practical 5 depends on this.)

## Security Policies Fundamentals
- Security policies are primarily managed through **Group Policy**.
- **GPOs** are named objects containing collections of rules governing the OS; they define configuration changes to multiple computers without editing individual settings.
- **Default GPOs:** Default Domain Policy (all users/computers in the domain) and Default Domain Controllers Policy (linked to the Domain Controllers OU).
- **Enforcement levels:** Local, Site, Domain, OU. Settings at a higher/later level (OU) typically override earlier ones.
- **Structure:** Computer Configuration (applied at boot) and User Configuration (applied at login).

## Security Baselines and Profiling
- **Security Baselining** — implementing a **minimum set of standard configurations** so systems are deployed in a consistently secure state.
- **Defining the baseline** — a collection of configuration settings representing a known "good"/secure state.
- **Profiling** — comparing a computer's *current* configuration against these established secure settings to identify differences and vulnerabilities.
- **Snapshots over time** — compare snapshots of a system at different times to detect unauthorised changes that may indicate a breach.

## Microsoft Security Compliance Toolkit (SCT)
A set of tools that lets enterprise security administrators **download, analyze, test, edit, and store** Microsoft-recommended security configuration baselines for Windows and other products. A foundational resource for hardening systems as part of a **Zero Trust** strategy.

**Components:**
| Tool | Purpose |
|---|---|
| **Policy Analyzer** | Compares **GPOs against other GPOs, local policy settings, and the local registry**. Effective at identifying **conflicts and differences** between recommended baselines and current settings. (Can surface **128+ combined differences** in a standard Windows installation vs Microsoft's recommendations.) |
| **LGPO.exe** (Local Group Policy Object tool) | Command-line utility to **manage local group policies**, applying computer-based settings **even on systems not joined to an AD domain**. |
| **Security Baselines** | Microsoft-recommended configuration settings that **reduce the attack surface** and improve security posture. |

**Two functions of the SCT** (tutorial 3 checklist): (1) **Policy comparison and auditing** — Policy Analyzer finds drift/conflicts against a recommended baseline; (2) **System hardening / baseline deployment** — download and apply Microsoft baseline GPOs, including to non-domain machines via LGPO.

## CIS Benchmarks
- **Definition:** a set of **best practices for securing IT systems and data**, with detailed guidelines for securely configuring systems and applications.
- **Purpose:** offer a **standardised approach to hardening** systems, reducing vulnerabilities, improving overall security posture.
- **Developed by:** the **Center for Internet Security (CIS)**, a global **nonprofit** dedicated to enhancing cybersecurity.

**Importance of configuration standards:**
- **Enhanced Security Posture** — protects Windows systems from known vulnerabilities and threats.
- **Compliance Requirements** — many regulations/standards (**GDPR, HIPAA**) require adherence to security best practices which CIS Benchmarks help fulfil.
- **Risk Management** — reduces the risk of breaches by addressing common and known vulnerabilities.

**Key benchmarks:**
- **CIS Microsoft Windows 10 and 11 Benchmark** — securing Windows 10/11 desktops.
- **CIS Windows Server Benchmarks** — Windows Server 2016, 2019, 2022.

**Deployment methods:**
1. **Active Directory GPO** — deploy chosen controls from the CIS Benchmark domain-wide.
2. **Locally** on a Windows client or server using **Local Security Policy (`secpol.msc`)** — this is how you harden a **standalone** OS (tutorial 3 reflection: yes, `secpol.msc` can harden a standalone machine; `gpedit.msc` covers the wider local GPO, and **LGPO.exe** can bulk-import baseline settings to non-domain machines).

CIS also publishes **Level 1** (safe, minimal functional impact) and **Level 2** (defence-in-depth, may reduce functionality) profiles, plus **CIS-CAT** for automated assessment.

## Security Templates & Security Configuration and Analysis (SCA) — *tutorial 3 Q2, not in slides*
Classic Microsoft workflow for baseline management on standalone/legacy systems:
1. **Security Templates snap-in** (`.inf` files) — author or import a template describing the desired baseline (account policies, local policies, event log, restricted groups, system services, registry, file system).
2. **Security Configuration and Analysis (SCA) snap-in** — open/create a **database (`.sdb`)**, **Import Template**, then:
   - **Analyze Computer Now** — compares the current config against the template and flags **configuration drift**. Results show a green tick (matches), a red cross (differs), or no icon (not defined).
   - **Configure Computer Now** — **applies** the template to bring the machine into compliance.
3. **`secedit.exe`** — the command-line equivalent, scriptable and usable in logon scripts:
   - `secedit /analyze /db sec.sdb /cfg baseline.inf /log sec.log`
   - `secedit /configure /db sec.sdb /cfg baseline.inf`
   - `secedit /export /cfg current.inf` — export the current settings
4. **At scale:** import the same `.inf` into a **GPO** (Computer Configuration → Policies → Windows Settings → **Security Settings** → right-click → **Import Policy**) and link it to the relevant OU — Group Policy then enforces and **re-applies** it every refresh cycle, correcting drift automatically.

## Securing Active Directory — Why It Matters (lecture 3 slides 32–34)
1. **Single Point of Authentication** — AD provides centralised authentication. If AD is compromised, attackers gain unauthorised access to **all systems and applications** relying on it (file servers, applications, databases).
2. **Domain Controller Compromise** — DCs manage the AD database and handle authentication/directory services. Compromising a DC lets attackers **manipulate the AD database, create or modify user accounts, and disrupt the entire network**.
3. **Authorization Management (RBAC)** — if AD is insecure, attackers could **escalate privileges**.
4. **Directory Information** — AD holds user credentials, group memberships and access rights; unauthorised access or manipulation leads to breaches and operational disruption.
5. **Attack Surface** — AD is a prime target for **Pass-the-Hash, Kerberoasting, Golden Ticket** attacks.
6. **Privileged Account Management** — highly privileged accounts (**Domain Admins, Enterprise Admins**); compromise gives full control.
7. **Service Disruption** — compromise or misconfiguration disrupts IT operations and user access.
8. **Recovery and Restoration** — recovery from an AD incident is complex and time-consuming; a well-maintained AD simplifies recovery and reduces downtime.
9. **Federated Systems (SSO)** — AD often integrates with other systems via SSO; compromise affects those integrations.
10. **Application Security** — many applications rely on AD for authentication/authorization.
