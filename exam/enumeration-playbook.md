# Enumeration Playbook — "Here is a preconfigured VM, answer questions about it"

## Strategy
Run **one broad collector first**, read the output, then run **targeted follow-ups** only for what the questions actually ask. Never enumerate interactively question-by-question — that wastes the exam clock.

**Order of preference for getting commands into the guest:**
1. `vmrun ... runProgramInGuest` (fully automated — needs VMware Tools + guest credentials) → see `../tools/README.md`
2. Ethan pastes one script into an elevated PowerShell in the VM, output lands in a shared/host folder
3. Ethan pastes output back into chat

## Phase 0 — Identify the machine (30 seconds)
```powershell
hostname
whoami /all
(Get-ComputerInfo).WindowsProductName, (Get-ComputerInfo).OsVersion
(Get-CimInstance Win32_ComputerSystem) | Select Name,Domain,DomainRole,PartOfDomain
Get-WindowsFeature | Where-Object Installed | Select Name,DisplayName
```
**`Win32_ComputerSystem.DomainRole`** tells you what you're on:
`0` Standalone Workstation · `1` Member Workstation · `2` Standalone Server · `3` **Member Server** · `4` **Backup DC** · `5` **Primary DC**

This one value decides which branch of the playbook to run.

## Phase 1 — Universal baseline (run on any VM)
```powershell
# Identity & OS
systeminfo
Get-ComputerInfo | Select CsName,CsDomain,CsDomainRole,WindowsProductName,OsVersion,OsBuildNumber,WindowsInstallDateFromRegistry,TimeZone

# Roles / features
Get-WindowsFeature | Where-Object Installed | Format-Table Name,DisplayName -Auto

# Networking
Get-NetIPConfiguration -Detailed
Get-NetIPAddress -AddressFamily IPv4 | Select InterfaceAlias,IPAddress,PrefixLength
Get-DnsClientServerAddress -AddressFamily IPv4
Get-NetRoute -AddressFamily IPv4 | Where NextHop -ne '0.0.0.0'
Get-NetAdapter | Select Name,Status,MacAddress,LinkSpeed

# Local accounts & groups
Get-LocalUser | Select Name,Enabled,LastLogon,PasswordLastSet,Description
Get-LocalGroup | Select Name,Description
Get-LocalGroupMember -Group Administrators

# Shares & permissions
Get-SmbShare | Select Name,Path,Description
foreach ($s in Get-SmbShare) { Get-SmbShareAccess -Name $s.Name }

# Firewall
Get-NetFirewallProfile | Select Name,Enabled,DefaultInboundAction,DefaultOutboundAction
Get-NetFirewallRule -Enabled True -Direction Inbound | Select DisplayName,Profile,Action | Sort DisplayName

# Services (running, non-Microsoft-default worth noting)
Get-Service | Where Status -eq Running | Select Name,DisplayName | Sort DisplayName

# Patches
Get-HotFix | Sort InstalledOn -Descending | Select -First 20

# Scheduled tasks (non-Microsoft)
Get-ScheduledTask | Where {$_.TaskPath -notlike "\Microsoft\*"} | Select TaskName,TaskPath,State
```

## Phase 2A — If it is a DOMAIN CONTROLLER (DomainRole 4 or 5)
```powershell
Import-Module ActiveDirectory

# Domain / forest shape
Get-ADDomain  | Select DNSRoot,NetBIOSName,DomainMode,DistinguishedName,InfrastructureMaster,PDCEmulator,RIDMaster
Get-ADForest  | Select Name,ForestMode,SchemaMaster,DomainNamingMaster,GlobalCatalogs,Domains
netdom query fsmo

# OU structure
Get-ADOrganizationalUnit -Filter * | Select Name,DistinguishedName | Sort DistinguishedName

# Users — the money query
Get-ADUser -Filter * -Properties SamAccountName,Enabled,Description,MemberOf,LastLogonDate,PasswordLastSet,PasswordNeverExpires,whenCreated,DistinguishedName |
  Select SamAccountName,Name,Enabled,Description,PasswordNeverExpires,whenCreated,DistinguishedName | Sort SamAccountName | Format-Table -Auto

# Groups and membership
Get-ADGroup -Filter * -Properties Members | Select Name,GroupScope,GroupCategory,DistinguishedName | Sort Name
foreach ($g in Get-ADGroup -Filter *) {
  $m = Get-ADGroupMember -Identity $g -ErrorAction SilentlyContinue
  if ($m) { "=== $($g.Name) [$($g.GroupScope)/$($g.GroupCategory)] ==="; $m | Select Name,objectClass }
}

# Privileged groups specifically
'Domain Admins','Enterprise Admins','Schema Admins','Administrators','Account Operators','Backup Operators','Server Operators','Print Operators','DnsAdmins','Group Policy Creator Owners' |
  ForEach-Object { "--- $_ ---"; Get-ADGroupMember $_ -ErrorAction SilentlyContinue | Select Name,objectClass }

# Computers
Get-ADComputer -Filter * -Properties OperatingSystem,LastLogonDate,DistinguishedName |
  Select Name,OperatingSystem,DistinguishedName | Sort Name

# Password policy
Get-ADDefaultDomainPasswordPolicy
Get-ADFineGrainedPasswordPolicy -Filter * | Select Name,Precedence,MinPasswordLength,ComplexityEnabled,PasswordHistoryCount,LockoutThreshold,AppliesTo

# Trusts / sites
Get-ADTrust -Filter * -ErrorAction SilentlyContinue
Get-ADReplicationSite -Filter *; Get-ADReplicationSubnet -Filter *

# Suspicious / exam-planted things
Get-ADUser -Filter {AdminCount -eq 1} -Properties AdminCount | Select Name        # currently/formerly privileged
Get-ADUser -Filter * -Properties ServicePrincipalName | Where ServicePrincipalName | Select Name,ServicePrincipalName  # Kerberoastable
Get-ADUser -Filter {PasswordNeverExpires -eq $true} | Select Name
Get-ADUser -Filter {Enabled -eq $false} | Select Name
Search-ADAccount -LockedOut; Search-ADAccount -PasswordNeverExpires
```

### GPOs on a DC
```powershell
Import-Module GroupPolicy
Get-GPO -All | Select DisplayName,GpoStatus,CreationTime,ModificationTime,Id | Sort DisplayName

# Where each GPO is linked + full settings — generate one big HTML/XML and read it
Get-GPOReport -All -ReportType XML -Path C:\gporeport.xml
Get-GPOReport -All -ReportType HTML -Path C:\gporeport.html

# Link structure per OU
Get-ADOrganizationalUnit -Filter * | ForEach-Object {
  $links = (Get-GPInheritance -Target $_.DistinguishedName)
  "$($_.DistinguishedName) | Blocked=$($links.GpoInheritanceBlocked) | " +
  ($links.GpoLinks | ForEach-Object { "$($_.DisplayName)(order=$($_.Order),enforced=$($_.Enforced))" }) -join '; '
}
Get-GPInheritance -Target (Get-ADDomain).DistinguishedName

# WMI filters
Get-ADObject -Filter 'objectClass -eq "msWMI-Som"' -Properties * | Select msWMI-Name,msWMI-Parm2
```

### DNS on a DC
```powershell
Get-DnsServerZone | Select ZoneName,ZoneType,IsDsIntegrated,IsReverseLookupZone,DynamicUpdate
Get-DnsServerZone | ForEach-Object { "=== $($_.ZoneName) ==="; Get-DnsServerResourceRecord -ZoneName $_.ZoneName | Select HostName,RecordType,@{n='Data';e={$_.RecordData}} }
Get-DnsServerForwarder
Get-DnsServerRootHint
Get-DnsServerSetting -All | Select ListeningIPAddress,EnableDnsSec
```

### DHCP on a DC
```powershell
Get-DhcpServerv4Scope | Select ScopeId,SubnetMask,StartRange,EndRange,State,Name
Get-DhcpServerv4OptionValue -All
Get-DhcpServerv4Scope | ForEach-Object { Get-DhcpServerv4OptionValue -ScopeId $_.ScopeId }
Get-DhcpServerv4Lease -ScopeId <scope>
Get-DhcpServerv4Reservation -ScopeId <scope>
Get-DhcpServerv4ExclusionRange -ScopeId <scope>
```

## Phase 2B — If it is a MEMBER SERVER or CLIENT (DomainRole 1 or 3)
```powershell
# What domain, which DC am I talking to
(Get-CimInstance Win32_ComputerSystem).Domain
nltest /dsgetdc:$env:USERDNSDOMAIN
nltest /dclist:$env:USERDNSDOMAIN

# Applied group policy — often the whole question
gpresult /r /v > C:\gpresult.txt
gpresult /h C:\gpresult.html
Get-GPResultantSetOfPolicy -ReportType Xml -Path C:\rsop.xml

# Domain objects readable as a normal user (no RSAT needed)
[System.DirectoryServices.ActiveDirectory.Domain]::GetCurrentDomain()
net user /domain
net group /domain
net group "Domain Admins" /domain
net accounts /domain

# Local security policy snapshot
secedit /export /cfg C:\secpol.inf
```

## Phase 3 — Role-specific deep dives
### IIS
```powershell
Import-Module WebAdministration
Get-Website | Select Name,ID,State,PhysicalPath,@{n='Bindings';e={$_.bindings.Collection}}
Get-WebVirtualDirectory | Select Path,PhysicalPath
Get-WebApplication
Get-WebBinding
# Authentication per site/vdir
Get-WebConfiguration -Filter /system.webServer/security/authentication/* -PSPath 'IIS:\Sites\Default Web Site' |
  Select SectionPath,enabled
# SSL settings
Get-WebConfiguration -Filter /system.webServer/security/access -PSPath 'IIS:\Sites\Default Web Site'
Get-ChildItem IIS:\SslBindings
```

### AD CS
```powershell
certutil -CAInfo
certutil -getreg CA\CommonName
certutil -template | Select-String "TemplatePropCommonName"
Get-CATemplate                       # templates the CA is issuing
Get-ChildItem Cert:\LocalMachine\My  | Select Subject,Issuer,NotAfter,Thumbprint,EnhancedKeyUsageList
Get-ChildItem Cert:\LocalMachine\Root| Select Subject,NotAfter | Where Subject -notlike "*Microsoft*"
certutil -view -restrict "Disposition=20" -out "RequestID,CommonName,NotAfter"   # issued certs
```

### WSUS
```powershell
Get-WsusServer | Select Name,PortNumber,ServerProtocolVersion
(Get-WsusServer).GetConfiguration() | Select SyncFromMicrosoftUpdate,TargetingMode
Get-WsusComputer | Select FullDomainName,ComputerGroup,LastSyncTime,LastReportedStatusTime
Get-WsusServer | Get-WsusComputerTargetGroup | Select Name
Get-WsusUpdate -Approval Approved | Select -First 30 Update
# Client side: which WSUS am I pointed at
Get-ItemProperty 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate' | Select WUServer,WUStatusServer
Get-ItemProperty 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU'
```

### IPsec / Firewall (elevated)
```powershell
netsh ipsec static show gpoassignedpolicy
netsh ipsec static show policy all
netsh ipsec static show filterlist all
netsh ipsec static show filteraction all
netsh ipsec static show rule all
netsh ipsec dynamic show all
Get-NetIPsecRule -PolicyStore ActiveStore
Get-NetIPsecMainModeSA; Get-NetIPsecQuickModeSA
Get-NetConnectionSecurityRule
```

### Remote Access / VPN / NPS
```powershell
Get-RemoteAccess
Get-VpnServerConfiguration
Get-VpnAuthProtocol
Get-RemoteAccessConnectionStatistics
Get-NpsRadiusClient
netsh ras show registeredserver
Export-NpsConfiguration -Path C:\nps.xml
```

### File permissions on a target path
```powershell
Get-Acl "C:\Path" | Format-List
(Get-Acl "C:\Path").Access | Format-Table IdentityReference,FileSystemRights,AccessControlType,IsInherited,InheritanceFlags -Auto
icacls "C:\Path" /T /C           # recursive
Get-Acl "C:\Path" | Select -Expand Audit    # SACL (needs SeSecurityPrivilege)
```

### Certificates / EFS on files
```powershell
cipher /c "C:\Path\file.txt"     # who can decrypt
Get-ChildItem C:\ -Recurse -Force -ErrorAction SilentlyContinue |
  Where { $_.Attributes -match 'Encrypted' } | Select FullName
```

## Phase 4 — Hunting for "planted" answers
Exam VMs usually have deliberate artefacts. Sweep for them:
```powershell
# Unusual local admins / recently created accounts
Get-LocalUser | Sort PasswordLastSet -Descending
Get-ADUser -Filter * -Properties whenCreated | Sort whenCreated -Descending | Select -First 15 Name,whenCreated

# Descriptions & comments often hold the flag/answer
Get-ADUser -Filter * -Properties Description,Info | Where {$_.Description -or $_.Info} | Select Name,Description,Info
Get-ADGroup -Filter * -Properties Description | Where Description | Select Name,Description
Get-ADComputer -Filter * -Properties Description | Where Description | Select Name,Description
Get-ADOrganizationalUnit -Filter * -Properties Description | Where Description | Select Name,Description
Get-LocalUser | Select Name,Description
Get-SmbShare | Select Name,Path,Description

# Non-default files
Get-ChildItem C:\ -Directory | Where Name -notin @('Program Files','Program Files (x86)','Windows','Users','PerfLogs','ProgramData','inetpub')
Get-ChildItem C:\Users -Directory
Get-ChildItem C:\Users\*\Desktop,C:\Users\*\Documents -Recurse -ErrorAction SilentlyContinue | Select FullName,Length,LastWriteTime

# Recently modified files (last 30 days) outside Windows
Get-ChildItem C:\ -Recurse -File -ErrorAction SilentlyContinue |
  Where { $_.LastWriteTime -gt (Get-Date).AddDays(-30) -and $_.FullName -notlike 'C:\Windows\*' } |
  Select FullName,LastWriteTime | Sort LastWriteTime -Descending | Select -First 50

# Security event highlights
Get-WinEvent -FilterHashtable @{LogName='Security'; Id=4720,4722,4724,4728,4732,4756} -MaxEvents 50 -ErrorAction SilentlyContinue |
  Select TimeCreated,Id,Message      # 4720=user created 4728/4732/4756=added to group
Get-WinEvent -FilterHashtable @{LogName='Security'; Id=4625} -MaxEvents 30 -ErrorAction SilentlyContinue  # failed logons

# Registry Run keys / persistence
Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run','HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run' -ErrorAction SilentlyContinue
```

## Question-type → command map (fast lookup during the exam)
| Question asks… | Run |
|---|---|
| Domain / forest name, functional level | `Get-ADDomain`, `Get-ADForest` |
| Who is a Domain Admin | `Get-ADGroupMember "Domain Admins"` |
| How many users / which users exist | `Get-ADUser -Filter * \| Measure`, `Get-ADUser -Filter *` |
| What OUs exist, what's in them | `Get-ADOrganizationalUnit -Filter *`, `Get-ADUser -SearchBase "<OU DN>" -Filter *` |
| Password policy values | `Get-ADDefaultDomainPasswordPolicy`, `Get-ADFineGrainedPasswordPolicy -Filter *` |
| Which GPOs exist / are linked / enforced / blocked | `Get-GPO -All`, `Get-GPInheritance -Target <DN>`, `Get-GPOReport -All -ReportType Html` |
| What policy actually applies to this machine/user | `gpresult /r /v`, `gpresult /h out.html` |
| Which GPO was filtered out and why | `gpresult /r` → "not applied because filtered out" section |
| DNS zones / records / forwarders | `Get-DnsServerZone`, `Get-DnsServerResourceRecord`, `Get-DnsServerForwarder` |
| DHCP scope / range / options / reservations | `Get-DhcpServerv4Scope`, `-OptionValue`, `-Reservation`, `-ExclusionRange` |
| Shares and their permissions | `Get-SmbShare`, `Get-SmbShareAccess` |
| NTFS permissions on a folder | `Get-Acl <path> \| fl`, `icacls <path>` |
| Effective permission for a user | Combine group membership + ACL; remember **Deny > Allow**, **most restrictive of Share vs NTFS** |
| Which roles/features installed | `Get-WindowsFeature \| Where Installed` |
| Firewall profile / rules / open ports | `Get-NetFirewallProfile`, `Get-NetFirewallRule -Enabled True`, `Get-NetTCPConnection -State Listen` |
| IPsec policy assigned | `netsh ipsec static show gpoassignedpolicy` (elevated) |
| IIS sites, vdirs, auth, bindings | `Get-Website`, `Get-WebVirtualDirectory`, `Get-WebBinding`, auth via `Get-WebConfiguration` |
| Certificates / CA / templates | `certutil -CAInfo`, `Get-CATemplate`, `Get-ChildItem Cert:\LocalMachine\My` |
| WSUS server / groups / client target | `Get-WsusServer`, `Get-WsusComputer`, registry `...\WindowsUpdate\WUServer` |
| Patch level / missing updates | `Get-HotFix`, `systeminfo` |
| Local accounts and admins | `Get-LocalUser`, `Get-LocalGroupMember Administrators` |
| My privileges right now | `whoami /all` |

## Gotchas
- **Run PowerShell elevated.** `netsh ipsec`, `gpresult /v` computer scope, SACL reads and some registry paths silently return nothing otherwise.
- **`Get-AD*` needs the ActiveDirectory module.** On a member server/client install RSAT first: `Add-WindowsCapability -Online -Name Rsat.ActiveDirectory.DS-LDS.Tools~~~~0.0.1.0` (or `Install-WindowsFeature RSAT-AD-PowerShell` on Server). If unavailable, fall back to `net`/`dsquery`/`[ADSI]` and the `[System.DirectoryServices.ActiveDirectory.Domain]` accelerator.
- **Long output:** always `| Out-File` or `> file.txt` and read the file rather than scrolling a console.
- **`Get-ADGroupMember` fails on very large groups** (>5000) — use `Get-ADGroup -Properties Members`.
- Domain Users / Domain Computers membership is via **primary group**, so `Get-ADGroupMember "Domain Users"` may look empty-ish — check `PrimaryGroupID` (513).
