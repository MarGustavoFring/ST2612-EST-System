# EST Paper — 2026-08-18 (Section A as supplied by Ethan)

Source: text pasted by Ethan. Section A only (20 MCQs). Section B not yet supplied.

---

**1.** Which built-in utility is used to prepare the Windows operating system for imaging or generalizing?
- (a) BCDEdit  (b) Sysprep  (c) Sigverif  (d) Regedit

**2.** If a Best Practice Analyzer (BPA) result is deemed acceptable for your environment, how do you remove the red flag in Server Manager?
- (a) Right-click the result and select "Delete Result".
- (b) Right-click the result and select "Exclude Result".
- (c) Right-click the result and select "Remove Result".
- (d) Right-click the result and select "Disable Result".

**3.** Which settings in a Group Policy Object (GPO) allow an administrator to configure password and account lockout policies?
- (a) Administrative Settings  (b) Security Settings  (c) Software Settings  (d) Client Settings

**4.** How can an administrator verify the current domain functional level?
- (a) Run Get-ADForest in Command prompt.  (b) Run Get-ADDomain in PowerShell.
- (c) View the Registry key HKLM\Software\Microsoft\Windows.  (d) Run Get-ADDetails in PowerShell.

**5.** An administrator needs to configure restricted access times for a domain user. Which tab within the User object's properties in ADUC should they use to find the "Logon Hours" setting?
- (a) General  (b) Profile  (c) Account  (d) Member Of

**6.** What is the purpose of User Account Control (UAC)?
- (a) To disable user accounts that is no longer valid.
- (b) To allow users to make changes without any restrictions.
- (c) To prompt user approval for changes that require administrative rights.
- (d) To provide decentralized authentication that has administrative permission.

**7.** Which DNS record type is used to identify the FQDN of a domain controller that provides Active Directory services like LDAP?
- (a) A record  (b) PTR record  (c) SRV record  (d) CNAME record

**8.** Which DHCP option number provides the IP address of a default gateway router to clients?
- (a) 003  (b) 006  (c) 015  (d) 066

**9.** Which of the following can be used as a valid IPv4 address to define the default gateway setting for a Domain Controller Server?
- (a) 0.0.0.0  (b) 127.0.0.1  (c) 192.168.80.0  (d) 192.168.80.2

**10.** What is the default shared permission for the "Everyone" group on a newly created advanced share?
- (a) Full Control  (b) Change  (c) Read  (d) Deny All

**11.** Which Microsoft technology is used to protect against Pass-the-Hash and Pass-the-Ticket attacks?
- (a) Credential Guard  (b) BitLocker  (c) AppLocker Guard  (d) Windows Defender Firewall

**12.** What is the name of the attack where an attacker forges a Kerberos TGT to gain unauthorized access to any service within a domain?
- (a) Man in the Middle Attack  (b) Pass the Hash Attack  (c) Golden Ticket Attack  (d) Replay Attack

**13.** Which Windows Registry root key contains information on every hardware component in the server, including drivers and setup configurations?
- (a) HKEY_USERS  (b) HKEY_CURRENT_USER  (c) HKEY_CLASSES_ROOT  (d) HKEY_LOCAL_MACHINE

**14.** Which classification refers to a broadly released fix for a product-specific security-related vulnerability?
- (a) Application Update  (b) Security Update  (c) Definition Update  (d) Service Pack

**15.** What is the process called where a user or computer requests a certificate from a Certificate Authority (CA)?
- (a) Revocation  (b) Enrollment  (c) Registration  (d) Promotion

**16.** Which service is used to provide lookups for certificate revocation information in a PKI?
- (a) NDES  (b) OCSP  (c) CRL (Certification Release Log)  (d) WINS

**17.** Which authentication method is considered the most secure for IPsec because it proves identity via a private key?
- (a) Preshared key  (b) NTLMv2  (c) Digital Certificate  (d) Kerberos

**18.** Which of the following commands is to view the current IPsec policy settings set by Domain group policy objects?
- (a) netsh ipsec dynamic show all  (b) netsh ipsec static show all
- (c) netsh dynamic ipsec show all  (d) netsh static ipsec show all

**19.** Which port must be opened on a firewall to allow IKEv2 VPN traffic?
- (a) TCP 1723  (b) UDP 500  (c) UDP 1701  (d) TCP 443

**20.** Which VPN protocol uses HTTPS port 443 to tunnel data, making it highly compatible with firewalls?
- (a) PPTP  (b) L2TP  (c) SSTP  (d) IKEv2
