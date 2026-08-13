# 04 — User Accounts, Security Groups, Permissions, EFS
Source: Lecture 2 (Part 2), Lecture 3 recap, Practical 1/2, Tutorial 2

## Account Types
| Type | Stored in | Scope |
|---|---|---|
| **Local user account** | The **Security Accounts Manager (SAM)** database on that standalone server/workstation | Rights and permissions **only on that specific machine** |
| **Domain user account** | **Active Directory**, managed with **Active Directory Users and Computers (ADUC)** | Valid on **all computers in the domain** |

- Login syntax in the labs: local = **`.\locadmin`** · domain = **`dcadmin@smw.soc.com`** (UPN) or **`SMW\dcadmin`** (NetBIOS).
- **Domain users can log into any computer in the domain EXCEPT the domain controller** by default (see User Rights Assignment, below).

**Default local accounts:** **Administrator** (full rights) and **Guest** (minimal rights, **disabled by default** for security).
**Default local groups:** Administrators, Users (non-administrative tasks), Backup Operators, etc.

**Management interfaces for local accounts:**
- **Local Users and Groups MMC snap-in** (`lusrmgr.msc`)
- Settings → Accounts
- PowerShell: `New-LocalUser`, `Get-LocalUser`, `Add-LocalGroupMember`

**Best practice:** **rename the default Administrator account** and **disable it** once a new, uniquely-named administrative account exists — reduces the attack surface. (Lab: `locadmin` → renamed to `dcadmin`.)

> **Disable vs Delete an account** (tutorial 2): **Disabling** keeps the object and its **SID**, so group memberships, file ownership and permissions, and encrypted/EFS data references are preserved — the account can be re-enabled or handed to a replacement. **Deleting** destroys the SID permanently; recreating an account with the same name generates a **new SID**, so all previous permissions and EFS access are lost. Standard practice on staff departure is *disable → move to a holding OU → delete after a retention period*.

### ⭐ A Domain Controller has NO usable local accounts
*(Added 2026-08-12 — a mock EST MCQ turned entirely on this.)*
**Promoting a server to a DC removes the local SAM database.** The former local Administrator becomes
the **domain** Administrator. Afterwards:
- `Administrator@domain.tld` (UPN), `DOMAIN\Administrator` (NetBIOS) and even **`.\Administrator`** all
  resolve to the **domain** account. There is no local account to log on to.
- The **only** local-ish account left is the **DSRM account** (password set during promotion,
  `!QWER4321` in the labs), and it is usable **only in Directory Services Restore Mode** — or after
  `dsrmadminlogonbehavior` is deliberately changed.
- Consequence for account policy questions: **local-account policies (Account Policies in an OU-linked
  GPO) are meaningless on a DC.** See `kb/05`.
> **Answer shape for "which login ID logs you on to a local admin account on a DC?" → *none of them*.**

### ⭐ Machine account passwords and "the trust relationship has failed"
*(Added 2026-08-12 — mock EST MCQ.)*
Every domain-joined computer holds a **computer account** whose password it **rotates automatically
every 30 days**. AD keeps the **current and previous** password only. A machine that is **off or
disconnected long enough for its stored password to fall two changes behind** (or one restored from an
old snapshot/image) loses its **secure channel**, and logon fails with:
> *"The trust relationship between this workstation and the primary domain has failed."*

| Fix | Notes |
|---|---|
| **Reset the computer account, then remove from the domain and rejoin** | The classic taught answer — always works |
| `Test-ComputerSecureChannel -Repair -Credential <domain admin>` | Modern one-liner, no rejoin needed |
| `Reset-ComputerMachinePassword -Credential <domain admin>` | Same idea |
| ❌ *Disable then re-enable the computer account in ADUC* | **Does not fix it** — a common distractor |
| ❌ *gpupdate /force* / Windows Update | **Does not fix it** — no secure channel to run over |

### Roaming user profiles
Stored on a **network share** (e.g. `\\server\profiles$`) and **copied down at logon and back up at
logoff**, so the user's desktop follows them to any domain machine. Set per user in
**ADUC → user Properties → Profile tab → Profile path**. Of the common AD services, this is the one that
**mainly relies on network shares to function** (Global Catalog replication uses RPC; File and Storage
Services *provides* shares rather than depending on them).

## Organisational Units and Delegation
- OUs act as containers (like folders) to group leaf objects for easier administration.
- Allow delegation — e.g. letting a specific team manage only the "Marketing" users.
- OUs are the **primary targets for Group Policy Objects**.
- **Delegation of Control Wizard:** right-click the OU → **Delegate Control** → Next → **Add** → Advanced → Find Now → select the user/group → Next → tick the tasks (e.g. **"Reset user passwords and force password change at next logon"**) → Next → Finish.

## Security Groups — Scope
Types: **Domain Local**, **Global**, **Universal**. All three can be **Security** or **Distribution** groups.
- **Security groups** — enable access to resources on a standalone server or in AD (can be given permissions).
- **Distribution groups** — for e-mail or telephone lists / mass distribution of information (**cannot** be given permissions).

| Scope | Can contain | Used for |
|---|---|---|
| **Domain Local** | Users, global groups, universal groups from any domain in the forest | **Providing access to resources in a specific domain**. Used when AD is deployed to manage resources in a domain. |
| **Global** | User accounts and other global groups **from a single domain** (its own) | **Holding accounts**. Can be a member of a domain local group in the same or another domain. |
| **Universal** | User accounts from **any** domain, global groups from any domain, other universal groups | **Providing extensive access to resources — spans domains** |

- A **Global group can be converted to a Universal group** *if it is not nested inside another global group or universal group*.
- Group attributes to know (tutorial 2): **Scope** (the domain in which the group exists), **Membership capabilities** (what AD object types can be its members), **Permissions** (resource permissions granted to the group).

### Guidelines (lecture 2 slide 30)
- Use **global groups to hold accounts** as members.
- Use **domain local groups to provide access to resources** in a specific domain.
- Use **universal groups to provide extensive access** to resources.

### AGDLP Strategy (Microsoft's recommended approach — memorise)
**A**ccounts → **G**lobal groups → **D**omain **L**ocal groups → **P**ermissions
> Nest **Accounts** into **Global** groups, then those into **Domain Local** groups, and finally assign **Permissions** to the domain local groups.
(Extended form in a multi-forest/universal design: **AGUDLP** — Accounts → Global → Universal → Domain Local → Permissions.)

This is exactly the lab pattern: `Mgr1` (account) → `GlobalMgrs` (global) → `DomainMgrs` / `DLMgrs` (domain local) → permission on a folder.

## Account Controls & Security Principles
- **Principle of Least Privilege (PoLP)** — users are granted only the **minimum set of privileges necessary** to perform their job functions.
- **User Account Control (UAC)** — prompts for confirmation or admin credentials before tasks requiring elevated privileges; stops malware making unauthorised changes. Keeps the user running in **standard user mode** to more fully insulate the kernel and keep OS/desktop files stabilised. **Administrator Approval Mode** prevents malware or an intruder acquiring control through a back door without the administrator knowing.
- **Multi-Factor Authentication (MFA)** — adds validation layers beyond the password. **Microsoft: MFA can prevent over 99.9% of account compromise attacks.**

## Password Policies
- **Default Domain Policy** — sets **global** requirements (length, complexity, age) for **all users in the domain**.
- **Fine-Grained Password Policies (FGPP)** — apply **different** requirements to specific **global security groups** (see `kb/05-group-policy.md` for detail). Created as **Password Settings Objects (PSOs)** in the **Active Directory Administrative Center (ADAC)**, *not* through traditional GPOs.

## User Rights vs Permissions (tutorial 2 Part B — key distinction)
- **User Rights** = what a user can **do to the system** (system-wide actions), assigned via **Group Policy → User Rights Assignment**. Two categories:
  - **Privileges** — relate to the ability to manage server or AD functions. Examples: *Add workstations to domain, Back up files and directories, Change the system time, Shut down the system.*
  - **Logon rights** — relate to how accounts, computers and services are accessed. Examples: *Access this computer from the network, Allow log on locally, Deny logon as a service, Deny logon locally.*
- **Permissions** = what a user can **do to an object** (a file, folder, printer, AD object), stored in that object's **DACL**.

## File and Folder Security

### File systems and attributes
- Windows Server 2022 primarily uses **NTFS** and **ReFS**; both support advanced security features like permissions and quotas.
- **Basic attributes:** read-only, hidden (General tab of file properties).
- **NTFS advanced/extended attributes** (General tab → **Advanced** button): **archive, index, compress, encrypt**.
  - **Archive** — indicates the folder/file needs backing up because it is new or changed.
  - **Compress** — stores the folder and contents in compressed format. **Saves space but increases CPU overhead** to open and copy files.
  - **Encrypt** — protects folders/files so **only the user who encrypted them can read them**; uses **EFS** (Encrypting File System).

### EFS (Encrypting File System)
- **EFS uses both symmetric and asymmetric encryption techniques.** (A symmetric FEK encrypts the file; the FEK is then encrypted with the user's public key.)
- When you **move an encrypted file to another folder on the same computer, it remains encrypted, even if renamed**.
- Practical: Folder Properties → General → **Advanced** → tick **"Encrypt contents to secure data"** → OK → Apply → choose **"Apply changes to this folder, subfolders and files"**. The folder/file shows a **padlock** icon.
- **`cipher` command** (CLI equivalent):
  | Command | Effect |
  |---|---|
  | `cipher` | Display EFS status of files in the current directory |
  | `cipher /e <path>` | **Encrypt** the folder/file |
  | `cipher /d <path>` | **Decrypt** the folder/file |
  | `cipher /s:<dir>` | Apply the operation to all subdirectories |
  | `cipher /a` | Apply to files as well as directories |
  | `cipher /w:<dir>` | **Wipe** — overwrites deleted data on the volume so it cannot be recovered. *(Practical 2-3a reflection answer: `-W`/`/W` securely erases free space; it does not touch existing files.)* |
  | `cipher /u` | Update encrypted files to the current user's key |
  | `cipher /r:<name>` | Generate an EFS recovery agent key and certificate |

### NTFS Permissions
- **Permissions control access to an object** such as a folder or file. Configuring permissions = configuring that object's **DACL** of security descriptors.
- **Basic (standard) NTFS permissions:** Full control · Modify · Read & execute · List folder contents · Read · Write.
- **Advanced/special permissions** (from the Advanced button): Traverse folder/execute file, List folder/read data, Read attributes, Read extended attributes, **Create files/write data**, **Create folders/append data**, Write attributes, Write extended attributes, **Delete subfolders and files**, **Delete**, Read permissions, Change permissions, Take ownership.
- **Inheritance:** by default, permissions set on a **parent folder are inherited** by all files and subfolders inside it. Inherited entries appear **greyed out/deactivated**.
  - **Disable inheritance** (Advanced Security Settings → *Disable inheritance*) offers two choices: **convert inherited permissions into explicit permissions** on this object, or **remove all inherited permissions**.
- **"Apply these permissions to objects and/or containers within this container only"** — the permission entry applies to the **immediate children** of this container only and is **not propagated further down** the tree (and does not apply to the container itself).

### Rules for Effective Permissions (exam-critical)
1. **Permissions are cumulative** — a user gets the **union** of all permissions from all their group memberships plus explicit user permissions.
2. **DENY overrides ALLOW.** An explicit Deny beats any Allow at the same level. *(This is Practical 2-3e: `newManager` is in both `GlobalMgrs`→`DLMgrs` (Full Control) and `GlobalStaff`→`DLStaff`; adding **Deny Read** to `DLStaff` blocks `newManager` entirely, even though `DLMgrs` grants Full Control.)*
3. **Explicit permissions override inherited permissions** — an inherited Deny is beaten by an explicit Allow on the object itself.
   - Precedence order (highest first): Explicit Deny → Explicit Allow → Inherited Deny → Inherited Allow.
4. **Combining Share + NTFS permissions: the MOST RESTRICTIVE wins.**
5. **File permissions override folder permissions.**
- **Troubleshooting:** use the **Effective Access** tab in **Advanced Security Settings** to calculate a user's actual permissions after group memberships and inheritance.

### Share Permissions and Sharing
- **Protocols:** **SMB** (Server Message Block) is the default for Windows clients; **NFS** (Network File System) typically for UNIX/Linux integration.
- **UNC path syntax:** **`\\servername\sharedfoldername`**
- **Share permission levels:**
  | Permission | Allows |
  |---|---|
  | **Read** | View file and subfolder names, read data in files, run programs |
  | **Change** | Everything in Read, **plus** add files and subfolders, change data in files, delete subfolders and files |
  | **Full Control** | Everything in Read and Change, **plus** change permissions (for NTFS files and folders only) |
  | **Owner** | Automatically assigned to the share owner; same effective permission as Full Control |
- Simple-sharing permission levels seen in the GUI: **Read** (Reader), **Read/Write** (Co-owner), **Owner**.
- **When a user accesses a file via a network share, Windows evaluates BOTH share permissions and NTFS permissions — the most restrictive applies.**
- Configure via the **Sharing** tab → **Share…** (simple) or **Advanced Sharing** → *Share this folder* → **Permissions** / **Caching** (offline files).
- **Only administrators can create shares on a domain server.**
- **Network Discovery** and **File and Printer Sharing** must be turned on (Network and Sharing Center / firewall rules) for shares to be browsable.

### Publishing a Shared Folder in AD
ADUC → right-click **Users** (or an OU) → **New** → **Shared Folder** → enter a name and the **UNC network path** → OK.
Clients find it via File Explorer → Network → **Search Active Directory**.
- **Pros:** central discoverability, searchable by keyword/description, decoupled from remembering server names, can be delegated per-OU.
- **Cons:** the AD object is only a *pointer* — it does **not** move with the share, so if the share is moved/renamed the published object becomes a broken link and must be maintained manually; it also exposes an inventory of shares to any authenticated user.

## Resource Access Troubleshooting
- **Drive Maps** — Group Policy can automatically map network drives for users based on department or OU (Group Policy Preferences).
- **`Test-NetConnection -ComputerName <srv> -Port 445`** — verify SMB connectivity / that firewalls are not blocking access.
- **Common causes of access problems:** conflicting group memberships (a **Deny** overriding an **Allow**), or **misconfigured DNS resource records** preventing clients from locating the file server.

## Useful PowerShell
```powershell
# Local accounts
Get-LocalUser ; Get-LocalGroup ; Get-LocalGroupMember -Group Administrators

# Domain accounts / groups (RSAT ActiveDirectory module)
Get-ADUser -Filter * -Properties *
Get-ADGroup -Filter *
Get-ADGroupMember -Identity "Domain Admins"
Get-ADPrincipalGroupMembership -Identity Mgr1
New-ADUser -Name "User1" -SamAccountName User1 -AccountPassword (Read-Host -AsSecureString) -Enabled $true
New-ADGroup -Name GlobalMgrs -GroupScope Global -GroupCategory Security
Add-ADGroupMember -Identity GlobalMgrs -Members Mgr1

# Permissions
Get-Acl C:\Folder | Format-List
(Get-Acl C:\Folder).Access
icacls C:\Folder
Get-SmbShare ; Get-SmbShareAccess -Name <share>
```
