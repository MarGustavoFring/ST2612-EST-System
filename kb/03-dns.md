# 03 — DNS: Configuration, Zones, Replication, Testing
Source: Lecture 2 (Part 1), Practical 2, Tutorial 2

## Fundamentals
- **DNS** = a **hierarchical namespace** used to identify computers on IP networks, primarily resolving **FQDNs → IP addresses**.
- **DNS is a requirement for Active Directory to function** — it provides the **locator (SRV) records** that let clients find domain controllers.
- Install: Server Manager → Add Roles and Features → **DNS Server**; or PowerShell **`Install-WindowsFeature -Name DNS`** (add `-IncludeManagementTools`).
- Manage via **DNS Manager MMC** (`dnsmgmt.msc`, or Server Manager → Tools → DNS) or PowerShell cmdlets.

## Name Resolution Flow (lecture 2 slide 4 — likely diagram question)
1. Client checks its **own DNS cache**.
2. If not found, asks the **organisation's DNS server**.
3. If the organisation DNS has it cached → replies immediately. Else the request goes to the **ISP's DNS server**.
4. If the ISP DNS has it cached → replies immediately. Else the ISP DNS contacts the **`.com` top-level DNS server**.
5. The `.com` server points to the **microsoft.com DNS server**.
6. The ISP DNS asks the microsoft.com DNS server for the IP.
7. microsoft.com returns the IP → cached and passed back (**ISP → organisation → client**).
8. The client caches the IP and connects to the website.

## Recursive vs Iterative Queries
- **Recursive query** — the client asks the resolver for a *final answer*; the resolver does the work. A DNS server that cannot resolve locally will perform recursion via root servers, or hand off to a **forwarder**.
- **Iterative query** — the server returns the *best answer it has* (usually a referral to another server) and the asker continues the chase.
- **Efficiency & security** (tutorial 2 checklist): recursion is *easier for the client* but puts load on and exposes the resolver (**cache poisoning**, **DNS amplification/DDoS** — an open recursive resolver can be abused as an amplifier). Iterative queries distribute the work and are more reliable, but slower. Best practice: restrict recursion to internal clients only.

## Forwarders vs Root Hints vs Conditional Forwarders vs Stub Zones
| Mechanism | What it does |
|---|---|
| **Default Forwarders** | DNS servers configured to relay any query they cannot resolve locally to an external server (e.g. the ISP's DNS or another org server). |
| **Conditional Forwarders** | Forward queries for a **specific domain** directly to that domain's authoritative DNS servers (e.g. a partner's network, or during company mergers). Rely on **manually configured static IPs**. |
| **Root Hints** | Files containing the IP addresses of the top-level (root) DNS zones. Used as a **last resort for recursion** if forwarders are unavailable. |
| **Stub Zone** | A non-authoritative zone holding only the records needed to identify the authoritative name servers for another zone. **Automatically tracks changes** to the target's NS records. ⚠ *lecturer says "authoritative" — see the conflict note below* |

### Forwarder vs Root Hints trade-off (lecture 2 slide 8 — exam favourite)
**Forwarder**
- **Faster** — recursive query; tries to provide an answer (possibly **non-authoritative**).
- **Risk:** the local DNS has **no way to verify the security configuration of an external forwarder**.
- **Benefit:** enables a **customisable in-house DNS service** for security enhancement — e.g. **DNS filtering, logging**.

**Root Hints**
- **Slower** — due to iterative queries; tries to provide the *best* answer.
- **More reliable** — the **13 root hints** are supported by **> 200 actual load-balancing servers**.

### Stub Zone vs Conditional Forwarder (tutorial 2 Part A)
- Both send queries for another zone to that zone's servers.
- A **stub zone stores actual records (SOA, NS, glue A)** and **automatically updates** when the target domain's authoritative name servers change.
- A **conditional forwarder** is just a static list of IPs — if the target's name servers change, you must **update it manually**.
- Both can be **AD-integrated** and replicated to all DCs.
- **Neither is authoritative** for the target zone.

## Zone Types
| Zone Type | Description | Authoritative? |
|---|---|---|
| **Primary Zone** | The **master read/write** copy of a zone file | **Yes** |
| **Secondary Zone** | A **read-only** copy of a primary zone, for load balancing and fault tolerance; receives updates via **zone transfers** | **Yes** (authoritative, but read-only) |
| **Stub Zone** | Contains only **SOA, NS, and glue A** records identifying the authoritative servers for another zone | **No** ⚠ |

> ⚠ **CONFLICT — do not answer this flatly.** The lecturer's Tutorial 2 suggested answer says a stub
> zone **IS** "also considered authoritative", contradicting **his own Lecture 2 Slide 10** and standard
> theory. **Recommend non-authoritative**, but present it in the rule 3b ⚠ format — see
> **`kb/14` conflict #1** for the exact wording that scores under either marking scheme.

## Forward vs Reverse Lookup Zones
- **Forward Lookup Zone** — resolves a **hostname (FQDN) → IP address**. Most common.
- **Reverse Lookup Zone** — resolves an **IP address → hostname**, using **PTR (Pointer)** records. Essential for certain network security and troubleshooting tools.
- *Why create PTR records* (tutorial 2 checklist): anti-spam checks on mail servers, logging/auditing tools that display hostnames instead of IPs, `nslookup <ip>` troubleshooting, and some authentication/logging services that perform reverse lookups.

## Active Directory-Integrated Zones
- Zones stored **inside the AD database** instead of a flat zone file.
- Use **AD replication** instead of traditional zone transfers.
- **Multi-master model** — **any DC running the DNS service can accept updates**, and changes replicate automatically to all other DNS servers in the domain/forest.
- Benefits: **automatic fault tolerance, higher availability**, and support for **secure dynamic updates** (only authenticated computers can register their own records).

## DNS Replication
- **Traditional zone transfers** — for standard primary/secondary zones the secondary periodically copies updated records from the primary (AXFR = full, IXFR = incremental).
- **AD-integrated replication** — multi-master, uses AD's replication topology; more secure and fault tolerant.

## Resource Records (common types)
| Record | Purpose |
|---|---|
| **SOA** (Start of Authority) | Identifies the primary/authoritative server for the zone, serial number, refresh/retry/expire timers |
| **NS** (Name Server) | Identifies the name servers for a zone |
| **A** | Hostname → IPv4 address |
| **AAAA** | Hostname → IPv6 address |
| **PTR** | IP address → hostname (reverse lookup) |
| **CNAME** | Alias → canonical name |
| **MX** | Mail exchanger for the domain |
| **SRV** | Locates services — **critical for AD** (e.g. `_ldap._tcp.dc._msdcs.<domain>`) |
| **TXT** | Arbitrary text (SPF, DKIM, domain verification) |

## Dynamic Updates and Scavenging
- **Dynamic DNS (DDNS)** — clients automatically create/update their own host records at boot, reducing administrative effort.
- **Secure dynamic updates** — only available on AD-integrated zones; only authenticated computers may register records.
- **Scavenging** — should be **enabled** to automatically remove **stale resource records** from computers no longer on the network.

## DNSSEC
- **Domain Name System Security Extensions** — **digitally sign zones** to prevent attackers from hijacking the lookup process via **cache poisoning**.

## Testing & Troubleshooting DNS
| Tool / Command | Use |
|---|---|
| **`nslookup`** | Standard CLI tool for forward and reverse lookups. Identifies whether a response is **authoritative** (from a zone file) or **non-authoritative** (from cache). |
| **`ipconfig /flushdns`** | Clears the **local client** resolver cache |
| **`Clear-DnsClientCache`** | PowerShell equivalent of `ipconfig /flushdns` |
| **`Clear-DnsServerCache`** | Clears the **server-side** cache (or via DNS Manager) |
| **`Resolve-DnsName <name>`** | PowerShell query of records |
| **`Test-NetConnection -Port 53`** | Verify the DNS service responds over the network |
| **DNS Manager → Monitoring tab** | Server properties → **Monitoring** tab → perform manual or automatic **simple** and **recursive** query tests |
| **Event Viewer → DNS Server log** | Tracks service events; **debug logging** can be enabled for packet-by-packet query info |
| **Restart the DNS Server service** | Many DNS issues are resolved this way (PowerShell `Restart-Service DNS` or DNS Manager) |

## DNS Manager Interface
- **Navigation pane** (left) — DNS server name; folders for **Forward Lookup Zones**, **Reverse Lookup Zones**, **Trust Points**, **Conditional Forwarders**.
- **Details pane** — resource records in the selected zone: name, type, data (IP), timestamps for dynamic updates.
- **Server actions** — right-click the server object to **restart the DNS Server service**, **clear the DNS cache**, or **launch nslookup**.
- **New Zone Wizard** — right-click a Lookup Zone folder to create zones.

## DNS Implementation Plan — Best Practices (lecture 2 slide 17)
1. Implement **Windows Server DNS** rather than other DNS versions, and use **Active Directory**.
2. Records and zones set up for **IPv4 can also be set up for IPv6**.
3. Use **namespaces to represent natural organisational boundaries**.
4. Make sure private-network DNS servers are **well secured** using Windows Server security options.
5. Plan to locate a **DNS server across most site links**.
6. Create **two or more DNS servers** for load balancing, multi-master relationships (with AD-integrated zones), and fault tolerance.
7. Designate one DNS server as a **forwarder** to reduce traffic.
8. **Block network clients from accessing external DNS directly** to prevent **data exfiltration via DNS tunnelling**.

## DNS Threats (lecture 2 slide 18)
- **DDoS with DNS Amplification Attack** — bogus queries sent to a DNS server trigger a **high volume of replies to the targeted victim** (spoofed source IP).
- **Cache Poisoning** — the DNS cache / stub zone / forwarder is compromised, causing the DNS to return **incorrect IP addresses**, diverting traffic to the attacker's computer.
- **Registrar Hijacking** (a.k.a. **Domain hijacking**) — changing the registration of a domain **without the permission of its original registrant**; done by exploiting a vulnerability in the domain registration system or through **social engineering**.

## Practical 2 — Key Procedures
**Update Root Hints:** DNS Manager → server **Properties** → **Root Hints** tab → **Copy from Server** → enter the IP of an active root server (e.g. **198.41.0.4** = server A; list at root-servers.org) → OK.

**Create a Reverse Lookup Zone:** DNS Manager → right-click **Reverse Lookup Zones** → **New Zone** → accept defaults → **IPv4 Reverse Lookup Zone** → enter the **Network ID** (first 3 octets of your segment) → wizard derives the zone name (`x.y.z.in-addr.arpa`).

**Add PTR records:** Forward Lookup Zones → your domain → double-click the host record → tick **"Update associated pointer (PTR) record"** → Apply → OK. (Repeat for each host.)

**Verify:** on the client run `nslookup`, type a hostname (returns IP), then type an IP (returns hostname once the reverse zone + PTR exist; before that you get an error).
