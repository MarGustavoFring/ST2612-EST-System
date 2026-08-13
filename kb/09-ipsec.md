# 09 — IP Security (IPsec)
Source: Lecture 5 (Part 1), Practical 5 Part 1, Tutorial 5

## What IPsec Is
**IPsec** = a set of protocols used to ensure **private, secure communications over IP networks** by using **cryptographic security services**. Based on:
- **Protecting the contents of IP packets**
- **Providing packet filtering**
- **Enforcing trusted communication**
- **Securing communication with encryption** of information travelling the network

**Why it is needed:** the original TCP/IP network protocol **was not designed with security in mind** — no data integrity or confidentiality. Subject to **DoS attacks, source spoofing, replay attacks, spying** and more.

Operates at the **network layer (Layer 3)**, so it protects **all TCP/IP-based applications and communications protocols** transparently.

## The Three Security Control Elements (memorise)
| Element | Purpose |
|---|---|
| **IKE — Internet Key Exchange** | Protocol for **exchanging encryption keys** (and negotiating the Security Association) |
| **AH — Authentication Header** | Provides an **authenticity guarantee for packets** (integrity + authentication, **no encryption**) |
| **ESP — Encapsulating Security Payload** | Provides **confidentiality through encryption** (and optionally integrity) |

IPsec also uses **IPComp (IP Compression)** to compress raw IP data.

- **Hashing supports AH** (authentication traffic).
- **Encryption supports ESP** (Encapsulating Security Payload traffic).

## How an IPsec Communication Begins
1. The computers first **negotiate (using the IKE module) and authenticate** between receiver and sender (using the Microsoft **AuthIP** extension).
2. Next, an extra **hashing scheme [optional]** helps ensure **data integrity at the packet header**.
3. Finally, data is **encrypted with integrity check [optional] at the NIC** of the sending computer as it is formatted into an IP packet.

## Where IPsec Policy Can Be Configured
- Through **Group Policy** in Active Directory
- Through the **IP Security Policies Management MMC snap-in** (`Computer Configuration → Policies → Windows Settings → Security Settings → IP Security Policies`)
- Through **Windows Defender Firewall with Advanced Security (WFAS)** — Connection Security Rules; provides **more IKE authentication options and AES encryption support**
- Through the **`netsh ipsec`** command-line tool
- Via **Local Policy Objects (LPO)** — a way to enable IPsec for computers **not members of a domain**

## Planning an IPsec Deployment
Configuration depends on: **the way you are using IPsec**, **the types of client operating systems** in your network, and **the types of network devices** in your network.

### IPsec is NOT recommended for:
- **Securing communication between domain members and their domain controllers**
  - Reduces network performance
  - Configuration of the IPsec policy is complicated
- **Securing all traffic in a network**
  - Reduced network performance
  - **IPsec can't support multicast and broadcast traffic**
  - **Network tools that need to inspect packet headers may not work**

### Proper uses of IPsec:
- **Packet filtering** — using IPsec with the Routing and Remote Access service to permit or block inbound/outbound traffic
- **Securing host-to-host traffic** on specific paths
- **Securing traffic to servers**
- **Combining L2TP and IPsec (L2TP/IPsec)** for securing VPN scenarios
- **Site-to-site or gateway-to-gateway tunnelling**

### Impact / implications of IPsec (exam question)
- **Time needed to establish an IPsec connection** (connection time overhead)
- **Time needed to filter and encrypt packets** (CPU overhead)
- **Increased packet size** (bandwidth overhead)
- Network inspection technologies in **routers, firewalls, IDS may not work** on IPsec packets
- **Application compatibility with other platforms**
- **Effect on Active Directory and domain controller connections**
- IPsec policies and **deployment overhead**
> **Do not deploy IPsec if the security it provides is not required.**

## The 5 Configurable Elements of an IPsec Rule (memorise)

> ⚠ **Same five elements, two different orderings in this KB.** If a question asks for them **in
> order**, use the **Security Rule Wizard order** (`kb/13`, `kb/15`), because that is the sequence the
> practical actually walked through:
> **1 Tunnel Endpoint → 2 Network Type → 3 IP Filter List → 4 Filter Action → 5 Authentication Method.**
> The list below is the same five grouped by concept, not by wizard page. *(`kb/09` calls element 5
> "Connection Type"; the wizard page is headed **Network Type**. Either name is accepted — the wizard
> wording is safer.)*
Each IPsec **Policy** may consist of **multiple rules**; each **rule** contains **5 configurable elements**:
1. **IP Filter List** — which traffic the rule matches
2. **Filter Action** — what to do with matched traffic (Permit / Block / Negotiate Security)
3. **Authentication Method** — Kerberos v5 / Certificates / Pre-shared key
4. **Tunnel Endpoint** — none (transport) or the tunnel endpoint IP
5. **Connection Type** — LAN, Remote Access, or All network connections

## Transport Mode vs Tunnel Mode (memorise)
| | **Transport mode** | **Tunnel mode** |
|---|---|---|
| Where | **Within a LAN** | **In a WAN** |
| Use | Secure communications **within a network**: server-to-server or server-to-client | Secure communications **between networks** (e.g. between two gateways) |
| Security | **End-to-end security** | Used with gateways or end systems that do not support L2TP/IPsec or PPTP VPN site-to-site connections |
| Encapsulation | Original IP header retained | **Double encapsulation** — a new outer IP header is added |

**Tunnel mode uses double encapsulation**, suitable for protecting traffic between network systems across an **untrusted medium like the Internet**:
- **AH Tunnel Mode** — encapsulates an IP packet by placing an **AH header between the internal IP header and the external IP header**
- **ESP Tunnel Mode** — the IP packet is **first encapsulated with an ESP header**, then the result is encapsulated with an **additional IP header**

### Lecture 5 slides 8–9 scenarios (which mode to use)
- **A:** Tunnel between the **router and the Firewall** so Alice can connect to HR Servers securely → **gateway-to-gateway tunnel**. Traffic between Alice's PC and the router is *not* protected.
- **B:** Tunnel between the **VPN client running on Alice's PC** and the IPsec gateway → tunnel mode; **all traffic from Alice's PC to the router is protected by IPsec** (this is the difference from A).
- **C:** Tunnel between the **router and IPsec software running on the HR Server** → the tunnel endpoints are the router (closest to Alice) and the HR server; the *server* end is protected all the way, but the Alice→router leg is not.
- **D:** **Transport mode** used between Alice's PC logging in to the Firewall to configure it → **client-to-server, end-to-end**.
> *Slide 9 discussion point (tutorial 5):* in case D, if the VPN connection already provides secured communication, **the IPsec protection applied here may be redundant** — you'd be double-encrypting the same traffic, paying CPU and MTU cost for no additional security boundary. It is only justified if you need protection *beyond* the VPN termination point (i.e. the traffic continues in clear inside the corporate LAN after the VPN gateway), or if you need per-application/per-host granularity that the VPN's blanket tunnel doesn't give.

## IPsec Filters
- An **IPsec Filter** is a specification in the IPsec rule used to **match IP packets**.
- Filters are grouped in a **system-wide Filter List**; in the rule properties, the system-wide filter list is available for selecting the filter.
- Packets that **match a filter** have the associated **filter actions** applied: **permit, block, or negotiate security**.
- **Filter lists identify traffic based on source, destination, and protocol** — e.g. *All ICMP Traffic*, *All IP Traffic*.
- **Filter actions:** **Permit**, **Block**, **Negotiate Security**. Administrators may construct/customise specific filter actions.

**Caveat (exam-worthy):** a system configured with IPsec **may not apply the expected security scheme if the filter is set wrongly.** **When network traffic does not match the IPsec filter, it will NOT be blocked — it just passes through.** (IPsec filters are not a firewall; unmatched traffic is unaffected.)

**IPsec policy can be managed in one of two ways:**
1. Create a new policy and define the set of rules for the policy, adding filter lists and filter actions as required
2. Create the set of filter lists and filter actions first, then create the policies and add rules that combine them

## IPsec Authentication Methods
If the connection matches the filter, **IKE (Phase 1)** is invoked for initial authentication. The authentication process uses **asymmetric key encryption (Diffie-Hellman)** for data exchange.

| Method | Notes |
|---|---|
| **Kerberos v5** | **Default authentication method for Windows 2000 Server or later.** Based on **mutual authentication**. Use when all clients can authenticate using Kerberos v5. **Requires the least administrative effort.** |
| **Certificates** | Grants access to users based on their **unique identification**. **Requires PKI.** Used for access to corporate resources, **external business partner communications**, or computers that do not run Kerberos v5. |
| **Pre-shared key** | Used **when other methods are not available**. It is a **shared secret key**. (Least secure — the key is stored in plain text in the policy.) |

- **More than one method can be selected**, ordered by **priority level**.
- **IKE Phase 1 will sort out if the two parties share one common authentication method.**
- IPsec Authentication specifies **how the computers will prove their identities to each other** when trying to establish a **SA (Security Association)**.

## Encryption and Hashing Levels
**Two basic categories of encryption:** symmetric key encryption and public key encryption.

**Methods of hashing (support AH):**
| Algorithm | Key size | Notes |
|---|---|---|
| **SHA** (Secure Hash Algorithm) | **160-bit** | **Very-high security method** |
| **MD5** (Message Digest 5) | **128-bit** | **Lower performance than SHA** |

**Methods of encryption (support ESP):**
| Algorithm | Key size | Notes |
|---|---|---|
| **DES** (Data Encryption Standard) | **56-bit** | **Not recommended for high security** |
| **3DES** (Triple DES) | **168-bit** | Provides **medium- and high-security** networks |
| **AES** | 128/192/256-bit | Modern; supported via WFAS |

## Deploying IPsec Policies
**IPsec policies can be deployed using:**
- **Local policy objects** — a way to enable IPsec for computers **not members of a domain**
- **Group Policy Objects** — IPsec policy is propagated to any computer accounts affected by the GPO
- **Command-line tools** — the **`netsh ipsec`** command

### The three default IPsec policies (memorise)
| Policy | Behaviour |
|---|---|
| **Client (Respond Only)** | Will **secure communication only if the other computer requests it**. Never initiates. |
| **Server (Request Security)** | **Accepts initial incoming communication that is unsecured**; **requests** that communication be secured; **will carry on with an unsecured connection if the client does not support** IPsec. |
| **Secure Server (Require Security)** | **Accepts initial inbound communication that is unsecured**, but **requires that all connections be secured**. Drops the connection if the peer cannot do IPsec. |

## IPsec Policy Precedence
- It is possible to configure IPsec for **multiple containers** affecting one computer.
- **Only ONE IPsec policy can be assigned to a computer at a time.**
- If multiple IPsec policies are assigned at different levels, **the last one takes effect**.
- **Precedence sequence, lowest to highest: Local GPO → Site → Domain → OU.**
- The default order can be overridden using **Enforced** and **Block Policy Inheritance**.

**Troubleshooting checklist:**
- Only a **single IPsec policy** can be assigned at a specific level in Active Directory
- An IPsec policy assigned to an **OU takes precedence over a domain-level policy** for members of that OU
- **IPsec policies from different organizational units are NEVER merged**
- An OU **inherits the policy of its parent OU** unless inheritance is explicitly blocked or a separate policy is explicitly assigned
- Before assigning an IPsec policy to a GPO, **verify the group policy settings required** for the IPsec policy
- **Use Enforced and Block Policy Inheritance carefully**

**Procedure for deleting policy objects:**
1. **Unassign** the IPsec policy in the GPO
2. **Wait 24 hours** to ensure the change is propagated
3. **Delete the GPO**

**Persistent policy** — provides **maximum protection against attacks during computer startup**. Adds to or overrides local or Active Directory policy; **remains in effect regardless of whether other policies are applied**; provides backup security in case the IPsec policy gets corrupted or errors occur. Can be set using the **`netsh`** command-line tool at the local station.

> **Key relationship fact (Practical 5-3):** *IPsec policies are independent of GPOs.* Once an IPsec policy has been added to Active Directory it becomes **available to ALL GPOs** — it just shows as *unassigned* in the others. **Each GPO can assign at most ONE IPsec policy.**

## `netsh` for IPsec
Must be run from an **elevated** Command Prompt / PowerShell — **without admin rights `netsh` runs but displays no IPsec information.**
```
netsh ipsec static show policy all
netsh ipsec static show filterlist all
netsh ipsec static show filteraction all
netsh ipsec static show rule all
netsh ipsec static show gpoassignedpolicy
netsh ipsec dynamic show all
netsh ipsec dynamic show mmsas     :: Phase 1 SAs.  ⚠ there is NO "show sa" subcommand
netsh ipsec dynamic show qmsas     :: Phase 2 SAs
netsh ipsec static exportpolicy file=C:\ipsec.ipsec
```
Type `help` or `?` at the `netsh` prompt to list available commands.

Modern PowerShell equivalents (WFAS-based):
```powershell
Get-NetIPsecRule ; Get-NetIPsecMainModeSA ; Get-NetIPsecQuickModeSA
Get-NetFirewallProfile ; Get-NetFirewallRule -Enabled True
```

## Practical 5 Part 1 — the ICMP lab (exam-likely walkthrough)
**Goal:** force IPsec on all ICMP traffic to/from Server1.

1. **Lab 5-1** — On the DC, GPMC → right-click **Group Policy Objects** → New GPO named **`securedICMPPolicy`**. Edit it → `Computer Configuration → Policies → Windows Settings → Security Settings → IP Security Policies on Active Directory`. Right-click → **Create IP Security Policy** → name **`ServerOneICMP`** → **leave "Activate the default response rule" UNCHECKED** → keep *Edit properties* ticked → Finish.

2. **Lab 5-2** — In `ServerOneICMP` Properties → **IP Security Rules** tab → **uncheck the default entry** → **Add** (Security Rule Wizard):
   - **Tunnel Endpoint:** *This rule does not specify a tunnel*
   - **Network Type:** *Local area network (LAN)*
   - **IP Filter List:** Add a new list named **`ServerOneICMP Traffic`**
     - Description: *Match all incoming or outgoing ICMP traffic of ServerOne*
     - **Mirrored: Yes (checked)**
     - **Source address:** *A specific IP Address or Subnet* = `<IP of Server1>`
     - **Destination address:** *Any IP Address*
     - **IP Protocol type:** **ICMP**
   - **Filter Action:** Add a new action named **`ICMP security`**
     - Behaviour: **Negotiate Security**
     - **Do not allow unsecured communication**
     - IP Traffic Security: **Custom** → **enable both AH and ESP** methods
   - **Authentication Method:** **Pre-shared key** = **`abc123def`**

3. **Lab 5-3** — Baseline ping tests first (**enable ICMP in the firewall via the *File and Printer Sharing (Echo Request – ICMPv4-In)* rule**, using GPO for the VMs and Local Policy for the host laptop). All pings should succeed.
   - **Assign** the policy: GPMC → edit `securedICMPPolicy` → IP Security Policies → right-click **ServerOneICMP** → **Assign**.
   - **Link** `securedICMPPolicy` to the OU holding Server1 (**MemberServerOU**). Run **`gpupdate /force`** on Server1.
   - **Expected result:** only pings **between the Domain Controller and Windows 10** succeed. **All pings to/from Server1 FAIL**, because Server1 now *requires* IPsec for ICMP and no peer has the matching policy/pre-shared key.
   - Then assign the **same `ServerOneICMP` policy** in the GPO linked to the Win10 OU (it is already listed there, just unassigned). `gpupdate` on both.
   - **New expected result:** Win10 ↔ Server1 pings **succeed** (both now negotiate IPsec successfully). DC ↔ Server1 still **fails** (DC has no policy). DC ↔ Win10 still succeeds (no filter matches — Win10's filter list only matches Server1's IP). The host notebook → Win10 succeeds for the same reason.
   - **Reset:** un-assign `ServerOneICMP` from all GPOs — **do not delete it**, it is needed in the next practical.

4. **Lab 5-4 optional** — Use **Wireshark** on a domain client to observe the effect (you'll see ISAKMP/IKE on UDP 500 then ESP/AH protocol packets instead of readable ICMP). Also try building an IPsec policy protecting **host-to-host HTTP** traffic (Win10 → Server1 web pages).

## Domain Isolation (tutorial 5 Q1C — not in slides)
A strategy that uses IPsec **Connection Security Rules** to require domain-joined machines to authenticate before communicating, effectively creating a logical network boundary independent of physical topology.

| Zone | Behaviour |
|---|---|
| **Domain Isolation Zone** | Members **require authentication** (typically **Kerberos v5**, since all members are domain-joined) for inbound connections. Untrusted/non-domain hosts are refused. |
| **Boundary Zone** | Systems that must talk to **both** trusted and untrusted hosts. Configured to **request but not require** security — **accepts both secure and insecure traffic**. Kept as small as possible; these are the highest-risk machines. |
| **Encryption Zone** | The most sensitive systems. **Requires authentication AND encryption** of the data payload (ESP), and typically requires **digital certificates** rather than Kerberos alone. |

## Firewall Rule vs Connection Security Rule (tutorial 5 Q1B)
- A **standard firewall rule** decides **whether a packet is allowed or blocked**, based on program, port, protocol, address, profile. It does **not** authenticate or encrypt anything.
- A **Connection Security Rule** decides **how two computers authenticate and protect** the traffic between them (it *is* IPsec in WFAS clothing) — Isolation, Authentication exemption, Server-to-server, Tunnel, Custom. It does **not** by itself allow or block traffic.
- **They work together:** you use a Connection Security Rule to establish authenticated/encrypted communication, then set a firewall rule to **"Allow the connection if it is secure"**, optionally restricting it to specific authorised computers/users.

## Security Association (SA) Negotiation — Main Mode vs Quick Mode (tutorial 5 Q1D)
| Phase | Name | Purpose |
|---|---|---|
| **IKE Phase 1** | **Main Mode** | Establishes a **secure, authenticated channel between the two peers**. Negotiates the encryption/hash algorithms, performs a **Diffie-Hellman key exchange**, and authenticates the peers (Kerberos/cert/PSK). Produces the **ISAKMP/Main Mode SA**. Relatively expensive; done once. |
| **IKE Phase 2** | **Quick Mode** | Runs **inside the protected Phase 1 channel**. Negotiates the actual **IPsec SAs (AH/ESP)** and the **session keys used to protect the data**, for a specific filter/traffic selector. Cheap; re-runs periodically to **rekey** without redoing Phase 1. Optionally uses **PFS (Perfect Forward Secrecy)**. |

Two SAs are created in Quick Mode — one for **inbound** and one for **outbound** traffic (SAs are unidirectional).
- *Main Mode* also has an aggressive variant (fewer messages, less identity protection).
- **IKE runs over UDP port 500** (and **UDP 4500** for NAT traversal). **AH = IP protocol 51, ESP = IP protocol 50.**

## Tutorial 5 Paired-Term Answers
- **IKE authentication vs AH authentication** — **IKE authentication** happens **once, at Phase 1**, and authenticates the **peer computers/identities** to each other so a Security Association can be built (Kerberos, certificate, or pre-shared key). **AH authentication** happens **per packet, on the data**, and provides **integrity + origin authentication of each IP packet** (a keyed hash covering the payload *and* the immutable IP header fields). One authenticates *who you are talking to*; the other authenticates *every packet you receive*.
- **IPsec filter vs IPsec rule** — a **filter** is just the *traffic selector* (source, destination, protocol/port) that decides **whether a packet matches**. A **rule** is the complete unit of policy — it **binds a filter list to a filter action** plus an authentication method, tunnel endpoint and connection type. A filter says *"which packets"*; a rule says *"which packets, and what to do with them, and how to authenticate"*.
- **IPsec policies vs Group Policies** — a **Group Policy** is the general-purpose delivery/enforcement mechanism for thousands of Windows settings; an **IPsec policy** is one specific *object* that a GPO can carry. IPsec policy objects live in AD **independently of any GPO**, so once created they appear in **every** GPO's IP Security Policies node (unassigned). A **GPO can assign at most one IPsec policy**, and a **computer can have at most one assigned IPsec policy in effect**, resolved by the LSDOU precedence order.
- **One possible but NOT recommended usage of IPsec** — using it to secure **all traffic in the network**, or to secure **domain member ↔ domain controller** traffic. It degrades performance, cannot handle **broadcast/multicast**, breaks IDS/firewall header inspection, and the policy complexity risks locking machines out of the domain entirely.
- **Scenarios where IPsec genuinely helps** — (1) protecting a specific sensitive path such as **web server ↔ SQL database** carrying personal or financial data across a shared LAN; (2) **domain isolation**, so unmanaged/rogue devices plugged into the network cannot talk to trusted servers at all; (3) **gateway-to-gateway site links** over the Internet between branch offices; (4) restricting a **management protocol** (RDP, SMB to an admin share) so it is only accepted from authenticated administrative workstations.
