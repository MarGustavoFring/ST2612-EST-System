# ST2612 Mock EST — Question Paper (transcribed 2026-08-12)

Source: photographs of the mock paper supplied by Ethan. Section A 40 marks, Section B 60 marks.

---

# SECTION A: MULTIPLE CHOICE QUESTIONS (40 marks)
Answer all (20) questions. Each question carries 2 marks.

**1.** Why is disabling User Account Control (UAC) considered a security risk in an organization?
- (a) It reduces the computer's processing capability.
- (b) It allows software requiring elevated privileges to run with fewer user warnings and approvals.
- (c) It prevents operating system updates from being installed.
- (d) It blocks access to shared network resources.

**2.** Which DNS resource record type is used in a reverse lookup zone to map an IP address to a host name?
- (a) CNAME  (b) NS  (c) PTR  (d) SOA

**3.** Which of the following login IDs can be possibly used for logging on to a **local administrator account of a Domain Controller**? (Select ALL that apply.)
- (a) Administrator@kitty.org
- (b) KITTY\Administrator
- (c) .\Administrator
- (d) None of the above.

**4.** Which of the following features are supported by The Best Practices Analyzer (BPA)? (Select ALL that apply.)
- (a) Scans server roles and features to identify configuration issues.
- (b) Compares current settings against CIS benchmarks.
- (c) Identifies security vulnerabilities and misconfigurations.
- (d) Automatically fixes detected issues and disables misconfigured services.

**5.** Which PowerShell cmdlet is used to create a new Active Directory user account?
- (a) Add-ADUser  (b) New-ADUser  (c) Create-ADUser  (d) Set-ADUser

**6.** A user attempts to log on to a domain workstation that has been powered off for 12 weeks. The logon fails with: *"The trust relationship between this workstation and the primary domain has failed."* As the administrator, what should you do to ensure the user can log on using the user's domain account?
- (a) Login to the computer with a local administrator account and start the check for windows update process.
- (b) Reset the computer account. Remove the computer from the domain and then rejoin the computer to the domain.
- (c) Run the 'gpupdate /force' command at the computer with a local account.
- (d) Run the Active Directory Users and Computers console to disable, and then re-enable the relevant computer account.

**7.** Which of the following mainly relies on network shares to function?
- (a) Cross-site domain user logon  (b) Global Catalog replication  (c) File and Storage Services  (d) Roaming user profiles

**8.** Which of the following methods can be used to determine the Forest Functional Level in an Active Directory environment?
- (a) Use Active Directory Domains and Trusts or the PowerShell cmdlet Get-Forest.
- (b) Use Active Directory Domains and Trusts or the PowerShell cmdlet Get-Forests.
- (c) Use Active Directory Administrative Center or the PowerShell cmdlet Get-ADForests.
- (d) Use ADSI Edit or the PowerShell cmdlet Get-ADForest.

**9.** Which of the following is True regarding the Windows firewall profiles?
- (a) Domain profile is in general the most permissive.
- (b) Public profile is in general the most permissive.
- (c) Domain profile is in general the most restrictive.
- (d) Private profile is in general the most restrictive.

**10.** Which PowerShell cmdlet is used to create a new Active Directory user account?
- (e) Add-ADUser  (f) New-ADUser  (g) Create-ADUser  (h) Set-ADUser

**11.** The Fine-Grained Password Policy (FGPP) feature enables multiple password policies within the same Active Directory domain by associating a Password Settings Object (PSO) directly with which of the following?
- (a) Organization Unit (OU) Container  (b) User account Object  (c) Domain Container  (d) Domain Local Security Group

**12.** Which of the following DHCP options should be configured in the SMW Lab DHCP service? (Select ALL that apply.)
- (a) Option 003  (b) Option 006  (c) Option 015  (d) Option 033

**13.** After completing SMW Practical Exercises 1 to 3, which of the following server roles are expected to be installed and configured on the first domain member server (Server1)? (Select ALL that apply.)
- (a) Windows Server Update Services (WSUS)  (b) File and Storage Services  (c) DNS Server (DNS)  (d) Internet Information Services (IIS)

**14.** Which of the following statements regarding the structure of an active directory is NOT TRUE?
- (a) A site may contain more than one domain controller.
- (b) A site may contain more than one domain.
- (c) A domain may be distributed to multiple forests.
- (d) Objects of an OU may be distributed to multiple sites.

**15.** Which of the following commands can be used to verify that an IPsec policy has been deployed and/or is configured on a **Server Core** domain-joined workstation **locally**? (Select ALL that apply.)
- (a) GPRESULT  (b) NETSH  (c) Get-NetIPsecMainModeSA  (d) RSOP.MSC

**16.** Which of the following attacks may allow an attacker to gain access using the identity of another **local** Windows user account? (Select ALL that apply.)
- (a) LDAP Attacks  (b) Pass-the-Hash (PtH)  (c) Cross-Site Scripting (XSS)  (d) Golden Ticket

**17.** Which of the following attacks involves **offline password cracking**? (Select ALL that apply.)
- (a) Golden Ticket  (b) Pass-the-Hash (PtH)  (c) Pass-the-Ticket  (d) Kerberoasting

**18.** An attacker successfully obtains the password hashes of several domain users, including Domain Administrators and the KRBTGT account. Which attack was most likely used? (Select ALL that apply.)
- (a) Pass-the-Hash  (b) DCSync  (c) Kerberoasting  (d) Silver Ticket

**19.** Which of the following can be used to harden the security of an Internet-facing Remote Desktop Service (RDP)? (Select ALL that apply.)
- (a) NLA  (b) RD Gateway  (c) Windows Defender Firewall  (d) VPN

**20.** Which of the following user authentication protocols are expected to be configured for VPN client connections in SMW Practical 5 (Part 2)? (Select ALL that apply.)
- (a) EAP-MSCHAP v2  (b) PEAP-MSCHAP v2 (Protected EAP)  (c) PEAP-TLS  (d) CHAP (Challenge Handshake Authentication Protocol)

---

# SECTION B: Answer All Questions (60 marks)

## Question 1

**(a) (i)** Write the PowerShell commands required to ensure that members of the **'Officers'** global security group are locked out after three unsuccessful logon attempts. All other domain user accounts should remain subject to the existing domain account lockout policy. **[6 marks]**

**(a) (ii)** After implementing your solution in part (i), what minimum password length would apply to members of the Officers group? Justify your answer. **[2 marks]**

**(b)** An organization has the following password requirements for its domain computers:

- Members of the **Executive Users** domain group must change their **domain account** passwords at least once every **30 days**.
- All other **domain user accounts** must change their passwords at least once every **45 days**.
- All **local user accounts on computers located in the Executive OU** must change their passwords at least once every **50 days**.
- All other **local user accounts on domain-joined computers** must change their passwords at least once every **70 days**.

As an Active Directory administrator, describe the administrative and configuration steps required to implement these requirements. Discuss any assumptions that apply. **[12 marks]**

## Question 2

**(a)** Based on the SMW practical setup using **Windows Server Update Services (WSUS)**, describe the steps required to configure a pilot group of Windows Server 2019 computers to receive approved security updates before general deployment.

> **Note:** Include only the steps required for **pilot group setup** and **client targeting**. Update approval, testing, validation, production deployment, and rollback procedures are outside the scope of this question.

Organize your answer to address the following pilot group configuration requirements:
- Create the pilot computer group.
- Assign the target Windows Server 2019 computers to the pilot group.
- Configure the necessary update settings to ensure that the pilot group receives approved security updates from the WSUS server.

List and describe the steps required to complete the above tasks. **[12 marks]**

**(b)** Based on SMW Practical 4, an IPsec policy is configured and deployed to Server1 and the Windows 10 client. The expected outcome is that any system attempting to ping Server1 must have the corresponding IPsec policy deployed.

Suppose the protected target system is to be changed from Server1 to the Windows 10 client.

Briefly describe and explain the steps required to modify the IPsec deployment and configuration to achieve this objective. **[8 marks]**

## Question 3

**(a)** What VPN protocols are available when the Remote Access role is installed on Windows Server 2019? **[5 marks]**

**(b)** Based on the implementation in SMW Practical 5 (Part 2), which VPN protocols can be successfully used by VPN clients? List all applicable protocols with the associated configuration requirement. **[10 marks]**

**(c)** Briefly explain why any VPN protocol(s) identified in part (a) cannot be used successfully in the SMW practical environment. **[5 marks]**

---

## Transcription notes
- Q2(b) says "SMW Practical 4" but the IPsec ICMP lab (`securedICMPPolicy` / `ServerOneICMP`) is
  **Practical 5 Part 1** in the issued lab documents. Practical 4 Part 1 is WSUS, Part 2 is AD CS.
  The content referenced is unambiguous — answer the IPsec ICMP lab.
- Q5 and Q10 are the **same question** (New-ADUser), with Q10's options lettered (e)–(h).
