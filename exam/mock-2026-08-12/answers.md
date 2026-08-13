# ST2612 Mock EST — Answers (2026-08-12)

Paper: [paper.md](paper.md). **Part 1 = what to write.** Part 2 = marking, confidence and flaws.

---
---
# PART 1 — WHAT TO WRITE

# SECTION A

| Q | Ans | Q | Ans |
|---|---|---|---|
| 1 | b | 11 | b |
| 2 | c | 12 | a, b, c |
| 3 | d | 13 | b, d |
| 4 | a, c | 14 | c |
| 5 | b | 15 | a, b, c |
| 6 | b | 16 | b |
| 7 | d | 17 | d |
| 8 | d | 18 | b |
| 9 | a | 19 | a, b, c, d |
| 10 | f (New-ADUser) | 20 | a |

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
lockout policy per domain. The PSO applies only to its subjects, so all other domain user accounts
continue to fall back to the existing Default Domain Policy, which is not modified. All values other
than the lockout threshold are set to match the output of `Get-ADDefaultDomainPasswordPolicy`.

## Q1(a)(ii) [2 marks]

7 characters — the minimum password length defined in the PSO.

A PSO supplies the complete password and account-lockout policy for the users it applies to. Those
settings are not merged with the Default Domain Policy, so members of the Officers group
do not inherit the domain's minimum password length; they receive whatever the PSO defines. Had
`-MinPasswordLength` been omitted, the PSO would still not inherit the domain value — it would take the
cmdlet's own default instead.

## Q1(b) [12 marks]

Account Policies set in a GPO linked at the domain define the policy for domain accounts. The same
settings in a GPO linked to an OU containing computer objects do not affect domain accounts; they
configure the local SAM database of those computers. Exceptions for domain accounts can only be made
with a PSO (Fine-Grained Password Policy), never with a GPO.

| # | Requirement | Mechanism | Where |
|---|---|---|---|
| 1 | Executive Users -> 30 days | PSO / FGPP | Password Settings Container, applied to the `Executive Users` global security group |
| 2 | All other domain users -> 45 days | Default Domain Policy | GPO linked at the domain |
| 3 | Local accounts, Executive OU computers -> 50 days | GPO `ExecLocalPwdPolicy` | Linked to the Executive OU |
| 4 | All other local accounts -> 70 days | GPO `StdLocalPwdPolicy` | Linked to the OU(s) holding all other computer objects |

All four password-age settings are **Maximum password age**, at:
`Computer Configuration -> Policies -> Windows Settings -> Security Settings -> Account Policies ->
Password Policy`.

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
Enabled, *Target group name for this computer* = `PilotGroup` (must match the WSUS group name exactly).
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

**Edit the filter.** `ServerOneICMP` Properties -> **Rules** -> select the rule -> **Edit** -> **IP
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
netsh ipsec static show filterlist name="Win10ICMP Traffic" level=verbose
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
| SSTP - Secure Socket Tunneling Protocol | TCP 443 | Employs PPP authentication techniques. Encapsulates the data packet in HTTP and uses an SSL/TLS channel. Viewed as more secure than PPTP or L2TP and passes through firewalls easily. |
| IKEv2 - Internet Key Exchange version 2 | UDP 500 and 4500 | Employs IPsec in tunnel mode. Encapsulates datagrams using ESP or AH headers. Encryption: AES-256, AES-192, AES-128 and 3DES (3DES not recommended). Supports MOBIKE, making it resilient to changing network connectivity. Believed to be the fastest and extremely secure. Proprietary, like SSTP. |

## Q3(b) [10 marks]

IKEv2 and PPTP can be used successfully. SSTP is supported by the server's configuration but is blocked
by one environmental limitation, given below. L2TP/IPsec cannot be used at all — see part (c).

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
- Client: Security tab -> **Type of VPN = IKEv2**, EAP -> **Microsoft: Secured password (EAP-MSCHAP v2)**.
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
  **not domain-joined** — the lab installs the *server's* certificate into the client's **Trusted Root**
  store, which its own notes describe as the option for non-domain clients. The client can therefore
  *validate the server*, but has nothing in **Local Computer\Personal** to offer as its own identity,
  and no route to the CA to enrol one.
- **No pre-shared key** was configured; the practical never opens the RRAS server's Security tab, where
  a custom IPsec policy for L2TP would be set.

IKE **Main Mode** therefore finds no common authentication method, the Security Association never forms,
and L2TP fails **before user authentication is ever attempted**.

**SSTP fails for a second, independent reason** — its mandatory revocation check on the server
certificate cannot complete, because the CRL Distribution Point lies on the domain subnet that the
isolated client cannot reach.

---
---
# PART 2 — MARKING, CONFIDENCE AND FLAWS
*(Written as an independent check. Not for the answer script.)*

## Section A — confidence per question

| Q | Ans | Confidence | Note |
|---|---|---|---|
| 1 | b | High | |
| 2 | c | High | |
| 3 | d | High | **Primary source — Practical 1 Lab 1-6, verbatim:** *"Login to Windows 10 with the local administrator account by using `.\locadmin`… A local user account exists only for that system locally. **You cannot log in with this account on to your Windows Server 2022.**"* And Lab 1-3: *"locadmin is now promoted to a Domain User account."* DC promotion destroys the local SAM; (a) UPN and (b) NetBIOS are domain forms, and on a DC `.\Administrator` also resolves to the domain. Only DSRM is a true local admin, and only in Directory Services Restore Mode. |
| 4 | a, c | **Medium** | Weakest MCQ on the paper. (a) and (d) are certain (in/out). (b) is out — BPA uses Microsoft best practices, not CIS. (c) hinges on whether BPA "identifies security vulnerabilities": BPA's real categories are Configuration / Pre-deployment / Post-deployment / Performance / BPA Prerequisites — **there is no Security category**. But the lecturer's own Tutorial 1 answer says BPA "shows issues for compliance, performance, **security**, stability". Following the lecturer -> include (c). Fallback if challenged: (a) alone. |
| 5 | b | High | |
| 6 | b | High | Machine password rotates every 30 days; 12 weeks offline breaks the secure channel. Real-world fix is `Test-ComputerSecureChannel -Repair`, but of the options (b) is right. (d) disable/re-enable does not fix it. |
| 7 | d | High | Roaming profiles live on a UNC share and copy at logon/logoff. File and Storage Services *provides* shares rather than depending on them. |
| 8 | d | High | `Get-ADForest` is the only cmdlet in the list that exists. (a) names the right console but a fictional cmdlet, so the whole option fails. |
| 9 | a | High | |
| 10 | f | High | Duplicate of Q5, options relettered. |
| 11 | b | High | A PSO applies to a global security group or a user object. Of the options only the user object qualifies. |
| 12 | a, b, c | High | Practical 1 used 003 Router, 006 DNS Servers, 015 DNS Domain Name. 033 is static route. |
| 13 | b, d | **Medium** | IIS is certain — P3-1: *"On Server1… install the IIS (Web Server)."* File and Storage Services is a judgement call: **no exercise ever installs it** (it is default-present), and Lab 2-4 shares the folder through Explorer's *Sharing tab → Advanced Sharing*, not the FSS console. Kept because "installed and configured" is satisfied by default-installed + a share configured on Server1. **Fallback if challenged: (d) alone.** Note "Select ALL" does not imply ≥2 here — Q16/17/18 are single-answer. WSUS is Server2 in Practical 4 (outside 1-3); DNS is on the DC. |
| 14 | c | High | A domain belongs to exactly one forest. |
| 15 | a, b, c | High | **(b) and (c) verified present on Server Core** — `netsh ipsec` is provided by the base networking helper `nshipsec.dll` (registered under `HKLM\SOFTWARE\Microsoft\NetSh`, present even on Windows Home; `netsh ipsec static show gpoassignedpolicy` runs), and `Get-NetIPsecMainModeSA` lives in the **NetSecurity** module, standard on Core. **(d) excluded** — Server Core has no MMC in the base image, so RSOP.MSC cannot run. (a) covers the "deployed" half via the applied-GPO list. |
| 16 | b | High | **Settled by the lecturer's own words** — `kb/14:191`: *"**SAM database is using NTLM, and AD database is using Kerberos** (with NTLM as a fallback) for user authentication."* Golden Ticket forges a **Kerberos** TGT, so it can never reach a local SAM account; Pass-the-Hash abuses **NTLM** hashes, which *is* the local SAM path. (b) alone. |
| 17 | d | High | Kerberoasting is the only one that yields material to crack offline. PtH/PtT reuse the credential; Golden Ticket forges with the krbtgt hash. |
| 18 | b | High | Obtaining the KRBTGT hash means replicating the directory = DCSync. Note DCSync is not taught in the lecture slides — a gap the paper exposed. |
| 19 | a, b, c, d | High | |
| 20 | a | High | **Verified from the practical's own screenshots**, not memory — `smw_pract5_part2.docx` image44 (NPS Constraints) shows exactly one EAP type, "Microsoft: Secured password (EAP-MSCHAP v2)", with CHAP explicitly unticked; image56 (client Security tab) selects the same. PEAP never added. |

## Section B — flaws found on review

**Q1(a)(i) — fixed.** The first draft hardcoded lockout duration/history/age values without tying them
to the domain. Corrected: the answer now states explicitly that all values other than the threshold are
set to match `Get-ADDefaultDomainPasswordPolicy`. Without that sentence the script silently changes
five other settings for Officers, which the question did not ask for.

**Q1(a)(ii) — fixed.** The first draft asserted the cmdlet's default minimum length is 7 as a hard fact.
That is stated from general knowledge and was not verified against a live PSO, so the claim has been
softened to "would take the cmdlet's own default" without a number. The answer itself does not depend on
it, because (i) sets the value explicitly. **The number written in (i) must match the number in (ii).**

**Q1(b) — one over-claimed assumption removed.** The first draft listed "the Executive OU contains
computer objects" as an assumption. The question already states "computers located in the Executive OU",
so it is given, not assumed. Presenting a given as an assumption looks like padding.

**Q1(b) — the load-bearing claim, double-checked and confirmed.** Two facts carry most of the marks:
(1) an Account Policy in a GPO linked to an OU of computers configures those computers' *local SAM*, not
domain accounts; (2) linking the 70-day policy at the domain root would redefine the *domain* account
policy and break the 45-day requirement. Both are correct Microsoft behaviour.

**Q2(a) — scope check.** Step 10 (Products and Classifications + Synchronize) sits close to the excluded
"update approval" territory. It is retained because the question's third bullet asks for the settings
that ensure the pilot group *receives approved security updates* — if Security Updates are not
synchronised there is nothing to receive. Flagged in case a marker reads scope narrowly.

**Q2(b) — one step is best practice, not strictly required.** Un-assigning before editing is not
mandatory; the filter list can be edited while assigned. It is kept because it demonstrates the
one-policy-per-computer rule, but it should not be presented as compulsory.

**Q2(b) — logic re-verified.** After the change, Server1 keeps the policy assigned so it can talk to
Win10. A DC->Server1 ping has source DC, destination Server1, and matches no filter in the edited list
(whose source is Win10, mirrored), so it passes unprotected. A DC->Win10 ping matches via the mirror,
Win10 requires IPsec, the DC has no policy, so it fails. Both stated outcomes are correct.

**Q3(b)/(c) — the one genuinely uncertain answer on the paper.** ⚠

The lab only ever configures and tests IKEv2, so there are two defensible readings:
- **Reading taken (recommended): 3 work / 1 fails.** IKEv2, SSTP and PPTP can all work with the
  infrastructure the practical builds; L2TP/IPsec cannot, because it needs mutual machine certificates
  or a pre-shared key and the practical provides neither. This fits the mark split — 10 marks for (b)
  with a configuration requirement each, 5 marks for (c) explaining one protocol.
- **Alternative reading: IKEv2 only.** If the lecturer means "what did the implementation actually
  enable", the answer is IKEv2 alone. This is weaker: 10 marks for one protocol, and (c) would then
  need three separate failure explanations in 5 marks, one of which (PPTP) has no real failure cause in
  a flat host-only segment with no NAT.

**Confidence: medium.** The recommended reading is the better fit for the mark allocation, and it
answers the question actually asked ("*can* be successfully used", not "*was* used").

**Q3(b)/(c) — contradiction resolved.** The first draft listed SSTP as working in (b) and then added a
caveat in (c) saying SSTP would fail its revocation check. That was self-contradictory. Resolved by
moving CRL reachability into (b) as SSTP's stated *configuration requirement* — which is exactly what
"with the associated configuration requirement" asks for — and leaving (c) to L2TP/IPsec alone.

## Errors that would have been made without checking the source
- **MCQ 20** was not answerable from the knowledge base at all. It was settled only by extracting
  `image44.png` and `image56.png` from `smw_pract5_part2.docx`. A guess of "a and b" (EAP-MSCHAPv2 plus
  PEAP) was the natural assumption and would have been **wrong** — PEAP is not configured.
- **Q3(b)/(c)** depended on the same screenshots to establish which authentication methods NPS accepts.
