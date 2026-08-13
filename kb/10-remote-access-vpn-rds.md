# 10 — Remote Access, VPN, NPS/RADIUS, Remote Desktop Services
Source: Lecture 5 (Part 2), Practical 5 Part 2, Tutorial 5

## Remote Access Services (RAS)
The **Remote Access Services role** can be enabled through **three means**:
1. **Virtual Private Networking (VPN)**
2. **DirectAccess** — establishes **two "tunnels"** for connecting to a DirectAccess server; **transparent to users and always on**
3. **Web Application Proxy** — lets users external to an organisation access applications on the organisation's servers

**VPN** — like a tunnel to a larger network that is **restricted to designated member clients only**.

## Implementing a VPN
- VPNs can use an **Internet connection or an internal network connection** as the transport medium to establish a connection with a VPN server.
- A VPN uses **LAN protocols as well as tunneling protocols** to **encapsulate** the data as it is sent across a public network.
- **Benefits:** users can connect to a local ISP and connect through the ISP to the local network; **ensures any data sent across a public network is secure**; **creates an encrypted tunnel between the client and the RAS server**.
- **A VPN server uses two or more NICs:**
  - One NIC connects to the **private network inside the organisation** (private IP addressing)
  - The other NIC connects to the **external public network**
- **Connection process:** the client first connects to the Internet using a remote access protocol → then establishes a **second connection with the VPN server** → the client and VPN server agree on how data will be **encapsulated and encrypted** across the virtual tunnel.
- **Caveat: Do NOT use any of your Domain Controllers as the VPN server.**
- Net effect after connection: the remote client is **assigned a set of local IP settings** (IP address, DNS, gateway), can access **all services offered by the site as if directly on the LAN**, and by default **all outgoing traffic from the remote client goes to the VPN server via the Internet** first.

## Remote Access Protocols
A **remote access protocol carries network packets over a WAN link**. **IP is the most-used transport protocol.**

**PPP (Point-to-Point Protocol)** — an early basic remote access protocol:
- Used in **legacy remote communications involving modems**
- Enables **authentication of connections and encryption** for network communications, but is **not considered as secure as more modern options**
- Can **automatically negotiate communications with several network communication layers at once**

**Four VPN tunneling protocols** (memorise the comparison):
| Protocol | Key characteristics |
|---|---|
| **PPTP** (Point-to-Point Tunneling Protocol) | Offers **PPP-based authentication** techniques. Encrypts data using **Microsoft Point-to-Point Encryption (MPPE)**. *(Oldest, weakest.)* |
| **L2TP** (Layer Two Tunneling Protocol) | Works similarly to PPTP. Uses **Layer Two Forwarding**, enabling forwarding based on **MAC addressing**. Uses **IPsec** for additional authentication and data encryption (L2TP/IPsec). |
| **SSTP** (Secure Socket Tunneling Protocol) | Employs **PPP authentication** techniques. **Encapsulates the data packet in HTTP** used through web communications, and uses an **SSL channel**. SSL has evolved into **TLS**. **Viewed as more secure than PPTP or L2TP.** *(Passes through firewalls easily — port 443.)* |
| **IKEv2** (Internet Key Exchange Version 2) | Employs **IPsec in tunnel mode over UDP ports 500 and 4500**. Encapsulates datagrams using **IPsec ESP or AH headers**. Encryption: **AES-256, AES-192, AES-128, and 3DES** (**3DES is not recommended**). |

**IKEv2 pros:** believed to be **faster and extremely secure**; supports **mobility (MOBIKE)**, making it **much more resilient to changing network connectivity** — can switch between access points / wired to wireless.
**IKEv2 cons:** **proprietary (like SSTP)** — though open-source implementations exist; **supported by only some network device vendors**.

## Configuring a VPN Server — General Steps
1. Install the **Network Policy and Access Services** role (and **Remote Access** role)
2. Configure the Windows Server as the network's **VPN server**, including the right protocols
3. Configure the VPN server as a **DHCP Relay Agent** for TCP/IP communications
4. Configure the **VPN server properties**
5. Configure a **remote access policy** for security

**Firewall:** the VPN server must be able to send communications through the network. An early configuration step is making sure communications can pass a firewall at the server. With Windows Firewall, the **TCP and UDP ports used by VPN are unblocked by default when you configure a VPN server** — but verify.

After setup, further configuration is done in the **Routing and Remote Access** tool by right-clicking the VPN server in the tree and clicking **Properties**.

### DHCP Relay Agent
**Broadcasts IP configuration information between the DHCP server on a network and the client acquiring an address.** Configured using the **Routing and Remote Access** tool.
Flow:
1. The client contacts the VPN server to make a connection
2. The VPN server, as a **DHCP relay agent**, contacts the DHCP server for an IP address for the client
3. The DHCP server notifies the VPN server of the IP address
4. The VPN server relays this IP address assignment to the client

### Remote Access Policy
Set up VPN security through a remote access policy — **greatly reduces administrative overhead and offers more flexibility and control** for authorizing connection attempts.

**Four elements of a Remote Access Policy:**
1. **Access permission**
2. **Conditions**
3. **Constraints**
4. **Settings**

**Evaluation order:**
- First determine if **access permission** is enabled at the VPN server. **The default permission is set to Deny access** — change it to **Grant access** in the default remote access policy.
- The **conditions** are a set of attributes compared with the attributes of the connection attempt.
- If the connection attempt **matches the conditions**, the **constraints** are evaluated.
- **Settings** are then examined — IP filters, encryption, IP settings, and others.

## Monitoring VPN Users
Use the **Routing and Remote Access** tool:
1. Expand the elements under the server's name in the left pane
2. Click **Remote Access Clients** in the left pane
3. The right pane shows the connected users
4. To disconnect a user, **right-click the user and click Disconnect**

## Troubleshooting VPN Installations
**Hardware solutions:**
- Use **Device Manager** to make sure network adapters and WAN adapters are working properly and have **no resource conflicts**
- For an external DSL adapter or combined DSL adapter/router: make sure the device is properly configured and connected; check its **monitor lights**; call your **ISP** to determine if problems are present on the ISP's WAN

**Software solutions — make sure these services are started** (via the Services tool or Server Manager):
**IP Helper · Remote Access Connection Manager · IKE and AuthIP IPsec Keying Modules · Routing and Remote Access · Netlogon · Remote Access Management service · Base Filtering Engine · Windows Firewall · Secure Socket Tunneling Protocol Service**

Also:
- Ensure **Windows Firewall is set up to allow remote access**
- Make sure the **VPN server is enabled** and **started**
- Check the **remote access policy** to be sure access permission is **granted** and is **consistent with the users' access needs**
- In Routing and Remote Access, check the **network IP parameters** are correctly configured

**If only certain clients have problems:**
- Make sure the clients are using the **same communications protocol** as the server
- If access is managed by **security groups**, make sure each user/computer account needing access **is in the appropriate group**

## Network Policy Server (NPS) / RADIUS — tutorial 5 Q2
- **NPS** is Microsoft's implementation of a **RADIUS server and RADIUS proxy**, providing centralised **AAA — Authentication, Authorization, and Accounting** for network access (VPN, 802.1X wired/wireless, dial-up).
  - **Authentication** — verifying the identity of the connecting user/device
  - **Authorization** — deciding *whether* they may connect and under what constraints, via **Network Policies**
  - **Accounting** — logging connection attempts, session duration and data usage (to a local log file or SQL Server) for audit and billing
- The VPN/wireless devices are configured as **RADIUS clients** pointing at the NPS server; NPS validates credentials against **Active Directory**.
- **Why register the RADIUS server in Active Directory?** Registering adds the NPS server's computer account to the **`RAS and IAS Servers`** security group in the domain. That group has been granted permission to **read users' dial-in properties** (`msNPAllowDialin`), account restrictions and password/lockout state. Without this membership NPS can authenticate the password but **cannot read the account's network-access authorisation attributes**, so every connection attempt is rejected. Register via *NPS console → right-click NPS (Local) → **Register server in Active Directory***, or `netsh ras add registeredserver`.

### Network Policies, Conditions and Constraints
- **Network Policies** are ordered rules; the **first policy whose conditions all match wins**, and its access permission (**Grant/Deny**) and settings are applied.
- **Conditions** — *who/what* is connecting: **Windows Groups / User Groups** (e.g. a `VPN Users` security group), Machine Groups, NAS Port Type (e.g. *Virtual (VPN)*), Day and Time Restrictions, Client IPv4 Address, Called Station ID.
- **Constraints** — *requirements that must also be met* or the connection is refused: **Authentication Methods** (EAP/PEAP/MS-CHAPv2), **Idle Timeout**, **Session Timeout**, **Day and time restrictions**, **NAS Port Type**.
- **Settings** — what is applied once granted: IP filters, encryption level, RADIUS attributes, IP settings.
> Restricting access to a `VPN Users` group = add a **Windows Groups condition**; an **idle timeout limit** = add an **Idle Timeout constraint**.

### Practical 5 Part 2 NPS configuration (lab)
Routing and Remote Access console → right-click **Remote Access Logging and Policies** → **Launch NPS** → **Network Policies**. Both default policies are **disabled (red crosses)**. Configure the first one ("Connections to Microsoft Routing and Remote Access server"):
- **Overview** tab: **Grant Access**, *ignore user account dial-in properties*, server type **VPN-Dialup** (Remote Access Server)
- **Conditions** tab: add a **User Groups** condition to allow all **Domain Users**
- **Constraints** tab: set the authentication methods
Apply → the policy shows as **enabled**.

## NAT with Remote Access (tutorial 5 Q2C)
- A Windows Server running the **Routing and Remote Access** role can act as a **NAT router** as well as a VPN server (Role Services: *DirectAccess and VPN (RAS)* **and** *Routing*).
- **NAT** translates between the organisation's **private RFC1918 address space** and a **single public IP address** on the external interface, rewriting source addresses/ports on outbound packets and maintaining a translation table to reverse it for the replies.
- **How remote clients securely reach private resources through one public IP:** the client establishes the **VPN tunnel to the public IP**; once authenticated the VPN server (as a **DHCP relay agent**) issues the client an **internal private address**, so the client is logically *inside* the private network and can address internal servers directly — the tunnel carries the traffic, and NAT handles the client's general Internet-bound traffic. NAT alone provides no security; the **encryption and authentication come from the VPN/IPsec layer**. NAT also conserves public addresses and hides the internal topology.
- **NAT-T (NAT Traversal)** is why IKEv2/IPsec uses **UDP 4500** — ESP has no ports, so it is encapsulated in UDP to survive NAT.

## Practical 5 Part 2 — VPN with IKEv2 (lab walkthrough)
**Prerequisites: 4 VMs** — Domain Controller w/ DHCP · Certificate issuer (SMWCA) · Client (new Win10) · VPN server with **two NICs** (new Win2019/2022).

1. **Two NICs on the VPN server:** FQDN **`ST2612VPN.smw.soc.com`** ⚠ *(the lab document writes
   `ST2612VPN.soc.smw.com` — that is a typo. The enrolled certificate's subject, seen in
   `smw_pract5_part2.docx` `image26.png`, is `ST2612VPN.smw.soc.com`, consistent with the domain
   `smw.soc.com`. **Write the corrected form.**)*; **NIC1 static `192.168.137.86/24`** on the domain network range; **NIC2 static `192.168.186.86/24`** on a simulated public-facing range using a **Host-only VMnet**. Sysprep if needed, then join the domain.
2. **Certificates:** duplicate the **IPsec** template on the CA → allow **private key export**; **Extensions → Application Policies**: remove *IP security IKE intermediate*, add **Server Authentication**; **Key Usage**: ensure **Digital signature**; **Security**: **Domain Computers** with Read/Enroll/Auto-Enroll; name it **`VPN`**. Issue the template from the Certification Authority console.
   - On the VPN server: MMC → **Certificates (Computer Account)** → Personal → All Tasks → **Request New Certificate** → the **VPN** enrollment policy → Properties → **Subject** tab → add **Common name** *and* **Alternative name (DNS)** = the VPN server FQDN → Enroll.
   - **Export** the certificate **with its private key** (strong password), copy to the client, and install it into the client's **Trusted Root Certification Authorities**.
   - *How many certificates does the client need?* Either **the VPN server certificate installed to Trusted Root** (for clients **not** in the domain but with a valid domain account), **or** just **the Root CA certificate of the issuer** (for clients **already joined to the same domain**, which get it automatically via AD).
3. **Roles on the VPN server:** add **Network Policy Server** and **Remote Access**; role services **DirectAccess and VPN (RA)** + **Routing**. (IIS comes along as part of DirectAccess; unused in VPN-only mode.)
4. **Post-deployment:** choose **Deploy VPN Only** → Routing and Remote Access console → right-click the VPN server node → **Configure and Enable Routing and Remote Access** → **Remote access (dial-up or VPN)** → tick **VPN** → select the **interface facing the simulated internet side** → IP assignment **Automatically** → "Do you want to set up this server to work with a RADIUS server?" → **No**.
5. **DHCP relay check:** RRAS → VPN server node → **Properties** → **IPv4** tab → ensure the **adapter for name resolution** is the one in the **local domain range** (e.g. `Ethernet 0`).
6. **NPS:** as above.
7. **Client:**
   - The client must be on the **same subnet as the VPN server's externally-facing NIC**.
   - The client must reach the VPN server by the **Common Name used in the certificate** — edit `C:\Windows\System32\drivers\etc\hosts` (notepad **as administrator**) to add the name/IP entry.
   - Network and Sharing Center → **Set up a new connection or network** → **Connect to a workplace** → **Use my Internet connection (VPN)** → *I'll set up an Internet connection later* → enter the VPN domain name + destination name → **Create**.
   - **By default the connection tries all VPN protocols (PPTP, L2TP, SSTP, IKEv2).** To force IKEv2: Network Connections → right-click the VPN connection → **Properties** → **Security** tab → **VPN type = IKEv2** + set the authentication protocol.
8. **Connect** and sign in with any valid domain user account. Verify by checking the assigned IP and internet access.
9. **Server-side check:** the **Remote Access Management console** shows connected remote client status.

### ⭐ Verified lab authentication settings (from the practical's own screenshots)
*(Added 2026-08-12 after a mock EST asked this directly and the KB could not answer it.
Source: `_source/smw_pract5_part2.docx`, embedded `image44.png` + `image56.png`.)*

**NPS → Network Policy → Constraints → Authentication Methods:**
- **EAP Types list contains exactly ONE entry: `Microsoft: Secured password (EAP-MSCHAP v2)`**
- Less secure methods **ticked**: *MS-CHAP-v2* ✓ and *MS-CHAP* ✓ (both with "user can change password after it has expired")
- **Unticked:** *Encrypted authentication (CHAP)* · *Unencrypted authentication (PAP, SPAP)* · *Allow clients to connect without negotiating an authentication method*
- **PEAP is never added.**

**Client → VPN connection Properties → Security tab:**
- **Type of VPN = IKEv2**
- **Data encryption = Optional encryption (connect even if no encryption)**
- **Authentication = Use Extensible Authentication Protocol (EAP) → `Microsoft: Secured password (EAP-MSCHAP v2)`**
- (*Use machine certificates* radio is NOT selected)

> **Exam answer:** "which user authentication protocol(s) are configured for VPN clients in Practical 5
> Part 2?" → **EAP-MSCHAP v2**. Not PEAP. Not CHAP.

### ⭐ Which VPN protocols actually work in the SMW lab
| Protocol | Works? | Configuration requirement in this environment |
|---|---|---|
| **IKEv2** | ✅ *(built and tested in the lab)* | VPN-template machine cert on the server (**Server Authentication** app policy, **Digital signature** key usage, **CN + SAN DNS = server FQDN**); client trusts the issuing root CA (auto via AD for domain members, manual import otherwise); **hosts file entry** so the dialled name matches the CN; client Security tab → **VPN type = IKEv2** + **EAP-MSCHAP v2**; UDP **500/4500** |
| **SSTP** | ✅ *(same certificate satisfies it)* | Cert in **Local Computer\Personal** bound to the SSL listener on **TCP 443** (RRAS → server Properties → **Security tab → SSL Certificate Binding**); client trusts the root CA; **client must be able to complete a CRL revocation check** — the CDP in an Enterprise-CA cert points at internal LDAP/HTTP, which the isolated external subnet cannot reach, so this is the binding constraint |
| **PPTP** | ✅ | **No certificate.** NPS must permit **MS-CHAP v2** (it does). **TCP 1723 + GRE (IP protocol 47)** end-to-end — fine here, the client shares a flat host-only segment with the server's external NIC and there is no NAT. Encryption via **MPPE** |
| **L2TP/IPsec** | ❌ **cannot work as built** | Needs IPsec peer auth = **machine certificate on BOTH ends**, or a **pre-shared key**. The VPN template was scoped to **Domain Computers** and enrolled on the **server only**; the client has the server/root cert for *validation* but **no identity cert of its own**, and **"Allow custom IPsec policy for L2TP/IKEv2 connection"** (RRAS → Properties → **Security** tab) was never enabled. IKE Main Mode finds no common auth method → SA never forms → fails **before** user authentication |

**Fix for L2TP if asked:** issue the client a machine certificate from the same CA, **or** set a
pre-shared key on both the RRAS server and the client connection.

## Remote Desktop Services (RDS)
An **RDS server** enables clients to run **session-based desktops, virtual desktops, and software applications on Windows Server instead of at the client**.
- **Session-based desktops** — the client accesses an RDS server to run applications on that server during a connection session.
- **Virtual desktops** — multiple virtual desktops can be in a **pool** for different purposes.

**Three broad purposes of RDS:**
1. To **run applications on a server instead of the client**
2. To **support thin clients**
3. To **centralize program access**

**Thin clients** — downsized PCs with minimal Windows-based OSs that access a Windows Server so **most CPU-intensive operations are performed on the server**. Also used for portable field or handheld remote devices.
**Centralised control** — highly classified or sensitive documents can be **stored and modified only on the server**, which can be configured for a high level of security.

**RDS supports these client OSs:** Windows 10/11 · Windows Server 2016/2019/2022 · **UNIX and UNIX-based X-terminals** · **Linux** · **Mac OS** · **Tablet operating systems**

**Four main components enabling remote desktop server connectivity:**
1. Windows Server multiuser **Remote Desktop Services**
2. **Remote desktop services client**
3. **Remote Desktop Protocol (RDP)**
4. **Remote Desktop Services administration tools**

**Six RDS role services:**
- **Remote Desktop Session Host**
- **Remote Desktop Web Access**
- **Remote Desktop Virtualization Host**
- **Remote Desktop Licensing**
- **Remote Desktop Gateway**
- **Remote Desktop Connection Broker**

**RemoteApp** — enables a client to **run an application without loading a remote desktop** on the client computer; the program appears to be just another program in a window running on the local computer.
**A RemoteApp program is started by clients in these ways:**
- From an **icon on the client's desktop**
- From the client's **Start menu**
- As a **link on a website via Remote Desktop Web Access**
- As an **`.rdp` (remote desktop protocol) file**

### Installing RDS
- When you install the Remote Desktop Services role, the **RDS Licensing role is also needed** to manage the number of terminal server user licenses obtained from Microsoft. Licenses can be purchased **per user account or by client device**.
- Installing the RDS role implements **Network Level Authentication (NLA)** — enables **authentication to take place BEFORE the RDS connection is established**; **designed to eliminate man-in-the-middle attacks**.
- **Plan access:** create groups of user accounts in advance. In an AD environment, consider creating a **domain local group** such as `RDS Users`, then different **global groups** per department, add the user accounts to each department's global group, and finally **add the global groups to the single domain local group** (AGDLP again).
- After installing the role and services, use **Server Manager** to complete the basic configuration.

### Built-in Remote Desktop
- All Windows Servers (and some Windows 10/11 editions) have **built-in Remote Desktop services** — **limited number of connections**, **simplified configuration options**, running on the **same Remote Desktop Protocol**.
- Clients sign in using the **Remote Desktop Connection (RDC)** client, installed by default in Windows 10 and Windows Server 2016 onwards.
- **Steps to start RDC:** Start → **Windows Accessories** folder → **Remote Desktop Connection** → enter the name of the computer to access → **Connect** → provide username and password → OK.
- CLI: **`mstsc /v:<computer>`**. **RDP uses TCP/UDP port 3389.**
