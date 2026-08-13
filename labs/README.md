# Labs Index — Practical Walkthroughs (condensed)
Each practical's exercises, with the exact click-paths and values used. Full theory is in `../kb/`.

## Lab environment baseline (memorise — the exam VM likely mirrors this)
- **Domain:** `smw.soc.com` (any FQDN, avoid single word) · NetBIOS `SMW`
- **Standard password:** `1qwer$#@!` · **DSRM password:** `!QWER4321` · **new-password on first logon:** `!QWER4321`
- **Local admin:** `locadmin` (renamed to `dcadmin` on the DC after promotion)
- **Network:** VMware **NAT (VMnet8)**; VMware local DHCP **disabled** so the DC's DHCP serves the segment. Example gateway `192.168.137.2`.
- **Machines:** `w2022` PDC (AD DS + DNS + DHCP) · `w10` client · `Server1` (Win2019 member/IIS) · `Server2` (WSUS) · `SMWCA` (AD CS) · `ST2612VPN` (VPN, two NICs)
- Functional level: created at **Windows Server 2012**, raised to **Windows Server 2016**.

## Practical 1 — DC, DNS, DHCP, OUs, users, groups, FGPP
- **1-1** Virtual Network Editor → VMnet8 (NAT); note subnet; **uncheck VMware local DHCP** once your own DHCP runs.
- **1-2** Static IP on the server → **Add Roles → AD DS → Promote** → new forest `smw.soc.com`, DNS+GC, DSRM `!QWER4321`.
- **1-3** Login `locadmin`; DC's preferred DNS becomes `127.0.0.1`; add the DC's own static IP as preferred DNS; **rename `locadmin` → `dcadmin`**.
- **1-4** Add **DHCP** role → post-deploy config → **New Scope** (range in NAT subnet, gateway = NAT gateway, DNS = PDC) → Activate.
- **1-5** Win10 → System → **join domain** `smw.soc.com` using `dcadmin`.
- **1-6** Login `.\locadmin` (local) vs `dcadmin@smw.soc.com` (domain).
- **1-7** **BPA scan**: Server Manager → Local Server → Best Practices Analyzer → Start BPA Scan. Severity: Information/Warning/Error.
- **1-8** **Windows Firewall with Advanced Security** — active profile = **Domain**; DNS inbound = **port 53**; find the ping rule (*File and Printer Sharing – Echo Request*).
- **1-9** **Raise Domain then Forest functional level** to 2016 (Active Directory Domains and Trusts). One-way, irreversible.
- **1-10** Create domain users **User1, Staff1, Mgr1** (pw `1qwer$#@!`, must change at next logon).
- **1-11** **Default Domain Controller Policy** → User Rights Assignment → **Allow log on locally** → add `Mgr1` (so a normal user can log on to the DC).
- **1-12** Add a user to **Domain Admins** to grant admin rights.
- **1-13** Create **`salesOU`**; move User1, Staff1, and the Win10 computer in; **Delegate Control** to Mgr1 (reset passwords only).
- **1-14** Create Domain Local group **`DomainMgrs`** + Global group **`GlobalMgrs`**; nest GlobalMgrs into DomainMgrs (AGDLP).
- **1-15** **FGPP** via **ADAC**: PSO length=6, complexity=No, history=3, lockout=None; link to **GlobalMgrs**; verify with Mgr1.

## Practical 2 — DNS root hints/reverse, member server, permissions, EFS, PowerShell
- **2-1a** DNS Manager → server Properties → **Root Hints** → Copy from Server (`198.41.0.4`).
- **2-1b** Create **Reverse Lookup Zone** (IPv4, Network ID = first 3 octets); add **PTR** records (tick "Update associated pointer record"). Verify with `nslookup`.
- **2-2** Join **Windows 2019 (Server1)** to the domain using **Mgr1** (any authenticated domain user can join machines).
- **2-3a** **EFS**: encrypt a folder (Advanced → Encrypt contents). **`cipher`** commands. `-W`/`/W` = wipe free space.
- **2-3b/c/d** Folder permissions, **inheritance** (Disable inheritance → remove/convert), advanced permissions ("apply to this container only").
- **2-3e** **DENY overrides ALLOW**: newManager in GlobalMgrs→DLMgrs (Full) *and* GlobalStaff→DLStaff; Deny Read on DLStaff blocks him.
- **2-4** **Shared folder** (Sharing tab / Advanced Sharing); Share + NTFS combined = **most restrictive wins**; UNC `\\Server1\...`.
- **2-5** **Publish a shared folder** in AD (ADUC → New → Shared Folder); find via Network → Search Active Directory.
- **2-6** **PowerShell log tracing** — `Get-EventLog`, filter by source `vmtools`, oldest 5 with Sort-Object/Select-Object.
- **2-7** **Domain enumeration** — `[System.DirectoryServices.ActiveDirectory.Domain]::GetCurrentDomain()`, `Get-ADUser -Filter *`, `Get-ADComputer -Filter *`.
- **2-8** Create **`MemberServerOU`**; move Server1 into it. OU vs folder distinction.

## Practical 3 — IIS, GPO, RSoP, WMI filters, CIS
- **3-1** Install **IIS** on Server1; default site `http://127.0.0.1`; **virtual directory** `webdoc` → `C:\MyWebsite`; **IP and Domain Restrictions** to limit access.
- **3-2** IIS **Basic Authentication** (Base64, reversible!) vs **Windows Authentication** (Kerberos, password not sent).
- **3-3** GPO **MemberServerPolicy** linked to MemberServerOU: **logon legal notice** text+title, **cache 5 logons**; test by disconnecting NIC.
- **3-4** **GPO application order**: Default Domain Policy (do not display user info when locked) → **Block Inheritance** on OU → **Enforced** overrides block.
- **3-5** **WMI Filter** `Win10WMIFilter`: `select * from Win32_OperatingSystem where Version like "10.%"`; apply to a GPO; verify with `GPRESULT /R`.
- **3-6** **User Configuration** vs Computer Configuration for Removable Storage Access (per-user vs per-machine).
- **3-7** **Group Policy Results Wizard** (RSoP) against Server1 + Mgr1.
- **3-8** **CIS password policy via GPO**: max age 60, min age 1, min length 14, complexity Enabled, history 24, reversible encryption Disabled; verify `gpupdate /force`, `rsop.msc`, `gpresult /h`, `secpol.msc`.

## Practical 4 Part 1 — WSUS
- **4-1** Prepare **Server2** (Win2022): static IP/DNS→PDC, **sysprep /Generalize** to fix duplicate SID, rename, join domain.
- **4-2** Add **WSUS** role (WID DB, content `C:\WSUS`); Config Wizard: sync from Microsoft, English only, product **Windows Server 2019**, **manual** sync; Synchronize Now. **Ports 8530/8531.** Microsoft Report Viewer for reports.
- **4-3** GPO **WSUS_Policy** on MemberServerOU: **Configure Automatic Updates = 4**; **Specify intranet update service location = `http://Server2:8530`**. `gpupdate /force`, `gpresult /R /V`, `usoclient.exe startscan`.
- **4-4** Create computer group **WinTestGroup**; move the client via Change Membership.
- **4-5** **Approve** Security Updates for the test group → Synchronize → client installs → Status Report.

## Practical 4 Part 2 — AD CS / PKI
- **4-6** Add **AD CS** role (Certification Authority + Web Enrolment + Online Responder → pulls IIS) on `SMWCA`; post-deploy as **Enterprise Root CA**, new private key. Needs **Domain Admins + Enterprise Admins**.
- **4-7** Default Domain Policy → **Automatic Certificate Request Settings** → new → **Computer** template (auto-enrol all domain machines).
- **4-8** IIS → **Server Certificates** → **Create Domain Certificate** (Common Name = FQDN); **bind** to site (https/443).
- **4-9** Download/install the **CA certificate chain** into **Trusted Root Certification Authorities** (auto-deployed via AD anyway).
- **4-10** Duplicate the **IPSec** template → `SMW IPSec` (Server 2016 compat, no manager approval, allow key export); **issue** it from the CA.
- **Optional 4-11..14** Fix **Web Server template** permissions (Domain Computers: Read+Enroll); enrol SSL cert with **SAN DNS entry** (browsers require it since 2017); **Require SSL** (403.4); **Require Client Certificate** (mutual SSL, disable Anonymous auth, enrol a user cert).

## Practical 5 Part 1 — IPsec (ICMP)
- **5-1/5-2** GPO **securedICMPPolicy** → IP Security Policy **ServerOneICMP**: filter list **ServerOneICMP Traffic** (source=Server1 IP, dest=Any, protocol=ICMP, mirrored), filter action **ICMP security** (Negotiate Security, no unsecured, AH+ESP), auth **pre-shared key `abc123def`**.
- **5-3** Baseline pings OK → **Assign** policy + link to MemberServerOU → `gpupdate` → only DC↔Win10 succeed (Server1 requires IPsec). Assign same policy to Win10's GPO → Win10↔Server1 succeed. **IPsec policy is independent of GPOs; each GPO assigns ≤1 policy.** Verify with `netsh` (elevated). Un-assign to reset (don't delete).

## Practical 5 Part 2 — VPN (IKEv2) + NPS
- **5** VPN server with **two NICs** (domain `192.168.137.86`, "public" host-only `192.168.186.86`). Duplicate IPsec template → **VPN** template (export key, **Server Authentication** app policy, Digital signature, Domain Computers auto-enrol). Enrol server cert (CN + SAN). Add **Network Policy Server + Remote Access (DirectAccess and VPN + Routing)** → **Deploy VPN Only** → RRAS wizard → external interface, automatic IP, no RADIUS. Configure **NPS Network Policy** (Grant, User Groups = Domain Users, auth methods). Client: same external subnet, edit **hosts** file, create VPN connection, force **IKEv2** in Security tab, connect with domain account. Check status in Remote Access Management console.
