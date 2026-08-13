# 07 — Patch Management & WSUS
Source: Lecture 4 (Part 1), Practical 4 Part 1, Tutorial 4

## Definitions
- **Patch management** — a method for keeping computers up to date with new software releases.
- **Security patch management** — patch management **concentrating on reducing security vulnerabilities**; essential for secure IT management and operations.

## The Critical Challenges (lecture 4 slide 3)
1. **The Vulnerability Landscape** — OSs are subject to ongoing weaknesses requiring regular remediation.
2. **Unpatched Exploit Risk** — e.g. **PrintNightmare**, kernel information disclosures.
3. **Zero-Day Threats** — vulnerabilities identified **before a vendor has provided a formal remediation or mitigation**.
4. **Impact on Production** — risk a patch **breaks a production system**, leading organisations to delay updates despite the security gap.
5. **Bandwidth Saturation** — all computers in a domain updating directly from Microsoft simultaneously can **saturate the Internet connection**.
6. **Legacy Systems** — older systems that cannot easily be patched, often requiring forced upgrades of both OS and applications.

## Update Deployment Options
| Option | Audience | Key points |
|---|---|---|
| **Microsoft Update / Automatic Updates** | Consumers and small businesses (**fewer than 50 computers**) | Installed with minimal/no user interaction; uses an Internet connection to search Microsoft Update. No technical detail needed. Microsoft cautions users to ensure no applications are affected. **Free for licensed users.** |
| **WSUS (Windows Server Update Services)** | **Medium or large businesses** | Admins manage update settings and control distribution; can **test updates on selected computers first**; updates downloaded **once** from Microsoft and stored on a local server (frees Internet bandwidth). **Does NOT support deployment of non-Microsoft updates.** **Free for licensed users.** |
| **Microsoft Endpoint Manager** (Configuration Manager / Intune) | Enterprise | Supports **Microsoft AND non-Microsoft** software updates and applications; supports **Windows and non-Windows endpoints**; **WSUS is part of it**; advanced administrator control. **Charges apply.** |

### Advantages of WSUS
1. The system administrator can **control which updates are applied**.
2. Clients get updates from a **local WSUS server** instead of Microsoft's site → **reduces network traffic**.
3. WSUS is a means to provide updates to computers that **don't have Internet access**.

## Information Sources
- **Microsoft Security Update Guide** — formerly the **Microsoft Security Bulletin**. Detailed guidance about the security update and the vulnerability. Portal: `portal.msrc.microsoft.com/en-us/security-guidance`
- **Microsoft Technical Security Notifications** (free sign-up services):
  - **Security Update Email Alerts** — new/major revision Microsoft product security content.
  - **Security Advisories Alerts** — help administrators plan for coming security updates.
- **RSS:** `msrc-blog.microsoft.com/feed/` · **Twitter:** `@msftsecresponse`
- **Get updates from the Microsoft website only.** Microsoft may send email notifications about security updates — **update installers are NEVER attached to the email.**

## WSUS Architecture
- **Centralised Update Management** — a server role to centrally manage, download and distribute updates for Windows and other Microsoft products.
- **Bandwidth conservation** — download from Microsoft Update **once** to the WSUS server, then distribute locally.
- **Simple architecture** — a single WSUS server acts as a middleman between clients and the Microsoft Update **CDN**.
- **Hierarchical deployment** — an **upstream server** synchronises with Microsoft and multiple **downstream servers** synchronise from the upstream server.
  - *Replica mode* — downstream inherits approvals and groups from upstream.
  - *Autonomous mode* — downstream gets the updates but is administered independently.
- **Scalability** — a single WSUS instance supports up to **100,000 clients**; beyond that, deploy multiple servers with a **load-balanced front end**.

### Hardware requirements (assume clients sync every 8 hours, rollup of 5,000 clients)
- **Processor:** 1.4 GHz x64 (2 GHz or faster recommended)
- **Memory:** 2 GB RAM
- **Available disk space:** 40 GB
- Applies to: Windows Server 2022 / 2019 / 2016
- *(Lab recommendation: give the WSUS VM 3–4 GB RAM and 15–20 GB free disk.)*

### Database options
- **Windows Internal Database (WID)** — built-in relational database, suitable for most small-to-medium environments. **This is the lab choice** (no MS SQL in the domain).
- **Microsoft SQL Server** — for greater scalability or when **multiple WSUS servers must share a single centralised database** for load balancing.

### Ports (memorise)
- **TCP 8530** — HTTP (default)
- **TCP 8531** — HTTPS
- Best practice: secure WSUS communications using **SSL**, which requires installing a custom certificate and configuring the server to use **port 8531**.
- *(Legacy WSUS 3.0 used 80/443.)*

### Storage
- Define a local folder (e.g. **`C:\WSUS`**) to store synchronised update content. This volume should be **fault-tolerant** with significant free space, especially for **multilingual** updates.
- Alternative: **do not store updates locally** — clients then download the binaries from Microsoft, but approvals are still centrally controlled.

## Synchronization and Product Selection
- **Configuration Wizard** — on first launch, guides through selecting an **upstream source** and **proxy server** settings.
- **Selecting Products** — only synchronise updates for product categories actually deployed (saves storage). *(Lab: Windows Server 2019 only.)*
- **Update Classifications** — download only necessary classifications: at minimum **Critical Updates** and **Security Updates**. *(Lab also suggests Definition Updates.)*
- **Defining the schedule** — synchronisations can be **manual** or **scheduled automatically** (e.g. once daily at 1:00 AM). *(Lab uses **Synchronize manually**.)*
- **The initial sync** can take several hours (lab warns possibly >24 h depending on product selection) as it downloads the extensive Windows Update catalogue.

**Two WSUS synchronization methods** (tutorial 4 checklist): **Manual synchronization** and **Automatic/scheduled synchronization**.

## WSUS Administration Tasks
During synchronization, new security updates can be handled in two ways:
1. **Automatically approve new versions of previously approved updates**
2. **Do not automatically approve new versions of approved updates**
> **In a testing environment the second option is better** — otherwise testers may overlook and skip testing of the new updates.

**WSUS has two logs for tracking events:**
- **Synchronization log** — time of the last and next scheduled synchronization; success/failure notification; update packages downloaded/updated since the last sync or that failed; whether the sync was **manual or automatic**.
- **Approval log** — tracks content that has been approved or not approved.

## Client Redirection and Group Management
- **Group Policy Redirection** — domain-joined computers are redirected to the WSUS server by a GPO.
  Path: `Computer Configuration → Policies → Administrative Templates → Windows Components → Windows Update`
  | Setting | Value |
  |---|---|
  | **Specify intranet Microsoft update service location** | Enabled; both "intranet update service for detecting updates" and "intranet statistics server" = **`http://Server2:8530`** (or the IP) |
  | **Configure Automatic Updates** | Enabled; option **4 – Auto download and schedule the install** (or 3, the default). Tick **Install during automatic maintenance**. |
  | **Automatic Updates detection frequency** | Optional; default 22 hours |
  | **Enable client-side targeting** | Enabled; name the WSUS group (e.g. "Domain Servers") |

  **Configure Automatic Updates options (memorise):**
  - **2** – Notify for download and notify for install
  - **3** – Auto download and notify for install *(default)*
  - **4** – Auto download and schedule the install
  - **5** – Allow local admin to choose setting
  - **7** – (newer) Notify for install and notify for restart

- **Client-Side Targeting** — when enabled via GPO, computers **automatically assign themselves** to a specific WSUS group on their next check-in. (The alternative is **server-side targeting**, where the admin moves computers into groups manually in the console.)
- **The Approval Workflow** — updates are **not installed until approved** by an administrator. Updates can be **Approved for Install**, **Declined**, or **Approved for Removal**. After updating, WSUS clients notify the WSUS server, which maintains update status for all clients.
- **Automatic Approval Rules** — reduce overhead by automatically approving specific updates (e.g. antivirus definitions, critical security patches) for certain groups.
- **Computer Groups** —
  - Put some clients into a **"Test"** group → approve new security updates for the Test group → those computers apply the updates → administrators test the results before allowing other computers to apply them.
  - Servers with the **same roles** can be put into the same group so they receive relevant updates at the same time.
  - *(Advantage for the tutorial checklist: staged/ring-based deployment lets you validate a patch on a small representative set before a broad rollout, limiting blast radius; and it lets you target role-specific updates and different schedules per group.)*
- **Client check-in interval: every 22 hours by default.**
- Force a client to check in immediately:
  - Windows 10/Server 2016+: **`usoclient.exe startscan`**
  - Legacy: `wuauclt /detectnow /reportnow`
  - Also: `wuauclt /resetauthorization /detectnow`

## Patch Management Process — Five-Stage Approach (memorise the five)
### Stage 1: Receive Microsoft Security Release Communications
- Microsoft notifies if there is an issue affecting customers' security; if security changes are required, a security update is released.
- **Patch Tuesday** — security updates and the corresponding bulletin are normally released on the **second Tuesday** (and sometimes the fourth) of the month.
- **"Exploit Wednesday"** — coined because many exploitation events were seen **shortly after the release of a patch** (attackers reverse-engineer the patch).
- **Since 2015**, Microsoft releases security updates to home PCs, tablets and phones **as soon as they are ready**, while **enterprise customers stay on the monthly update cycle**. **Urgent updates are released immediately.**

### Stage 2: Evaluate Risk
Administrators should ask:
- **Does the vulnerability apply to the organization?** → requires an **up-to-date inventory list of all IT assets**.
- **Does the vulnerability represent a high risk to the organization?**
- Consider the **cost of deploying** a security update: cost of **testing**, cost of **deploying**, and **support costs** in case of a negative result (e.g. an important application stops working).

**Microsoft's four severity ratings (memorise):**
| Rating | Definition |
|---|---|
| **Critical** | Exploitation could enable the **propagation of an Internet worm with little or no user action** |
| **Important** | Exploitation could result in compromise of the **confidentiality, integrity, or availability of users' data**, or of the integrity or availability of processing resources |
| **Moderate** | Exploitation is **mitigated to a significant degree** by factors such as default configuration, auditing, or difficulty of exploitation |
| **Low** | Exploitation is **extremely difficult**, or the impact is **minimal** |

> Tutorial 4 checklist: *which causes more damage, Critical or Important?* — **Critical**, because it can self-propagate as a worm with no user interaction, so the blast radius is the entire network rather than a single user's data. (But note the caveat: real-world damage depends on exposure — an *Important* flaw on an internet-facing server may in practice be worse than a *Critical* one on an isolated box.)
>
> Possible outcomes of a risk evaluation: **deploy immediately / emergency out-of-band**, **deploy on the normal monthly cycle**, **defer and apply a mitigation or workaround**, or **accept the risk / not applicable** (the vulnerable component isn't installed).

### Stage 3: Evaluate Mitigation
- While evaluating updates, apply **short-term security controls** — e.g. adjust firewall policies, restrict a port to a specific subnet instead of the whole network.
- Microsoft may provide **suggested mitigations or workarounds** in their security advisories if the update cannot be applied immediately.
- **Such mitigations and workarounds are for short-term use; they do NOT replace security updates.**

### Stage 4: Deploy Updates — SIX steps (memorise)
1. **Plan the deployment.** Determine which updates need a quick rollout and which can undergo more thorough testing. Set a **deployment schedule** — do some computer groups need updates more urgently? By what date must all computers be updated?
2. **Determine whether the security update is available for download.** If no update is available, Microsoft advises appropriate protective actions.
3. **Obtain the required update files** — from the Microsoft Security Guide; Microsoft deployment tools (Microsoft Update, Windows Update, WSUS, Endpoint Manager); the **Microsoft Download Center** (`microsoft.com/download/`); the **Microsoft Update Catalog** (`catalog.update.microsoft.com`).
4. **Create the update package** (if updates need customising).
5. **Test the package** — to ensure business-critical systems keep running; the package **can be uninstalled / there is a way to roll back**; the system restarts properly; the update is effective.
   - **Test Environment** — a test lab with computers mirroring the actual environment. *Extra overhead incurred.*
   - **Pilot Environment** — test on **selected production computers**. *Authentic; can test the deployment plan too; extra risk incurred.*
6. **Roll out the deployment** — deploy to the computers that need it, compliant with the **Standard Patch Deployment Timeline**.

### Stage 5: Monitor Systems
Determine which systems successfully deployed the update and which did not.
**Possible reasons an update was not successfully deployed:**
- The computer is **offline**
- The computer is being **rebuilt or reimaged**
- The computer has **insufficient disk space**
- The computer is **not communicating with the update server**
- The **required update client software is not running**
- The computer is **missing dependent software**

Resolution tools:
- **Windows Update Catalog** — download the specific update package from the catalog website to install locally.
- **Windows Update Troubleshooter** — a free Microsoft tool that fixes most common Windows Update errors. (Settings → Update and Security → Troubleshoot → Windows Update → *Run the troubleshooter*.)
- Also: check disk space; `net stop wuauserv` + clear `C:\Windows\SoftwareDistribution` + `net start wuauserv`.

## Post-Deployment Review
Conducted **after** deployment. Steps:
1. **Review the organization's performance** during the incident.
2. **Discuss changes to your service windows.**
3. **Assess the total incident damage and cost** (if any).
4. **Update the existing baseline** for your environment.

## Rollback Strategy (tutorial 4 Q1 Part D)
- **Within WSUS/Update Services:** change the update's approval to **"Approved for Removal"** — WSUS instructs clients to uninstall it. (Only works for updates that support uninstall.) You can also **Decline** the update to stop further distribution.
- **On the client:** `wusa /uninstall /kb:<number>`, or *Settings → Update & Security → View update history → Uninstall updates*, or DISM `Remove-Package`.
- **Hyper-V production checkpoints** assist by providing an **application-consistent, VSS-based point-in-time snapshot** taken *before* the patch window. Because they use the in-guest VSS writers rather than saved state, restoring one returns the VM to a supported, consistent pre-patch state without the risks of a standard/saved-state checkpoint — an instant, whole-machine rollback if the patch breaks the workload.
- Best practice: combine both — checkpoint the VM, deploy to a **pilot/ring**, verify, then broaden.

## Practical 4 Part 1 — Key Steps
1. **Lab 4-1** — Prepare Server2 (Windows Server 2022) as the WSUS server: rename VM to `wsus_server`, computer name `Server2`, set time zone, **static IP / gateway / DNS pointing at the PDC**, then join the domain.
   - **Duplicate SID error?** Run **`sysprep`** (right-click Start → Run → `sysprep`) with **Generalize** ticked, run as administrator. This regenerates a unique SID. After reboot the computer name is randomised — set it back to `Server2` and rename the local admin from `Administrator` to `locadmin`.
   - *Sysprep = System Preparation Tool: generalises a Windows image by removing machine-specific data (SID, computer name, driver bindings, activation state) so it can be cloned/deployed; AD will not accept two machines with the same SID.*
2. **Lab 4-2** — Add the **Windows Server Update Services** role (pulls in **Web Server (IIS)** and other features). Choose **WID** database, content location **`C:\WSUS`**. Run post-installation tasks, then the WSUS **Configuration Wizard**: upstream = **Synchronize from Microsoft Update**, no proxy, language **English only**, products **Windows Server 2019** only, default classifications, **Synchronize manually**. Then **Synchronize Now**.
   - **Microsoft Report Viewer** must be installed to view WSUS reports.
3. **Lab 4-3** — Create GPO **`WSUS_Policy`** linked to **`MemberServerOU`** with the two Windows Update settings above. On Server1: `gpupdate /force`, verify with `gpresult /R /V > gpresult.txt`. Allow ~20 min for the client to contact WSUS, or force with `usoclient.exe startscan`.
4. **Lab 4-4** — WSUS console → Computers → right-click **All Computers** → **Add Computer Group** → **`WinTestGroup`**. Move the Windows 2019 client from **Unassigned Computers** via **Change Membership**.
   - *If no computers appear, right-click "Computers" → Search to force the AD search.* Also set **Status = Any** and click **Refresh**.
5. **Lab 4-5** — Updates → **Security Updates** → Approval = *Unapproved*, Status = *Needed* → Refresh → right-click an update → **Approve** for the test group. Change Approval to *Approved* to confirm. **Synchronize Now** to download the binaries. Then **Status Report** on the client computer to view installed updates.
