# 16 — Exam VM: Anomalies, Diagnosis and Fixes
Verified live against `ExamVM-PRISTINE` on 2026-08-05. **Nothing here has been applied to the VM.**

> **Do NOT "fix" anything unless a question asks you to.** The VM's configuration is likely what is
> being graded. These are prepared answers, not a to-do list.
>
> ## ⚠ AND DO NOT ASSUME THIS IS THE VM YOU WILL BE GIVEN
> Everything below describes **the VM distributed before the mock**. The real EST may issue a
> different or re-configured image. **Treat this file as a map of where to look and what the lecturer
> considers a fault — never as a list of facts to state about a VM you have not enumerated.**
> Re-run `Invoke-SmwCollect` on the day and answer from that report. If a finding here is not
> reproduced in the fresh collection, **it is not true of the exam VM.**

---
## ⚠ CORRECTION — the "DNS is set to ::1" finding was WRONG

My first pass read `DNSServer : ::1` from the network section and called it a misconfiguration.
**Live verification shows that is normal and correct.** Do not change it.

```
InterfaceAlias   AddressFamily   ServerAddresses
Ethernet0                    2   {192.168.137.10}      <- IPv4 (family 2): points at ITSELF. CORRECT.
Ethernet0                   23   {::1}                 <- IPv6 (family 23): loopback. NORMAL on a DC.
```
- **AddressFamily 2 = IPv4, 23 = IPv6.**
- The **IPv4** DNS server is **`192.168.137.10`** — the DC pointing at itself, exactly as Practical 1-3 requires.
- The `::1` is only the **IPv6** entry, and a DC pointing at IPv6 loopback for DNS is Microsoft default behaviour.

**If asked "is the DNS client correctly configured?" the answer is YES**, and the evidence is:
```powershell
Get-DnsClientServerAddress -AddressFamily IPv4 | Select InterfaceAlias,ServerAddresses
# Ethernet0   {192.168.137.10}
```
*Lesson: `Get-NetIPConfiguration`'s summary line can show the IPv6 DNS entry. Always confirm with
`-AddressFamily IPv4` before calling DNS misconfigured.*

---
## ANOMALY 1 — DHCP is installed, running and authorised, but has ZERO scopes ✅ CONFIRMED

### Verified evidence
```
Service state : Running
Startup type  : Auto
Scopes        : 0
DHCP authorised in AD:  192.168.137.10   swmest.smw.soc.com
Server v4 options:      (none)
```
### Why it matters
The DHCP Server role is installed, the service is running, and the server **is authorised in Active
Directory** — but **no scope exists**, so it will **never lease an address to any client**. A scope
defines the address range, and without one DHCP is inert. There are also **no server-level options**
(no 003 Router, no 006 DNS Servers, no 015 DNS Domain Name).

### Likely exam questions
*"Clients cannot obtain an IP address — why?"* · *"What is missing from the DHCP configuration?"* ·
*"Create and activate a scope for this subnet."*

### Answer to write
> The DHCP Server role is installed, the service is running and the server is authorised in AD, but
> **no IPv4 scope has been created**, so there is no address range to lease from. A scope must be
> created and **activated**, with at least option **003 (Router)**, **006 (DNS Servers)** and
> **015 (DNS Domain Name)** configured.

### Evidence command (short enough to transcribe)
```powershell
Get-DhcpServerv4Scope        # returns nothing = no scopes
Get-DhcpServerInDC           # 192.168.137.10  swmest.smw.soc.com  = authorised
```

### GUI path to create a scope  `[LAB]` — verbatim from Practical 1-4
> **Server Manager → Tools → DHCP** → expand the server → right-click **IPv4** → **New Scope…**
> → *Scope Name* → **IP Address Range** (start/end + subnet mask) → *Add Exclusions and Delay*
> (leave blank) → *Lease Duration* → **"Yes, I want to configure these options now"** →
> **Router (Default Gateway)** = `192.168.137.2` → **Domain Name and DNS Servers** = `smw.soc.com` /
> `192.168.137.10` → *WINS* (skip) → **Activate Scope → Yes** → Finish.

### CLI equivalent
```powershell
Add-DhcpServerv4Scope -Name "EST Scope" -StartRange 192.168.137.100 -EndRange 192.168.137.200 `
    -SubnetMask 255.255.255.0 -State Active
Set-DhcpServerv4OptionValue -ScopeId 192.168.137.0 -Router 192.168.137.2 `
    -DnsServer 192.168.137.10 -DnsDomain smw.soc.com
Get-DhcpServerv4Scope        # verify
```
*(Authorising, if it were needed: `Add-DhcpServerInDC -DnsName swmest.smw.soc.com -IPAddress 192.168.137.10`)*

---
## ANOMALY 2 — the `EST` OU is empty, has NO GPO linked, and IS protected from deletion ✅ CONFIRMED

### Verified evidence
```
Name                ProtectedFromAccidentalDeletion   DistinguishedName
Domain Controllers  False                             OU=Domain Controllers,DC=smw,DC=soc,DC=com
EST                 True                              OU=EST,DC=smw,DC=soc,DC=com

Objects inside OU=EST:   (none — the OU contains only itself)

TARGET: OU=EST,DC=smw,DC=soc,DC=com
  InheritanceBlocked : False
  (no LINK line — nothing is linked)
```
### Three separate exam hooks here
1. **Nothing is linked to it** — it will only receive the inherited Default Domain Policy.
2. **It is empty** — no users or computers to receive anything.
3. **It is the ONLY protected OU** — `ProtectedFromAccidentalDeletion = True`, while the built-in
   Domain Controllers OU is `False`. The revision list explicitly names *"Protecting Organisational
   Unit (OU)"*, so **expect a question on this.**

### Answers to write
**"What GPOs apply to the EST OU?"**
> Only the **Default Domain Policy**, inherited from the domain root. **No GPO is linked directly to
> the EST OU**, and inheritance is not blocked.

**"Why can the EST OU not be deleted?"**
> It has **"Protect object from accidental deletion"** enabled, which places a **Deny ACE for
> `Everyone` on Delete and Delete Subtree**. It must be cleared before the OU can be deleted or moved.

**"How do you protect / unprotect an OU?"**
> ADUC → **View → Advanced Features** (essential — the tab is hidden otherwise) → right-click the OU
> → **Properties** → **Object** tab → tick/untick **Protect object from accidental deletion**.

### Evidence commands
```powershell
Get-ADOrganizationalUnit -Filter * -Properties ProtectedFromAccidentalDeletion |
    Select Name,ProtectedFromAccidentalDeletion
Get-ADObject -SearchBase "OU=EST,DC=smw,DC=soc,DC=com" -Filter *      # empty
(Get-GPInheritance -Target "OU=EST,DC=smw,DC=soc,DC=com").GpoLinks    # empty
```

### GUI: create and link a GPO to the EST OU  `[LAB]` — Practical 3-3 / 4-3
> **Server Manager → Tools → Group Policy Management** → expand *Forest → Domains → smw.soc.com* →
> right-click the **EST** OU → **"Create a GPO in this domain, and Link it here…"** → name it →
> OK → right-click the new GPO → **Edit** to configure settings.
>
> To link an existing one instead: right-click the OU → **Link an Existing GPO…** → select → OK.

### CLI equivalent
```powershell
New-GPO -Name "EST_Policy" | New-GPLink -Target "OU=EST,DC=smw,DC=soc,DC=com"
Get-GPInheritance -Target "OU=EST,DC=smw,DC=soc,DC=com"
```

---
---
# ⚠ TWO MORE FALSE POSITIVES — verified live, do NOT report these as faults

## ❌ "The firewall profile is Public, it should be Domain" — that is OUR environment, not a fault
```
Name : Unidentified network   NetworkCategory : Public
IPv4Connectivity : NoTraffic  IPv6Connectivity : NoTraffic
Ping 192.168.137.2 (its own gateway) -> PingSucceeded : False
NlaSvc : Running
```
The DC is on the **Public** profile because **Network Location Awareness cannot reach anything** —
its gateway `192.168.137.2` does not exist on Ethan's host (**the subnet mismatch**, see RUNBOOK).
NLA cannot authenticate to the domain, so the network is "Unidentified" and falls back to Public.

**In the lecturer's environment, with a real 192.168.137.2 gateway, this DC would sit on the Domain
profile.** Reporting it as a misconfiguration would be wrong.
> **This is the strongest argument for fixing the subnet before the exam** — it restores the Domain
> profile and makes the machine behave as designed.

## ❌ "Audit policy is not configured (GPRESULT says N/A)" — auditing IS enabled
GPRESULT's legacy *Audit Policy* section shows `N/A`, but that section only displays the **9 legacy
categories**. The machine actually uses **Advanced Audit Policy subcategories**, which are active:
```
Logon                      Success and Failure
Logoff                     Success
Account Lockout            Success
Special Logon              Success
System Integrity           Success and Failure
Other System Events        Success and Failure
Security State Change      Success
Network Policy Server      Success and Failure
File System / Registry     No Auditing
IPsec Main/Quick/Extended  No Auditing
```
**Correct answer:** *"Auditing is configured via Advanced Audit Policy — `auditpol /get /category:*`
shows Logon (Success and Failure), Account Lockout, Special Logon and System Integrity enabled.
Object Access (File System / Registry) is **not** audited, so SACL-based file auditing would not
record anything."*
**Never answer this from GPRESULT alone — `auditpol /get /category:*` is the command that settles it.**

---
# HIGH-VALUE FINDINGS (verified) — most likely exam questions first

## A. Account lockout is effectively DISABLED ⭐⭐⭐
```
LockoutThreshold         : 0        <- "Never". Accounts can NEVER lock out.
LockoutDuration          : 00:10:00
LockoutObservationWindow : 00:10:00
```
Someone **half-configured** it: both 10-minute timers are set (Windows default is *Not Defined*),
yet the threshold is 0. Unlimited online password guessing against `estadmin`, who is
Domain + Enterprise + Schema Admin.
**Answer:** *"Lockout threshold is 0, meaning accounts never lock out, so brute-force attempts are
unlimited. Set **Account lockout threshold = 5** invalid attempts (CIS L1) in the **Default Domain
Policy** → Computer Configuration → Policies → Windows Settings → Security Settings → Account
Policies → **Account Lockout Policy**."*

## B. Automatic Updates disabled by a "tattooed" registry value, and no WSUS server ⭐⭐⭐
```
HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU
    NoAutoUpdate : 1
(no WUServer / WUStatusServer value anywhere; GPRESULT Administrative Templates = N/A)
```
Two faults: updates are **off on a DC**, and the value sits in the **Policies** hive with **no GPO
behind it** — written directly to the registry, so **`gpupdate /force` will NOT remove it**. The
machine is also **not a WSUS client** at all.
**Consequence, and the evidence for it:** only **3 hotfixes ever installed, last on 4/3/2026** —
four months before the snapshot; `wuauserv` is set to **Manual**.
**Answer:** *"Automatic Updates are disabled via `NoAutoUpdate = 1`. Because it is in the Policies
key with no GPO delivering it, it is tattooed and must be removed manually or overridden by a new
GPO. The server should be pointed at WSUS with **Specify intranet Microsoft update service location**
= `http://<wsus>:8530` and **Configure Automatic Updates = 4**."*

## C. CA Web Enrollment is served over plain HTTP with anonymous auth ⭐⭐⭐
```
Bindings : http *:80:        SSL BINDINGS: (empty)     port 443: NOT listening
anonymousAuthentication : True     windowsAuthentication : False
APPLICATIONS: /CertSrv -> C:\Windows\system32\CertSrv\en-US
```
The **Certification Authority Web Enrollment** page is reachable unencrypted with anonymous
authentication. Certificate requests and credentials cross the wire in clear.
**Answer — three changes:** *(1) enrol a **Web Server** certificate **with a SAN DNS entry** for
`SWMEST.smw.soc.com` (browsers reject CN-only since 2017); (2) add an **https binding on 443** and
tick **Require SSL** on /CertSrv; (3) **disable Anonymous** and **enable Windows Authentication**.*

## D. No reverse lookup zone for the server's own subnet ⭐⭐⭐
```
0.in-addr.arpa / 127.in-addr.arpa / 255.in-addr.arpa   <- automatic placeholders only
smw.soc.com / _msdcs.smw.soc.com                       <- forward, AD-integrated, Secure
```
There is **no `137.168.192.in-addr.arpa` zone**, so `nslookup 192.168.137.10` fails.
**GUI `[LAB]` (Practical 2-1b):** DNS Manager → right-click **Reverse Lookup Zones** → **New Zone** →
Primary, *store in AD* → **IPv4** → **Network ID `192.168.137`** → *Allow only secure dynamic
updates* → Finish. Then tick **"Update associated pointer (PTR) record"** on the host record.

## E. `estadmin` is the built-in RID-500 Administrator with every top-level group ⭐⭐
```
S-1-5-21-2922912629-2813780301-3692585914-500   <- RID 500 = built-in Administrator
Description : Built-in account for administering the computer/domain
PasswordNeverExpires : True    AdminCount : 1
Groups: Domain Admins, Enterprise Admins, Schema Admins, Administrators,
        Group Policy Creator Owners
Local Profile : C:\Users\Administrator            <- proves the rename
```
**Renaming the built-in Administrator is GOOD practice — say so first, it earns a mark.** Then the
faults: `PasswordNeverExpires = True` exempts the most powerful account in the forest from the
42-day policy; permanent **Schema Admins** membership violates least privilege (should be empty
except during a schema change); and it is the **only** admin account, so there is no separation
between daily-use and privileged accounts.

## F. No GPO can apply to any user — all accounts live in `CN=Users` ⭐⭐⭐
```
estadmin / Guest / krbtgt  ->  CN=Users,DC=smw,DC=soc,DC=com
GPRESULT user side: Applied Group Policy Objects ----- N/A
```
**`CN=Users` is a CONTAINER, not an OU — a GPO cannot be linked to it.** That is precisely why the
user half of GPRESULT is `N/A`. Combined with the empty `EST` OU, this is the real shape of the
Group Policy task: **any "make a GPO apply to the users" question requires first MOVING the accounts
into the `EST` OU**, then linking a GPO there.

## G. No IPsec policy of any kind ⭐⭐
```
ASSIGNED GPO POLICY: No currently assigned Policy
ALL POLICIES:  ERR IPsec[05072] : No Policies in Policy Store
CONNECTION SECURITY RULES (WFAS): (empty)
```
The three built-in policies (**Client Respond Only / Server Request Security / Secure Server Require
Security**) exist in AD but **none is assigned**. Remember: **only ONE IPsec policy per computer**,
and **AH = integrity/auth (protocol 51)**, **ESP = confidentiality (protocol 50)**.

## H. Enterprise Root CA installed **on the Domain Controller** ⭐⭐
`CA type: 0 -- Enterprise Root CA` on `SWMEST.smw.soc.com`, which also holds **all five FSMO roles**,
Global Catalog, DNS, DHCP and IIS — with **no second DC**.
**Answer:** *"Best practice is an **offline standalone root CA**, never on a DC — a CA can never be
renamed or the server demoted once installed, and compromising the DC compromises the entire PKI
trust chain. This host is also a single point of failure for AD, DNS, DHCP and PKI simultaneously."*
Root CA validity is **10 years** (`NotAfter 7/14/2036`) where the AD CS default is **5**.

## I. Orphan self-signed EFS certificate for a non-existent user ⭐
```
Subject / Issuer : OU=EFS File Encryption Certificate, L=EFS, CN=locadmin
NotAfter : 6/20/2126        <- 100-year lifetime
```
Three faults at once: **self-signed** (Subject = Issuer) so EFS did **not** use the Enterprise CA
sitting on this very machine; **100-year validity**; and the subject **`locadmin` does not exist**
here (only estadmin/Guest/krbtgt) — a leftover from the lab baseline image.
Related: **no EFS Data Recovery Agent and no Key Recovery Agent** (`KRA cert count: 0`), and **no
Public Key Policy configured at all** — so *if a user encrypts files and loses the key, the data is
unrecoverable*.

## J. Other worthwhile "what would you change" points ⭐
| Finding | Evidence | Fix |
|---|---|---|
| **Print Spooler running on a DC** | `Spooler Automatic`, RPC listening on `::56029` | Disable — PrintNightmare + coercion/relay vector; no printers shared |
| **LLMNR + NetBIOS enabled** | firewall allows UDP **5355** (LLMNR), **137/138** (NBT); port **139** listening; `lmhosts` running | Poisoning/relay (Responder). Disable LLMNR by GPO *Turn off multicast name resolution*; NetBIOS on the adapter's WINS tab |
| **LDAP signing not required** | `LDAPServerIntegrity : 1` (= None) | Set to **2** (Require signing). Windows default but CIS-non-compliant |
| **`Everyone` has *Access this computer from the network*** | `NetworkLogonRight : … Everyone` | Remove `Everyone`; *Allow log on locally* on a DC should be **Administrators only**, not 4 operator groups. **No Deny rights are defined at all.** |
| **`Pre-Windows 2000 Compatible Access` contains `Authenticated Users`** | group membership | Grants read of **all users and groups**; remove. (Positive: `LSAAnonymousNameLookup — Not Enabled`.) |
| **No AD subnet objects** | `SUBNETS: (empty)`, only `Default-First-Site-Name` | Clients cannot determine their site |
| **Legacy IIS role services** | `Web-ASP`, `Web-Metabase`, `Web-Mgmt-Compat`, `Web-Dir-Browsing`, `Web-Basic-Auth` | Remove — deprecated / leak file listings / Base64 credentials |
| **Evaluation edition, long expired** | `Windows Server 2022 Standard **Evaluation**`, installed 10/8/2024 | 180-day grace long past; `WLMS` running |
| **Both default GPOs modified after promotion** | DDP modified 11:41:26, two **4739** "Domain Policy was changed" events | The 11:41 DDP edit is the lockout/password tampering. *Caveat: the 11:52 **DDCP** edit is plausibly innocent — installing IIS legitimately adds `IIS_IUSRS` to* Log on as a batch job. |

---
# 🚫 ANTI-TRAPS — tempting wrong answers. Do NOT report these as findings.
| Looks bad | Reality |
|---|---|
| `CreateExplorerShellUnelevatedTask` running `Explorer.EXE **/NoUACCheck**` | **Legitimate Windows-shipped task.** Relaunches Explorer unelevated. Not persistence. The two `MicrosoftEdgeUpdate` tasks are also genuine. **There is no malicious scheduled task.** |
| "Kerberoastable accounts" | Only **`krbtgt`** has an SPN (`kadmin/changepw`) — it always does, and it is disabled. **No service accounts with SPNs exist**, so nothing is realistically Kerberoastable. |
| Registry Run keys | `SecurityHealth`, `VMware User Process`, `AzureArcSetup` — all legitimate signed vendor/OS binaries. **HKLM RunOnce and HKCU Run are empty. No persistence.** |
| `CN=smw-SWMEST-CA` appears **twice** in `LocalMachine\Root` | **Identical thumbprint** `0174DC4D…07E8` — same cert enumerated from two stores. **Not a rogue root CA.** |
| Failed logons in the Security log | Only **two**, both **March 2025** (image build). No 4740 lockouts (impossible — threshold 0). **No evidence of intrusion or brute force.** |
| Network profile = **Public** | **Our subnet mismatch**, not a fault. See the false-positive section above. |
| GPRESULT *Audit Policy: N/A* | Auditing **is** on via Advanced Audit Policy. See above. |

---
# 📋 VERBATIM VALUES — quote these directly

**Password & lockout policy** (`Get-ADDefaultDomainPasswordPolicy`)
```
ComplexityEnabled           : True          MaxPasswordAge  : 42.00:00:00
MinPasswordLength           : 7             MinPasswordAge  : 1.00:00:00
PasswordHistoryCount        : 24            LockoutThreshold: 0
LockoutDuration             : 00:10:00      LockoutObservationWindow : 00:10:00
ReversibleEncryptionEnabled : False
```
> All Windows defaults **except** the two 10-minute lockout timers. Below CIS on **length (needs 14)**
> and **lockout threshold (needs ≤5)**.

**Kerberos policy** — all defaults: `MaxTicketAge 10 h · MaxServiceAge 600 min · MaxRenewAge 7 days · MaxClockSkew 5 min`

**Firewall** — all three profiles **Enabled=True**, all default actions **NotConfigured**,
**124 enabled inbound rules**, active profile **Public** (see false-positive note).

**Shares — every share, all default. There is NO user-created share.**
```
ADMIN$  C:\Windows        C$  C:\           IPC$
CertEnroll  C:\Windows\system32\CertSrv\CertEnroll      (AD CS)
NETLOGON    C:\Windows\SYSVOL\sysvol\smw.soc.com\SCRIPTS (AD DS)
SYSVOL      C:\Windows\SYSVOL\sysvol                     (AD DS)
```
> Expect a **task**: "create a share and set permissions so that…". Recall: **Share vs NTFS → most
> restrictive wins**; permissions **cumulative**; **explicit beats inherited**; **Deny beats Allow**.

**Empty sections — each is itself an answer:** DHCP scopes · DHCP server options · all IPsec blocks ·
WFAS connection security rules · IIS SSL bindings · AD subnets · WMI filters · PSOs · HKCU Run ·
RunOnce · user profile content · trusts *(correct for a single-domain forest — say so)*.

> **`certutil -view` failed to collect issued certificates** (`0x80070057`). If asked what the CA has
> issued, get it live: `certutil -view -restrict "Disposition=20" -out "RequestID,CommonName,NotAfter"`
> or Certification Authority console → **Issued Certificates**.

---
## Quick reference — evidence commands for the whole VM
| Question | Command | Expected on this VM |
|---|---|---|
| Is it a DC? | `(Get-CimInstance Win32_ComputerSystem).DomainRole` | **5** = PDC |
| Hostname | `hostname` | **SWMEST** |
| Domain | `(Get-ADDomain).DNSRoot` | **smw.soc.com** |
| Functional levels | `(Get-ADDomain).DomainMode; (Get-ADForest).ForestMode` | **Windows2016Domain / Windows2016Forest** |
| Roles | `Get-WindowsFeature \| Where Installed` | AD DS, DNS, DHCP, **AD CS** |
| CA name / type | `certutil -CAInfo` | **smw-SWMEST-CA**, type **0 = Enterprise Root CA** |
| Users | `Get-ADUser -Filter *` | **3**: estadmin, Guest, krbtgt |
| OUs | `Get-ADOrganizationalUnit -Filter *` | Domain Controllers, **EST** |
| GPOs | `Get-GPO -All \| Select DisplayName` | **only the 2 defaults** |
| DNS zones | `Get-DnsServerZone` | smw.soc.com, _msdcs.smw.soc.com — AD-integrated, **Secure** |
| DHCP scopes | `Get-DhcpServerv4Scope` | **none** |
| IIS site | `Get-IISSite` | Default Web Site, Started, `http *:80` |
