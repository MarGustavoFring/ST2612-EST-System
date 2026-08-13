# 13 — GUI Navigation Paths (exact click-paths)

**Tagging — read this before quoting a path in an answer:**
**[LAB]** = the path appears in an ST2612 practical manual — the wording below is the manual's own wording, with the practical cited. Quote it as-is; this is what the lecturer wrote and marks against. **[STD]** = standard Windows Server 2022 navigation that is **not** written in any practical — accurate but *reconstructed*; if a mark depends on the exact wording, verify it live in the VM (see the last section).

Notation: `→` = "then click / select". Menu items are given in on-screen wording and capitalisation. Where a manual's wording differs from the on-screen label (the manuals often drop the trailing `…`), the manual's wording is what is quoted.

**Fast index:** [1 Server Manager](#1--server-manager--roles-and-features) · [2 AD DS](#2--active-directory-domain-services) · [3 DNS](#3--dns-manager) · [4 DHCP](#4--dhcp-manager) · [5 Group Policy](#5--group-policy-gpmc--editor) · [6 WSUS](#6--wsus) · [7 AD CS / PKI / IIS certs](#7--ad-cs-certificates-and-iis-ssl) · [8 IPsec](#8--ipsec-ip-security-policies) · [9 Firewall](#9--windows-defender-firewall-with-advanced-security) · [10 IIS](#10--iis-manager-non-certificate-tasks) · [11 Files/shares/EFS](#11--files-folders-shares-efs) · [12 VPN/RRAS/NPS](#12--remote-access-vpn-rras-nps) · [13 Misc consoles](#13--miscellaneous-consoles-and-run-shortcuts) · [14 Run shortcuts table](#run-dialog-shortcuts)

---
---
# 1 — Server Manager: roles and features

### Open Server Manager [LAB]
Launches automatically at administrator logon; otherwise **Start → Server Manager**.

### Add a role or feature [LAB — Practical 1-2, 4-6]
`Server Manager → Local Server → Manage → Add Roles and Features`
→ *Before You Begin* → **Next**
→ *Installation Type*: **Role-based or feature-based installation** → **Next**
→ *Server Selection*: **Select a server from the server pool** → pick the server → **Next**
→ *Server Roles*: tick the role → pop-up appears → **Add Features** → **Next**
→ *Features* → **Next** → (role-specific pages) → *Confirmation*
→ optionally tick **Restart the destination server automatically if required** → **Install**

> Practical 1-2 wording verbatim: *"At Server Manager -> Local Server -> Manage -> Add Roles and Features … Click 'Next' accept all default selection until reach Server Roles … Select Active Directory Domain Services -> Click Add Features -> Click Next accept all default selection until reach Confirmation -> Click Install"*

### Add extra **role services** to an already-installed role [LAB — Practical 3-2]
`Server Manager` → *Roles Summary* → click **Web Server** → right-hand pane → **Add Role Services**
→ under **Security** tick **Basic Authentication** / **Windows Authentication** → **Next** → **Install**
*(Practical 3-1 uses the same route for* **IP and Domain Restrictions***: "Under Roles Summary, click on Web Server->Security, check IP and Domain Restrictions".)*

### Remove a role or feature [STD]
`Server Manager → Manage → Remove Roles and Features` → select server → untick the role → **Next** → **Remove**

### Best Practices Analyzer (BPA) scan [LAB — Practical 1-7, exact five steps]
1. Open **Server Manager**.
2. Click **Local Server** in the left pane.
3. In the right pane, scroll to **Best Practices Analyzer**.
4. Click the down arrow for **TASKS**.
5. Click **Start BPA Scan** and wait for the scan to complete.

One line: `Server Manager → Local Server → (right pane) Best Practices Analyzer → TASKS ▾ → Start BPA Scan`
*(The same BPA tile appears on each role page — AD DS, DNS, DHCP, IIS — scanning only that role.)*
**Severities:** Information · Warning · Error. **Categories:** Configuration · Pre-deployment · Post-deployment · Performance · BPA Prerequisites.

### Local Server properties page [LAB — Practical 1-3]
`Server Manager → Local Server` → the **Properties** tile; every setting is a **blue clickable link**
(computer name, workgroup/domain, Windows Defender Firewall, Remote management, Remote Desktop, NIC teaming, Ethernet0 IP, IE Enhanced Security Configuration, Windows Update, Windows Defender Antivirus, time zone, product ID).

### Change the computer name [LAB — Practical 1-1]
Right-click the **Windows** button → **System** → **Change settings** → **Change** → enter the new name → **OK** → restart
**Alternative (Server Manager) [LAB — Practical 1-3]:** `Server Manager → Local Server → Properties` → click the blue **computer name** link → *System Properties* → **Change…**

### Change the IP address from Server Manager [LAB — Practical 1-3]
`Server Manager → Local Server → Properties` → click the blue **Ethernet0** IP-address link → *Network Connections* window → right-click the adapter → **Properties** → **Internet Protocol Version 4 (TCP/IPv4)** → **Properties**

### View adapter details in the GUI (no `ipconfig`) [LAB — Practical 1-5]
`Network Connections` → right-click **Ethernet0** → **Status** → **Details…**

### Join a domain — Windows 10 client [LAB — Practical 1-5]
Right-click the **Windows** menu → **System** → **Rename this PC (advanced)** → *System Properties* → **Change** → *Computer Name/Domain Changes* → enter the **Computer name**, select **Domain**, enter the domain name (e.g. `smw.soc.com`) → **OK** → supply domain credentials → restart

### Join a domain — Server [LAB — Practical 2-2 / 4-1, same dialog]
`Server Manager → Local Server → Properties` → click the **WORKGROUP** link → *System Properties* → **Change…** → **Domain** → enter the FQDN → **OK** → credentials → restart
> Practical 2-2 note: *any authenticated domain account* (e.g. `Mgr1`) can join a machine to the domain by default.

### Sysprep (regenerate SID on a cloned VM) [LAB — Practical 4-1]
Right-click the **Windows** button → **Run** → type **`sysprep`** → Enter → the sysprep folder opens → right-click **sysprep.exe** → **Run as administrator** → tick **Generalize** → **OK**

---
# 2 — Active Directory Domain Services

## 2.1 Promotion and functional levels

### Promote a server to a Domain Controller [LAB — Practical 1-2]
After the AD DS role installs, click the **notification flag** in the Server Manager header → **Promote this server to a domain controller**
→ *Deployment Configuration*: **Add a new forest** → **Root domain name** (FQDN, e.g. `smw.soc.com` — *"Please avoid using a single word"*) → **Next**
→ *Domain Controller Options*: set **Forest functional level** and **Domain functional level** (lab: **Windows Server 2012** for both); tick **Domain Name System (DNS) server** and **Global Catalog (GC)**; enter the **Directory Services Restore Mode (DSRM) password** (lab: `!QWER4321`) → **Next**
→ *DNS Options*: **no DNS delegation** needed for a first/primary DC → **Next**
→ *Additional Options*: take the default **NetBIOS domain name** → **Next**
→ *Paths*: take the defaults → **Next**
→ *Review Options* — the **View script** button shows the PowerShell equivalent → **Next**
→ *Prerequisites Check* → **Install** → server restarts

### Raise the **Domain** Functional Level [LAB — Practical 1-9, verbatim steps]
1. In **Server Manager**, click **Tools** and click **Active Directory Domains and Trusts**.
2. In the tree in the left pane, right-click the **domain name** (e.g. `smw.soc.com`).
3. Click **Raise Domain Functional Level**.
4. Select a functional level (lab: **Windows Server 2016**).
5. Click **Raise**.
6. Read the message box and click **OK**.
7. Read the acknowledgement box and click **OK**.
8. Close the Active Directory Domains and Trusts window.

### Raise the **Forest** Functional Level [LAB — Practical 1-9, verbatim steps]
1. In **Server Manager**, click **Tools** and click **Active Directory Domains and Trusts**.
2. In the tree in the left pane, right-click **Active Directory Domains and Trusts** (the root node).
3. Click **Raise Forest Functional Level**.
4. Select a functional level → **Raise** → **OK** → **OK** → close the window.

> **Raising is one-way — you can raise but never lower.** Raise the *domain* first, then the *forest*.

### Verify the current functional levels (without raising) [STD]
`Active Directory Domains and Trusts` → right-click the **domain** → **Properties** → *General* tab shows both levels.
*(The Raise… dialogs also display the current level at the top, which is the [LAB] route.)*

## 2.2 ADUC — opening and object management

### Open Active Directory Users and Computers (ADUC) [LAB — Practical 1-3 / 1-13]
`Server Manager → Tools → Active Directory Users and Computers`

### Open ADUC via a custom MMC [LAB — Practical 1-10, verbatim]
Right-click **Start** → **Run** → type **`mmc`** → **OK** → maximise the console → **File** menu → **Add/Remove Snap-in** → under *Available snap-ins* click **Active Directory Users and Computers** → **Add** → **OK**
*(Save the console at the end: close → **Yes** to save → choose **Desktop** → name it e.g. `Manage Accounts` → **Save**.)*

### Create a domain user [LAB — Practical 1-10, verbatim]
`ADUC` → left pane, expand **Active Directory Users and Computers** → expand the **domain name** → click the **Users** folder
→ **Action** menu (or right-click **Users** in the left pane) → point to **New** → click **User**
→ enter **First name / Full name / User logon name** → **Next**
→ enter **Password** and confirmation, tick **User must change password at next logon** → **Next**
→ verify the information → **Finish**

**Account options on that page** (know all four): *User must change password at next logon* · *User cannot change password* · *Password never expires* · *Account is disabled*.

### User object property tabs [LAB — Practical 1-10 walks the tabs]
`ADUC` → middle pane → **double-click the account** → tabs appear:
**General** (description) · **Address** · **Account** · **Profile** · **Telephones** · **Organization** · **Member Of** · **Dial-in** · **Environment** · **Sessions** · **Remote control** · **Remote Desktop Services Profile** · **COM+**
**Only after `View → Advanced Features` [STD]:** **Object** · **Security** · **Published Certificates** · **Password Replication** · **Attribute Editor**

**Account tab contents [STD]:** *User logon name* (UPN) · *User logon name (pre-Windows 2000)* (SAM) · **Logon Hours…** · **Log On To…** · *Unlock account* · **Account options** checkbox list · **Account expires** (Never / End of).

### Create an Organizational Unit (OU) [LAB — Practical 1-13, verbatim]
`ADUC` → right-click the **top domain** in the tree in the left pane (e.g. `smw.soc.com`) → point to **New** → click **Organizational Unit** → enter the name (e.g. `salesOU`) → **OK**

### Move an object into an OU [LAB — Practical 1-13 / 2-8]
`ADUC` → select the object (e.g. `User1`, `Staff1`, the Windows 10 computer object) → **drag** it into the OU → click **Yes** at the *"moving objects in Active Directory"* warning
**Menu alternative [STD]:** right-click the object → **Move…** → select the OU → **OK**
*(Practical 2-8: create `MemberServerOU` and move `Server1` out of the **Computers** container into it.)*

### Protect an OU from accidental deletion [STD — not walked in any practical]
- **At creation:** the *New Object – Organizational Unit* dialog contains the checkbox **Protect container from accidental deletion**, **ticked by default**.
- **Afterwards:** `ADUC` → **View** menu → tick **Advanced Features** *(essential — the Object tab is hidden without it)* → right-click the OU → **Properties** → **Object** tab → tick/untick **Protect object from accidental deletion** → **Apply** → **OK**
- **ADAC route [STD]:** `ADAC` → select the OU → **Properties** → same checkbox in the *Managed By / general* section.

> Mechanism (worth one line in an answer): it writes a **Deny ACE for `Everyone` on Delete and Delete Subtree**. Symptom if you forget: *"You do not have sufficient privileges to delete <OU>, or this object is protected from accidental deletion."*

### Delegate Control over an OU [LAB — Practical 1-13, verbatim steps]
1. Right-click the OU, such as `salesOU`.
2. Click **Delegate Control**.
3. Click **Next** when the *Delegation of Control Wizard* starts.
4. Click **Add**.
5. Click the **Advanced** button.
6. Click **Find Now**.
7. Select the user (e.g. `Mgr1`) → click **OK**.
8. Click **OK** in the *Select Users, Computers, or Groups* dialog box.
9. Click **Next** in the Delegation of Control Wizard.
10. Tick **Reset user passwords and force password change at next logon**.
11. Click **Next** → review the tasks → click **Finish**.

### Create a security group [LAB — Practical 1-14, verbatim]
`ADUC` → display the contents under the domain → click **Users** in the tree → **Action** menu → point to **New** → click **Group**
→ **Group name** box → under **Group scope** click **Domain local** / **Global** / **Universal** → under **Group type** ensure **Security** → **OK**
**Toolbar alternative [LAB]:** click the **Create a new group in the current container** icon on the button bar (*the icon with two heads*).

### Add members to a group [LAB — Practical 1-14, verbatim]
`ADUC` → double-click the group → **Members** tab → **Add** button → **Advanced** button in the *Select Users, Contacts, Computers, Service Accounts, or Groups* dialog box → **Find Now** → select the account(s) *(Ctrl-click for multiple)* → **OK** → **OK** → **OK**
*(AGDLP nesting in the lab: add `GlobalMgrs` (global) as a member of `DomainMgrs` (domain local) by the same route.)*

### Publish a shared folder in AD [LAB — Practical 2-5, verbatim]
`Server Manager → Tools → Active Directory Users and Computers` → right-click the **Users** folder in the tree *(or an OU, to delegate administration of the published folder)* → point to **New** → click **Shared Folder**
→ enter the **Name** for the published shared folder → enter the **Network path** (e.g. `\\servername\Users\Administrator\Documents\DocumentationXX`) → **OK**
*Client side:* File Explorer → **Network** node → **Search Active Directory**.

## 2.3 ADAC and Fine-Grained Password Policy

### Open Active Directory Administrative Center (ADAC) [STD]
`Server Manager → Tools → Active Directory Administrative Center` (Run → **`dsac.exe`**)

### Create a Fine-Grained Password Policy / PSO [STD path — the *task* is LAB (Practical 1-15), the click-path is not written in the manual]
`ADAC` → switch the left pane to **Tree View** → expand the **domain** → **System** → **Password Settings Container** → right-hand **Tasks** pane → **New** → **Password Settings**
→ set **Name**, **Precedence**, **Enforce minimum password length**, **Password must meet complexity requirements**, **Enforce password history**, **Enforce minimum/maximum password age**, and the **account lockout** settings
→ under **Directly Applies To** → **Add…** → select the **global security group** (lab: `GlobalMgrs`) → **OK** → **OK**

**Lab values (Practical 1-15):** length **6**, complexity **No**, history **3**, account lockout **None**, applied to **GlobalMgrs**, verified by logging in as **Mgr1** and changing the password.
**Precedence rule:** the **LOWEST** precedence number wins; a PSO applied directly to a *user* beats any group-linked PSO.
> Practical 1-15 does not give click-by-click steps — it points to the video *"How To Manage Fine-Grained Password Policies in Active Directory"*. If an exam answer must be word-perfect, verify this path in the VM.

### Enable the AD Recycle Bin [STD]
`ADAC` → select the domain → **Tasks** pane → **Enable Recycle Bin…** → **OK** → **OK** *(irreversible)*

### Active Directory Sites and Services [STD]
`Server Manager → Tools → Active Directory Sites and Services` (Run → **`dssite.msc`**)

---
# 3 — DNS Manager

### Open DNS Manager [LAB — Practical 2-1b: *"run Administrative Tools, DNS Manager"*]
`Server Manager → Tools → DNS` (Run → **`dnsmgmt.msc`**)

### Update the **Root Hints** list [LAB — Practical 2-1a, verbatim]
1. On the Domain Controller, start the **DNS Manager** and access the **properties** menu *(right-click the server name → **Properties**)*.
2. Select the **Root Hints** tab.
3. Click the **Copy from Server** button.
4. Enter the IP address of the root hints server (e.g. **`198.41.0.4`**, root server **A**) into the popup.
5. Press **OK**.
6. Close the properties menu by pressing **OK**.

**View the root hints list without editing [LAB — Practical 2-1b]:** `DNS Manager` → click your **Domain Controller computer name** → in the right-hand pane **double-click Root Hints**.
*Source for current root server IPs: https://root-servers.org/*

### Verify / set **Forwarders** [LAB — Practical 2-1b: *"Right click on the Forwarders to verify your forwarder settings"*]
`DNS Manager` → right-click the **server name** → **Properties** → **Forwarders** tab → **Edit…** → enter forwarder IPs → **OK**
*(The **Forwarders** node also appears directly in the console tree under the server on some builds.)*

### Create a **Reverse Lookup Zone** [LAB — Practical 2-1b]
`DNS Manager` → left pane → right-click **Reverse Lookup Zone** → select **New Zone** → *(New Zone Wizard)* **Next**
→ *Zone Type*: **Primary zone** (leave **Store the zone in Active Directory** ticked) → **Next**
→ *AD Zone Replication Scope*: take the default → **Next**
→ choose **IPv4 Reverse Lookup Zone** → **Next**
→ enter the **Network ID** — *"the first 3 bytes of your network segment"*; the wizard derives the zone name `x.y.z.in-addr.arpa` → **Next**
→ *Dynamic Update*: take the default (**Allow only secure dynamic updates**) → **Next** → **Finish**

> Practical 2-1b wording: *"Right click on the Reverse Lookup Zone and select New Zone. Take all the default value and choose the create a IPv4 Reverse Lookup Zone."*

### Create a **Forward Lookup Zone** [STD — the lab's forward zone is created automatically by DC promotion]
`DNS Manager` → expand the server → right-click **Forward Lookup Zones** → **New Zone…** → **Next**
→ *Zone Type*: **Primary zone** (+ **Store the zone in Active Directory**) → **Next**
→ *Replication scope* → **Next** → **Zone name** → **Next**
→ *Dynamic Update*: **Allow only secure dynamic updates** → **Next** → **Finish**

### Add a **PTR record** via the existing host (A) record [LAB — Practical 2-1b, the exam-likely one]
`DNS Manager` → under **Forward Lookup Zone** click your **domain name** → in the right-hand pane **double-click your Domain Controller computer name** (the host record) → tick the box **Update associated pointer (PTR) record** → **Apply** → **OK**
*Repeat for the Windows 10 client. The reverse lookup zone must exist first, or there is nowhere to write the PTR.*

### Create a **new host (A) record** [STD]
`DNS Manager` → right-click the forward zone → **New Host (A or AAAA)…** → **Name** → **IP address** → optionally tick **Create associated pointer (PTR) record** → **Add Host** → **Done**

### DNS **Aging / Scavenging** [STD — not covered in any practical; verify live if the mark hinges on wording]
**Server level (the switch + how often the server runs it):**
`DNS Manager` → right-click the **server** → **Properties** → **Advanced** tab → tick **Enable automatic scavenging of stale records** → set **Scavenging period** (default **7 days**) → **OK**

**Zone level (the two ageing intervals):**
`DNS Manager` → right-click the **zone** → **Properties** → **General** tab → **Aging…** button → tick **Scavenge stale resource records** → set **No-refresh interval** (default **7 days**) and **Refresh interval** (default **7 days**) → **OK**

**Set the default for every zone at once:** right-click the **server** → **Set Aging/Scavenging for All Zones…**
**Run scavenging now:** right-click the **server** → **Scavenge Stale Resource Records** → **Yes**
**See timestamps:** `DNS Manager` → **View** menu → **Advanced**

> Eligible for deletion after **No-refresh + Refresh = 14 days** by default. **Static (manually created) records have timestamp 0 and are never scavenged.**

### **Monitoring** tab — test a query [STD]
`DNS Manager` → right-click the **server** → **Properties** → **Monitoring** tab → tick **A simple query against this DNS server** and/or **A recursive query to other DNS servers** → **Test Now** *(or tick **Perform automatic testing at the following interval**)* → results show *Pass/Fail* per test.

### Clear the DNS server cache / restart / launch nslookup [STD]
`DNS Manager` → right-click the **server object** → **Clear Cache**
`DNS Manager` → right-click the **server object** → **All Tasks** → **Restart** / **Stop** / **Start**
`DNS Manager` → right-click the **server object** → **Launch nslookup**
**View the cache contents:** **View** menu → **Advanced** → a **Cached Lookups** node appears under the server.

---
# 4 — DHCP Manager

### Post-deployment DHCP configuration (authorise + create security groups) [LAB — Practical 1-4: *"you still need to complete the required post-deployment configurations … accept all the defaults"*]
`Server Manager` → **notification flag** → **Complete DHCP configuration** → *Description* → **Next** → *Authorization*: **Use the following user's credentials** (a Domain Admin) → **Commit** → **Close**
*This is what authorises the DHCP server in Active Directory and creates the `DHCP Administrators` / `DHCP Users` local groups.*

### Open the DHCP console [LAB — Practical 1-4: *"Access to the DHCP Manager via Server Manager"*]
`Server Manager → Tools → DHCP` (Run → **`dhcpmgmt.msc`**)

### Create a scope — the **New Scope Wizard**, page by page [LAB — Practical 1-4]
`DHCP` → expand the server → right-click the **IPv4** node → select **New Scope** → *(New Scope Wizard)* **Next**
1. **Scope Name** — *Name* and *Description* → **Next**
2. **IP Address Range** — **Start IP address**, **End IP address**, **Length** / **Subnet mask** *(must match your VMnet NAT segment)* → **Next**
3. **Add Exclusions and Delay** — *"leave it blank and Click Next to proceed"* → **Next**
4. **Lease Duration** — take the default (**8 days**) → **Next**
5. **Configure DHCP Options** — **Yes, I want to configure these options now** → **Next**
6. **Router (Default Gateway)** — *"You must enter your VMNet NAT gateway address"* (example in the manual: `192.168.137.2`) → **Add** → **Next**
7. **Domain Name and DNS Servers** — *"Double check if the domain name and DNS server address (It should be your PDC address.)"* → **Next**
8. **WINS Servers** — *"You can skip the next WINS Servers screen"* → **Next**
9. **Activate Scope** — **Yes, I want to activate this scope now** → **Next** → **Finish**

> Options set by those wizard pages: **003 Router**, **006 DNS Servers**, **015 DNS Domain Name**.

### Scope options vs Server options [STD]
**Scope options:** `DHCP` → expand server → **IPv4** → expand the scope → right-click **Scope Options** → **Configure Options…** → *General* tab → tick the option number (e.g. **003 Router**, **006 DNS Servers**, **015 DNS Domain Name**) → enter the value → **Add** → **OK**
**Server options:** `DHCP` → expand server → **IPv4** → right-click **Server Options** → **Configure Options…** → same dialog *(applies to every scope on the server)*
**Precedence, lowest → highest:** **Server options → Scope options → Class options → Reservation options** (most specific wins).

### Create a reservation [STD]
`DHCP` → **IPv4** → expand the scope → right-click **Reservations** → **New Reservation…** → **Reservation name**, **IP address**, **MAC address**, *Description*, **Supported types: Both / DHCP only / BOOTP only** → **Add** → **Close**
*(To reserve an address a client already holds: **Address Leases** → right-click the lease → **Add to Reservation**.)*

### Authorise / unauthorise the server in AD [STD]
`DHCP` → right-click the **server name** → **Authorize** *(or **Unauthorize**)* → refresh; the IPv4 node's red down-arrow turns into a green tick.
**Across the domain:** right-click **DHCP** (root node) → **Manage authorized servers…** → **Authorize…**

### Other useful nodes [STD]
`DHCP → IPv4 → <scope> →` **Address Pool** · **Address Leases** · **Reservations** · **Scope Options** · **Policies**
Activate / deactivate a scope: right-click the scope → **Activate** / **Deactivate**.
Backup/restore the database: right-click the **server** → **Backup…** / **Restore…**

---
# 5 — Group Policy (GPMC + Editor)

## 5.1 GPMC

### Open the Group Policy Management Console [LAB — Practical 1-11: *"Under Administrative Tools, run Group Policy Management"*]
`Server Manager → Tools → Group Policy Management` (Run → **`gpmc.msc`**)
Tree: **Group Policy Management → Forest: <forest> → Domains → <domain> →** OUs, **Group Policy Objects**, **WMI Filters**, **Starter GPOs**; plus **Sites**, **Group Policy Modeling**, **Group Policy Results**.

### Create a GPO **and link it** in one step [LAB — Practical 3-8, verbatim]
`GPMC` → expand your domain to see the Organizational Units → right-click the **OU** where the target computers are → select **"Create a GPO in this domain, and Link it here…"** → enter a descriptive **Name** (e.g. `CIS Password Policy`) → **OK**

### Create an **unlinked** GPO [LAB — Practical 5-1]
`GPMC` → right-click **Group Policy Objects** → **New** → enter the **Name** (e.g. `securedICMPPolicy`) → **OK**

### Link an existing GPO to an OU [LAB — Practical 3-3 / 5-3]
`GPMC` → right-click the **OU** (e.g. `MemberServerOU`) → choose **Link an Existing GPO** → select the GPO from the list → **OK**

### Edit a GPO [LAB — Practical 3-3]
`GPMC` → right-click the GPO (under the OU or under **Group Policy Objects**) → **Edit** → opens the **Group Policy Management Editor**

### Block Inheritance [LAB — Practical 3-4]
`GPMC` → right-click the **OU** (e.g. `MemberServerOU`) → choose **Block Inheritance**
*"You will see the OU icon change to a new one"* — a **blue exclamation mark** appears on the OU.

### Enforced [LAB — Practical 3-4]
`GPMC` → right-click the **GPO / GPO link** (e.g. **Default Domain Policy** under the domain) → choose **Enforced**
*The link icon gains a small padlock.* **Enforced beats Block Inheritance.**

### Security Filtering [STD]
`GPMC` → select the **GPO** → **Scope** tab → *Security Filtering* pane → **Add…** / **Remove** *(default entry is **Authenticated Users**)*
*Finer control:* **Delegation** tab → **Advanced** → set **Apply group policy = Allow/Deny** per principal.

### Apply a **WMI Filter** to a GPO [LAB — Practical 3-5]
`GPMC` → select the **GPO** → **Scope** tab → *WMI Filtering* dropdown at the bottom → choose the filter → **Yes** to confirm

### Create a **WMI Filter** [LAB — Practical 3-5, with the lab's exact values]
`GPMC` → right-click **WMI Filters** → **New…**
→ **Name**: `Win10WMIFilter`
→ **Description**: `Only match with Windows 10.* systems.`
→ **Add** → **Namespace**: `root\CIMv2` (the default)
→ **Query**: `select * from Win32_OperatingSystem where Version like "10.%"` → **OK** → **Save**
> Note from the manual: `10.%` matches **Windows 10, Windows 11, Windows Server 2019 and Windows Server 2022** — which is exactly why the lab's filter did *not* exclude Server 2019 as expected.

### Link order / precedence between multiple GPOs on one OU [STD]
`GPMC` → select the **OU** → **Linked Group Policy Objects** tab → select a link → use the **↑ ↓ arrows** on the left to change **Link Order**.
**Lowest Link Order number = highest precedence (applied last, wins).**
`GPMC` → select the **OU** → **Group Policy Inheritance** tab shows the final computed order including inherited GPOs.

### Group Policy **Results** Wizard (RSoP for another machine) [LAB — Practical 3-7, verbatim]
1. In the Domain Controller, run **Group Policy Management**.
2. Right-click **Group Policy Results** and choose **Group Policy Results Wizard**.
3. **Next** → choose **Another Computer** and enter `Server1`.
4. **Next** → when prompted for the specific user, select the `SMW\Mgr1` login account.
5. **Next** → *Summary of Selections* → **Next** → **Finish**.
Report tabs: **Summary** · **Details** · **Policy Events**. *(This is the "which GPOs actually applied, and which were filtered out" report.)*

### Group Policy **Modeling** Wizard (what-if) [STD]
`GPMC` → right-click **Group Policy Modeling** → **Group Policy Modeling Wizard** → choose a DC → specify user/computer container → simulate slow link, loopback, site, security groups, WMI filters → **Finish**

### Local RSoP on the machine itself [LAB — Practical 3-8]
Open Command Prompt and type **`rsop.msc`** → review under `Computer Configuration → Policies → Windows Settings → Security Settings → Account Policies → Password Policy`
*(Command equivalents used in the practicals: `gpupdate /force`, `gpresult /R`, `gpresult /R /V > gpresult.txt`, `gpresult /h report.html`.)*

## 5.2 Key paths **inside** the Group Policy Management Editor

### Account Policies — Password / Lockout / Kerberos [LAB — Practical 3-8]
`Computer Configuration → Policies → Windows Settings → Security Settings → Account Policies → Password Policy`
*(siblings: **Account Lockout Policy**, **Kerberos Policy**)*

**CIS password settings configured in Practical 3-8 (double-click each, set, OK):**
| Setting | Lab value |
|---|---|
| Maximum password age | **60** days |
| Minimum password age | **1** day |
| Minimum password length | **14** characters |
| Password must meet complexity requirements | **Enabled** |
| Enforce password history | **24** passwords remembered |
| Store passwords using reversible encryption | **Disabled** |

> Account policies affecting **domain** accounts must be set in a GPO linked at the **domain** level (normally the **Default Domain Policy**). For per-group exceptions use a **PSO/FGPP**, not another GPO.

### User Rights Assignment [LAB — Practical 1-11, verbatim]
`Computer Configuration → Policies → Windows Settings → Security Settings → Local Policies → User Rights Assignment`
→ in the right-hand pane double-click **Allow log on locally** → **Add User or Group** → **Browse** → type the name (e.g. `Mgr1`) → **Check Names** → **OK** → **OK** → **OK**
> Practical 1-11 does this in the **Default Domain Controller Policy** — *"(Note: DO NOT select the Default Domain Policy instead)"* — because only that GPO controls logon rights on DCs.

### Security Options [LAB — Practical 3-3 / 3-4]
`Computer Configuration → Policies → Windows Settings → Security Settings → Local Policies → Security Options`
Settings used in the practicals:
- **Interactive logon: Message text for users attempting to log on** → lab text: *"Unauthorised access is strictly prohibited and will be investigated. Your activities may be monitored and logged."*
- **Interactive logon: Message title for users attempting to log on** → lab text: *"Legal Notice"*
- **Interactive logon: Number of previous logons to cache (in case domain controller is not available)** → lab value: **5**
- **Interactive logon: Display user information when the session is locked** → lab value: **Do not display user information**

### Audit Policy [STD]
`Computer Configuration → Policies → Windows Settings → Security Settings → Local Policies → Audit Policy`
→ double-click e.g. **Audit account logon events** → tick **Define these policy settings** → tick **Success** and/or **Failure** → **OK**
**Granular version [STD]:** `… → Security Settings → Advanced Audit Policy Configuration → Audit Policies → <category>` (~60 subcategories). Results land in **Event Viewer → Windows Logs → Security**.

### Public Key Policies [LAB — Practical 4-7]
`Computer Configuration → Policies → Windows Settings → Security Settings → Public Key Policies`
Child nodes: **Encrypting File System** · **Data Protection** · **BitLocker Drive Encryption** · **Automatic Certificate Request Settings** · **Trusted Root Certification Authorities** · **Enterprise Trust** · **Intermediate Certification Authorities** · **Trusted Publishers** · **Untrusted Certificates** · **Trusted People** · **Certificate Services Client - Certificate Enrollment Policy** · **Certificate Services Client - Auto-Enrollment**
*(See §7.4 for the two auto-enrolment routes.)*

### IP Security Policies [LAB — Practical 5-1]
`Computer Configuration → Policies → Windows Settings → Security Settings → IP Security Policies on Active Directory (<domain>)`
*(See §8.)*

### Windows Update / WSUS client settings [LAB — Practical 4-3]
`Computer Configuration → Policies → Administrative Templates → Windows Components → Windows Update`
*(See §6.4.)*

### Removable Storage Access (USB block) [LAB — Practical 3-6]
Computer scope: `Computer Configuration → Policies → Administrative Templates → System → Removable Storage Access → Deny read access` / **Deny write access**
User scope: `User Configuration → Policies → Administrative Templates → System → Removable Storage Access → Deny read access` / **Deny write access**
> The manual's point: these settings exist in **both** Computer Configuration and User Configuration. Computer scope blocks *every* user on that machine; User scope blocks *that user* on every machine the GPO reaches.

### Windows Defender Firewall inside a GPO [LAB — Practical 5-3 hint: *"Use Group Policy to adjust your VMs firewall settings"*]
`Computer Configuration → Policies → Windows Settings → Security Settings → Windows Defender Firewall with Advanced Security → Windows Defender Firewall with Advanced Security - LDAP://…` → **Inbound Rules** → right-click → **New Rule…**

### Import a security template (.inf) into a GPO [STD]
`Computer Configuration → Policies → Windows Settings` → right-click **Security Settings** → **Import Policy…** → select the `.inf` file

---
# 6 — WSUS

### 6.1 Install and first-run configuration [LAB — Practical 4-2]
`Server Manager → Add roles and features` → *Server Roles*: **Windows Server Update Services** → **Add Features**
→ *WSUS Role Services*: **WID Connectivity** + **WSUS Services** (default; WID = Windows Internal Database, used because the lab has no MS SQL server)
→ *Content location*: tick **Store updates in the following location** → `C:\WSUS` *(the wizard creates the folder)*
→ *Web Server Role (IIS)* pages → **Next** → **Install**
→ when finished, the alert flag shows **Launch Post-Installation tasks** → click it and wait.

**Open the console the first time [LAB — Practical 4-2]:** `Server Manager` → select the **Windows Server Update Services** node in the left pane → right-click in the main pane → **Windows Server Update Services** *(management console)*.
**Normal route [STD]:** `Server Manager → Tools → Windows Server Update Services`.

### 6.2 WSUS Server Configuration Wizard [LAB — Practical 4-2, page by page]
Runs automatically the first time the console opens.
1. *Before You Begin* → **Next** · *Microsoft Update Improvement Program* → **Next**
2. **Choose Upstream Server** — leave the default **Synchronize from Microsoft Update** → **Next**
3. **Specify Proxy Server** — none needed in the lab → **Next**
4. **Connect to Upstream Server** — click **Start Connecting** *(the manual warns this may take up to an hour)* → **Next**
5. **Choose Languages** — **English** only, *"to conserve storage requirement"* → **Next**
6. **Choose Products** — minimum set (lab: **Windows Server 2019**) → **Next**
7. **Choose Classifications** — take the default *(lab guidance: at minimum **Critical Updates + Security Updates**, plus **Definition Updates**)* → **Next**
8. **Set Sync Schedule** — **Synchronize manually** → **Next**
9. tick **Begin initial synchronization** → **Next** → **Finish**

**Re-run the wizard later [LAB — Practical 4-2]:** `WSUS console` → **Options** → **WSUS Server Configuration Wizard** *(the last entry in the Options pane)*.
*You must run one full synchronization before the complete Products and Classifications lists appear.*

### 6.3 Console navigation [LAB — Practical 4-2 → 4-5]
Left pane tree: **<server> →** **Updates** (*All Updates, Critical Updates, Security Updates, WSUS Updates*) · **Computers** (*All Computers → Unassigned Computers, <your groups>*) · **Downstream Servers** · **Synchronizations** · **Reports** · **Options**

**Synchronize now [LAB]:** `WSUS` → **Synchronizations** → *Actions* pane (far right) → **Synchronize Now**
**Synchronization report [LAB]:** `WSUS` → **Synchronizations** → select the sync in the middle pane → *Actions* pane → **Synchronization Report** *(needs Microsoft Report Viewer installed)*

**Create a computer group [LAB — Practical 4-4]:** `WSUS` → left pane, expand **Computers** → right-click **All Computers** → choose **Add Computer Group** → **Name** (lab: `WinTestGroup`) → **Add**
**Move a computer into a group [LAB — Practical 4-4]:** `WSUS` → left pane → **Unassigned Computers** → right-click the computer → choose **Change Membership** → tick the group → **OK**
**If no computers are listed [LAB — Practical 4-3]:** change **Status** to **Any** and click **Refresh**; if still empty, right-click the **Computers** label → **Search** to force an Active Directory search.

**Approve an update [LAB — Practical 4-5]:** `WSUS` → expand **Updates** → click **Security Updates** → set *Approval* = **Unapproved** and *Status* = **Needed** → **Refresh** → select one or two updates → right-click → **Approve** → click the target group → **Approved for Install** → **OK**
*Verify:* change the **Approval** dropdown to **Approved** → **Refresh** → the approved update is listed. It downloads from Microsoft at the **next synchronization**.

**Computer status report [LAB — Practical 4-5]:** `WSUS` → expand **Computers → All Computers** → click **WinTestGroup** → right-click the computer → **Status Report**

### 6.4 WSUS client GPO [LAB — Practical 4-3, exact settings]
`Computer Configuration → Policies → Administrative Templates → Windows Components → Windows Update`

| Setting | Lab configuration |
|---|---|
| **Configure Automatic Updates** | **Enabled** → select **4 - Auto download and schedule the install** → tick **Install during automatic maintenance** → **OK** |
| **Specify intranet Microsoft update service location** | **Enabled** → type `http://Server2:8530` in **both** *"Set the intranet update service for detecting updates"* and *"Set the intranet statistics server"* → **OK** |
| **Automatic Updates detection frequency** | Optional; default **22 hours** |

**Apply and verify (Practical 4-3):** on the client, elevated prompt → `gpupdate /force` → `gpresult /R /V > gpresult.txt`.
**Force a check-in:** `Server Manager → Local Server → Windows Update` link → **Check for updates**; on Windows 10 and later run **`usoclient.exe startscan`**.
**Ports: HTTP 8530 / HTTPS 8531.** Clients poll every **22 hours** by default; allow ~20 min after the GPO applies before the client first contacts WSUS.

---
# 7 — AD CS, certificates and IIS SSL

## 7.1 Install and configure the CA

### Install the AD CS role [LAB — Practical 4-6]
Log on to the CA server (lab name `SMWCA`) **with an account in both Domain Admins and Enterprise Admins**.
`Server Manager → Add roles and features` → **Role-based or feature-based installation** → *Select server roles*: **Active Directory Certificate Services** → **Add Features** → **Next**
→ *Role Services*: tick **Certification Authority**, **Certification Authority Web Enrollment**, **Online Responder** *(the wizard prompts that IIS and other services must also be installed)*
→ *Web Server (IIS) Role Services*: additionally enable **Basic Authentication** and **Centralized SSL Certificate Support** on top of the defaults
→ *Confirmation*: tick **Restart the destination server automatically if required** → **Install**

### Post-deployment configuration [LAB — Practical 4-6]
`Server Manager` → **AD CS** menu / **notification flag** → click **more** → **Configure Active Directory Certificate Services on the destination server**
→ *Credentials* — must belong to **Domain Admins and Enterprise Admins** → **Next**
→ *Role Services* — **configure one role service at a time** → tick **Certification Authority** → **Next**
→ *Setup Type*: **Enterprise CA** → **Next**
→ *CA Type*: **Root CA** → **Next**
→ *Private Key*: **Create a new private key** → **Next**
→ *Cryptography for CA*: take the lab settings → **Next**
→ *CA Name*: take all the default values → **Next**
→ *Validity Period* → **Next** → *Certificate Database* → **Next** → *Confirmation* → **Configure**
→ answer **Yes** to the prompt to configure the remaining role services → repeat for **Certification Authority Web Enrollment** and then **Online Responder**
> *"Take note that Web Enrolment Configuration does not prompt you for any options"* — and neither does Online Responder.

### Open the Certification Authority console [LAB — Practical 4-10]
`Server Manager → Tools → Certification Authority` *(the manual: "Should be the first or second choice in the Tools menu")* (Run → **`certsrv.msc`**)
Console tree: `<CA name> →` **Revoked Certificates** · **Issued Certificates** · **Pending Requests** · **Failed Requests** · **Certificate Templates**

## 7.2 Certificate templates

### Open the Certificate Templates Console — two routes
**Via MMC [LAB — Practical 4-10]:** Start → search box → type **`MMC`** → Enter → **File** → **Add/Remove Snap-in** → locate and add **Certificate Templates** → **OK** → double-click **Certificate Templates** in the left pane to list every template.
**Via the CA console [LAB — Practical 4-11 Optional Lab]:** `Certification Authority` → right-click the **Certificate Templates** node in the left pane → click **Manage**.

### Duplicate and configure a template [LAB — Practical 4-10 (IPsec) and Practical 5-2 (VPN)]
`Certificate Templates Console` → highlight the source template (e.g. **IPSec**) → right-click → **Duplicate Template**
→ **Compatibility** tab — *"For the current ST2612 Lab setup, we should select Server 2016 for both settings"*: **Certification Authority = Windows Server 2016**, **Certificate recipient = Windows Server 2016**
→ **General** tab — **Template display name** (e.g. `SMW IPSec`), **Template name** (e.g. `SMW IPSec Template`)
→ **Request Handling** tab — tick **Allow private key to be exported** *(so the requester can export the private key)*
→ **Issuance Requirements** tab — ensure **CA certificate manager approval** is **NOT** checked *(this is what makes auto-enrolment possible)*
→ **Extensions** tab → select **Application Policies** → **Edit…** → *(VPN template, Practical 5-2)* **Remove** *"IP security IKE intermediate"* and **Add** *"Server Authentication"*
→ **Extensions** tab → select **Key Usage** → **Edit…** → ensure **Digital signature** is selected
→ **Security** tab — ensure **Domain Computers** is in *Group or user names*; tick **Read**, **Enroll** and **Autoenroll**
→ **Apply** → **OK**

### Fix "the Web Server template is greyed out" — template permissions [LAB — Practical 4-11 Optional Lab]
On the CA, logged in as an **Enterprise Admins** member:
`Certification Authority` → right-click **Certificate Templates** → **Manage** → locate **Web Server** → right-click → **Properties** → **Security** tab → **Add** → select **Domain Computers** → tick **Allow** for **Read** and **Enroll** → **Apply** → **OK**
> Root cause to state in the answer: by default **Domain Computers has no Enroll permission on the Web Server template**, so the template does not appear in the Certificate Enrollment list (even with *Show all templates* ticked it shows as unavailable).

### Publish a template so the CA can issue it [LAB — Practical 4-10]
`Certification Authority` → expand your Root CA node → right-click **Certificate Templates** → **New** → **Certificate Template to Issue** → select the template (e.g. `SMW IPSec`) → **OK**
*The template now appears in the CA's Certificate Templates list and clients can enrol for it.*

## 7.3 Enrolling, exporting and installing certificates

### Certificates MMC snap-in [LAB — Practical 5-2 / 4-11]
Run → **`mmc`** → **File** → **Add/Remove Snap-in…** → **Certificates** → **Add** → choose **Computer account** *(or **My user account** for a user certificate)* → **Next** → **Local computer** → **Finish** → **OK**
**Shortcuts [STD]:** **`certlm.msc`** = Certificates (Local Computer) · **`certmgr.msc`** = Certificates (Current User)

### Request a new certificate [LAB — Practical 5-2 / 4-11]
`Certificates (Local Computer)` → right-click **Personal** → **All Tasks** → **Request New Certificate…** → **Next** → *Select Certificate Enrollment Policy*: **Active Directory Enrollment Policy** → **Next**
→ tick the template (e.g. **VPN**, **Web Server**); if it shows *"More information is required to enroll for this certificate. Click here to configure settings"*, click the link *(or click the **Details** column → **Properties**)*
→ **Subject** tab → under *Subject name* choose **Type: Common name**, **Value = the server's FQDN** → **Add**
  *(Practical 4-11 also adds:* Organization `ST2612`, Organization Unit `Lab6`, Locality `sg`, State `sg`, Country `SG`*)*
→ **Subject** tab → under *Alternative name* choose **Type: DNS**, **Value = the same FQDN** → **Add**
→ **General** tab → **Friendly name** and **Description**
→ **Apply** → **OK** → **Enroll** → **Finish**

> ⭐ **Why the SAN entry matters** (verbatim from Practical 4-11): *"The modern-day browsers (since 2017) require the SSL certificate to contain an Alternative name entry (DNS) to hold the FQDN of the server. Without this DNS entry in the certificate, most of the browsers will flag it out as an invalid certificate warning!"* — a Common Name alone is **not** enough.
> To see all templates the CA offers regardless of availability: tick **Show all templates** on the enrolment page.

### Export a certificate **with its private key** [LAB — Practical 5-2]
`Certificates (Local Computer) → Personal → Certificates` → right-click the certificate → **All Tasks** → **Export…** → **Next**
→ **Yes, export the private key** → **Next**
→ **Personal Information Exchange - PKCS #12 (.PFX)** *(keep the default options)* → **Next**
→ tick **Password**, enter a **strong** password → **Next**
→ **Browse…** → file name → **Next** → **Finish**

### Download and install the CA certificate chain via web enrolment [LAB — Practical 4-9]
Browse to **`https://<FQDN of your Root CA server>/certsrv`** *(supply credentials if prompted — no special privilege is needed to download a root CA certificate)*
→ click **Download a CA certificate, certificate chain, or CRL**
→ check that **Current [<Your Root CA Record>]** is selected → click **Download CA certificate chain** → save to the Downloads folder
→ **Do not open the downloaded file directly** — go to the download folder, **right-click the file → Install Certificate** → **Next**
→ *Store Location*: **Local Machine** → **Next**
→ **Place all certificates in the following store** → **Browse…** → **Trusted Root Certification Authorities** → **OK** → **Next** → **Finish**

### Inspect the trusted root store via Internet Options [LAB — Practical 4-9]
Search **Internet Options** → *Internet Properties* → **Content** tab → **Certificates** → **Trusted Root Certification Authorities** tab
> Domain-joined machines receive the Enterprise Root CA certificate **automatically via Active Directory** — the manual walkthrough above is the manual method for non-domain clients.

## 7.4 Auto-enrolment GPO — **two different paths, know both**

### (a) The practical's route — Automatic Certificate Request Settings [LAB — Practical 4-7]
`GPMC` → edit the **Default Domain Policy**
→ `Computer Configuration → Policies → Windows Settings → Security Settings → Public Key Policies → Automatic Certificate Request Settings`
→ **right-click the right-hand side panel** → **New** → **Automatic Certificate Request…** *(starts a wizard)* → **Next**
→ select only **Computer** *(a type of Policy Templates)* → **Next** → **Finish**

### (b) The modern route — Certificate Services Client – Auto-Enrollment [STD]
`Computer Configuration → Policies → Windows Settings → Security Settings → Public Key Policies` → double-click **Certificate Services Client - Auto-Enrollment**
→ **Configuration Model: Enabled** → tick **Renew expired certificates, update pending certificates, and remove revoked certificates** and **Update certificates that use certificate templates** → **OK**
*(User equivalent: `User Configuration → Policies → Windows Settings → Security Settings → Public Key Policies → Certificate Services Client - Auto-Enrollment`.)*

> **Which to quote?** If the question says "as you did in the practical", answer **(a)** — that is Practical 4-7's wording. If it asks how modern auto-enrolment works, answer **(b)**, and note it must be paired with template ACLs granting **Read + Enroll + Autoenroll** and a template that does **not** require CA manager approval. Mentioning both earns the mark either way.

## 7.5 IIS server certificates and HTTPS

### Server Certificates — create a domain certificate [LAB — Practical 4-8]
`IIS Manager` → select the **server node** → double-click **Server Certificates** → *Actions* pane → **Create Domain Certificate…**
→ *Distinguished Name Properties*: **Common name** *(must exactly match the web server's FQDN, e.g. `smwca.kitty.org`)*, **Organization**, **Organizational unit**, **City/locality**, **State/province**, **Country/region** → **Next**
→ *Online Certification Authority*: **Select…** your own CA → **Friendly name** (lab: `certSrvSSL1`) → **Finish**
> The **Create Domain Certificate** wizard produces a certificate with a **Common Name only and no SAN**, which is exactly why the browser still warns. Practical 4-11 fixes this by enrolling through the **Certificates MMC** with a **DNS Alternative name** instead.

### Add an HTTPS binding [LAB — Practical 4-8 / 4-11]
`IIS Manager` → expand the server → **Sites** → select the site (e.g. **Default Web Site**) → *Actions* pane → **Bindings…** → **Add…**
→ **Type: https** → **IP address: All Unassigned** → **Port: 443** → **SSL certificate:** select it by its **friendly name** *(the **View…** button shows the certificate contents — use it to confirm the Alternative name is present)* → **OK** → **Close**

### Require SSL [LAB — Practical 4-13 Optional Lab]
`IIS Manager` → console tree → click the site or virtual directory (lab: **MutualSSL**) → centre pane → double-click **SSL Settings** → tick **Require SSL** → *Actions* pane → **Apply**
*Effect: HTTP access to that path is refused (HTTP 403.4 — SSL required); HTTPS keeps working.*

### Require **client certificates** (mutual SSL) [LAB — Practical 4-14 Optional Lab]
`IIS Manager` → select the virtual directory → **SSL Settings** → tick **Require SSL** → under **Client certificates** select **Require** *(options: **Ignore** / **Accept** / **Require**)* → *Actions* → **Apply**
**Then** you must also fix authentication: select the directory → double-click **Authentication** → **disable Anonymous Authentication** → **enable Windows Authentication** and disable all the rest.
*Client side: the user needs a **User certificate** issued by the same Root CA in their personal store — enrol it with the **Certificates (Current User)** MMC snap-in.*

---
# 8 — IPsec (IP Security Policies)

All of §8 is **[LAB — Practical 5-1]** unless marked otherwise.

### Where IPsec policies live
`GPMC` → edit the GPO (lab: `securedICMPPolicy`) → `Computer Configuration → Policies → Windows Settings → Security Settings → IP Security Policies on Active Directory (<domain>)`
Three default policies are already listed: **Client (Respond Only)** · **Server (Request Security)** · **Secure Server (Require Security)**.

### Create an IP Security Policy
Right-click **IP Security Policies on Active Directory** → choose **Create IP Security Policy** *(starts the IP Security Policy Wizard)* → **Next**
→ **Name** = `ServerOneICMP` *(+ description)* → **Next**
→ *Requests for Secure Communication*: take the default — **leave "Activate the default response rule" unchecked** → **Next**
→ *Completing the IP Security Policy Wizard*: verify **Edit properties** is checked → **Finish**

### Add a rule — the Security Rule Wizard (the **five elements**)
In the policy **Properties** → **IP Security Rules** tab → **ensure the default entry is unchecked** → **Add** → *(Security Rule Wizard)* **Next**

1. **Tunnel Endpoint** → **This rule does not specify a tunnel** → **Next**
2. **Network Type** → **Local area network (LAN)** → **Next**
3. **IP Filter List** → **Add…** → **Name** = `ServerOneICMP Traffic` → **Add** *(IP Filter Wizard)* → **Next**
   → *Description*: `Match all incoming or outgoing ICMP traffic of ServerOne`; tick **Mirrored. Match packets with the exact opposite source and destination addresses** → **Next**
   *(verified verbatim 2026-08-12 from `smw_pract5_part1.docx` `image10.png` — the checkbox has **no** "Also")*
   → *IP Traffic Source*: **Source address: A specific IP Address or Subnet** → `<IP address of Server1>` → **Next**
   → *IP Traffic Destination*: **Destination address: Any IP Address** → **Next**
   → *IP Protocol Type*: **ICMP** → **Next** → **Finish** → **OK**
   → back on the wizard page, **select `ServerOneICMP Traffic`** as the filter list → **Next**
4. **Filter Action** → **Add…** *(Filter Action Wizard)* → **Next** → **Name** = `ICMP security` → **Next**
   → *Filter Action General Options*: **Negotiate security** → **Next**
   → *Communicating with computers that do not support IPsec*: **Do not allow unsecured communication** → **Next**
   → *IP Traffic Security*: **Custom** → **Settings…** → tick **both** *Data and address integrity without encryption (AH)* **and** *Data integrity and encryption (ESP)* → **OK** → **Next** → **Finish**
   → **select `ICMP security`** as the filter action → **Next**
5. **Authentication Method** → **Use this string to protect the key exchange (preshared key)** → enter `abc123def` → **Next** → **Finish**
Then **OK** to close the policy properties.

*(Other authentication choices on that page: **Active Directory default (Kerberos V5 protocol)** — the default and least admin effort; **Use a certificate from this certification authority (CA)** — requires a PKI.)*

### Phase 2 algorithm settings — Filter Action → **Custom → Settings…** [LAB]
- **Data and address integrity without encryption (AH)** → Integrity algorithm: **MD5** / **SHA1**
- **Data integrity and encryption (ESP)** → Integrity: **MD5 / SHA1**; Encryption: **DES / 3DES** *(newer builds add AES)*
- **Session key settings**: *Generate a new key every* **N Kbytes** (default 100000) / **N seconds** (default 3600)

### Phase 1 (key exchange) settings [STD]
Policy **Properties** → **General** tab → **Settings…** → *Key Exchange Settings* → **Methods…** → per-method: **Integrity (SHA1/MD5)**, **Encryption (3DES/DES)**, **Diffie-Hellman Group (Low(1) / Medium(2) / High(2048))**; plus **Master key perfect forward secrecy (PFS)** and key lifetimes.

### Assign / un-assign a policy [LAB — Practical 5-3]
Use GPMC to edit the GPO → locate the **IP Security Policies** container → right-click the policy (e.g. `ServerOneICMP`) → choose **Assign** *(or **Un-assign**)* → close the GPO editor → link the GPO to the OU that hosts the target machine → run `gpupdate` on the target.

> ⭐ Facts the practical explicitly makes you record:
> - **IPsec policies are independent of GPOs** — once created in AD, the policy appears in **every** GPO's IP Security Policies node, just **unassigned**. To arm a second machine, edit the GPO already linked to *its* OU and **Assign** the same policy there.
> - **Each GPO can assign at most ONE IPsec policy**, and **only one policy can be active on a computer at a time**.
> - Verify from an **elevated** prompt: `netsh ipsec static show gpoassignedpolicy`. Without admin rights netsh runs but shows **no IPsec information at all**.
> - Reset after the lab: **un-assign** the policy from all GPOs — **do not delete it**.

---
# 9 — Windows Defender Firewall with Advanced Security

### Open the console [LAB — Practical 1-8, verbatim]
Left-click the **Windows** button → expand **Windows Administrative Tools** → click **Windows Firewall with Advanced Security**
(Run → **`wf.msc`**; or `Control Panel → Windows Defender Firewall → Advanced settings`)

### Check the active profile [LAB — Practical 1-8]
The **Overview** pane on the console home page lists **Domain Profile**, **Private Profile** and **Public Profile**, with *"… is Active"* beside the one currently in effect.

### Inbound rules [LAB — Practical 1-8]
Left pane → **Inbound Rules** → sort by **Name**.
- DNS server rules are named **DNS (UDP, Incoming)** and **DNS (TCP, Incoming)** → **UDP 53 / TCP 53**.
- Double-click a rule → tabs **General** · **Programs and Services** · **Remote Computers** · **Protocols and Ports** · **Scope** *(this is where any source-IP restriction would be)* · **Advanced** · **Local Principals** · **Remote Users**.

### Enable ping (ICMP echo) [LAB — Practical 5-3 hint: *"To enable ping: look for the File and Printer Sharing Rule"*]
**Inbound Rules** → find **File and Printer Sharing (Echo Request - ICMPv4-In)** → right-click → **Enable Rule**

### Create a new inbound rule [STD]
Left pane → **Inbound Rules** → *Actions* pane → **New Rule…** → *Rule Type*: **Program / Port / Predefined / Custom** → **Next** → protocol + ports → **Next** → *Action*: **Allow the connection** / **Allow the connection if it is secure** / **Block the connection** → **Next** → *Profile*: **Domain / Private / Public** → **Next** → **Name** → **Finish**

### Profile properties [STD]
Right-click **Windows Defender Firewall with Advanced Security** (root node) → **Properties** → tabs **Domain Profile** · **Private Profile** · **Public Profile** · **IPsec Settings**
→ per profile: *Firewall state*, *Inbound connections* (Block / Block all / Allow), *Outbound connections*, **Settings → Customize…** (notifications, unicast response), **Logging → Customize…**

### Connection Security Rules (the modern replacement for IPsec policies) [STD]
Left pane → **Connection Security Rules** → right-click → **New Rule…**
→ *Rule Type*: **Isolation** / **Authentication exemption** / **Server-to-server** / **Tunnel** / **Custom** → **Next**
→ *Requirements*: **Request authentication for inbound and outbound connections** / **Require inbound and request outbound** / **Require inbound and outbound** → **Next**
→ *Authentication Method*: **Default / Computer and User (Kerberos V5) / Computer (Kerberos V5) / Computer certificate / Advanced** → **Next** → *Profile* → **Next** → **Name** → **Finish**
**Monitoring:** left pane → **Monitoring → Security Associations → Main Mode / Quick Mode** shows live SAs.

---
# 10 — IIS Manager (non-certificate tasks)

### Install the Web Server (IIS) role [LAB — Practical 3-1]
`Server Manager → Add Roles and Features` → *Server Roles*: **Web Server (IIS)** → **Add Features** → *Role Services*: *"Take all the default services but ensure you have selected **Windows Authentication** under the security settings"* → **Install**
*Creates `C:\inetpub\wwwroot`, the default web content folder.*

### Open IIS Manager [LAB — Practical 3-1 / 4-12]
`Server Manager → Tools → Internet Information Services (IIS) Manager` *(Practical 4-12: "Click Start, Administrative Tools, Internet Information Service (IIS) Manager")* (Run → **`inetmgr`**)

### Add a virtual directory [LAB — Practical 3-1 / 4-12]
`IIS Manager` → expand the server → expand **Sites** → right-click **Default Web Site** → **Add Virtual Directory…** → **Alias** (lab: `webdoc`, `MutualSSL`) → **Physical path** (lab: `C:\MyWebsite`, `C:\sslDemoWeb`) → take the default pass-through authentication → **OK**

### Authentication [LAB — Practical 3-2]
`IIS Manager` → expand the site → select the folder/virtual directory (lab: **admin** under **Webdoc**) → in the middle pane **double-click Authentication** → right-click a method → **Enable** / **Disable**
Methods: **Anonymous Authentication** · **ASP.NET Impersonation** · **Basic Authentication** · **Digest Authentication** · **Forms Authentication** · **Windows Authentication**
> Practical 3-2's sequence: disable **Anonymous**, enable **Basic** → browser prompts for `SMW\Mgr1` *(note: Base64, trivially reversed)*; then disable **Basic**, enable **Windows** → no prompt, existing credentials are used and **the password never crosses the network**.

### Directory Browsing [LAB — Practical 3-1]
`IIS Manager` → select the folder (lab: `userlist`) → double-click **Directory Browsing** → *Actions* pane → **Enable** / **Disable**
> *"It is generally NOT a good security practice to allow users to view a directory listing of your web server, so disable Directory Browsing."*

### IPv4 Address and Domain Restrictions [LAB — Practical 3-1]
First add the role service: `Server Manager` → *Roles Summary* → **Web Server** → **Security** → tick **IP and Domain Restrictions** → install *(may need a restart)*.
Then: `IIS Manager` → click your website → in the middle pane **double-click IPv4 Address and Domain Restrictions** → *Actions* pane → **Add Allow Entry…** / **Add Deny Entry…** / **Edit Feature Settings…** *(sets the default access and enables **domain-name** restrictions, which require reverse DNS)*

### Restart / stop / start a site [STD]
`IIS Manager` → select the site → *Actions* pane → **Manage Website → Restart / Start / Stop**; server level: *Actions* → **Restart / Start / Stop**.

---
# 11 — Files, folders, shares, EFS

### NTFS permissions — grant a group Modify [LAB — Practical 2-3b, verbatim]
Right-click the folder → **Properties** → **Security** tab → **Edit** button → **Add** button
→ **Advanced** button in the *Select Users, Computers, Service Accounts, or Groups* dialog box → **Find Now** → select the group (lab: `DomainMgrs`) → **OK** → **OK**
→ in the **Permissions** dialog box ensure the group is selected → tick the **Allow** box for **Modify** → **OK** → **OK**
*(Greyed-out ticked boxes = **inherited** permissions and cannot be cleared here.)*

### Advanced (special) permissions [LAB — Practical 2-3d, verbatim]
Properties → **Security** tab → **Edit** → **Add** → **Advanced** → **Find Now** → double-click the group (lab: `Domain Users`) → **OK** → **OK**
→ back on **Security**, ensure the group is selected → **Advanced** button
→ select the entry under **Permission entries** → **Edit** button → **Show advanced permissions**
→ tick **Allow** for: **Create files / write data**, **Create folders / append data**, **Delete subfolders and files**, **Delete**
→ tick **Only apply these permissions to objects and/or containers within this container** *(i.e. do not propagate below this level)*
→ **OK** → **OK** → **OK**
*(The **Applies to** dropdown is the equivalent modern control: This folder only / This folder, subfolders and files / …)*

### Disable inheritance [LAB — Practical 2-3c, verbatim]
Right-click the folder → **Properties** → **Security** tab → **Advanced** button → **Disable inheritance** button
→ choose **Convert inherited permissions into explicit permissions on this object** *or* **Remove all inherited permissions from this object** *(the lab chooses **Remove all**)*
→ **OK** → **OK**

### Effective Access [STD]
Properties → **Security** → **Advanced** → **Effective Access** tab → **Select a user** → pick the principal → **View effective access** → a tick/cross list of every permission.

### Auditing (SACL) [STD]
Properties → **Security** → **Advanced** → **Auditing** tab → **Add** → **Select a principal** → **Type: Success / Fail / All** → **Applies to** → permissions → **OK**
*(Requires **Audit object access** enabled in Group Policy; events land in **Event Viewer → Windows Logs → Security**.)*

### Encrypt a folder with EFS [LAB — Practical 2-3a, verbatim]
Right-click the folder → **Properties** → **General** tab → **Advanced** button
→ tick **Encrypt contents to secure data** → **OK** → **Apply**
→ *Confirm Attribute Changes*: be certain **Apply changes to this folder, subfolders and files** is selected → **OK** → **OK**
*The folder and files gain a **lock** overlay icon.*
> Same dialog, mutually exclusive checkbox: **Compress contents to save disk space**. Command-line equivalents from the practical: `cipher` (show status), `cipher /e`, `cipher /d`, `cipher /w` (wipe free space).

### Simple sharing — Share with → Specific people [LAB — Practical 2-4, verbatim]
Right-click the folder → point to **Share with** → click **Specific people** *(File Sharing window)*
→ click the **down arrow** next to the **Add** button → click **Find people…**
→ **Advanced** button in the *Select Users or Groups* dialog box → **Find Now** → double-click the group (lab: `DomainMgrs`) → **OK**
→ click the down arrow for the **Permission Level** → choose **Read** / **Read/Write** *(lab: Read/Write for DomainMgrs; Read for Authenticated Users)*
→ **Share** button → **Done**
*(Permission levels map to: **Read** = Reader, **Read/Write** = Co-owner.)*

### Advanced Sharing [LAB — Practical 2-4, verbatim]
Right-click the folder → **Properties** → **Sharing** tab → **Advanced Sharing** button
→ tick **Share this folder** → set **Share name** and **Limit the number of simultaneous users**
→ **Permissions** button → share-level permissions are **Full Control**, **Change** *(same as Contribute)*, **Read**, each with **Allow** / **Deny**; add or remove users and groups → **OK**
→ **Caching** button → **All files and programs that users open from the shared folder are automatically available offline** *(optimize for performance is enabled by default)* → **OK**
→ **OK** → **Close**
> Practical 2-4 note: clicking the plain **Share** button on the Sharing tab prompts for administrator credentials — *"Only administrators can create shares in a domain server."*
> **Share vs NTFS: the effective permission is the MOST RESTRICTIVE of the two.**

### Prerequisite for sharing [LAB — Practical 2-4]
Turn on **File and Printer Sharing** and **Network Discovery** via the **Network and Sharing Center** *(or by enabling the corresponding firewall rules manually)*.

---
# 12 — Remote Access: VPN, RRAS, NPS

All **[LAB — Practical 5-2]** unless marked.

### Install the roles
`Server Manager → Add roles and features` → *Server Roles*: **Network Policy and Access Services** and **Remote Access**
→ *Remote Access Role Services*: tick **DirectAccess and VPN (RAS)** and **Routing** → **Next** → **Install**
*(IIS is pulled in as part of DirectAccess; it is not used in VPN-only mode.)*

### Post-deployment configuration
`Server Manager` → **notification flag** → **Open the Getting Started Wizard** → select **Deploy VPN only**
*This launches the **Routing and Remote Access** console.*

### Configure the VPN in RRAS
`Server Manager → Tools → Routing and Remote Access` → right-click the **VPN server node** → **Configure and Enable Routing and Remote Access** → **Next**
→ **Remote access (dial-up or VPN)** → **Next**
→ tick **VPN** → **Next**
→ *VPN Connection*: select the **interface that faces the simulated internet side** → **Next**
→ *IP Address Assignment*: **Automatically** *(use the existing DHCP)* → **Next**
→ *Managing Multiple Remote Access Servers*: **No, use Routing and Remote Access to authenticate connection requests** → **Next** → **Finish**

### Confirm the DHCP-relay / name-resolution adapter
`RRAS` → right-click the **VPN server node** → **Properties** → **IPv4** tab → under *Name resolution*, the **Adapter** dropdown → select the adapter **in your local domain range** (lab: `Ethernet 0`) → **OK**

### Launch NPS from RRAS
`RRAS` → right-click **Remote Access Logging and Policies** → select **Launch NPS** (Run → **`nps.msc`**)

### Configure the network policy
`Network Policy Server` console → **Policies** → **Network Policies** → the two default policies show **red crosses (disabled)** → right-click the **first** policy (*"Connections to Microsoft Routing and Remote Access server"*) → **Properties**
→ **Overview** tab: select **Grant access. Grant access if the connection request matches this policy.**, tick **Ignore user account dial-in properties**, set *Type of network access server* = **Remote Access Server (VPN-Dial up)**
→ **Conditions** tab: **Add…** → **User Groups** → **Add Groups…** → select e.g. **Domain Users** → **OK**
→ **Constraints** tab: **Authentication Methods** *(tick the EAP/MS-CHAPv2 methods required)*, plus **Idle Timeout**, **Session Timeout**, **Called Station ID**, **Day and time restrictions**, **NAS Port Type**
→ **Apply** → **OK** → the policy now shows as **enabled**.

### Register NPS in Active Directory [STD]
`NPS` → right-click **NPS (Local)** at the top of the tree → **Register server in Active Directory** → **OK** → **OK**

### Monitor connected VPN clients
`RRAS` → expand the server → click **Remote Access Clients** → the right pane lists connected users → right-click a user → **Disconnect** / **Status**
*(Or the **Remote Access Management** console → **Remote Client Status**.)*

### Client: add a hosts-file entry so the name matches the certificate CN
On the client, run **notepad.exe as administrator** → open `C:\Windows\System32\drivers\etc\hosts` → add `<VPN server external IP>  <VPN server certificate common name>` → save.

### Client: create the VPN connection
**Network and Sharing Center** → **Set up a new connection or network** → **Connect to a workplace** → **Next**
→ **Use my Internet connection (VPN)**
→ **I'll set up an Internet connection later**
→ **Internet address** = the VPN server's certificate **common name**; **Destination name** = a display name → tick the connection options → **Create**

### Client: force IKEv2 only
**Network Connections** → right-click the VPN connection → **Properties** → **Security** tab → **Type of VPN** = **IKEv2** → set the **Authentication** / **Data encryption** options → **OK**
> By default a new connection tries **all** of **PPTP, L2TP, SSTP and IKEv2** (Automatic).

### Client: connect
**Network Connections** → right-click the VPN connection → **Connect / Disconnect** → click the connection in the flyout → **Connect** → sign in with any valid **domain user account**.

---
# 13 — Miscellaneous consoles and Run shortcuts

| Task | Path | Tag |
|---|---|---|
| Local Security Policy | Press **Win + R**, type **`secpol.msc`**, press Enter → *Account Policies → Password Policy* | [LAB — Practical 3-8] |
| Resultant Set of Policy (local) | Open Command Prompt and type **`rsop.msc`** | [LAB — Practical 3-8] |
| Event Viewer | Press **Win + R**, type **`eventvwr.msc`** → **Windows Logs → Security** | [LAB — Practical 3-8] |
| Registry Editor | Run → **`regedit`** — keys → subkeys → entries | [LAB] |
| Services | `Server Manager → Tools → Services` (Run → **`services.msc`**) | [LAB — Practical 1-3] |
| System Information | `Server Manager → Tools → System Information` (Run → **`msinfo32`**) | [LAB — Practical 1-3] |
| Windows PowerShell | Start → **Windows PowerShell** tile; or Start → **Windows PowerShell** folder → **Windows PowerShell** | [LAB — Practical 2-6] |
| PowerShell ISE | Search → **PowerShell ISE** *(the manual writes "PowerShell ISH")* | [LAB — Practical 2-7] |
| Local Group Policy Editor | Run → **`gpedit.msc`** | [STD] |
| Computer Management | Run → **`compmgmt.msc`** | [STD] |
| Local Users and Groups | Run → **`lusrmgr.msc`** | [STD] |
| Disk Management | Run → **`diskmgmt.msc`** | [STD] |
| Task Scheduler | Run → **`taskschd.msc`** | [STD] |
| Task Manager | **Ctrl + Shift + Esc** | [STD] |
| Remote Desktop Connection | Start → **Windows Accessories** → **Remote Desktop Connection** (Run → **`mstsc`**) | [STD] |
| Windows Administrative Tools folder | Left-click the **Windows** button → expand **Windows Administrative Tools** | [LAB — Practical 1-8] |

## Run dialog shortcuts

Open the Run box: **Win + R**, or right-click **Start → Run**.

| Type this | Opens |
|---|---|
| `dsa.msc` | Active Directory Users and Computers |
| `domain.msc` | Active Directory Domains and Trusts |
| `dssite.msc` | Active Directory Sites and Services |
| `adsiedit.msc` | ADSI Edit |
| `dsac.exe` | Active Directory Administrative Center |
| `dnsmgmt.msc` | DNS Manager |
| `dhcpmgmt.msc` | DHCP Manager |
| `gpmc.msc` | Group Policy Management Console |
| `gpedit.msc` | Local Group Policy Editor |
| `rsop.msc` | Resultant Set of Policy |
| `secpol.msc` | Local Security Policy |
| `certsrv.msc` | Certification Authority |
| `certlm.msc` | Certificates — **Local Computer** store |
| `certmgr.msc` | Certificates — **Current User** store |
| `certtmpl.msc` | Certificate Templates Console |
| `pkiview.msc` | Enterprise PKI (CDP/AIA/OCSP health) |
| `ocsp.msc` | Online Responder Management |
| `wf.msc` | Windows Defender Firewall with Advanced Security |
| `nps.msc` | Network Policy Server |
| `rrasmgmt.msc` | Routing and Remote Access |
| `inetmgr` | Internet Information Services (IIS) Manager |
| `services.msc` | Services |
| `compmgmt.msc` | Computer Management |
| `lusrmgr.msc` | Local Users and Groups |
| `diskmgmt.msc` | Disk Management |
| `eventvwr.msc` | Event Viewer |
| `perfmon.msc` | Performance Monitor |
| `taskschd.msc` | Task Scheduler |
| `regedit` | Registry Editor |
| `msinfo32` | System Information |
| `mmc` | Empty MMC console (then **File → Add/Remove Snap-in…**) |
| `sysdm.cpl` | System Properties (computer name / domain) |
| `ncpa.cpl` | Network Connections |
| `firewall.cpl` | Windows Defender Firewall (control panel) |
| `inetcpl.cpl` | Internet Properties (Content → Certificates) |
| `sysprep` | Opens the Sysprep folder |
| `mstsc` | Remote Desktop Connection |

---
# Answering GUI-path questions under exam conditions

1. **If the entry above is [LAB], write it verbatim.** That wording came from the paper's author.
2. **If it is [STD], say so** — e.g. *"standard Windows Server 2022 path"* — and, if there is time, open the console in the VM and read the labels off the screen. A screenshot of the dialog is the strongest evidence a written answer can carry.
3. **Answer with the console name first**, then the tree, then the dialog: `Tools → <console> → <tree node> → right-click → <menu item> → <tab> → <field>`. Marks come from naming the console, the node and the final setting; adornments like "click OK" rarely score.
4. **Where two routes exist, give the one the practical used, and name the other in one clause.** (Auto-enrolment is the classic case — see §7.4.)

### Verifying a path live in the VM
```powershell
# what consoles actually exist on THIS server
Get-ChildItem C:\Windows\System32 -Filter *.msc | Select-Object Name
Get-ChildItem "C:\ProgramData\Microsoft\Windows\Start Menu\Programs\Administrative Tools" | Select-Object Name

# confirm a role's console will be present before naming it
Get-WindowsFeature | Where-Object Installed | Select-Object Name,DisplayName
```
