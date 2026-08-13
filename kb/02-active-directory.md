# 02 — Active Directory Domain Services (AD DS)
Source: Lecture 1 (Part 2), Lecture 2 recap, Tutorial 1/2

## What AD DS Is
- **AD DS is a directory service** — a central repository for an organisation's information: user accounts, computer accounts, security policies.
- A server hosting AD has the role of **Domain Controller (DC)** — the central "hub" for **authentication and identification**. DCs contain **writable copies** of the AD information.
- All DCs host an **identical** AD database (ideally) and replicate with each other.
- Key benefit: **Single Sign-On (SSO)** — a user authenticates **once** to a DC and automatically proves identity to all other domain-joined servers and clients.
- Also provides components to centrally manage and secure all domain-joined computers, reducing redundant administrative effort.

## Purpose / Value of a Directory Service (exam question)
1. **Centralized Repository** — structured database of network resources (users, computers, groups).
2. **Central Source of Truth** — single point of contact for authentication and identification, replacing the decentralised management of a **workgroup**.
3. **Unified Identity** — credentials validated against the central database on a DC.
4. **Single Sign-On (SSO)**.
5. **Access Control** — works with **Access Control Lists (ACLs)** to grant/deny access based on the user's identity.
6. **Reduced redundancy** — automates and centralises security controls.
7. **Group Policy integration** — deploy software and configure security/OS/application settings across thousands of computers.
8. **Delegated administration** — via OUs, delegate tasks (e.g. resetting passwords) to junior staff without full admin access.
9. **Scalability** — unlimited number of objects; small business to global enterprise.

## Logical Structure (hierarchy)
**Forest → Domain → Organizational Unit (OU)**, plus **Sites**.

| Component | Definition |
|---|---|
| **Forest** | The **top-level container**; one or more AD domains in a common relationship. **The absolute security boundary for the entire organisation.** |
| **Domain** | Logical grouping of objects (users, computers, groups) sharing a **central database and common security policies**. |
| **Organizational Unit (OU)** | Container object *within* a domain used to group like objects for ease of management and to **delegate administrative permissions**. The primary target for GPO linking. |
| **Site** | Represents a **physical location / IP subnet grouping**; used to control DC **replication traffic** across locations. |
| **Global Catalog (GC)** | Stores a **partial replica of objects from every domain in the forest**. Enables **fast forest-wide searching** and **cross-domain logons**; reduces replication overhead. Each domain contains at least one GC. Typically enabled on DCs during promotion. |
| **Schema** | The "dictionary" — defines every **object class and attribute** that can exist in the database. |

> **OU vs Folder/Container** (Practical 2 reflection): The generic containers (`Users`, `Computers`, `Builtin`) shown with a plain folder icon are **default CN containers** — you **cannot link a GPO to them** and cannot delegate control in the same structured way. An **OU** (folder-with-book icon) **can have GPOs linked to it** and supports the **Delegation of Control Wizard**. This is why lab exercises move computers out of the `Computers` folder into `MemberServerOU`.

## Trust Relationships
- Allow users in one domain to access resources in another.
- Can be **one-way or two-way**, and **transitive or nontransitive**, depending on design needs.
- Within a forest, parent-child trusts are automatically created, two-way and transitive.

## AD Objects
- Everything in the AD database (users, printers, computers) is stored as an **object** conforming to specific standards (defined by the schema).
- **User objects** — let employees log into any domain-joined computer with their credentials and access granted resources.
- **Computer objects** — represent domain-joined hosts; establish a **secure channel** with a DC to authenticate user logins.
- **Security Groups** (Universal, Global, Domain Local) — collect users and computers into a single unit to simplify assigning rights and permissions.

## Access Control & Identity
- Every user, group and computer is assigned a **Security Identifier (SID)** — a unique value that **persists even if the object is renamed**.
- On login the system generates a **Security Access Token (SAT)** containing the user's SID and **all group SIDs**; it follows the session and determines resource access.
- **Discretionary Access Control List (DACL)** — identifies which security principals are **allowed or denied** specific actions on an object.
- **System Access Control List (SACL)** — used for **auditing** access.

## Security of Domain Controllers
- DCs are critical assets: **physically secure** them and run only essential roles (**AD DS and DNS**) to minimise attack surface.
- **Kerberos** is the **default ticket-based authentication protocol** for AD DS — provides **mutual authentication** and protection against eavesdropping and relay attacks. (Without AD, the default is **NTLMv2**.)
- **Read-Only Domain Controller (RODC)** — for branch offices where physical security is limited. Holds a **read-only** copy of the AD database, **blocks local changes**, and only **caches passwords for specified (non-privileged) users**, mitigating the risk of server theft. Safer for sites with no IT staff or high-security server rooms.

## Important AD Features (lecture 1 slide 37 — likely exam list)
1. **Restart capability** — stop / start / restart AD DS **without shutting down the server**.
2. **Read-Only Domain Controller (RODC)** — blocks local changes; safer for branch offices.
3. **Cloning domain controllers** — easier deployment of multiple DCs in a multi-VM environment.
4. **Fine-grained password policy** — different security groups can have different password policies; managed via **ADAC** (password setting objects in the AD schema).

## Installation & Deployment of a Domain Controller
**Prerequisites (do these BEFORE promotion):**
1. Assign a **static IP address**.
2. Configure **DNS** to point to a valid server (**often itself**).
3. **Finalise the hostname** — it cannot be easily changed after promotion.

**Steps:**
1. Add Roles and Features Wizard → install **Active Directory Domain Services** role + management tools.
2. Click **"Promote this server to a domain controller"**.
3. **Deployment Configuration** — one of:
   - Add a **new forest** (first DC),
   - Add a **new domain to an existing forest**,
   - Add an **additional DC to an existing domain** (redundancy).
4. Set the **root domain name (FQDN)** — e.g. `smw.soc.com` (avoid a single word).
5. **Domain Controller Options** — set **Forest** and **Domain functional levels**; specify **DNS server** and **Global Catalog (GC)** capabilities; set the **Directory Services Restore Mode (DSRM) password** (vital for database repair/recovery).
6. **DNS Options** — no DNS delegation needed for a first/primary DC.
7. **Additional Options** — accept the default **NetBIOS** domain name.
8. **Paths** — defaults (database, log files, SYSVOL).
9. **Review Options** — the **"View script"** button shows the equivalent **PowerShell** deployment script.
10. **Prerequisites Check** → **Install** → restart.

PowerShell equivalent:
```powershell
Install-WindowsFeature AD-Domain-Services -IncludeManagementTools
Install-ADDSForest -DomainName "smw.soc.com" -DomainNetbiosName "SMW" `
  -ForestMode Win2012 -DomainMode Win2012 -InstallDns -CreateDnsDelegation:$false
```

## Functional Levels
- Raising the functional level enables **newer AD features** (e.g. the **AD Recycle Bin**).
- **This is a ONE-WAY operation — it cannot be reversed / lowered.**
- **Raise Domain Functional Level:** Server Manager → Tools → **Active Directory Domains and Trusts** → right-click the *domain name* → **Raise Domain Functional Level**.
- **Raise Forest Functional Level:** same console → right-click **Active Directory Domains and Trusts** (the root node) → **Raise Forest Functional Level**.
- Lab path: created at **Windows Server 2012** level, raised to **Windows Server 2016**.
- *Why the feature exists:* to allow a mixed-version environment during migration — you only raise the level once every DC in the domain/forest runs at least that OS version, at which point version-gated features unlock.

PowerShell: `Get-ADDomain | Select DomainMode` · `Get-ADForest | Select ForestMode`
`Set-ADDomainMode -Identity <domain> -DomainMode Windows2016Domain`

## Sites, Subnets and Replication
- Create **Site objects** in **Active Directory Sites and Services**, associate them with specific **IP subnets** — this controls DC replication traffic across physical locations.
- **Site Links** restrict replication between sites to specific **times or frequencies**, balancing data consistency against geographical bandwidth costs.

## FSMO Roles (Flexible Single Master Operations) — *tutorial 1 Part B, not in slides*
AD is **multi-master** (any DC can accept changes), but five operations must be **single-master** to prevent database conflicts. These are the FSMO roles:

**Forest-wide (one per forest):**
1. **Schema Master** — the only DC that can modify the AD schema.
2. **Domain Naming Master** — controls adding/removing domains in the forest.

**Domain-wide (one per domain):**
3. **RID Master** — allocates blocks of Relative IDs to DCs so no two objects get the same SID.
4. **PDC Emulator** — authoritative time source for the domain, processes password changes and account lockouts first, backwards compatibility.
5. **Infrastructure Master** — updates cross-domain object references (group memberships from other domains).

Check with: `netdom query fsmo` or `Get-ADDomain | Select *Master*` / `Get-ADForest | Select *Master*`

## Ongoing Maintenance and Disaster Recovery
- **Best Practices Analyzer (BPA)** — run periodically to scan for configuration issues against Microsoft's guidelines.
- **AD Recycle Bin** — enabled via the **Active Directory Administrative Center (ADAC)**; restores deleted objects (e.g. user accounts) with their **original configuration intact and without downtime** — no full system-state restore needed.
- **Backup** — regular **system state backups**; these contain the AD database (**`ntds.dit`**) and the Windows **Registry**.

## Modern AD Security Tooling
- **Windows Defender for Identity (MDI)** — monitors network signals to detect advanced threats like **Golden Ticket** or **Pass-the-Hash** in real time.
- **Credential Guard** — uses **virtualization-based security** to isolate secrets in memory, preventing tools from extracting **NTLM or Kerberos** credentials.

## Answers to Tutorial 1 "Challenging questions"
- **Minimum server roles for a Primary Domain Controller:** **AD DS** and **DNS Server**. (DHCP is optional/common but not required for a DC to function; DNS is mandatory because AD relies on DNS **SRV locator records** for clients to find DCs.)
- **Minimum requirement for a Windows client to join a domain within the same LAN:**
  1. Network connectivity to a DC,
  2. **The client's preferred DNS must point at the domain's DNS server** (not the ISP/router) so it can resolve the `_ldap._tcp.dc._msdcs.<domain>` SRV records,
  3. A **unique computer name** and unique SID,
  4. Credentials of an account **authorised to join computers to the domain** (by default *any authenticated domain user* may join up to 10 machines),
  5. Time synchronised within **5 minutes** of the DC (Kerberos requirement),
  6. A Pro/Enterprise/Education edition of Windows (Home cannot join a domain).
