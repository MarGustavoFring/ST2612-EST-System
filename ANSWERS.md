# ANSWERS — copy this verbatim

> **This file is the single source of truth for what to write.** It is rewritten as answers are
> produced and corrected. Everything here is answer text — nothing in this file is commentary.
> Reasoning, marking and confidence live in `exam/<paper>/answers.md` PART 2.
>
> **Order matches the writing order: Section B first (long answers), MCQs last.**

**Paper:** Mock EST — 2026-08-12 · **Last updated:** 2026-08-12 · **Status:** audited AND externally marked — Q1 20/20, Q2 20/20, Q3 20/20 (18/20 under the alternative marking scheme; amendments applied). Section A: all 20 independently confirmed.

---
# SECTION B

## Q1(a)(i) [6 marks]

```powershell
# 1. Read the existing domain policy so the PSO can mirror it
Get-ADDefaultDomainPasswordPolicy

# 2. Create a Password Settings Object with the 3-attempt lockout
New-ADFineGrainedPasswordPolicy -Name "OfficersPSO" -Precedence 10 `
  -LockoutThreshold 3 `
  -LockoutDuration "00:30:00" -LockoutObservationWindow "00:30:00" `
  -MinPasswordLength 7 -ComplexityEnabled $true -PasswordHistoryCount 24 `
  -MinPasswordAge "1.00:00:00" -MaxPasswordAge "42.00:00:00" `
  -ReversibleEncryptionEnabled $false

# 3. Apply it to the Officers global security group
Add-ADFineGrainedPasswordPolicySubject -Identity "OfficersPSO" -Subjects "Officers"

# 4. Verify
Get-ADFineGrainedPasswordPolicy -Identity "OfficersPSO"
Get-ADUserResultantPasswordPolicy -Identity <an Officers member>
```

A Fine-Grained Password Policy (PSO) is used because the Default Domain Policy allows only one account
lockout policy per domain (requires domain functional level Windows Server 2008 or higher). The PSO
applies only to its subjects, so all other domain user accounts
continue to fall back to the existing Default Domain Policy, which is not modified. All values other
than the lockout threshold are set to match the output of `Get-ADDefaultDomainPasswordPolicy`.

## Q1(a)(ii) [2 marks]

7 characters — the minimum password length defined in the PSO.

A PSO supplies the complete password and account-lockout policy for the users it applies to. Those
settings are not merged with the Default Domain Policy, so members of the Officers group do not inherit
the domain's minimum password length; they receive whatever the PSO defines. Had `-MinPasswordLength`
been omitted, the PSO would still not inherit the domain value — it would take the cmdlet's own default
instead.

## Q1(b) [12 marks]

Account Policies set in a GPO linked at the domain define the policy for domain accounts. The same
settings in a GPO linked to an OU containing computer objects do not affect domain accounts; they
configure the local SAM database of those computers. Exceptions for domain accounts can only be made
with a PSO (Fine-Grained Password Policy), never with a GPO.

| # | Requirement | Mechanism | Where |
|---|---|---|---|
| 1 | Executive Users -> 30 days | PSO / FGPP | Password Settings Container, applied to `Executive Users` global security group |
| 2 | All other domain users -> 45 days | Default Domain Policy | GPO linked at the domain |
| 3 | Local accounts, Executive OU computers -> 50 days | GPO `ExecLocalPwdPolicy` | Linked to the Executive OU |
| 4 | All other local accounts -> 70 days | GPO `StdLocalPwdPolicy` | Linked to the OU(s) holding all other computer objects |

All four settings are **Maximum password age**, at `Computer Configuration -> Policies -> Windows
Settings -> Security Settings -> Account Policies -> Password Policy`.

1. **Req 2 — domain baseline.** Default Domain Policy -> Maximum password age = **45**. This is the
   single domain account policy and governs all domain accounts.
2. **Req 1 — executives.** (DFL must be 2008+.) **ADAC -> Tree View -> domain -> System -> Password
   Settings Container -> Tasks -> New -> Password Settings**: `ExecUsersPSO`, Precedence 10, Maximum
   password age = **30**, every other attribute copied from `Get-ADDefaultDomainPasswordPolicy`
   (a PSO supplies the whole password/lockout policy — it does **not** merge). *Directly Applies To*
   -> `Executive Users`.
   `New-ADFineGrainedPasswordPolicy -Name ExecUsersPSO -Precedence 10 -MaxPasswordAge "30.00:00:00"` ;
   `Add-ADFineGrainedPasswordPolicySubject -Identity ExecUsersPSO -Subjects "Executive Users"`
3. **Put computer objects in OUs** — Executive OU for the executives' machines, e.g. `Corp Computers`
   for the rest. Move them out of `CN=Computers`: **a GPO cannot be linked to a container**. `redircmp`
   redirects new joins.
4. **Req 3.** GPO `ExecLocalPwdPolicy` linked to the **Executive OU**, Maximum password age = **50**.
5. **Req 4.** GPO `StdLocalPwdPolicy` linked to the other computer OU(s), Maximum password age = **70**.
   **Not at the domain root** — a domain-linked Account Policy redefines the *domain* policy and would
   break req 2.
6. **Why 50 and 70 win locally:** the domain's 45 is also inherited as each member computer's local SAM
   policy, but the OU-linked GPO is processed **later under LSDOU**, so it overrides it. Domain accounts
   are unaffected.
7. **Verify.** `gpupdate /force`; `Get-ADDefaultDomainPasswordPolicy` (45);
   `Get-ADUserResultantPasswordPolicy -Identity <exec>` (30); `net accounts` on a client (50 or 70).

A PSO governs domain accounts only — it cannot set any policy for local SAM accounts, which is why
requirements 3 and 4 must be GPOs.

Assumptions:
- `Executive Users` is a **global security group** — a PSO accepts no other group scope. If it is
  domain local or universal, create a shadow global group.
- **Domain controllers are out of scope** for reqs 3 and 4 — promotion removes the local SAM.
- Any computer left in `CN=Computers` gets 45 days for its local accounts, not 70.

## Q2(a) [12 marks]

The pilot group is a **WSUS computer group** used as the first deployment ring.

### Create the pilot computer group
1. On the WSUS server (Server2) open the **WSUS console** (Server Manager -> the Windows Server Update
   Services node; or Tools -> Windows Server Update Services).
2. Expand the server -> **Computers** -> right-click **All Computers** -> **Add Computer Group** ->
   Name `PilotGroup` (the practical used `WinTestGroup`) -> **Add**.
3. Set the targeting mode at **Options -> Computers**: *"Use the Update Services console"* (server-side,
   the practical's method) **or** *"Use Group Policy or registry settings on computers"* (client-side).
   Client-side targeting does nothing unless this is selected.

### Assign the Windows Server 2019 computers to the pilot group
**Method A — server-side targeting (as in the practical):**
4. **Computers -> Unassigned Computers**, Status = **Any**, **Refresh**. If nothing is listed,
   right-click **Computers -> Search** to force the AD lookup.
5. Select the Server 2019 machines -> right-click -> **Change Membership** -> tick `PilotGroup` -> OK.

> Dependency: a computer only appears here **after** the intranet-update-service GPO below has applied
> and the client has checked in — up to ~20 minutes, or force it with `usoclient.exe startscan`.

**Method B — client-side targeting by GPO:** in the GPO below set **Enable client-side targeting** =
Enabled, *Target group name for this computer* = `PilotGroup` (must match the WSUS group name exactly —
WSUS will not create the group itself).
Use **either** method, not both — under Method A this setting must be omitted. If the OU holds more
than the pilot machines, narrow with **Security Filtering** or a WMI filter
(`... WHERE Version LIKE "10.0.17763%" AND ProductType = 3`).

### Configure the update settings
6. Confirm on the WSUS server (already set by the Configuration Wizard): **Options -> Products and
   Classifications** -> Products = **Windows Server 2019**, Classifications = the default set, which
   includes **Security Updates** and **Critical Updates**.
7. Create GPO `WSUS_Pilot_Policy`, link it to the OU holding the Server 2019 computer objects
   (`MemberServerOU`), and set under `Computer Configuration -> Policies -> Administrative Templates ->
   Windows Components -> Windows Update`:

| Setting | Value |
|---|---|
| **Specify intranet Microsoft update service location** | Enabled; detect updates **and** statistics server = `http://Server2:8530` |
| **Configure Automatic Updates** | Enabled; **option 4 - Auto download and schedule the install**; tick *Install during automatic maintenance* |
| *Enable client-side targeting* | **Only under Method B** — Enabled, target group `PilotGroup` |
| Automatic Updates detection frequency | Optional; default check-in **22 hours** |

WSUS ports: **8530 HTTP / 8531 HTTPS**.

8. On a pilot server run `gpupdate /force`, verify with `gpresult /R /V` (elevated), then force a
   check-in with `usoclient.exe startscan`.
9. In the WSUS console, **Computers -> PilotGroup**, Status = **Any**, **Refresh** — the Server 2019
   machines now appear in the pilot group.

## Q2(b) [8 marks]

**The deployment does not change.** Server1 and the Windows 10 client both already have
`ServerOneICMP` assigned and both must keep it — Win10 as the new protected target, Server1 as the peer
allowed to ping it. Only the policy's **IP filter list** changes.

**Edit the filter.** `ServerOneICMP` Properties -> **IP Security Rules** tab -> select the rule -> **Edit** -> **IP
Filter List** -> `ServerOneICMP Traffic` -> **Edit** -> select the filter -> **Edit** -> **Addresses**.
Change **Source address** from Server1's IP to **the Windows 10 client's IP**. Leave Destination =
**Any IP Address**, **Mirrored** ticked, protocol **ICMP**. Rename both to `Win10ICMP` /
`Win10ICMP Traffic`.

**Mirrored must stay ticked** — it creates the reverse filter, so traffic *from* Win10 and traffic *to*
Win10 both match. That is what subjects every system pinging Win10 to the policy.

**Nothing else changes.** Filter action `ICMP security` (Negotiate security, do not allow unsecured,
AH + ESP) and authentication **pre-shared key `abc123def`** stay as they are — only *which* traffic is
matched has changed, not how it is protected.

**Apply and verify.** `gpupdate /force` on both machines, then from an elevated prompt:
```
netsh ipsec static show gpoassignedpolicy
```

| Ping | Outcome |
|---|---|
| Server1 <-> Win10 | Succeeds, **IPsec-protected** — both hold the policy |
| DC -> Win10 | **Fails** — Win10 requires IPsec, the DC has no policy |
| Win10 -> DC | **Fails** — the mirrored filter matches Win10 to *any* destination. **This proves the protected target has moved** |
| DC <-> Server1 | Succeeds **unprotected** — no filter matches, and unmatched traffic is not blocked |

ICMP must stay permitted by the firewall (**File and Printer Sharing (Echo Request – ICMPv4-In)**) on
the Windows 10 client, or the ping fails for a non-IPsec reason.

## Q3(a) [5 marks]

Four VPN tunnelling protocols are available: PPTP, L2TP/IPsec, SSTP and IKEv2.

| Protocol | Ports / transport | Characteristics |
|---|---|---|
| PPTP - Point-to-Point Tunneling Protocol | TCP 1723 + GRE (IP protocol 47) | Offers PPP-based authentication techniques. Encrypts data using Microsoft Point-to-Point Encryption (MPPE). Oldest and weakest. |
| L2TP/IPsec - Layer Two Tunneling Protocol | UDP 1701; IKE UDP 500; NAT-T UDP 4500 | Works similarly to PPTP but uses Layer Two Forwarding, enabling forwarding based on MAC addressing. Uses IPsec for additional authentication and data encryption. |
| SSTP - Secure Socket Tunneling Protocol | TCP 443 | Employs PPP authentication techniques. Encapsulates the data packet in HTTP and uses an SSL/TLS channel. Viewed as more secure than PPTP or L2TP and passes through firewalls easily. Proprietary. |
| IKEv2 - Internet Key Exchange version 2 | UDP 500 and 4500 | Employs IPsec in tunnel mode. Encapsulates datagrams using ESP or AH headers. Encryption: AES-256, AES-192, AES-128 and 3DES (3DES not recommended). Supports MOBIKE, making it resilient to changing network connectivity. Believed to be the fastest and extremely secure. Proprietary, like SSTP. |

## Q3(b) [10 marks]

IKEv2, PPTP and — subject to one condition — SSTP can be used successfully. L2TP/IPsec cannot be used
at all; see part (c).

Common to every protocol: the NPS network policy "Connections to Microsoft Routing and Remote Access
server" must be enabled with **Grant access**, *Ignore user account dial-in properties*, server type
**Remote Access Server (VPN-Dial up)**, Conditions = **User Groups: Domain Users**, and Constraints ->
Authentication Methods = EAP type **Microsoft: Secured password (EAP-MSCHAP v2)** plus **MS-CHAP v2**
and **MS-CHAP**. Both default policies ship disabled.

**IKEv2** — used and proven in the practical.
- Server: computer certificate from the duplicated **VPN template** — **Server Authentication**
  application policy, **Digital signature** key usage, **CN and SAN (DNS) = the VPN server's FQDN**.
- Client: trusts the issuing CA. Domain-joined clients get the root CA certificate automatically via
  AD; a non-domain client must import it into **Trusted Root Certification Authorities**.
- Client: **hosts file entry**, so the name dialled matches the certificate's CN (no DNS on that subnet).
- Client: Security tab -> **Type of VPN = IKEv2**, EAP -> **Microsoft: Secured password (EAP-MSCHAP v2)**;
  Data encryption = **Optional encryption**.
- Network: **UDP 500 and 4500**.

**PPTP** — works, and needs the least.
- **No certificate required.**
- NPS must permit **MS-CHAP v2** (it does).
- **TCP 1723 + GRE (IP protocol 47)** end to end — satisfied here: client and the server's external NIC
  share one flat host-only segment with no NAT to strip GRE.
- Client: **Type of VPN = PPTP**. Encryption by **MPPE**, which requires MS-CHAP v2 or EAP.

**SSTP** — server side satisfied, client side blocked.
- The **same server certificate** satisfies it (Server Authentication EKU, subject = the dialled name),
  held in **Local Computer\Personal**; RRAS binds it to the SSTP SSL listener on **TCP 443** automatically.
- Client trusts the issuing root CA. User authentication by **MS-CHAP v2 or EAP-MSCHAP v2**.
- **But it will not complete as the practical is built:** the SSTP client performs a **mandatory
  revocation check** on the server certificate, and the **CRL Distribution Point** in an Enterprise-CA
  certificate points at LDAP/HTTP locations on the domain subnet, which the isolated client cannot reach
  — the same isolation that forced the hosts file entry. It works only if the CDP is reachable, or
  revocation checking is disabled on the client.

## Q3(c) [5 marks]

**L2TP/IPsec cannot be used.** L2TP relies on IPsec to authenticate the two *computers* before the
tunnel is built, and IPsec peer authentication needs either a **machine certificate on both ends** or a
**pre-shared key**. The practical provides neither:

- Enrolment on the VPN template is granted only to **Domain Computers**, and the practical's client is
  **not domain-joined** (it has no DNS and no path to the CA — hence the hosts-file entry) — the lab
  installs the *server's* certificate into the client's **Trusted Root**
  store, which its own notes describe as the option for non-domain clients. The client can therefore
  *validate the server*, but has nothing in **Local Computer\Personal** to offer as its own identity,
  and no route to the CA to enrol one.
- **No pre-shared key** was configured; the practical never opens the RRAS server's Security tab, where
  a custom IPsec policy for L2TP would be set.

IKE **Main Mode** therefore finds no common authentication method, the Security Association never forms,
and L2TP fails **before user authentication is ever attempted**.

**SSTP fails for a second, independent reason** — its mandatory revocation check on the server
certificate cannot complete, because the CRL Distribution Point lies on the domain subnet that the
isolated client cannot reach. If the CDP is reachable, or revocation checking is disabled on the
client, SSTP also works.

---
# SECTION A — MCQ

| Q | Ans | Q | Ans |
|---|---|---|---|
| 1 | **b** | 11 | **b** |
| 2 | **c** | 12 | **a, b, c** |
| 3 | **d** | 13 | **b, d** |
| 4 | **a, c** | 14 | **c** |
| 5 | **b** | 15 | **a, b, c** |
| 6 | **b** | 16 | **b** |
| 7 | **d** | 17 | **d** |
| 8 | **d** | 18 | **b** |
| 9 | **a** | 19 | **a, b, c, d** |
| 10 | **f** (New-ADUser) | 20 | **a** |
