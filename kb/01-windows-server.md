# 01 — Windows Server 2022 Fundamentals, Platforms & Administration
Source: Lecture 1 (Part 1), Lecture 2 (Part 2), Practical 1

## Basics
- Windows Server 2022 = Microsoft's flagship server OS, built on the **Windows 10 code base**.
- Platform to house, protect, and serve data to clients. **Over 70%** of organisational servers worldwide run some Windows Server version.
- **Server Role** = defines the *primary purpose* of a server (Domain Controller, Web Server, DHCP Server).
- **Feature** = supporting software component that *complements* roles (Failover Clustering, Group Policy Management, BitLocker).
- **Client** = a computer that accesses resources on another computer/server via a network.
- Core infrastructure roles: **AD DS** (centralised authentication + identifies all network objects), **DNS** (hostname → IP), **DHCP** (IP configuration to clients).
- A single server **can host multiple roles simultaneously** (e.g. DC + file server + DNS server).

## Editions (exam favourite — compare Standard vs Datacenter)
| Edition | Target | VM entitlement / notes |
|---|---|---|
| **Standard** | Physical or *minimally virtualised* environments | Up to **2 VMs** |
| **Datacenter** | Highly virtualised data centres, mission-critical apps | **Unlimited VMs**; required for **Storage Spaces Direct**, Storage Replica, Software-Defined Networking |
| **Essentials** | Small business | Up to **25 users / 50 devices**, cost-effective |
| **Datacenter: Azure Edition** | Cloud-based (Azure) | Exclusive features e.g. **hot-patching** |

- **Licensing:** per-**processor core** licensing for most editions, usually plus **Client Access Licenses (CALs)** for user or device connectivity.

## Installation Options
| Option | Description | Security posture |
|---|---|---|
| **Desktop Experience** | Standard GUI, familiar to Windows 10 users; primary choice for those new to server admin | Largest footprint / attack surface |
| **Server Core** | Headless, command-line-driven; removes most graphical frameworks | **Enhanced security, smaller footprint, fewer system resources** — reduced attack surface |
| **Nano Server** | Ultra-small footprint image | Exclusively a base for **containerised web applications** |

> **Critical exam fact:** In Windows Server 2022, administrators **CANNOT switch between Desktop Experience and Server Core once the OS is installed.** (This was possible in earlier versions.)

- On **Server Core**, the **`sconfig`** utility gives a menu-driven interface for common tasks: IP settings, computer name, updates.

## Core Technologies
- **AD DS** — central repository identifying all network objects; centralised authentication and **single sign-on (SSO)**.
- **Hyper-V** — a **Type 1 hypervisor**; consolidates multiple guest OSs onto one physical server.
- **Advanced Storage** — **Storage Spaces Direct** (combines disks across multiple servers into one resilient volume) and **Storage Replica** (data protection).
- **Secured-core Server** — specialised hardware/firmware protections: **TPM 2.0** + **UEFI Secure Boot**, guarding against boot-time / firmware-level attacks.
- **Advanced Encryption** — **TLS 1.3 enabled by default**, **DNS-over-HTTPS (DoH)** support.
- **SMB improvements** — **SMB over QUIC** (secure mobile access) and **AES-256 encryption** for file transfer.

## Management Interfaces / Administration Tools
| Tool | What it is |
|---|---|
| **Server Manager** | Primary GUI dashboard; manages local + remote servers and their roles. Launches by default on admin login. |
| **`sconfig`** | Menu-driven CLI config utility on Server Core |
| **Windows Admin Center (WAC)** | Modern **web-based/browser** management platform for local and remote servers |
| **RSAT** (Remote Server Administration Tools) | Lets admins manage servers **from a Windows 10/11 workstation** |
| **Windows PowerShell** | CLI shell + scripting language for advanced admin, automation, remote management |
| **MMC snap-ins** | Specialised tasks (e.g. Group Policy); usually reached from Server Manager → Tools |
| **DHCP Manager** | Manages IP address distribution. **Scopes** = range of addresses leasable on a subnet; **Reservations** ensure a specific device (e.g. a printer) always gets the same IP |

**Server Manager vs Windows Admin Center** (tutorial 1 checklist): Server Manager is a *locally installed desktop MMC-style app* shipped with the OS and is role/feature-lifecycle oriented; WAC is a *separately downloaded, browser-based (HTML5) gateway* that manages servers/clusters/hyperconverged infra remotely including Server Core and Azure hybrid, with no client install.

## 2022 Enhancements Summary
- **Active Directory:** better Azure AD integration, **Domain Controller Cloning**, improved Kerberos auth, Secured-core Server.
- **DNS:** DNS-over-HTTPS, **DNS Cache Locking**, better logging/scalability/performance.
- **DHCP:** enhanced failover, load balancing, IPAM integration.

## Post-Installation Configuration Procedures
1. Set correct **time and time zone** — prevents network authentication (Kerberos) and logging problems.
2. Change the randomly-generated **computer name** to the organisation's naming convention — **requires a restart**.
3. Configure network interfaces — servers normally need a **static IP address** so client requests and network services stay reliable. Set subnet mask, default gateway, DNS servers (via Server Manager Properties pane or PowerShell).
4. **Windows Firewall** is enabled by default and blocks unauthorised access — manually allow the ports/protocols the server's roles need.

## Using Server Manager: Add Roles and Features Wizard
Entry points: Dashboard **Quick Start** tile, the **Manage** menu (top bar), or the **Tasks** menu in a server pane.

Wizard flow:
1. **Installation Type** → normally *"Role-based or feature-based installation"*.
2. **Server Selection** → local server, a managed remote server in the pool, or an **offline virtual hard disk (.vhdx)**.
3. **Server Roles** → checking a role may pop up *"additional required features must also be installed"*. Highlighting a role/feature shows a description.
4. **Confirmation** → optionally *"Restart the destination server automatically if required"*.
5. **Install** → can close the wizard; monitor via task details / the **notification flag** in the Server Manager header.
6. New roles appear in the Server Manager navigation pane for direct management and health monitoring.

**Removing roles:** *Manage* menu → **Remove Roles and Features Wizard** → select target server → deselect the checkbox. Usually needs a restart; server then acts as a basic member server.

## Best Practices Analyzer (BPA)
Role-based scanner that checks configuration against Microsoft guidelines.
**Steps:** Server Manager → Local Server → scroll to **Best Practices Analyzer** → **TASKS** dropdown → **Start BPA Scan**.

**Severity levels:**
- **Information** — role complies, but a change is recommended (e.g. valid DHCP-leased IPv4 address, but a static address is recommended).
- **Warning** — complies under *current* operating conditions, but may change if conditions change.
- **Error** — does not meet best practices; problems can be expected.

**Categories:** Configuration · Pre-deployment · Post-deployment · Performance · BPA Prerequisites.

PowerShell: `Get-BpaModel`, `Invoke-BpaModel -ModelId <id>`, `Get-BpaResult -ModelId <id>`

## Windows Registry
Launched with **`regedit`** (from Run, Command Prompt, or PowerShell).
Hierarchical: **keys**, **subkeys**, **entries**.
- **Registry key** — a category/division of information within the registry
- **Registry subkey** — a lower-level key inside a key
- **Registry entry** — a data parameter associated with a software/hardware characteristic

**Root keys:**
| Root key | Contents |
|---|---|
| **HKEY_LOCAL_MACHINE** | All hardware components: CPU, disk drives, NICs, optical drives |
| **HKEY_CURRENT_USER** | Desktop setup for the account currently signed into the server console |
| **HKEY_USERS** | Profile information for each user who has logged onto the computer |
| **HKEY_CLASSES_ROOT** | Associates file extensions with programs |
| **HKEY_CURRENT_CONFIG** | Current hardware profile |

> Registry vs Active Directory (tutorial 1 checklist): the **Registry** is the *local* configuration database for one machine; the **AD database (`ntds.dit`)** is the *network-wide, replicated* directory for the whole domain. Group Policy is the bridge — GPOs stored in AD write settings into each client's local registry.

## System Integrity Tools
- **System File Checker (`sfc`)** — scans system files for integrity; run from an **elevated** Command Prompt or PowerShell.
  - `sfc /scannow` — scan all system files and replace as needed
  - `sfc /scanfile:<filename>` — scan only certain files
- **`sigverif`** — verifies whether system and critical files have a **digital signature**. Only *scans*, does **not overwrite** files, so it can be used while users are logged on. Finds unsigned files needing replacement.

## Monitoring and Troubleshooting
- **Task Manager** and **Resource Monitor** — first, reactive tools to identify rogue processes or hardware bottlenecks (CPU/memory).
- **Event Viewer** — historical roadmap of system activity: information, warnings, errors from system components and roles.
- **Performance Monitor** — tracks detailed behaviour over time using **counters**; establishes **baselines** and identifies long-term trends.

## Data Storage
**Partitioning schemes:**
| Scheme | Limits |
|---|---|
| **MBR** (Master Boot Record) | Older; up to **4 primary partitions**, volumes up to **2 TB** |
| **GPT** (GUID Partition Table) | Modern; **required for disks > 2 TB**, supports up to **128 partitions** |

**Storage device types:** traditional hard disks (cost-effective for large data) and SSDs (fast transfer for OS/applications).

**Software RAID levels:** RAID 0 = striping (speed, **no fault tolerance**) · RAID 1 = mirroring (fault tolerance) · RAID 5 = striping with parity (efficiency + fault tolerance).

**File systems:** **NTFS** and **ReFS** — both support permissions and quotas.

**Tools/features:**
- **Disk Management** + Server Manager storage tools — initialise disks, create partitions, manage volumes.
- **Storage Spaces Direct** — fault-tolerant RAID volumes by pooling local storage from multiple servers.
- **File Server Resource Manager (FSRM)** — advanced management for file servers (quotas, file screens, reports).
- **Data Deduplication** — scans volumes for duplicate content, stores a single copy. Supported on **NTFS and ReFS**.
- **Optimising** — Windows automatically **defragments** hard disks / **trims** SSDs weekly.
- **Repairing** — `chkdsk` or the **`Repair-Volume`** PowerShell cmdlet fix file-system errors / bad sectors.
- **Backup** — **Windows Server Backup** performs regular/scheduled backups; **system state backups** contain the AD database (`ntds.dit`) and the registry.

## PowerShell for Administration Efficiency
- **Cmdlet structure:** intuitive **verb-noun** (action-object) form, e.g. `Get-Process`, `New-ADUser`.
- **Pipeline `|`** — chains commands, sending the output of one cmdlet into the next; enables complex multi-step tasks in one line.
- **Tab completion** — auto-completes cmdlets/parameters, increasing speed and reducing errors.
- Many GUI tools actually **run PowerShell cmdlets in the background**, so the CLI is a more direct and faster route to the same result.
- **Scripts** = text files with a **`.ps1`** extension; can accept input arguments for reuse; `foreach` loops enumerate large datasets.
- **PowerShell Gallery** — download/repurpose existing community and Microsoft scripts.

### Creating an AD user with a hash table (lecture 2 example)
```powershell
$PW  = 'Pa$$w0rd'
$PSS = ConvertTo-SecureString -String $PW -AsPlainText -Force
$NewUserHT = @{}
$NewUserHT.AccountPassword       = $PSS
$NewUserHT.Enabled               = $true
$NewUserHT.PasswordNeverExpires  = $true
$NewUserHT.ChangePasswordAtLogon = $false
$NewUserHT.SamAccountName        = 'TanCC'
$NewUserHT.UserPrincipalName     = 'tancc@domainname'
$NewUserHT.Name                  = 'TanCC'
$NewUserHT.DisplayName           = 'Tan Ching Chuan (IT)'
New-ADUser @NewUserHT          # @ = "splatting" the hash table
```
