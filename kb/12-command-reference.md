# 12 — Command Reference (CLI / PowerShell cheat sheet)
The fast-lookup command table for the EST. Grouped by task.

> **Golden rule:** run PowerShell **as Administrator**. `gpresult /v` computer scope, `netsh ipsec`, SACL reads and some registry keys return nothing or partial data without elevation.
> **`Get-AD*` needs the ActiveDirectory module** — present on DCs, on members/clients only with RSAT. Always-available fallbacks are noted below.
> For "which command answers this exam question", see `../exam/enumeration-playbook.md` → *Question-type → command map*.

## Identify the machine (run these first)
| Question | Command |
|---|---|
| Computer name | `hostname` · `$env:COMPUTERNAME` |
| FQDN | `[System.Net.Dns]::GetHostByName($env:COMPUTERNAME).HostName` |
| OS name / version / build | `Get-ComputerInfo \| Select OsName,OsVersion,OsBuildNumber` · `systeminfo` |
| Edition (Standard/Datacenter) | `Get-ComputerInfo \| Select WindowsProductName` |
| **Server Core vs Desktop Experience** | `Get-ComputerInfo \| Select WindowsInstallationType` → `Server Core` / `Server` (=Desktop Experience) / `Client` |
| Install date / last boot | `systeminfo \| findstr /C:"Original Install Date" /C:"System Boot Time"` |
| Domain or workgroup | `(Get-CimInstance Win32_ComputerSystem).Domain` and `.PartOfDomain` |
| **Is this a DC?** | `(Get-CimInstance Win32_ComputerSystem).DomainRole` |
| Time zone / time sync | `Get-TimeZone` · `w32tm /query /status` |

**`DomainRole` values (memorise):** `0` Standalone Workstation · `1` Member Workstation · `2` Standalone Server · `3` **Member Server** · `4` **Backup Domain Controller** · `5` **Primary Domain Controller**

**Role → feature name → service map** (for "what roles are installed?"):
| Role | Feature name | Service |
|---|---|---|
| AD DS (Domain Controller) | `AD-Domain-Services` | `NTDS` |
| DNS Server | `DNS` | `DNS` |
| DHCP Server | `DHCP` | `DHCPServer` |
| Web Server (IIS) | `Web-Server` | `W3SVC` |
| AD CS (Certificate Services) | `AD-Certificate` | `CertSvc` |
| WSUS | `UpdateServices` | `WSusService` |
| Remote Access / VPN | `RemoteAccess` | `RemoteAccess`, `RasMan` |
| Network Policy Server | `NPAS` | `IAS` |
| Remote Desktop Services | `RDS-RD-Server` | `TermService` |
| File Server | `FS-FileServer` | `LanmanServer` |

```powershell
Get-WindowsFeature | Where Installed | Select Name,DisplayName     # Server only
Get-WindowsOptionalFeature -Online | Where State -eq 'Enabled'     # Client OS
```

## Networking / IP configuration
| Task | Command |
|---|---|
| Show all IP config | `ipconfig /all` |
| Flush DNS resolver cache | `ipconfig /flushdns` |
| Release / renew DHCP lease | `ipconfig /release` · `ipconfig /renew` |
| Display DNS resolver cache | `ipconfig /displaydns` |
| Registered DNS names | `ipconfig /registerdns` |
| Show IP (PowerShell) | `Get-NetIPConfiguration` · `Get-NetIPAddress` |
| Set static IP (PowerShell) | `New-NetIPAddress -InterfaceAlias "Ethernet0" -IPAddress 192.168.137.10 -PrefixLength 24 -DefaultGateway 192.168.137.2` |
| Set DNS servers | `Set-DnsClientServerAddress -InterfaceAlias "Ethernet0" -ServerAddresses 192.168.137.10,8.8.8.8` |
| Test port / connectivity | `Test-NetConnection <host> -Port 445` |
| Routing table | `route print` · `Get-NetRoute` |
| ARP cache | `arp -a` |
| Active connections / listening ports | `netstat -ano` · `Get-NetTCPConnection` |
| Ping | `ping <host>` (needs *File and Printer Sharing (Echo Request - ICMPv4-In)* allowed) |
| Trace route | `tracert <host>` |
| Show adapters | `Get-NetAdapter` · `netsh interface show interface` |
| **Static vs DHCP?** | `Get-NetIPAddress \| Select InterfaceAlias,IPAddress,PrefixOrigin` — `Manual` = static, `Dhcp` = dynamic. Or `Get-NetIPInterface \| Select InterfaceAlias,Dhcp` |
| Default gateway only | `Get-NetRoute -AddressFamily IPv4 \| Where DestinationPrefix -eq '0.0.0.0/0'` |

## DNS
| Task | Command |
|---|---|
| Install DNS role | `Install-WindowsFeature DNS -IncludeManagementTools` |
| Interactive lookup | `nslookup` → then hostname / IP (or `nslookup <name> <server>`) |
| Query a record (PowerShell) | `Resolve-DnsName <name>` · `Resolve-DnsName <name> -Type PTR` |
| List zones | `Get-DnsServerZone` |
| List records in a zone | `Get-DnsServerResourceRecord -ZoneName smw.soc.com` |
| Add an A record | `Add-DnsServerResourceRecordA -Name host -ZoneName smw.soc.com -IPv4Address 192.168.137.20` |
| Clear server cache | `Clear-DnsServerCache` |
| Clear client cache | `Clear-DnsClientCache` |
| Verify DNS over the network | `Test-NetConnection <dns> -Port 53` |
| Restart DNS service | `Restart-Service DNS` |

## Active Directory (RSAT ActiveDirectory module — `Import-Module ActiveDirectory`)
| Task | Command |
|---|---|
| Install AD DS role | `Install-WindowsFeature AD-Domain-Services -IncludeManagementTools` |
| Promote to first DC in new forest | `Install-ADDSForest -DomainName smw.soc.com -InstallDns` |
| Current domain info | `Get-ADDomain` · `Get-ADForest` |
| Domain / forest functional level | `(Get-ADDomain).DomainMode` · `(Get-ADForest).ForestMode` |
| **All domain users** | `Get-ADUser -Filter *` (add `-Properties *` for all attributes) |
| One user, all attributes | `Get-ADUser -Identity Mgr1 -Properties *` |
| **All domain computers** | `Get-ADComputer -Filter *` |
| **All groups** | `Get-ADGroup -Filter *` |
| Members of a group | `Get-ADGroupMember -Identity "Domain Admins"` |
| A user's group memberships | `Get-ADPrincipalGroupMembership -Identity Mgr1` |
| All OUs | `Get-ADOrganizationalUnit -Filter *` |
| Find privileged users | `Get-ADGroupMember "Domain Admins"`, `... "Enterprise Admins"`, `... "Schema Admins"` |
| Default password policy | `Get-ADDefaultDomainPasswordPolicy` |
| Fine-grained policies | `Get-ADFineGrainedPasswordPolicy -Filter *` |
| A user's effective PSO | `Get-ADUserResultantPasswordPolicy -Identity Mgr1` |
| FSMO role holders | `netdom query fsmo` · `Get-ADDomain \| Select *Master*; Get-ADForest \| Select *Master*` |
| Create user | `New-ADUser -Name User1 -SamAccountName User1 -AccountPassword (Read-Host -AsSecureString) -Enabled $true` |
| Create group | `New-ADGroup -Name GlobalMgrs -GroupScope Global -GroupCategory Security` |
| Add group member | `Add-ADGroupMember -Identity GlobalMgrs -Members Mgr1` |
| Create OU | `New-ADOrganizationalUnit -Name salesOU` |
| Move object to OU | `Move-ADObject -Identity "<DN>" -TargetPath "OU=salesOU,DC=smw,DC=soc,DC=com"` |
| Reset a password | `Set-ADAccountPassword -Identity User1 -Reset` |
| Enable / disable account | `Enable-ADAccount` / `Disable-ADAccount -Identity User1` |
| Search by attribute | `Get-ADUser -Filter "Department -eq 'IT'"` |
| Last logon / lockout | `Search-ADAccount -LockedOut` · `Search-ADAccount -AccountDisabled` |

| All DCs in the domain | `Get-ADDomainController -Filter *` · `netdom query dc` · `netdom query pdc` |
| Replication health | `repadmin /replsummary` · `repadmin /showrepl` · `dcdiag /v` |
| AD Recycle Bin enabled? | `Get-ADOptionalFeature -Filter 'name -like "Recycle Bin*"' \| Select EnabledScopes` |
| Trusts | `Get-ADTrust -Filter *` · `nltest /domain_trusts /all_trusts` |
| Sites / subnets / site links | `Get-ADReplicationSite -Filter *` · `Get-ADReplicationSubnet -Filter *` · `Get-ADReplicationSiteLink -Filter *` |

### No RSAT / not a DC — fallbacks that always work
```powershell
# The Practical 2-7 method — works for any domain user, no module needed
[System.DirectoryServices.ActiveDirectory.Domain]::GetCurrentDomain()
[System.DirectoryServices.ActiveDirectory.Forest]::GetCurrentForest()

nltest /dsgetdc:$env:USERDNSDOMAIN     # locate a DC, see its capabilities (PDC, GC, KDC…)
nltest /dclist:$env:USERDNSDOMAIN
nltest /domain_trusts /all_trusts
whoami /fqdn ; whoami /groups ; whoami /all
echo $env:USERDNSDOMAIN ; echo $env:LOGONSERVER
```
Legacy cmd tools: `net user`, `net user /domain`, `net user <name> /domain`, `net group /domain`,
`net group "Domain Admins" /domain`, `net localgroup`, `net accounts /domain`,
`dsquery user`, `dsquery computer`, `dsquery group`, `dsget`.

Install RSAT if you need the real cmdlets:
```powershell
Install-WindowsFeature RSAT-AD-PowerShell                                        # Windows Server
Add-WindowsCapability -Online -Name Rsat.ActiveDirectory.DS-LDS.Tools~~~~0.0.1.0 # Windows 10/11
```

## Group Policy
| Task | Command |
|---|---|
| Force reapply all policy | `gpupdate /force` |
| Refresh + reboot if needed | `gpupdate /force /boot` |
| Result summary + group membership | `gpresult /r` |
| Verbose (elevated) | `gpresult /r /v` |
| HTML report | `gpresult /h report.html` |
| RSoP GUI | `rsop.msc` |
| GPMC / editors | `gpmc.msc` · `gpedit.msc` · `secpol.msc` |
| List GPOs (PowerShell) | `Get-GPO -All` |
| GPO report | `Get-GPOReport -Name "WSUS_Policy" -ReportType Html -Path report.html` |
| Backup all GPOs | `Backup-GPO -All -Path C:\GPOBackup` |

## WSUS / Windows Update
| Task | Command |
|---|---|
| Install WSUS role | `Install-WindowsFeature UpdateServices -IncludeManagementTools` |
| Force client detection (modern) | `usoclient.exe startscan` |
| Force client detection (legacy) | `wuauclt /detectnow /reportnow` |
| Reset WU auth + detect | `wuauclt /resetauthorization /detectnow` |
| Check update history (PS) | `Get-WUHistory` (PSWindowsUpdate) · `Get-HotFix` |
| Uninstall an update | `wusa /uninstall /kb:<number>` |
| WSUS ports | HTTP **8530**, HTTPS **8531** |

## Certificates / PKI
| Task | Command |
|---|---|
| Install AD CS | `Install-WindowsFeature AD-Certificate -IncludeManagementTools` |
| Configure Enterprise Root CA | `Install-AdcsCertificationAuthority -CAType EnterpriseRootCA` |
| Cert MMC (local computer) | `certlm.msc` |
| Cert MMC (current user) | `certmgr.msc` |
| CA console | `certsrv.msc` |
| Web enrolment | `https://<CA-FQDN>/certsrv` |
| List my certs (PS) | `Get-ChildItem Cert:\LocalMachine\My` · `Cert:\CurrentUser\My` |
| Trusted roots | `Get-ChildItem Cert:\LocalMachine\Root` |
| CLI cert tool | `certutil` (e.g. `certutil -CAInfo`, `certutil -template`) |

## IPsec / Firewall
| Task | Command |
|---|---|
| Show assigned IPsec policy | `netsh ipsec static show gpoassignedpolicy` (elevated) |
| Show IPsec policies/rules | `netsh ipsec static show policy all` · `... show rule all` |
| Dynamic IPsec state | `netsh ipsec dynamic show all` |
| PowerShell IPsec | `Get-NetIPsecRule` · `Get-NetIPsecMainModeSA` · `Get-NetIPsecQuickModeSA` |
| Firewall profiles | `netsh advfirewall show allprofiles` · `Get-NetFirewallProfile` |
| List enabled firewall rules | `Get-NetFirewallRule -Enabled True` |
| Enable ping inbound | `netsh advfirewall firewall add rule name="ICMP Allow" protocol=icmpv4:8,any dir=in action=allow` |

## System / integrity / services
| Task | Command |
|---|---|
| Scan & repair system files | `sfc /scannow` |
| Verify signed files | `sigverif` |
| DISM image repair | `DISM /Online /Cleanup-Image /RestoreHealth` |
| Check disk | `chkdsk` · `Repair-Volume` |
| Registry editor | `regedit` |
| Services MMC / cmdlets | `services.msc` · `Get-Service` · `Restart-Service <name>` |
| System info | `systeminfo` · `msinfo32` · `Get-ComputerInfo` |
| Installed roles/features | `Get-WindowsFeature \| Where Installed` |
| Installed hotfixes | `Get-HotFix` · `wmic qfe list` |
| Running processes | `Get-Process` · `tasklist` |
| Sysprep | `%WINDIR%\System32\Sysprep\sysprep.exe` (Generalize) |
| Local users/groups | `Get-LocalUser` · `Get-LocalGroup` · `Get-LocalGroupMember Administrators` · `net user` · `net localgroup` |
| Who am I / privileges | `whoami /all` · `whoami /priv` · `whoami /groups` |
| Computer name / domain | `hostname` · `(Get-ComputerInfo).CsDomain` · `systeminfo \| findstr /i domain` |
| Shares | `Get-SmbShare` · `net share` · `Get-SmbShareAccess -Name <share>` |
| Effective NTFS perms | `Get-Acl <path> \| Format-List` · `icacls <path>` |
| Event logs | `Get-EventLog -List` · `Get-WinEvent -LogName Security -MaxEvents 50` · `eventvwr.msc` |

### PowerShell log tracing (Practical 2-6)
```powershell
Get-EventLog -List
Get-Help Get-EventLog -full
# Application-log events from source VMTools:
Get-EventLog -LogName application | Where-Object { $_.Source -eq "vmtools" }
# Oldest 5 VMTools events:
Get-EventLog -LogName application | Where-Object { $_.Source -eq "vmtools" } |
  Sort-Object TimeGenerated | Select-Object -First 5
# High-memory processes:
Get-Process | Where-Object { $_.WS -gt 100MB }
```

## EFS / cipher
| Task | Command |
|---|---|
| Show EFS status | `cipher` |
| Encrypt | `cipher /e <path>` |
| Decrypt | `cipher /d <path>` |
| Recurse subdirs | `cipher /s:<dir>` |
| Wipe free space | `cipher /w:<dir>` |

## Common MMC consoles (type in Run)
`dsa.msc` (AD Users and Computers) · `dssite.msc` (AD Sites and Services) · `domain.msc` (AD Domains and Trusts) · `adac` / `dsac.exe` (AD Administrative Center) · `dnsmgmt.msc` (DNS) · `dhcpmgmt.msc` (DHCP) · `gpmc.msc` · `certsrv.msc` · `certlm.msc` · `certmgr.msc` · `secpol.msc` · `lusrmgr.msc` · `services.msc` · `eventvwr.msc` · `compmgmt.msc` · `wf.msc` (Windows Firewall Advanced Security) · `rsop.msc` · `iis.msc` / `inetmgr` (IIS Manager)

## PowerShell fundamentals for enumeration
```powershell
Get-Command *AD*                 # discover cmdlets
Get-Help <cmdlet> -Full          # full help
Get-Help <cmdlet> -Examples
<cmdlet> | Get-Member            # see properties/methods
<cmdlet> | Format-List *         # all properties
<cmdlet> | Format-Table -Auto
<cmdlet> | Out-File C:\out.txt   # save long output
<cmdlet> | Export-Csv C:\out.csv -NoTypeInformation
<cmdlet> | Where-Object { $_.Prop -eq "x" }
<cmdlet> | Select-Object Name,Enabled | Sort-Object Name
```
