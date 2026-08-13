# 15 — EST Focus Topics (the lecturer's revision list, answered)

Maps 1:1 to the official revision tips. **If a question matches a heading here, this is the fastest
route to the answer.** GUI paths are cross-checked against `kb/13-gui-paths.md`.

---
# TOPIC 1–3

## 1. Managing Best Practice Analyzer (BPA) within Server Manager
**GUI:** `Server Manager → Local Server` (or a role page e.g. AD DS) → scroll right pane to
**Best Practices Analyzer** → **TASKS** ▾ → **Start BPA Scan**. Results filterable by severity.

**Severity levels:** **Information** (complies, change recommended) · **Warning** (complies under
current conditions, may not if they change) · **Error** (does not meet best practice, expect problems).

**Categories:** Configuration · Pre-deployment · Post-deployment · Performance · BPA Prerequisites.

**When to run** (lecturer's wording): after initial installation, after role/feature changes, and
**periodically** — to pick up updated Microsoft recommendations and to detect **unexpected or
unauthorised configuration changes**.

**PowerShell:**
```powershell
Get-BpaModel                                    # list installed BPA models + IDs
Invoke-BpaModel -ModelId Microsoft/Windows/DirectoryServices
Get-BpaResult  -ModelId Microsoft/Windows/DirectoryServices |
    Where-Object Severity -ne 'Information' | Select Severity,Title,Problem,Resolution
Get-BpaResult -ModelId <id> | Group-Object Severity -NoElement   # quick counts
```
Common ModelIds: `Microsoft/Windows/DirectoryServices`, `.../DNSServer`, `.../DHCPServer`,
`.../CertificateServices`, `.../UpdateServices`, `.../WebServer`.

## 2. Windows Registry root keys
| Root key | Abbrev | Contents |
|---|---|---|
| **HKEY_LOCAL_MACHINE** | HKLM | All **hardware** components — CPU, disk drives, NICs, optical drives; plus system-wide software/config |
| **HKEY_CURRENT_USER** | HKCU | **Desktop setup for the account presently signed into the server console** |
| **HKEY_USERS** | HKU | **Profile information for each user** who has logged onto the computer |
| **HKEY_CLASSES_ROOT** | HKCR | Associates **file extensions with programs** |
| **HKEY_CURRENT_CONFIG** | HKCC | Information about the **current hardware profile** |

Structure = **keys → subkeys → entries** (an entry is a data parameter). Launch with **`regedit`**.
Value types: REG_SZ, REG_EXPAND_SZ, REG_BINARY, REG_DWORD, REG_QWORD, REG_MULTI_SZ.
**Relationship to AD:** GPOs stored in AD are retrieved by clients and applied by **translating them
into corresponding registry settings**, overriding local values (see `kb/14`, the accepted answer).

## 3. Purpose and function of User Account Control (UAC)
**Purpose:** keep the user running in **standard user mode** even when logged on as an administrator,
so that elevation is explicit and malware cannot silently make system changes.

**Function / mechanism:**
- At logon an admin receives **two tokens**: a **filtered standard-user token** (used by default) and a
  **full administrator token** (used only after elevation). This is *token filtering*.
- Any action needing elevation triggers a **consent prompt** (admin) or **credential prompt** (standard user), shown on the **secure desktop**.
- **Administrator Approval Mode** — prevents malware or an intruder acquiring control **through a back door without the administrator knowing**.
- Goals from the lecture: **more fully insulate the kernel**, and **keep operating system and desktop files stabilized**.

**Where configured:** Control Panel → *Change User Account Control settings* (4 slider levels), or GPO
`Computer Configuration → Policies → Windows Settings → Security Settings → Local Policies → Security Options`
→ the **User Account Control:** settings, notably:
- *Run all administrators in Admin Approval Mode* (`EnableLUA`) — the master switch
- *Behavior of the elevation prompt for administrators in Admin Approval Mode*
- *Detect application installations and prompt for elevation*
- *Admin Approval Mode for the Built-in Administrator account*

> **Practical relevance:** UAC token filtering is exactly why `vmrun` may return non-elevated in the
> exam VM. Check the collector header for `Elevated=True/False`.

## 4. Verifying Forest and Domain Functional Levels
**GUI (either works):**
- `Server Manager → Tools → Active Directory Domains and Trusts` → right-click the **domain** → **Properties** → *General* tab shows both the **domain functional level** and **forest functional level**. (The **Raise…** dialogs also display the current level.)
- `ADUC` → right-click the **domain** → **Properties** → *General* tab.
- **ADAC** → select the domain → the overview pane shows both.

**PowerShell:**
```powershell
Get-ADDomain | Select-Object DNSRoot,DomainMode
Get-ADForest | Select-Object Name,ForestMode
(Get-ADDomain).DomainMode      # e.g. Windows2016Domain
(Get-ADForest).ForestMode      # e.g. Windows2012Forest
Get-ADDomain, (Get-ADForest) | Format-List *Mode*
```
**Raising (one-way, irreversible):**
```powershell
Set-ADDomainMode -Identity smw.org -DomainMode Windows2016Domain
Set-ADForestMode -Identity smw.org -ForestMode Windows2016Forest
```
Lab path: created at **Windows Server 2012**, raised to **Windows Server 2016**.
*(Ethan's own DC reads DomainMode `Windows2016Domain`, ForestMode `Windows2012Forest` — note they can differ.)*

## 5. Managing User Object properties in ADUC
**Turn on `View → Advanced Features`** to reveal the **Object**, **Security** and **Attribute Editor** tabs.

**Tabs:** General · Address · **Account** · Profile · Telephones · Organization · **Member Of** ·
Dial-in · Environment · Sessions · Remote control · Remote Desktop Services Profile · COM+ ·
Published Certificates · Password Replication · **Object** · **Security** · **Attribute Editor**

**Account tab — the exam-relevant one:**
- **User logon name** (UPN, e.g. `Mgr1@smw.org`) and **User logon name (pre-Windows 2000)** (SAM, `SMW\Mgr1`)
- **Logon Hours…** — permitted days/times
- **Log On To…** — workstation restrictions (which computers this account may use)
- **Account expires** — Never / End of
- **Account options** checkboxes:
  *User must change password at next logon* · *User cannot change password* · **Password never expires** ·
  *Store password using reversible encryption* · **Account is disabled** · *Smart card is required for
  interactive logon* · *Account is sensitive and cannot be delegated* · *This account supports Kerberos
  AES 128/256 bit encryption* · *Do not require Kerberos preauthentication*

**Checking attributes with PowerShell:**
```powershell
Get-ADUser -Identity Mgr1 -Properties *                       # everything
Get-ADUser -Identity Mgr1 -Properties MemberOf,LastLogonDate,PasswordLastSet,PasswordNeverExpires,
    Enabled,AccountExpirationDate,LockedOut,UserPrincipalName,DistinguishedName | Format-List
Get-ADUser -Filter * -Properties PasswordNeverExpires | Where PasswordNeverExpires
Get-ADPrincipalGroupMembership Mgr1 | Select Name,GroupScope
Search-ADAccount -LockedOut ; Search-ADAccount -AccountDisabled ; Search-ADAccount -AccountExpired
Set-ADUser -Identity Mgr1 -Description 'Sales manager' -Department Sales -Title Manager
Set-ADUser -Identity Mgr1 -ChangePasswordAtLogon $true
Unlock-ADAccount -Identity Mgr1
Set-ADAccountPassword -Identity Mgr1 -Reset -NewPassword (Read-Host -AsSecureString)
```

## 6. Protecting an Organizational Unit (OU)
**What it is:** the **"Protect object from accidental deletion"** flag. It writes a **Deny ACE for
`Everyone`** on **Delete** and **Delete Subtree**, so the object cannot be deleted (or moved, since a
move is a delete+create) until the flag is cleared.

**GUI:**
- **On creation:** the *New Object – Organizational Unit* dialog has the checkbox **"Protect container from accidental deletion"** — **ticked by default**.
- **Afterwards:** ADUC → **View → Advanced Features** (essential — the tab is hidden otherwise) → right-click the OU → **Properties** → **Object** tab → tick/untick **Protect object from accidental deletion** → OK.
- **ADAC:** select the OU → *Properties* → the same checkbox under the object's general section.

**Symptom in the exam:** *"You do not have sufficient privileges to delete <OU>, or this object is
protected from accidental deletion."* → clear the checkbox first.

**PowerShell:**
```powershell
# check every OU's protection state
Get-ADOrganizationalUnit -Filter * -Properties ProtectedFromAccidentalDeletion |
    Select-Object Name,ProtectedFromAccidentalDeletion,DistinguishedName

# create protected
New-ADOrganizationalUnit -Name salesOU -Path "DC=smw,DC=org" -ProtectedFromAccidentalDeletion $true

# unprotect (then it can be deleted)
Set-ADOrganizationalUnit -Identity "OU=salesOU,DC=smw,DC=org" -ProtectedFromAccidentalDeletion $false
Remove-ADOrganizationalUnit -Identity "OU=salesOU,DC=smw,DC=org" -Confirm:$false

# protect every OU in the domain at once
Get-ADOrganizationalUnit -Filter * | Set-ADOrganizationalUnit -ProtectedFromAccidentalDeletion $true
```
Also applies to **user and computer objects** (`Set-ADUser`/`Set-ADComputer -ProtectedFromAccidentalDeletion`).

## 7. Creating and managing Users and Groups, and checking attributes
**Users — GUI:** ADUC → right-click the target OU/container → **New → User** → First/Last/Full name,
**User logon name** → Next → password + option checkboxes → Next → Finish.

**Groups — GUI:** ADUC → right-click container → **New → Group** → **Group name** → choose
**Group scope** (*Domain local / Global / Universal*) and **Group type** (*Security / Distribution*) → OK.
Membership: double-click the group → **Members** tab → **Add…** → *Advanced* → *Find Now*.

**Group scope quick table**
| Scope | Can contain | Use for |
|---|---|---|
| **Global** | Accounts + global groups **from its own domain** | **Holding accounts** by role |
| **Domain Local** | Accounts, global, universal groups from **any** domain in the forest | **Granting access to resources** in one domain |
| **Universal** | Accounts, global, universal groups from **any** domain | **Spanning domains** |

**AGDLP** — **A**ccounts → **G**lobal → **D**omain **L**ocal → **P**ermissions.

**PowerShell:**
```powershell
# create a user
$pw = Read-Host -AsSecureString
New-ADUser -Name "User1" -SamAccountName User1 -UserPrincipalName "User1@smw.org" `
  -Path "OU=salesOU,DC=smw,DC=org" -AccountPassword $pw -Enabled $true -ChangePasswordAtLogon $true

# create groups
New-ADGroup -Name GlobalMgrs -GroupScope Global      -GroupCategory Security -Path "CN=Users,DC=smw,DC=org"
New-ADGroup -Name DomainMgrs -GroupScope DomainLocal -GroupCategory Security

# nest per AGDLP and verify
Add-ADGroupMember -Identity GlobalMgrs -Members Mgr1
Add-ADGroupMember -Identity DomainMgrs -Members GlobalMgrs
Get-ADGroupMember -Identity DomainMgrs -Recursive | Select Name,objectClass

# check attributes
Get-ADGroup -Identity GlobalMgrs -Properties * | Format-List Name,GroupScope,GroupCategory,Members,Description
Get-ADGroup -Filter * | Select Name,GroupScope,GroupCategory | Sort GroupScope,Name
Get-ADUser -Filter * -Properties MemberOf | Select Name,@{n='Groups';e={($_.MemberOf -replace '^CN=([^,]+).*','$1') -join ', '}}
```
Counting (a likely short-answer): `(Get-ADUser -Filter *).Count`, `(Get-ADGroup -Filter *).Count`.

## 8. Fine-Grained Password Policies (FGPP) and Password Settings Objects (PSO)
**Concept:** the Default Domain Policy allows **one** password policy per domain. FGPP (since
**Windows Server 2008**) allows **different policies for different users/groups**, implemented as
**Password Settings Objects (PSOs)** — **not** GPOs.

**Requirements:** domain functional level **Windows Server 2008 or higher**; PSOs are linked to
**global security groups** (or directly to users). Stored in
`CN=Password Settings Container,CN=System,DC=<domain>`.

**Precedence:** each PSO has a **Precedence** number; **the LOWEST number wins**. A PSO applied
**directly to a user** always beats any group-linked PSO. Ties are broken by the **smallest GUID**.

**GUI (ADAC):** `Server Manager → Tools → Active Directory Administrative Center` → switch to
**Tree View** → expand the domain → **System** → **Password Settings Container** → right pane
**Tasks → New → Password Settings** → set *Name, Precedence, Minimum password length, Password must
meet complexity requirements, Enforce password history, Minimum/Maximum password age*, and the
**Account lockout** settings → under **Directly Applies To** click **Add…** and select the global
group → OK.

**Lab values (Practical 1-15):** length **6**, complexity **No**, history **3**, lockout **None**,
applied to **GlobalMgrs**, verified with **Mgr1**.

**PowerShell:**
```powershell
New-ADFineGrainedPasswordPolicy -Name "MgrPSO" -Precedence 10 `
  -MinPasswordLength 6 -ComplexityEnabled $false -PasswordHistoryCount 3 `
  -MinPasswordAge 0 -MaxPasswordAge 42 `
  -LockoutThreshold 0 -LockoutDuration 0 -LockoutObservationWindow 0

Add-ADFineGrainedPasswordPolicySubject -Identity "MgrPSO" -Subjects "GlobalMgrs"

Get-ADFineGrainedPasswordPolicy -Filter * |
  Select Name,Precedence,MinPasswordLength,ComplexityEnabled,PasswordHistoryCount,LockoutThreshold,AppliesTo
Get-ADFineGrainedPasswordPolicySubject -Identity "MgrPSO"

# which policy actually applies to a user  <-- the money command
Get-ADUserResultantPasswordPolicy -Identity Mgr1

# the domain default, for comparison
Get-ADDefaultDomainPasswordPolicy
```

## 9. Locating and configuring Security Settings
**Domain-wide (GPO):**
`GPMC → edit a GPO → Computer Configuration → Policies → Windows Settings → Security Settings`
| Node | Contains |
|---|---|
| **Account Policies** | Password Policy · Account Lockout Policy · Kerberos Policy |
| **Local Policies** | **Audit Policy** · **User Rights Assignment** · **Security Options** |
| **Event Log** | Log size and retention |
| **Restricted Groups** | Enforced membership of local groups |
| **System Services** | Startup type + permissions |
| **Registry / File System** | ACLs on keys and paths |
| **Windows Defender Firewall with Advanced Security** | Firewall + connection security rules |
| **Public Key Policies** | Auto-enrollment, trusted roots, EFS |
| **Software Restriction / AppLocker** | Application control |
| **IP Security Policies on Active Directory** | Legacy IPsec policies |
| **Advanced Audit Policy Configuration** | ~60 granular audit subcategories |

**Standalone machine:** **`secpol.msc`** (Local Security Policy) — same Account/Local Policies tree.
Wider local policy: **`gpedit.msc`**. Bulk-apply a baseline to a non-domain machine: **LGPO.exe** (SCT).

**Which GPO for what:** account policies must be set in a GPO linked at the **domain** level (normally
**Default Domain Policy**) to affect domain accounts. DC-specific rights (e.g. *Allow log on locally*)
go in the **Default Domain Controllers Policy**.

## 10. Identifying DNS record types
| Record | Purpose |
|---|---|
| **SOA** | Start of Authority — primary server, serial number, refresh/retry/expire/minimum TTL. One per zone. |
| **NS** | Name Server — the authoritative servers for the zone |
| **A** | Host → **IPv4** address |
| **AAAA** | Host → **IPv6** address |
| **PTR** | IP → hostname (**reverse lookup**, in `x.y.z.in-addr.arpa`) |
| **CNAME** | Alias → canonical name |
| **MX** | Mail exchanger (has a **preference/priority** value) |
| **SRV** | **Service locator** — `_service._protocol.name`; **critical for AD** |
| **TXT** | Arbitrary text — SPF, DKIM, domain verification |
| **SPF / DKIM / DMARC** | Email authentication (carried as TXT) |
| **DNSKEY / RRSIG / DS / NSEC** | **DNSSEC** records |
| **CAA** | Which CAs may issue certificates for the domain |

**AD-critical SRV records** (seen in Ethan's DC): `_ldap._tcp.dc._msdcs.<domain>`,
`_kerberos._tcp.dc._msdcs.<domain>`, `_ldap._tcp.<site>._sites.dc._msdcs.<domain>`, `_gc._tcp.<domain>`.
These live in the **`_msdcs.<domain>`** zone and are how clients find a DC — which is why a client's
**preferred DNS must point at the domain DNS server** to join a domain.

**Inspect:** `Get-DnsServerResourceRecord -ZoneName smw.org` · `Resolve-DnsName <name> -Type SRV` ·
`nslookup -type=SRV _ldap._tcp.dc._msdcs.smw.org`

## 11. Configuring DNS Scavenging
**What it does:** automatically deletes **stale dynamically-registered records**. Only records with a
**timestamp** are eligible — **manually created (static) records have timestamp 0 and are never scavenged**.

**Three intervals — know all three:**
| Setting | Default | Meaning |
|---|---|---|
| **No-refresh interval** | **7 days** | After a timestamp update, the record **cannot be refreshed** during this period (suppresses replication churn) |
| **Refresh interval** | **7 days** | Following the no-refresh period, the record **can be refreshed** |
| **Scavenging period** | **7 days** | How often the **server** actually runs the scavenging process |

**A record becomes eligible for deletion after No-refresh + Refresh = 14 days by default**, measured
from its last timestamp.

**Enable in three places (all needed):**
1. **Server level** — DNS Manager → right-click the **server** → **Properties** → **Advanced** tab →
   tick **Enable automatic scavenging of stale records** → set **Scavenging period**.
2. **Zone level** — right-click the **zone** → **Properties** → **General** tab → **Aging…** →
   tick **Scavenge stale resource records** → set **No-refresh** and **Refresh** intervals.
3. **Default for all zones** — right-click the **server** → **Set Aging/Scavenging for All Zones…**

**Manual run:** right-click the server → **Scavenge Stale Resource Records**.
**Timestamp visibility:** DNS Manager → **View → Advanced** shows the timestamp column.

**PowerShell:**
```powershell
Get-DnsServerScavenging
Set-DnsServerScavenging -ScavengingState $true -ScavengingInterval 7.00:00:00 `
    -RefreshInterval 7.00:00:00 -NoRefreshInterval 7.00:00:00 -ApplyOnAllZones

Get-DnsServerZoneAging -Name smw.org
Set-DnsServerZoneAging -Name smw.org -Aging $true `
    -RefreshInterval 7.00:00:00 -NoRefreshInterval 7.00:00:00

Start-DnsServerScavenging -Force      # run it now
```
**Why it matters:** without scavenging, stale records accumulate and cause name resolution to wrong
or decommissioned hosts; over-aggressive settings delete records for machines that are simply offline.

## 12. Identifying DHCP option numbers ⭐
| # | Option | Notes |
|---|---|---|
| **001** | **Subnet Mask** | Implicit in the scope definition |
| **003** | **Router** | **Default gateway** — set in the New Scope Wizard |
| 004 | Time Server | |
| 005 | Name Servers | |
| **006** | **DNS Servers** | **The most examined option** |
| 012 | Host Name | |
| **015** | **DNS Domain Name** | The domain suffix given to clients |
| 028 | Broadcast Address | |
| 042 | NTP Servers | |
| **044** | **WINS/NBNS Servers** | Legacy NetBIOS name servers |
| **046** | **WINS/NBT Node Type** | 0x1 B-node, 0x2 P-node, 0x4 M-node, **0x8 H-node** |
| 047 | NetBIOS Scope ID | |
| **051** | **Lease Time** | |
| **058** | **Renewal (T1) Time Value** | **50%** of lease by default |
| **059** | **Rebinding (T2) Time Value** | **87.5%** of lease by default |
| 060 | PXEClient | |
| **066** | **Boot Server Host Name** | TFTP server — PXE boot |
| **067** | **Bootfile Name** | PXE boot image |
| 119 | DNS Search List | |
| 121 | Classless Static Routes | |

**Practical 1 used: 003 (Router), 006 (DNS Servers), 015 (DNS Domain Name).**

**Option levels, lowest → highest precedence:**
**Server options** → **Scope options** → **Class options** → **Reservation options**
(the most specific wins; a reservation-level option beats everything).

**GUI:** DHCP console → expand server → **IPv4** → right-click **Server Options** or a scope's
**Scope Options** → **Configure Options…** → tick the option number → enter values.

**PowerShell:**
```powershell
Get-DhcpServerv4Scope
Get-DhcpServerv4OptionValue                                # server-level
Get-DhcpServerv4OptionValue -ScopeId 192.168.189.0         # scope-level
Set-DhcpServerv4OptionValue -ScopeId 192.168.189.0 -OptionId 3 -Value 192.168.189.2
Set-DhcpServerv4OptionValue -ScopeId 192.168.189.0 -DnsServer 192.168.189.77 -DnsDomain smw.org
Get-DhcpServerv4Reservation -ScopeId 192.168.189.0
Get-DhcpServerv4ExclusionRange -ScopeId 192.168.189.0
Get-DhcpServerv4Lease -ScopeId 192.168.189.0
Add-DhcpServerv4Reservation -ScopeId 192.168.189.0 -IPAddress 192.168.189.50 -ClientId "00-11-22-33-44-55"
```
**DHCP DORA:** **D**iscover → **O**ffer → **R**equest → **A**cknowledge. Ports **UDP 67 (server) / 68 (client)**.
**DHCP relay** uses **UDP 67** too; needed when clients are on a different subnet from the server.

## 13. Type and nature of Active Directory attacks
| Attack | Nature |
|---|---|
| **Pass-the-Hash (PtH)** | Steal **NTLM hashes** from memory and authenticate **without the plaintext password** |
| **Pass-the-Ticket (PtT)** | Use **stolen Kerberos tickets** to authenticate as the legitimate user |
| **Golden Ticket** | **Forge a TGT** using the **`krbtgt`** hash → access to **any service in the domain**; survives password resets until krbtgt is reset **twice** |
| **Silver Ticket** | Forge a **service ticket (TGS)** using a **service account's** hash → access to **one service**; **never contacts the DC**, so stealthier |
| **Kerberoasting** | Request TGS for accounts with an **SPN**; the ticket is encrypted with the **service account's password hash** → **crack offline**, no lockout risk |
| **DCOM attack** | Exploit **Distributed COM** to execute commands remotely |
| **AD CS attack** | Exploit **Certificate Services** to issue **fraudulent certificates** → unauthorized access or MITM |
| **LDAP injection** | Manipulate **LDAP queries** to extract or alter directory data |

**Defences to pair with them:** Credential Guard (VBS isolates secrets) · Windows Defender for
Identity (detects Golden Ticket/PtH) · Protected Users group · gMSA + long random service passwords
(defeats Kerberoasting) · **rotate `krbtgt` twice** · LAPS · tiered admin model · RODC at branches ·
least privilege (AGDLP, JEA) · auditing with SACLs · patching.

---
# TOPIC 4

## 14. Recognizing different Update Classifications
The WSUS classification list (Options → **Products and Classifications** → *Classifications* tab):

| Classification | Meaning |
|---|---|
| **Critical Updates** | Broadly released fixes for **specific critical, non-security** bugs |
| **Definition Updates** | **Antivirus/antimalware definition** files (Defender) — released very frequently |
| **Drivers** | Device driver software |
| **Driver Sets** | Groups of drivers |
| **Feature Packs** | **New features**, usually rolled into the next product release |
| **Security Updates** | Fixes for **security-related vulnerabilities**, rated Critical / Important / Moderate / Low |
| **Service Packs** | Cumulative set of hotfixes, security updates, critical and non-critical updates |
| **Tools** | Utilities or features that aid in accomplishing a task |
| **Update Rollups** | **Cumulative bundle** of hotfixes packaged for easy deployment |
| **Updates** | Fixes for **non-critical, non-security** bugs |
| **Upgrades** | **OS upgrades** (e.g. feature upgrades of Windows 10/11) |
| **Applications** | Application software |

**Lab guidance:** synchronize **at minimum Critical Updates + Security Updates**; the practical also
recommends **Definition Updates**, and restricting **Products** (e.g. Windows Server 2019 only) and
**Languages** (English only) to conserve storage.

**Related, from the model answer:** each update references a unique **CVE identifier** for the
vulnerability it remediates.

**Severity ratings** (different from classification — don't confuse them):
**Critical** (worm propagation, little/no user action) · **Important** (compromise of data
confidentiality/integrity/availability) · **Moderate** (mitigated by default config/auditing/difficulty)
· **Low** (extremely difficult to exploit or minimal impact).

## 15. Configuring WSUS client policy via GPO
`Computer Configuration → Policies → Administrative Templates → Windows Components → Windows Update`

| Setting | Value |
|---|---|
| **Specify intranet Microsoft update service location** | **Enabled**; *intranet update service for detecting updates* = `http://Server2:8530`; *intranet statistics server* = same |
| **Configure Automatic Updates** | **Enabled**; option **4 – Auto download and schedule the install** (lab), tick *Install during automatic maintenance* |
| **Enable client-side targeting** | Enabled; name the WSUS computer group (e.g. `WinTestGroup`) |
| **Automatic Updates detection frequency** | Optional; default **22 hours** |
| **No auto-restart with logged on users…** | Optional |
| **Allow signed updates from an intranet location** | Optional, for third-party content |

**Configure Automatic Updates options:**
**2** – Notify for download and notify for install · **3** – Auto download and notify for install *(default)*
· **4** – Auto download and **schedule** the install · **5** – Allow local admin to choose setting
· **7** – Notify for install and notify for restart

**Ports: HTTP 8530 / HTTPS 8531.** Clients check in every **22 hours** by default.

**Apply and verify:**
```powershell
gpupdate /force
gpresult /R /V > gpresult.txt          # elevated
usoclient.exe startscan                # force check-in (modern); legacy: wuauclt /detectnow /reportnow
# confirm the client actually took the policy:
Get-ItemProperty 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate'    | Select WUServer,WUStatusServer,TargetGroup
Get-ItemProperty 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU' | Select AUOptions,UseWUServer,NoAutoUpdate
```
**Server side:** WSUS console → **Computers → All Computers** → set *Status = Any* → **Refresh**.
If nothing appears, right-click **Computers** → **Search**.

## 16. Navigating Active Directory Certificate Services (ADCS)
**Role services:** **Certification Authority** · **Certification Authority Web Enrollment** ·
**Online Responder** (OCSP) · Network Device Enrollment Service (NDES) · Certificate Enrollment Web
Service · Certificate Enrollment Policy Web Service.

**Consoles:**
- **`certsrv.msc`** — Certification Authority (the CA itself)
- **`certlm.msc`** — Certificates, **Local Computer** store
- **`certmgr.msc`** — Certificates, **Current User** store
- **`ocsp.msc`** — Online Responder Management
- **`pkiview.msc`** — **Enterprise PKI health view** (shows CDP/AIA/OCSP status at a glance)
- Web enrollment: **`https://<CA-FQDN>/certsrv`**

**Certification Authority console tree:**
`<CA name>` → **Revoked Certificates** · **Issued Certificates** · **Pending Requests** ·
**Failed Requests** · **Certificate Templates**

**Key navigation for the exam:**
- **Publish a template:** right-click **Certificate Templates** → **New → Certificate Template to Issue**
- **Edit templates:** right-click **Certificate Templates** → **Manage** → opens the Certificate Templates Console → right-click a template → **Duplicate Template** (tabs: *Compatibility, General, Request Handling, Cryptography, Extensions, Subject Name, Security, Issuance Requirements, Superseded Templates*)
- **CA properties:** right-click the CA → **Properties** → *General, Policy Module, Exit Module, Extensions (**CDP/AIA**), Storage, Certificate Managers, Auditing, Recovery Agents, Security*
- **CRL settings:** right-click **Revoked Certificates** → **Properties** → **CRL publication interval** (default **1 week**), **Publish Delta CRLs** (default **1 day**)
- **Publish a CRL now:** right-click **Revoked Certificates** → **All Tasks → Publish**
- **Revoke:** **Issued Certificates** → right-click a certificate → **All Tasks → Revoke Certificate** → choose a reason code

```powershell
certutil -CAInfo                    # CA name, type, status
certutil -CATemplates               # templates the CA issues
Get-CATemplate                      # same, PowerShell
certutil -crl                       # publish CRL now
Get-CertificationAuthority          # if the ADCSAdministration module is present
```

## 17. Certificate Enrolment and revocation lookups (OCSP / CRL)
### Enrolment methods
| Method | How |
|---|---|
| **Auto-enrollment** | GPO *Certificate Services Client – Auto-Enrollment* + template ACL granting **Read, Enroll, Autoenroll**. Requires **Enterprise CA**; template must **not** require CA manager approval. |
| **Certificates MMC** | `certlm.msc`/`certmgr.msc` → Personal → **All Tasks → Request New Certificate…** |
| **Web enrollment** | `https://<CA>/certsrv` → *Request a certificate* |
| **`certreq.exe`** | Scripted/offline: `certreq -new req.inf req.req` → `certreq -submit req.req` → `certreq -retrieve <ReqID> cert.cer` → `certreq -accept cert.cer` |
| **NDES / SCEP** | Network devices |

**Enrolment flow:** Submit request → **Approve/Reject** → Retrieve the issued certificate.
**Renewal:** auto-renewal on expiry, or manual renewal before expiry.
**Certificate renewal vs Key renewal:** *certificate renewal* re-signs a new certificate with the
**same public key**; *key renewal* generates a **new key pair** and replaces the public key.

### Revocation checking
| | **CRL** | **OCSP** |
|---|---|---|
| What | A signed **list of revoked serial numbers**, published periodically | Per-certificate **query/response** to a responder |
| Location in cert | **CDP** (CRL Distribution Point) extension | **AIA** extension (OCSP URL) |
| Freshness | Valid for a limited time; clients cache until it expires | Near real-time |
| Load | Client downloads the whole list — can be large | Small single response |
| Weakness | Size grows over time; latency between revocation and publication | **Uses non-encrypted messages, so may be intercepted**; adds a live dependency |
| Status | n/a | **Good / Revoked / Unknown** — or **no response** if the responder isn't implemented |
| Relationship | — | **Complements CRLs, does NOT replace them** (RFC 6960) |

**Base CRL vs Delta CRL:** the base is the full list (default publish **weekly**); the delta contains
only changes since the last base (default **daily**), so clients get fresh revocation data cheaply.

**Testing revocation:**
```powershell
certutil -URL <certfile.cer>              # opens the URL Retrieval Tool - test AIA / CDP / OCSP
certutil -verify -urlfetch <certfile.cer> # full chain build + live revocation check
certutil -CRL                             # force the CA to publish a fresh CRL
Get-ChildItem Cert:\LocalMachine\My | Select Subject,NotAfter,Thumbprint
(Get-ChildItem Cert:\LocalMachine\My)[0].Extensions | Where-Object {$_.Oid.FriendlyName -match 'CRL|Authority Information'} |
    ForEach-Object { $_.Format($true) }
```
`pkiview.msc` shows CDP/AIA/OCSP location health for the whole PKI in one view.

**Model-answer point:** a CA outage does **not** break an already-issued certificate — TLS validation
uses the cached chain. It breaks **new issuance/renewal**, and may degrade revocation checking if the
**OCSP responder** is also down (though responders usually run on separate, multiple servers).

---
# TOPIC 5

## 18. VPN protocols
| Protocol | Ports / transport | Encryption & notes |
|---|---|---|
| **PPTP** | **TCP 1723** + GRE (**protocol 47**) | PPP-based authentication; **MPPE** encryption. Oldest, weakest. |
| **L2TP/IPsec** | **UDP 1701** (L2TP), IKE **UDP 500**, NAT-T **UDP 4500** | Works like PPTP but uses **Layer Two Forwarding** (forwarding based on **MAC addressing**) and **IPsec** for authentication and encryption |
| **SSTP** | **TCP 443** | PPP authentication; **encapsulates the data packet in HTTP** and uses an **SSL/TLS channel**. **More secure than PPTP or L2TP**; passes firewalls easily. Proprietary. |
| **IKEv2** | **UDP 500 and 4500** | **IPsec in tunnel mode**; encapsulates datagrams with **ESP or AH** headers. **AES-256/192/128 and 3DES** (**3DES not recommended**). Supports **MOBIKE** → resilient to changing networks (wired↔wireless, roaming). Believed **fastest and extremely secure**. Con: **proprietary (like SSTP)**, limited vendor support. |

**PPP** — early protocol for modem-era remote access; authenticates connections and encrypts, **not
as secure as modern options**; can **negotiate several network layers at once**.

**Forcing IKEv2 on the client:** Network Connections → right-click the VPN → **Properties** →
**Security** tab → **Type of VPN = IKEv2** (by default a new connection tries *all* of PPTP, L2TP, SSTP, IKEv2).

## 19. IPsec authentication methods
| Method | When to use |
|---|---|
| **Kerberos V5** | **Default** for Windows 2000 Server and later. **Mutual authentication.** Use when all clients can authenticate via Kerberos (i.e. domain members). **Requires the least administrative effort.** |
| **Certificates** | Grants access based on **unique identification**. **Requires a PKI.** For corporate resource access, **external business partners**, or computers that **don't run Kerberos v5**. |
| **Preshared key** | Used **when the other methods are not available**. A **shared secret string**. Least secure — **stored in plain text** in the policy. Lab value: `abc123def`. |

- **More than one method can be selected**, ordered by **priority**.
- **IKE Phase 1 (Main Mode) determines whether the two parties share a common authentication method.**
- The exchange itself uses **asymmetric key encryption (Diffie–Hellman)**.

**GUI:** Security Rule Wizard → *Authentication Method* page; or rule Properties → **Authentication
Methods** tab → **Add** / **Move up/down** to set priority.

## 20. netsh commands to view IPsec policy settings
> **Must be run from an ELEVATED prompt.** Without admin rights `netsh` runs but **displays no IPsec
> information at all** — a silent empty result, not an error.

```cmd
netsh ipsec static show gpoassignedpolicy          :: which policy is assigned via GPO  <-- start here
netsh ipsec static show policy all                 :: all policies in the store
netsh ipsec static show policy name="ServerOneICMP"
netsh ipsec static show filterlist all             :: all filter lists
netsh ipsec static show filterlist name="ServerOneICMP Traffic" level=verbose
netsh ipsec static show filteraction all           :: permit / block / negotiate actions
netsh ipsec static show rule all                   :: rules = filter list + action + auth
netsh ipsec static show rule name="..." level=verbose
netsh ipsec static show all                        :: everything at once
netsh ipsec dynamic show all                       :: the ACTIVE runtime state / current SAs
netsh ipsec dynamic show mmsas                     :: Main Mode (Phase 1) SAs
netsh ipsec dynamic show qmsas                     :: Quick Mode (Phase 2) SAs
netsh ipsec static exportpolicy file=C:\ipsec.ipsec
netsh ipsec static importpolicy file=C:\ipsec.ipsec
netsh ipsec static set policy name="ServerOneICMP" assign=y     :: assign / unassign (n)
```
Type **`help`** or **`?`** at any `netsh` prompt level to list available commands.
`netsh ipsec **static**` = the stored/persistent configuration. `netsh ipsec **dynamic**` = what is
actually loaded and running now.

**Modern (WFAS) equivalents:**
```powershell
Get-NetIPsecRule -PolicyStore ActiveStore
Get-NetIPsecMainModeSA          # Phase 1 SAs
Get-NetIPsecQuickModeSA         # Phase 2 SAs
Get-NetConnectionSecurityRule
Get-NetFirewallProfile
```

## 21. Security algorithm options available for IPsec policies
### Phase 2 — Filter Action → Custom → **Settings** (protects the *data*)
| Choice | Options |
|---|---|
| **Data and address integrity without encryption (AH)** | Integrity algorithm: **MD5** or **SHA1** |
| **Data integrity and encryption (ESP)** | Integrity: **MD5 / SHA1** · Encryption: **DES / 3DES** (newer builds add **AES-128/192/256**) |
| **Session key settings** | Generate a new key every **N Kbytes** (default **100000**) and/or every **N seconds** (default **3600**) |

Both AH and ESP can be enabled together (the Practical 5 lab enables **both**).

### Phase 1 — Policy Properties → **General** tab → **Settings…** → **Methods…** (protects the *negotiation*)
| Choice | Options |
|---|---|
| **Integrity** | **SHA1** / **MD5** |
| **Encryption** | **3DES** / **DES** |
| **Diffie-Hellman Group** | **Low (1)** / **Medium (2)** / **High (2048)** — newer: DH Group 14, 24, ECDH P-256, ECDH P-384 |
| **Key lifetimes** | Authenticate and generate a new key after **N minutes** / after **N sessions** |
| **Master key PFS** | Perfect Forward Secrecy for the master key |

### Course-level comparison (memorise)
**Hashing (supports AH):** **SHA = 160-bit, very-high security** · **MD5 = 128-bit, lower performance than SHA**
**Encryption (supports ESP):** **DES = 56-bit, not recommended for high security** · **3DES = 168-bit, medium- and high-security networks**
Modern additions via **WFAS**: **AES-128/192/256**, **AES-GCM**, **SHA-256/384**, **ECDH** — the lecture
notes WFAS provides "more IKE authentication options and **AES encryption support**".

## 22. Creating and managing IP Security Policies within a GPO
**Location:** `GPMC → edit GPO → Computer Configuration → Policies → Windows Settings → Security Settings → IP Security Policies on Active Directory (<domain>)`

**Three built-in default policies:**
| Policy | Behaviour |
|---|---|
| **Client (Respond Only)** | Secures communication **only if the other computer requests it**; never initiates |
| **Server (Request Security)** | Accepts unsecured initial communication, **requests** security, **falls back to unsecured** if the peer can't |
| **Secure Server (Require Security)** | Accepts unsecured **initial inbound** communication but **requires all connections be secured** |

**Create a policy:** right-click **IP Security Policies…** → **Create IP Security Policy** → Next →
**Name** → Next → leave **Activate the default response rule unchecked** → Next → keep *Edit properties* → **Finish**.

**Add a rule (Security Rule Wizard) — the five elements:**
1. **Tunnel endpoint** — *This rule does not specify a tunnel* (transport) or an endpoint IP (tunnel)
2. **Network type** — **LAN** / Remote access / All network connections
3. **IP filter list** — Add → name it → *IP Filter Wizard*: description, **Mirrored ✓**, source
   address, destination address, **protocol type**
4. **Filter action** — Add → **Permit** / **Block** / **Negotiate security**; if negotiating,
   *Do not allow unsecured communication* and **Custom → AH and/or ESP** with the algorithms above
5. **Authentication method** — Kerberos v5 / Certificate / **Preshared key**

**Assign / unassign:** right-click the policy → **Assign** (or **Un-assign**).

**Critical facts:**
- **Only ONE IPsec policy can be assigned to a computer at a time.**
- **Each GPO can assign at most one IPsec policy.**
- **IPsec policies live in AD independently of GPOs** — once created, a policy appears in **every**
  GPO's IP Security Policies node, just *unassigned*.
- **Precedence lowest → highest: Local GPO → Site → Domain → OU.** The last applied takes effect.
- **IPsec policies from different OUs are NEVER merged.**
- **Traffic that does not match a filter is NOT blocked — it simply passes through unprotected.**
- **Deleting a policy:** un-assign it in the GPO → **wait 24 hours** for propagation → delete the GPO.
- **Persistent policy** — maximum protection during startup; adds to/overrides local or AD policy;
  remains in effect regardless of other policies; set via **`netsh`** locally.

**Practical 5 lab recipe (likely exam material):** GPO `securedICMPPolicy` → policy `ServerOneICMP`
→ filter list `ServerOneICMP Traffic` (source = Server1 IP, destination = Any, protocol **ICMP**,
mirrored) → filter action `ICMP security` (**Negotiate security**, *do not allow unsecured*, **AH + ESP**)
→ auth **preshared key `abc123def`** → **Assign** → link the GPO to `MemberServerOU` → `gpupdate /force`.
