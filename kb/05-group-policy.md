# 05 — Group Policy, Account Policies, User Rights, Auditing
Source: Lecture 1 (Part 2), Lecture 3, Practical 3, Tutorial 3

## Core Concepts
- **Group Policy** is the engine in AD environments used to **centrally manage and automate settings** for users and workstations.
- A **Group Policy Object (GPO)** is a **single named object / package** containing a collection of configuration settings applied to domain computers and users.
- **Automatic enforcement:** settings are issued automatically to any system simply by being **joined to the domain** and located in the correct target area of AD — admins never touch individual clients.
- **Scope and scalability:** a single GPO can apply to **thousands of objects** simultaneously.
- Over **5,000 settings** across Software Settings, Windows Settings, and Administrative Templates.

**Tools:**
- **Group Policy Management Console (GPMC)** (`gpmc.msc`) — create, edit, delete, **link** GPOs.
- **Group Policy Management Editor** — modify the actual settings inside a GPO.
- **Local Group Policy Editor** (`gpedit.msc`) — local (non-domain) policy.
- **Local Security Policy** (`secpol.msc`) — local security settings on a standalone machine.
- **Resultant Set of Policy** (`rsop.msc`).

**GPO vs Group Policy Container/Template** (tutorial 3): a GPO has two physical halves — the **Group Policy Container (GPC)**, an AD object under `CN=Policies,CN=System,DC=…` holding version info, status and GUID; and the **Group Policy Template (GPT)**, the folder of actual settings files in **`\\<domain>\SYSVOL\<domain>\Policies\{GUID}`**. Both are replicated; the GUID links them.

## GPO Sections
Every GPO has two main sections:
- **Computer Configuration** — applied to the **machine at boot time**.
- **User Configuration** — applied to the **user at login**.

> Practical 3-6 shows this: moving the "Deny read/write access" Removable Storage settings from **Computer Configuration** (affects everyone on that machine) to **User Configuration** (affects only the targeted users) changes who is blocked. The Removable Storage Access settings exist in **both** sections.

## Default GPOs
- **Default Domain Policy** — applies to **all users and computers in the domain**; where global account policies (password, lockout, Kerberos) are normally set.
- **Default Domain Controllers Policy** — linked to the **Domain Controllers OU**; controls all DCs (e.g. *Allow log on locally*).

## Processing Order — LSDOU (memorise)
**L**ocal → **S**ite → **D**omain → **O**U

- Settings that do **not** conflict are all applied (cumulative).
- For conflicting settings, **the LAST setting applied becomes the effective setting** — so an OU-level GPO overrides a Domain-level GPO, which overrides Site, which overrides Local.
- **Within one container with multiple linked GPOs:** the GPO with the **lowest Link Order number has the highest precedence** — it is processed **last** and therefore **wins**.
  - *(Lecture 3 slide 27 example: Link order 1 = "Sales figures" wallpaper, Link order 2 = "ABC logo". Result = **Sales figures**, because link order 1 is applied last.)*

## Special Configuration Options
| Option | Applied to | Effect |
|---|---|---|
| **Block Inheritance** | A **container** (OU or domain) | Prevents the container from inheriting GPO settings from **parent containers** (site / higher-level OUs / domain). OU icon changes to show a blue exclamation mark. |
| **Enforced** (formerly "No Override") | A **GPO link** | The GPO **bypasses any Block Inheritance** set on child OUs, is **applied last**, and its settings **override any conflicting configurations** in other GPOs. Takes the highest precedence. |

**Rule of thumb: Enforced beats Block Inheritance.** A Domain Administrator can Enforce a policy so lower-level OU administrators cannot block it.

> ⚠ **THE EXCEPTION — easy mark to lose.** When **two Enforced GPOs conflict, the one applied EARLIEST
> wins** — i.e. the one **highest in LSDOU** (Site beats Domain beats OU). This **inverts** the normal
> "last applied wins" rule. It is the lecturer's own stated answer (`kb/14` conflict #2) and is genuine
> Windows behaviour. **Follow it.**

**Best practice to avoid complexity:** limit the number of GPOs (can a single domain policy apply to all?) and **minimise the use of Block Inheritance and Enforced**.

## Advanced Scoping
- **Security Filtering** — limits the scope of a GPO to specific **users, computers, or security groups** rather than everyone in a linked OU. (GPO → **Scope** tab → *Security Filtering*. The target needs **Read** + **Apply group policy** permissions.)
- **WMI Filtering** — narrows GPO application based on **hardware/OS attributes** queried via WMI. A GPO applies only if the WMI query returns true.
- **Item-level targeting** — (Group Policy Preferences) narrows individual preference items by group membership, OS, IP range, etc.

### WMI Filter example (Practical 3-5 — memorise this)
```
Name:        Win10WMIFilter
Description: Only match with Windows 10.* systems.
Namespace:   root\CIMv2      (the default namespace)
Query:       select * from Win32_OperatingSystem where Version like "10.%"
```
> Note: `10.%` matches **Windows 10, Windows 11, Windows Server 2019 and Windows Server 2022** — they all report kernel version 10.x. To distinguish a *client* from a *server*, add `and ProductType = 1` (1 = workstation, 2 = domain controller, 3 = member server).

Apply it: GPMC → select the GPO → **Scope** tab → **WMI Filtering** dropdown → choose the filter.
Verify: `GPRESULT /R` on the target shows the GPO under **"The following GPOs were not applied because they were filtered out"** with reason **WMI Filter**.

## Starter GPOs — reusable GPO templates
*(Added 2026-08-05 after a graded quiz asked about this and the KB had no entry.)*

A **Starter GPO** is a **template** used as the baseline when creating new GPOs, so a standard set of
settings does not have to be re-configured every time.

- Stored in a **`StarterGPOs`** folder in **SYSVOL**, created the first time you click
  *Create Starter GPOs Folder* in GPMC.
- **Contains Administrative Template policy settings only** — it cannot carry Security Settings,
  Software Installation, or Preferences. *(If a question implies a baseline of "security settings and
  administrative templates", Starter GPO is still the intended answer among typical options — but
  the strictly correct scope is Administrative Templates.)*
- Can be **exported to / imported from a `.cab` file** to move baselines between domains.
- Microsoft ships downloadable Starter GPOs for client baselines.

**Create a GPO from one:** GPMC → right-click **Group Policy Objects** → **New** → give it a name →
choose the template in the **Source Starter GPO** dropdown → OK.
**Manage them:** GPMC → **Starter GPOs** node → *New / Edit / Save as Cab / Load Cab*.

> **Do not confuse with:** *Group Policy Preferences* (unmanaged, changeable-by-user settings such as
> drive maps and shortcuts), *WMI filters* (scope by OS/hardware query), or *RSoP* (a reporting tool).

## Software Installation — deploying applications by GPO
*(Added 2026-08-05 — same gap.)*

Path: `Computer Configuration` **or** `User Configuration` → **Policies** → **Software Settings** →
**Software Installation** → right-click → **New → Package…** → select an **`.msi`** on a **UNC path**
(e.g. `\\server\share\app.msi` — never a local path, clients must reach it) → choose a deployment method.

| Method | Where | Behaviour |
|---|---|---|
| **Assigned to a computer** | Computer Configuration | Installs **at startup**, for every user of that machine. Cannot be uninstalled by users. |
| **Assigned to a user** | User Configuration | **Advertised at logon** — appears on Start menu / installs on first use (or fully installs at logon if *Install this application at logon* is ticked). Follows the user to any domain machine. |
| **Published to a user** | User Configuration | Optional — appears in *Programs and Features → Install a program from the network*. **Not available for computers.** |

- Requires **Windows Installer (`.msi`)** packages; `.exe` installers need repackaging or a
  **`.zap`** file (published-only, no elevation, no rollback).
- Removal: right-click the package → **All Tasks → Remove** → *Immediately uninstall* (forced) or
  *Allow users to continue to use* (orphaned).
- **Answer shape for "install automatically when a Finance user logs on":** *Group Policy
  **Software Installation**, with the application **assigned** under **User Configuration** in a GPO
  linked to the Finance OU.*
| Command | Purpose |
|---|---|
| **`gpupdate`** | Refresh policy (only changed settings) |
| **`gpupdate /force`** | **Reapply ALL policy settings**, bypassing the refresh cycle |
| **`gpupdate /force /boot`** | Force restart if needed to apply |
| **`gpupdate /target:computer`** / `/target:user` | Refresh only one section |
| **`gpresult /r`** | Summary of applied/filtered GPOs and security group membership |
| **`gpresult /r /v`** | Verbose — shows actual settings (**run elevated** to see computer settings) |
| **`gpresult /h report.html`** | Generate an HTML report — open in a browser |
| **`gpresult /scope computer /v`** | Only computer-side results |
| **`rsop.msc`** | Resultant Set of Policy MMC — GUI view of effective settings |
| GPMC → **Group Policy Results Wizard** | Run RSoP **remotely** against another computer + user |
| GPMC → **Group Policy Modeling Wizard** | "What-if" simulation before deploying |

**Group Policy refresh timing (exam question — memorise):**
- **Domain members (workstations/member servers): every 90 minutes plus a random offset of 0–30 minutes** (so 90–120 min).
- **Domain Controllers: every 5 minutes.**
- Also applied at **computer startup** (Computer Configuration) and **user logon** (User Configuration).
- Configurable via **Computer Configuration → Policies → Administrative Templates → System → Group Policy → "Set Group Policy refresh interval for computers"** (and the corresponding one for users / for domain controllers).
- **AD/SYSVOL replication between DCs**: within a site, change notification means replication starts in **~15 seconds** and reaches all DCs in the site within about a minute; between sites it follows the **site link schedule/interval (default 180 minutes)**, configurable in **Active Directory Sites and Services**.

**Three events that trigger Computer Configuration settings to apply** (tutorial 3 checklist): (1) computer **startup/boot**, (2) the **background refresh cycle** (90–120 min), (3) a manual **`gpupdate /force`**. *(Also: a DC's 5-minute cycle, and re-establishing a network link to a DC.)*

## Group Policy Results Wizard (Practical 3-7)
GPMC → right-click **Group Policy Results** → **Group Policy Results Wizard** → choose **"Another Computer"** and enter the name (e.g. `Server1`) → select the user (e.g. `SMW\Mgr1`) → report generated.

## Account Policies — the Three Pillars
Located at **Computer Configuration → Policies → Windows Settings → Security Settings → Account Policies**. Normally set in the **Default Domain Policy** (they only take effect domain-wide from there).

### 1. Password Policy
| Setting | Meaning | CIS/lab value |
|---|---|---|
| **Enforce password history** | How many unique passwords before one can be reused | **24 passwords remembered** |
| **Maximum password age** | Days a password is valid before reset required | **60 days** (also seen: 42) |
| **Minimum password age** | Prevents immediately changing a password back to an old one | **1 day** |
| **Minimum password length** | Characters required | **14 characters** (modern recommendation) |
| **Password must meet complexity requirements** | Mixed character classes, no username | **Enabled** |
| **Store passwords using reversible encryption** | Stores recoverable passwords | **Disabled** (must always be disabled) |

**Modern guidance:** NIST and Microsoft suggest moving toward **longer passphrases** and **removing periodic reset requirements** unless a compromise is suspected.

### 2. Account Lockout Policy
| Setting | Meaning | Best practice |
|---|---|---|
| **Account lockout threshold** | Number of failed login attempts before the account is disabled | **5 attempts** |
| **Account lockout duration** | How long the account stays locked. **0 = admin must manually unlock** | 15 or 30 minutes (auto-unlock reduces help-desk calls) |
| **Reset account lockout counter after** | Timeframe in which the failed attempts must occur to trigger a lockout | Should generally **align with the lockout duration** |

**Mitigating DoS:** balance strict thresholds against the risk of an attacker **intentionally locking out legitimate users** across the domain.

### 3. Kerberos Policy
Sets limits for **ticket lifetimes** and **clock synchronisation** within the domain.
- Kerberos uses **tickets exchanged** between the client requesting logon/network access and the server or AD that grants access.
- Once a user is authenticated, the Kerberos **ticket-granting service** grants a **service ticket** to that computer, good for the **duration of the logon session**.
- Uses **AES** encryption.
- **When AD is installed, the account policies enable Kerberos. When AD is NOT installed, the default authentication is NTLMv2.**
- Settings: *Maximum lifetime for user ticket* (default 10 hrs), *Maximum lifetime for service ticket*, *Maximum lifetime for user ticket renewal* (7 days), **Maximum tolerance for computer clock synchronization (default 5 minutes)**, *Enforce user logon restrictions*.

## Fine-Grained Password Policies (FGPP)
- Available since **Windows Server 2008** AD. Before that, **only one password policy per domain** (the Default Domain Policy) was possible.
- Allow **different password/lockout requirements for different users or groups**.
- **Use cases:** stricter requirements for privileged accounts (Domain Admins) while allowing more lenient settings for service accounts or shared "shop floor" computers.
- Implemented as **Password Settings Objects (PSOs)** created in the **Active Directory Administrative Center (ADAC)** — **not** through traditional GPOs.
- A PSO is **linked to a global security group** (or directly to a user).
- **Precedence:** a user may be in multiple groups with different PSOs; each PSO has a **precedence number** and the policy with the **LOWEST number (highest precedence) wins**. A PSO applied *directly to a user* always beats any group-linked PSO.
- Requires the domain functional level to be Windows Server 2008 or higher.
- **Lab 1-15 values:** length = 6, complexity = No, history = 3, account lockout = None; linked to the **GlobalMgrs** group; verified by logging in as **Mgr1** and changing the password.

PowerShell:
```powershell
New-ADFineGrainedPasswordPolicy -Name "MgrPSO" -Precedence 10 `
  -MinPasswordLength 6 -ComplexityEnabled $false -PasswordHistoryCount 3 `
  -LockoutThreshold 0
Add-ADFineGrainedPasswordPolicySubject -Identity "MgrPSO" -Subjects "GlobalMgrs"
Get-ADFineGrainedPasswordPolicy -Filter *
Get-ADUserResultantPasswordPolicy -Identity Mgr1
```

### ⭐ A PSO REPLACES the domain policy — it does not merge
*(Added 2026-08-12 — a mock EST turned on exactly this.)*
A PSO supplies the **complete** password **and** lockout policy for its subjects. The settings it does
not carry over are **not inherited from the Default Domain Policy** — they come from the PSO's own
values (or the creating cmdlet's defaults). So a PSO created only to change the lockout threshold will
**silently change minimum length, complexity, history and ages too**.
> **Always set every attribute explicitly to match `Get-ADDefaultDomainPasswordPolicy`,** and change
> only the one the question asks for. Then "what minimum length applies to that group?" = the PSO's value.

## ⭐ Account Policies: domain accounts vs LOCAL (SAM) accounts
*(Added 2026-08-12 — the highest-value distinction in an account-policy question.)*

| GPO linked at… | Account Policy affects |
|---|---|
| **Domain** (normally Default Domain Policy) | **Domain accounts** — the one and only domain account policy. It is *also* inherited by member computers, so it becomes their **local SAM** policy too unless overridden lower down. |
| **An OU containing COMPUTER objects** | **Only the local SAM database** of those computers. It has **no effect whatsoever on domain accounts**, even for users logging on to those machines. |
| **Domain Controllers OU** | Irrelevant for local accounts — promotion removes the local SAM (only DSRM remains). |

**Consequences worth marks:**
- You **cannot** give a subset of *domain* users a different password/lockout policy with a GPO. That is
  what **FGPP/PSO** is for.
- You **can** give different *local* account policies to different machines — link different Account
  Policy GPOs to different computer OUs.
- To set a local-account policy that differs from the domain baseline, the GPO **must be linked to an OU,
  never at the domain root** — a domain-linked Account Policy redefines the *domain* policy.
- **A GPO cannot be linked to a container.** Computers sitting in the default `CN=Computers` container
  receive only the Default Domain Policy. Move them into OUs, or redirect with **`redircmp`**.
- Verify locally with **`net accounts`** or `secpol.msc → Account Policies → Password Policy`; verify the
  domain with `Get-ADDefaultDomainPasswordPolicy`; verify a user's effective policy with
  `Get-ADUserResultantPasswordPolicy`.

## Local Policies (inside Security Settings)
### User Rights Assignment
See `kb/04` for the Privileges vs Logon rights split. Key exam examples:
- **Privileges:** *Add workstations to domain · Back up files and directories · Change the system time · Shut down the system*
- **Logon rights:** *Access this computer from the network · Allow log on locally · Deny logon as a service · Deny logon locally*

> **Practical 1-11:** By default, only a handful of accounts may **Allow log on locally** on a Domain Controller (Administrators, Account/Backup/Print/Server Operators). Normal domain users **cannot** log on to a DC — "security by default". To grant it: edit the **Default Domain Controller Policy** (NOT the Default Domain Policy) → Computer Configuration → Policies → Windows Settings → Security Settings → Local Policies → **User Rights Assignment** → **Allow log on locally** → Add User or Group.

### Security Options
Granular security-related settings, divided into categories:
**Accounts · Audit · Domain controller · Interactive logon · Network security · Recovery console · Shutdown · System settings · User Account Control**

Examples used in the labs:
- **Interactive logon: Message text for users attempting to log on** → *"Unauthorised access is strictly prohibited and will be investigated. Your activities may be monitored and logged."*
- **Interactive logon: Message title for users attempting to log on** → *"Legal Notice"*
- **Interactive logon: Number of previous logons to cache (in case domain controller is not available)** → **5**
  - *(Practical 3-3 test: disconnect the NIC; users who have never logged on to that machine get **"no logon servers available"**, but a user whose logon is cached — e.g. Mgr1 — can still log in.)*
- **Interactive logon: Display user information when the session is locked** → *Do not display user information*
- Other exam-worthy ones: *require smart card for login*, *Do not display last signed-in username*.

### Restricted Groups
Centrally govern membership in built-in **local groups** (e.g. the local Administrators group), ensuring only authorised accounts have elevated rights. Any member not listed in the policy is **removed** at refresh.

## Audit Policy (Auditing and Tracking Security Events)
- The **Audit Policy** defines which events Windows records in its **security logs**. Key categories: **logon events, object access (files and folders), policy changes**, account management, privilege use, process tracking, directory service access, system events.
- **To audit resource access you must configure a SACL** on the specific file/folder — it determines what type of event (**Success, Failure, or both**) generates an entry in the Security log.
  - Two-step process: (1) enable the audit *category* in Group Policy, (2) set the **SACL** on the object (file Properties → Security → Advanced → **Auditing** tab).
- **Object Access Auditing** — track activity on sensitive data, e.g. record each time a file in a financial folder is modified.
- **Event Logging Policies** — use GPOs to define **maximum log size and retention** settings so critical security data isn't overwritten too quickly.
- **Expression-Based Audit Policies** — targeted audit policies using expressions based on user, computer and resource claims (e.g. auditing access only for contractors). Part of Dynamic Access Control.
- **Advanced Audit Policy Configuration** offers ~60 granular subcategories instead of the 9 basic categories.

## Practical 3 Lab Recipes (quick reference)
**Create + link a GPO:** GPMC → right-click the OU → **"Create a GPO in this domain, and Link it here…"** → name it → right-click → **Edit**.
**Link an existing GPO:** right-click the OU → **Link an Existing GPO** → select it.
**Block inheritance:** right-click the OU → **Block Inheritance**.
**Enforce:** right-click the GPO *link* → **Enforced**.

**CIS Password Policy GPO (Lab 3-8) path:**
`Computer Configuration → Policies → Windows Settings → Security Settings → Account Policies → Password Policy`

**Verify on the client:** `gpupdate /force` → `rsop.msc` → `gpresult /h report.html` → `secpol.msc` (Local Security Policy) → test password changes → **Event Viewer → Windows Logs → Security**.
