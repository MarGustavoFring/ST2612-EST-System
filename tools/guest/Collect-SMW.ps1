<#
  Collect-SMW.ps1 — one-shot Windows/AD enumeration collector for the ST2612 EST.
  Run INSIDE the exam VM, in an ELEVATED PowerShell.

      powershell -ExecutionPolicy Bypass -File C:\Collect-SMW.ps1

  Writes a single text report (default C:\SMW-ENUM.txt) plus, when available,
  a GPO HTML report and gpresult HTML next to it.

  Design notes:
   - Never throws. Every section is wrapped; missing modules/roles are reported, not fatal.
   - Auto-detects DC vs member server vs client and only runs relevant sections.
   - Output is plain text with clear === SECTION === banners so it greps well.
#>

[CmdletBinding()]
param(
    [string]$OutFile = 'C:\SMW-ENUM.txt',
    [switch]$Deep,          # adds slow sweeps: recursive file scan, full ACL walk, all group members
    [switch]$Quick          # baseline only: identity, network, roles, local accounts
)

# Module autoloading can be broken in a minimal/remote PowerShell session (observed under
# vmrun on a Windows 10 guest): Core cmdlets resolve but Out-File, Select-Object, Format-*
# and Get-CimInstance throw CommandNotFoundException. Force it on and import explicitly so
# this script behaves identically however it is launched.
$PSModuleAutoLoadingPreference = 'All'
foreach ($m in 'Microsoft.PowerShell.Management','Microsoft.PowerShell.Utility',
               'Microsoft.PowerShell.Security','CimCmdlets') {
    Import-Module $m -ErrorAction SilentlyContinue -Force
}

$ErrorActionPreference = 'SilentlyContinue'
$ProgressPreference    = 'SilentlyContinue'
$sw = [Diagnostics.Stopwatch]::StartNew()
$lines = New-Object System.Collections.Generic.List[string]

function W  { param([string]$t = '') $lines.Add($t) }
function Section {
    param([string]$Name, [scriptblock]$Body)
    W ''
    W ("=" * 78)
    W ("=== $Name")
    W ("=" * 78)
    try {
        $out = & $Body 2>&1 | Out-String -Width 400
        if ([string]::IsNullOrWhiteSpace($out)) { W '(no data)' } else { W $out.TrimEnd() }
    } catch {
        W "[ERROR] $($_.Exception.Message)"
    }
}

$isAdmin = ([Security.Principal.WindowsPrincipal] `
    [Security.Principal.WindowsIdentity]::GetCurrent()
   ).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)

# ---------------------------------------------------------------- header
W "SMW / ST2612 ENUMERATION REPORT"
W "Generated : $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')"
W "Host      : $env:COMPUTERNAME"
W "RunAs     : $env:USERDOMAIN\$env:USERNAME  (Elevated=$isAdmin)"
W "PSVersion : $($PSVersionTable.PSVersion)"
if (-not $isAdmin) {
    W ''
    W "*** WARNING: NOT ELEVATED. netsh ipsec, computer-scope gpresult, SACLs and"
    W "*** some registry reads will return nothing. Re-run as Administrator."
}

$cs   = Get-CimInstance Win32_ComputerSystem
$role = [int]$cs.DomainRole
$roleName = switch ($role) {
    0 {'Standalone Workstation'} 1 {'Member Workstation'} 2 {'Standalone Server'}
    3 {'Member Server'}          4 {'Backup Domain Controller'} 5 {'Primary Domain Controller'}
    default {"Unknown ($role)"}
}
$isDC     = ($role -ge 4)
$inDomain = [bool]$cs.PartOfDomain
W "DomainRole: $role = $roleName"
W "Domain    : $($cs.Domain)  (PartOfDomain=$inDomain)"

# ---------------------------------------------------------------- baseline
Section 'IDENTITY / OS' {
    Get-CimInstance Win32_OperatingSystem |
        Select-Object Caption, Version, BuildNumber, OSArchitecture, InstallDate, LastBootUpTime, SystemDirectory |
        Format-List
    $cs | Select-Object Name, Domain, DomainRole, PartOfDomain, Manufacturer, Model,
                        TotalPhysicalMemory, NumberOfProcessors | Format-List
    "TimeZone : " + (Get-TimeZone).DisplayName
}

Section 'WHOAMI /ALL' { whoami /all }

Section 'INSTALLED ROLES AND FEATURES' {
    if (Get-Command Get-WindowsFeature -ErrorAction SilentlyContinue) {
        Get-WindowsFeature | Where-Object Installed |
            Select-Object Name, DisplayName, FeatureType | Format-Table -AutoSize
    } else {
        Get-WindowsOptionalFeature -Online | Where-Object State -eq 'Enabled' |
            Select-Object FeatureName | Format-Table -AutoSize
    }
}

Section 'NETWORK CONFIGURATION' {
    Get-NetIPConfiguration -Detailed | Format-List
    'ROUTES:'
    Get-NetRoute -AddressFamily IPv4 | Where-Object { $_.NextHop -ne '0.0.0.0' } |
        Select-Object DestinationPrefix, NextHop, InterfaceAlias, RouteMetric | Format-Table -AutoSize
    'ADAPTERS:'
    Get-NetAdapter | Select-Object Name, InterfaceDescription, Status, MacAddress, LinkSpeed | Format-Table -AutoSize
    'DNS CLIENT SERVERS:'
    Get-DnsClientServerAddress -AddressFamily IPv4 | Select-Object InterfaceAlias, ServerAddresses | Format-Table -AutoSize
    'LISTENING TCP PORTS:'
    Get-NetTCPConnection -State Listen | Select-Object LocalAddress, LocalPort,
        @{n='Process';e={(Get-Process -Id $_.OwningProcess).ProcessName}} |
        Sort-Object LocalPort -Unique | Format-Table -AutoSize
}

Section 'LOCAL USERS / GROUPS' {
    # Get-LocalUser/Group come from Microsoft.PowerShell.LocalAccounts, which only exists from
    # Windows 10 1607 / Server 2016 onward. Fall back to WMI + net for older guests so this
    # section never comes back empty.
    if (Get-Command Get-LocalUser -ErrorAction SilentlyContinue) {
        'LOCAL USERS:'
        Get-LocalUser | Select-Object Name, Enabled, LastLogon, PasswordLastSet,
            PasswordNeverExpires, Description, SID | Format-Table -AutoSize
        'LOCAL GROUPS:'
        Get-LocalGroup | Select-Object Name, Description | Format-Table -AutoSize
        'MEMBERS OF PRIVILEGED LOCAL GROUPS:'
        foreach ($g in 'Administrators','Remote Desktop Users','Backup Operators','Power Users') {
            $m = Get-LocalGroupMember -Group $g -ErrorAction SilentlyContinue
            if ($m) { "--- $g ---"; $m | Select-Object Name, ObjectClass, PrincipalSource | Format-Table -AutoSize }
        }
    } else {
        '(LocalAccounts module unavailable - using WMI/net fallback)'
        'LOCAL USERS:'
        Get-CimInstance Win32_UserAccount -Filter "LocalAccount=True" |
            Select-Object Name, Disabled, Lockout, PasswordRequired, PasswordChangeable, SID |
            Format-Table -AutoSize
        'LOCAL GROUPS:'
        Get-CimInstance Win32_Group -Filter "LocalAccount=True" |
            Select-Object Name, Description | Format-Table -AutoSize
        'MEMBERS OF PRIVILEGED LOCAL GROUPS:'
        foreach ($g in 'Administrators','Remote Desktop Users','Backup Operators','Power Users') {
            $out = net localgroup "$g" 2>$null
            if ($LASTEXITCODE -eq 0) { "--- $g ---"; $out }
        }
    }
}

Section 'SHARES AND SHARE PERMISSIONS' {
    Get-SmbShare | Select-Object Name, Path, Description, ShareState | Format-Table -AutoSize
    foreach ($s in Get-SmbShare) {
        "--- $($s.Name)  ($($s.Path)) ---"
        Get-SmbShareAccess -Name $s.Name | Select-Object AccountName, AccessRight, AccessControlType | Format-Table -AutoSize
        if ($s.Path -and (Test-Path $s.Path)) {
            "NTFS ACL:"
            (Get-Acl $s.Path).Access |
                Select-Object IdentityReference, FileSystemRights, AccessControlType, IsInherited | Format-Table -AutoSize
        }
    }
}

Section 'FIREWALL' {
    Get-NetFirewallProfile | Select-Object Name, Enabled, DefaultInboundAction,
        DefaultOutboundAction, LogFileName | Format-Table -AutoSize
    'ENABLED INBOUND RULES:'
    # NOTE: joining each rule to Get-NetFirewallPortFilter individually is O(n) WMI round-trips
    # and takes minutes on a stock Windows image. Pull the whole port-filter table once and
    # index it by InstanceID instead -- same data, ~100x faster.
    $rules = Get-NetFirewallRule -Enabled True -Direction Inbound
    $pf    = @{}
    Get-NetFirewallPortFilter | ForEach-Object { $pf[$_.InstanceID] = $_ }
    $rules | Select-Object DisplayName, Profile, Action,
            @{n='Proto';e={ $pf[$_.InstanceID].Protocol }},
            @{n='LocalPort';e={ ($pf[$_.InstanceID].LocalPort) -join ',' }} |
        Sort-Object DisplayName | Format-Table -AutoSize
    "TOTAL enabled inbound rules: $($rules.Count)"
}

if (-not $Quick) {

Section 'SERVICES (RUNNING)' {
    Get-Service | Where-Object Status -eq 'Running' |
        Select-Object Name, DisplayName, StartType | Sort-Object DisplayName | Format-Table -AutoSize
}

Section 'INSTALLED UPDATES (latest 30)' {
    Get-HotFix | Sort-Object InstalledOn -Descending |
        Select-Object -First 30 HotFixID, Description, InstalledOn, InstalledBy | Format-Table -AutoSize
}

Section 'WINDOWS UPDATE / WSUS CLIENT SETTINGS' {
    'HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate:'
    Get-ItemProperty 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate' | Format-List
    'HKLM\...\WindowsUpdate\AU:'
    Get-ItemProperty 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU' | Format-List
}

Section 'SCHEDULED TASKS (non-Microsoft)' {
    Get-ScheduledTask | Where-Object { $_.TaskPath -notlike '\Microsoft\*' } |
        Select-Object TaskName, TaskPath, State,
            @{n='Action';e={($_.Actions | ForEach-Object { "$($_.Execute) $($_.Arguments)" }) -join ' | '}} |
        Format-Table -AutoSize
}

Section 'REGISTRY RUN KEYS' {
    foreach ($k in 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run',
                   'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\RunOnce',
                   'HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run') {
        "--- $k ---"; Get-ItemProperty $k | Format-List
    }
}

# ---------------------------------------------------------------- group policy
Section 'GPRESULT (applied policy)' {
    if ($inDomain) {
        gpresult /r /v
    } else { '(not domain joined)' }
}

# ---------------------------------------------------------------- IPsec
Section 'IPSEC POLICY' {
    if ($isAdmin) {
        'ASSIGNED GPO POLICY:'; netsh ipsec static show gpoassignedpolicy
        'ALL POLICIES:';        netsh ipsec static show policy all
        'FILTER LISTS:';        netsh ipsec static show filterlist all
        'FILTER ACTIONS:';      netsh ipsec static show filteraction all
        'RULES:';               netsh ipsec static show rule all
    } else { '(requires elevation)' }
    'CONNECTION SECURITY RULES (WFAS):'
    Get-NetIPsecRule -PolicyStore ActiveStore |
        Select-Object DisplayName, Enabled, Mode, InboundSecurity, OutboundSecurity | Format-Table -AutoSize
    Get-NetIPsecMainModeSA  | Format-Table -AutoSize
    Get-NetIPsecQuickModeSA | Format-Table -AutoSize
}

} # end -not Quick

# ---------------------------------------------------------------- DOMAIN CONTROLLER SECTIONS
if ($isDC -and -not $Quick) {

    $adOk = $false
    try { Import-Module ActiveDirectory -ErrorAction Stop; $adOk = $true } catch {}

    if (-not $adOk) {
        Section 'ACTIVE DIRECTORY' { '[ERROR] ActiveDirectory module unavailable on a DC — unexpected. Try: Install-WindowsFeature RSAT-AD-PowerShell' }
    } else {

    Section 'AD DOMAIN / FOREST' {
        Get-ADDomain | Select-Object DNSRoot, NetBIOSName, DomainMode, DistinguishedName,
            InfrastructureMaster, PDCEmulator, RIDMaster, ReplicaDirectoryServers,
            ChildDomains, DomainSID | Format-List
        Get-ADForest | Select-Object Name, ForestMode, RootDomain, Domains, Sites,
            GlobalCatalogs, SchemaMaster, DomainNamingMaster, UPNSuffixes | Format-List
        'FSMO (netdom):'; netdom query fsmo
    }

    Section 'AD ORGANIZATIONAL UNITS' {
        Get-ADOrganizationalUnit -Filter * -Properties Description, whenCreated |
            Select-Object Name, Description, whenCreated, DistinguishedName |
            Sort-Object DistinguishedName | Format-Table -AutoSize
    }

    Section 'AD USERS' {
        Get-ADUser -Filter * -Properties SamAccountName, DisplayName, Enabled, Description, Info,
            EmailAddress, Department, Title, LastLogonDate, PasswordLastSet, PasswordNeverExpires,
            PasswordNotRequired, CannotChangePassword, AdminCount, ServicePrincipalName,
            whenCreated, whenChanged, LockedOut, MemberOf |
            Select-Object SamAccountName, Name, Enabled, Description, Department, Title,
                PasswordLastSet, PasswordNeverExpires, AdminCount, whenCreated, DistinguishedName |
            Sort-Object SamAccountName | Format-Table -AutoSize

        ''
        'USER -> GROUP MEMBERSHIPS:'
        foreach ($u in Get-ADUser -Filter * -Properties MemberOf, PrimaryGroup) {
            $g = @($u.MemberOf | ForEach-Object { ($_ -split ',')[0] -replace '^CN=' })
            if ($u.PrimaryGroup) { $g += "[primary] " + (($u.PrimaryGroup -split ',')[0] -replace '^CN=') }
            "{0,-22} : {1}" -f $u.SamAccountName, ($g -join ', ')
        }

        ''
        'USER COUNT: ' + (Get-ADUser -Filter * | Measure-Object).Count
    }

    Section 'AD GROUPS' {
        Get-ADGroup -Filter * -Properties Description, whenCreated |
            Select-Object Name, GroupScope, GroupCategory, Description, DistinguishedName |
            Sort-Object GroupScope, Name | Format-Table -AutoSize
        ''
        'GROUP MEMBERSHIP:'
        foreach ($g in Get-ADGroup -Filter * | Sort-Object Name) {
            $m = Get-ADGroupMember -Identity $g.DistinguishedName -ErrorAction SilentlyContinue
            if ($m) {
                "--- $($g.Name)  [$($g.GroupScope)/$($g.GroupCategory)] ---"
                $m | Select-Object Name, objectClass, distinguishedName | Format-Table -AutoSize
            }
        }
    }

    Section 'AD PRIVILEGED GROUPS' {
        foreach ($n in 'Domain Admins','Enterprise Admins','Schema Admins','Administrators',
                       'Account Operators','Backup Operators','Server Operators','Print Operators',
                       'DnsAdmins','Group Policy Creator Owners','Cert Publishers','Protected Users') {
            $m = Get-ADGroupMember -Identity $n -ErrorAction SilentlyContinue
            "--- $n ---"
            if ($m) { $m | Select-Object Name, objectClass | Format-Table -AutoSize } else { '(empty or not present)' }
        }
    }

    Section 'AD COMPUTERS' {
        Get-ADComputer -Filter * -Properties OperatingSystem, OperatingSystemVersion, Description,
            LastLogonDate, IPv4Address, whenCreated, Enabled |
            Select-Object Name, Enabled, OperatingSystem, IPv4Address, Description,
                whenCreated, DistinguishedName | Sort-Object Name | Format-Table -AutoSize
    }

    Section 'AD PASSWORD & LOCKOUT POLICY' {
        'DEFAULT DOMAIN POLICY:'
        Get-ADDefaultDomainPasswordPolicy | Format-List
        ''
        'FINE-GRAINED PASSWORD POLICIES (PSOs):'
        $psos = Get-ADFineGrainedPasswordPolicy -Filter *
        if ($psos) {
            $psos | Select-Object Name, Precedence, MinPasswordLength, ComplexityEnabled,
                PasswordHistoryCount, MinPasswordAge, MaxPasswordAge, LockoutThreshold,
                LockoutDuration, AppliesTo | Format-List
        } else { '(none defined)' }
        ''
        'net accounts:'; net accounts /domain
    }

    Section 'AD TRUSTS / SITES / REPLICATION' {
        'TRUSTS:';  Get-ADTrust -Filter * | Select-Object Name, Direction, TrustType, IntraForest | Format-Table -AutoSize
        'SITES:';   Get-ADReplicationSite -Filter * | Select-Object Name, Description | Format-Table -AutoSize
        'SUBNETS:'; Get-ADReplicationSubnet -Filter * | Select-Object Name, Site | Format-Table -AutoSize
        'DCs:';     Get-ADDomainController -Filter * | Select-Object Name, Site, IPv4Address,
                        IsGlobalCatalog, IsReadOnly, OperatingSystem, OperationMasterRoles | Format-List
    }

    Section 'AD SECURITY OBSERVATIONS' {
        'Accounts with AdminCount=1 (currently or formerly privileged):'
        Get-ADUser -Filter { AdminCount -eq 1 } -Properties AdminCount | Select-Object Name | Format-Table -AutoSize
        'Accounts with an SPN (Kerberoastable):'
        Get-ADUser -Filter * -Properties ServicePrincipalName |
            Where-Object ServicePrincipalName | Select-Object Name, ServicePrincipalName | Format-Table -AutoSize
        'PasswordNeverExpires:'
        Get-ADUser -Filter { PasswordNeverExpires -eq $true } | Select-Object Name | Format-Table -AutoSize
        'PasswordNotRequired:'
        Get-ADUser -Filter { PasswordNotRequired -eq $true } | Select-Object Name | Format-Table -AutoSize
        'Disabled accounts:'
        Search-ADAccount -AccountDisabled | Select-Object Name, ObjectClass | Format-Table -AutoSize
        'Locked out accounts:'
        Search-ADAccount -LockedOut | Select-Object Name | Format-Table -AutoSize
        'Objects with a Description or Info set (exam answers often hide here):'
        Get-ADObject -Filter { Description -like "*" } -Properties Description, Info |
            Select-Object Name, ObjectClass, Description, Info | Format-Table -AutoSize -Wrap
    }

    # ---- Group Policy
    Section 'GROUP POLICY OBJECTS' {
        try { Import-Module GroupPolicy -ErrorAction Stop } catch { '[ERROR] GroupPolicy module unavailable'; return }
        Get-GPO -All | Select-Object DisplayName, GpoStatus, WmiFilter, CreationTime,
            ModificationTime, Id | Sort-Object DisplayName | Format-Table -AutoSize
        ''
        'GPO LINKS AND INHERITANCE PER CONTAINER:'
        $targets = @((Get-ADDomain).DistinguishedName)
        $targets += (Get-ADOrganizationalUnit -Filter *).DistinguishedName
        foreach ($t in $targets) {
            $inh = Get-GPInheritance -Target $t -ErrorAction SilentlyContinue
            if ($inh) {
                "TARGET: $t"
                "  InheritanceBlocked : $($inh.GpoInheritanceBlocked)"
                foreach ($l in $inh.GpoLinks) {
                    "  LINK  : {0,-40} order={1} enforced={2} enabled={3}" -f $l.DisplayName, $l.Order, $l.Enforced, $l.Enabled
                }
                foreach ($l in $inh.InheritedGpoLinks) { "  INHERITED: $($l.DisplayName)" }
            }
        }
        ''
        'WMI FILTERS:'
        Get-ADObject -Filter 'objectClass -eq "msWMI-Som"' -Properties 'msWMI-Name','msWMI-Parm1','msWMI-Parm2' |
            Select-Object @{n='Name';e={$_.'msWMI-Name'}}, @{n='Desc';e={$_.'msWMI-Parm1'}},
                          @{n='Query';e={$_.'msWMI-Parm2'}} | Format-List
    }

    # ---- DNS
    Section 'DNS SERVER' {
        if (-not (Get-Command Get-DnsServerZone -ErrorAction SilentlyContinue)) { '(DNS cmdlets not available)'; return }
        'ZONES:'
        Get-DnsServerZone | Select-Object ZoneName, ZoneType, IsDsIntegrated, IsReverseLookupZone,
            DynamicUpdate, ReplicationScope | Format-Table -AutoSize
        ''
        'RECORDS:'
        foreach ($z in Get-DnsServerZone | Where-Object { -not $_.IsAutoCreated }) {
            "--- $($z.ZoneName) ---"
            Get-DnsServerResourceRecord -ZoneName $z.ZoneName -ErrorAction SilentlyContinue |
                Select-Object HostName, RecordType,
                    @{n='Data';e={ $_.RecordData.IPv4Address, $_.RecordData.NameServer,
                                   $_.RecordData.PtrDomainName, $_.RecordData.DomainName,
                                   $_.RecordData.HostNameAlias -ne $null -join ' ' }} |
                Format-Table -AutoSize
        }
        ''
        'FORWARDERS:';  Get-DnsServerForwarder | Format-List
        'ROOT HINTS:';  Get-DnsServerRootHint | Select-Object @{n='NS';e={$_.NameServer.RecordData.NameServer}},
                            @{n='IP';e={$_.IPAddress.RecordData.IPv4Address}} | Format-Table -AutoSize
        'SETTINGS:';    Get-DnsServerSetting -All | Select-Object ListeningIPAddress, EnableDnsSec,
                            RoundRobin, LocalNetPriority | Format-List
    }

    # ---- DHCP
    Section 'DHCP SERVER' {
        if (-not (Get-Command Get-DhcpServerv4Scope -ErrorAction SilentlyContinue)) { '(DHCP cmdlets not available)'; return }
        'SCOPES:'
        Get-DhcpServerv4Scope | Select-Object ScopeId, Name, SubnetMask, StartRange, EndRange,
            LeaseDuration, State | Format-Table -AutoSize
        'SERVER-LEVEL OPTIONS:'
        Get-DhcpServerv4OptionValue | Select-Object OptionId, Name, Value | Format-Table -AutoSize
        foreach ($s in Get-DhcpServerv4Scope) {
            "--- SCOPE $($s.ScopeId) ---"
            'Options:';      Get-DhcpServerv4OptionValue -ScopeId $s.ScopeId | Select-Object OptionId, Name, Value | Format-Table -AutoSize
            'Exclusions:';   Get-DhcpServerv4ExclusionRange -ScopeId $s.ScopeId | Format-Table -AutoSize
            'Reservations:'; Get-DhcpServerv4Reservation -ScopeId $s.ScopeId | Select-Object IPAddress, ClientId, Name, Description | Format-Table -AutoSize
            'Leases:';       Get-DhcpServerv4Lease -ScopeId $s.ScopeId | Select-Object IPAddress, HostName, ClientId, AddressState | Format-Table -AutoSize
        }
    }
    } # end $adOk
}

# ---------------------------------------------------------------- ROLE-SPECIFIC (any machine)
if (-not $Quick) {

if (Get-Service W3SVC -ErrorAction SilentlyContinue) {
    Section 'IIS' {
        Import-Module WebAdministration -ErrorAction SilentlyContinue
        'SITES:'
        Get-Website | Select-Object Name, ID, State, PhysicalPath,
            @{n='Bindings';e={ ($_.bindings.Collection | ForEach-Object { $_.protocol + ' ' + $_.bindingInformation }) -join ' | ' }} |
            Format-List
        'APPLICATIONS:';        Get-WebApplication | Select-Object Path, PhysicalPath, ApplicationPool | Format-Table -AutoSize
        'VIRTUAL DIRECTORIES:'; Get-WebVirtualDirectory | Select-Object Path, PhysicalPath | Format-Table -AutoSize
        'APP POOLS:';           Get-ChildItem IIS:\AppPools | Select-Object Name, State, ManagedRuntimeVersion | Format-Table -AutoSize
        'SSL BINDINGS:';        Get-ChildItem IIS:\SslBindings | Format-Table -AutoSize
        ''
        'AUTHENTICATION PER SITE:'
        foreach ($site in Get-Website) {
            "--- $($site.Name) ---"
            foreach ($a in 'anonymousAuthentication','basicAuthentication','windowsAuthentication',
                           'digestAuthentication','clientCertificateMappingAuthentication') {
                $v = Get-WebConfigurationProperty -Filter "/system.webServer/security/authentication/$a" `
                        -PSPath "IIS:\Sites\$($site.Name)" -Name enabled -ErrorAction SilentlyContinue
                "  {0,-45} : {1}" -f $a, $v.Value
            }
            $ssl = Get-WebConfigurationProperty -Filter '/system.webServer/security/access' `
                      -PSPath "IIS:\Sites\$($site.Name)" -Name sslFlags -ErrorAction SilentlyContinue
            "  sslFlags (Ssl=RequireSSL, SslRequireCert=mutual)  : $($ssl.Value)"
        }
    }
}

if ((Get-Service CertSvc -ErrorAction SilentlyContinue) -or (Test-Path 'HKLM:\SYSTEM\CurrentControlSet\Services\CertSvc')) {
    Section 'AD CERTIFICATE SERVICES (CA)' {
        certutil -CAInfo
        ''
        'TEMPLATES THIS CA ISSUES:'
        if (Get-Command Get-CATemplate -ErrorAction SilentlyContinue) { Get-CATemplate | Format-Table -AutoSize }
        else { certutil -CATemplates }
        ''
        'ISSUED CERTIFICATES:'
        certutil -view -restrict "Disposition=20" -out "RequestID,Request.CommonName,Certificate.NotAfter,Certificate.Template" 2>&1 |
            Select-Object -First 80
    }
}

Section 'LOCAL CERTIFICATE STORES' {
    'LocalMachine\My (personal):'
    Get-ChildItem Cert:\LocalMachine\My | Select-Object Subject, Issuer, NotAfter, Thumbprint,
        @{n='EKU';e={($_.EnhancedKeyUsageList | ForEach-Object FriendlyName) -join ','}},
        @{n='SAN';e={($_.Extensions | Where-Object {$_.Oid.FriendlyName -eq 'Subject Alternative Name'} |
                      ForEach-Object { $_.Format($false) }) -join ' '}} | Format-List
    'LocalMachine\Root (non-Microsoft trusted roots):'
    Get-ChildItem Cert:\LocalMachine\Root |
        Where-Object { $_.Subject -notmatch 'Microsoft|VeriSign|DigiCert|GlobalSign|Baltimore|Thawte|GeoTrust|Symantec|Go Daddy|Entrust|COMODO|Sectigo|USERTrust|Starfield|AddTrust|Certum|QuoVadis|SecureTrust|Amazon|ISRG' } |
        Select-Object Subject, Issuer, NotAfter, Thumbprint | Format-List
    'CurrentUser\My:'
    Get-ChildItem Cert:\CurrentUser\My | Select-Object Subject, Issuer, NotAfter | Format-List
}

if (Get-Command Get-WsusServer -ErrorAction SilentlyContinue) {
    Section 'WSUS SERVER' {
        $w = Get-WsusServer
        $w | Select-Object Name, PortNumber, ServerProtocolVersion | Format-List
        $w.GetConfiguration() | Select-Object SyncFromMicrosoftUpdate, TargetingMode,
            LocalContentCachePath, HostBinariesOnMicrosoftUpdate | Format-List
        'COMPUTER GROUPS:'
        $w.GetComputerTargetGroups() | Select-Object Name, Id | Format-Table -AutoSize
        'CLIENTS:'
        Get-WsusComputer | Select-Object FullDomainName, IPAddress, OSDescription,
            LastSyncTime, LastReportedStatusTime | Format-Table -AutoSize
        'SUBSCRIPTION:'
        $w.GetSubscription() | Select-Object LastSynchronizationTime, SynchronizeAutomatically,
            SynchronizeAutomaticallyTimeOfDay | Format-List
    }
}

if (Get-Command Get-RemoteAccess -ErrorAction SilentlyContinue) {
    Section 'REMOTE ACCESS / VPN / NPS' {
        Get-RemoteAccess | Format-List
        Get-VpnServerConfiguration -ErrorAction SilentlyContinue | Format-List
        Get-VpnAuthProtocol -ErrorAction SilentlyContinue | Format-List
        'CONNECTED CLIENTS:'; Get-RemoteAccessConnectionStatistics -ErrorAction SilentlyContinue | Format-Table -AutoSize
        'NPS RADIUS CLIENTS:'; Get-NpsRadiusClient -ErrorAction SilentlyContinue | Format-Table -AutoSize
        'REGISTERED RADIUS SERVERS:'; netsh ras show registeredserver
    }
}

# ---------------------------------------------------------------- artefact hunt
Section 'NON-DEFAULT FOLDERS AT C:\' {
    $std = 'Program Files','Program Files (x86)','Windows','Users','PerfLogs','ProgramData',
           '$Recycle.Bin','System Volume Information','Recovery','inetpub'
    Get-ChildItem C:\ -Directory -Force | Where-Object { $_.Name -notin $std } |
        Select-Object Name, CreationTime, LastWriteTime, FullName | Format-Table -AutoSize
}

Section 'USER PROFILE CONTENT (Desktop / Documents / Downloads)' {
    # Depth-limited: a full -Recurse over C:\Users takes ~2 minutes on a real profile
    # and adds nothing -- planted exam artefacts sit at the top of these folders.
    # Use -Deep for the exhaustive sweep.
    $depth = if ($Deep) { 8 } else { 2 }
    Get-ChildItem C:\Users\*\Desktop, C:\Users\*\Documents, C:\Users\*\Downloads `
        -Recurse -Depth $depth -Force -File -ErrorAction SilentlyContinue |
        Select-Object FullName, Length, LastWriteTime | Sort-Object LastWriteTime -Descending |
        Select-Object -First 100 | Format-Table -AutoSize
}

Section 'ENCRYPTED (EFS) FILES under C:\Users' {
    # Same reasoning: depth-limited by default (a full recursive attribute scan of
    # C:\Users costs ~100s). -Deep widens it.
    $depth = if ($Deep) { 10 } else { 4 }
    $hits = Get-ChildItem C:\Users -Recurse -Depth $depth -Force -File -ErrorAction SilentlyContinue |
        Where-Object { $_.Attributes -band [IO.FileAttributes]::Encrypted }
    if ($hits) { $hits | Select-Object FullName, LastWriteTime | Format-Table -AutoSize }
    else { "(none found within depth $depth -- rerun with -Deep for an exhaustive scan)" }
}

Section 'SECURITY EVENT HIGHLIGHTS' {
    'Account management events (4720 create, 4722 enable, 4724 pwd reset, 4728/4732/4756 group add):'
    Get-WinEvent -FilterHashtable @{LogName='Security'; Id=4720,4722,4724,4726,4728,4732,4756} -MaxEvents 60 -ErrorAction SilentlyContinue |
        Select-Object TimeCreated, Id, @{n='Msg';e={($_.Message -split "`n")[0]}} | Format-Table -AutoSize
    ''
    'Failed logons (4625), latest 30:'
    Get-WinEvent -FilterHashtable @{LogName='Security'; Id=4625} -MaxEvents 30 -ErrorAction SilentlyContinue |
        Select-Object TimeCreated, @{n='Msg';e={($_.Message -split "`n")[0]}} | Format-Table -AutoSize
    ''
    'Policy change (4739 domain policy changed, 4719 audit policy changed):'
    Get-WinEvent -FilterHashtable @{LogName='Security'; Id=4739,4719} -MaxEvents 20 -ErrorAction SilentlyContinue |
        Select-Object TimeCreated, Id, @{n='Msg';e={($_.Message -split "`n")[0]}} | Format-Table -AutoSize
}

if ($Deep) {
    Section 'DEEP: recently modified files outside C:\Windows (last 60 days, top 200)' {
        Get-ChildItem C:\ -Recurse -File -Force -ErrorAction SilentlyContinue |
            Where-Object { $_.LastWriteTime -gt (Get-Date).AddDays(-60) -and
                           $_.FullName -notlike 'C:\Windows\*' -and
                           $_.FullName -notlike 'C:\Program Files*' } |
            Select-Object FullName, Length, LastWriteTime |
            Sort-Object LastWriteTime -Descending | Select-Object -First 200 | Format-Table -AutoSize
    }
    Section 'DEEP: local security policy export' {
        secedit /export /cfg "$env:TEMP\secpol.inf" | Out-Null
        Get-Content "$env:TEMP\secpol.inf"
    }
}

} # end -not Quick

# ---------------------------------------------------------------- write out
$sw.Stop()
W ''
W ("=" * 78)
W "=== END OF REPORT  (elapsed $([int]$sw.Elapsed.TotalSeconds)s)"
W ("=" * 78)

$dir = Split-Path $OutFile -Parent
if ($dir -and -not (Test-Path $dir)) { [void][IO.Directory]::CreateDirectory($dir) }
# Use raw .NET rather than Out-File: Out-File lives in Microsoft.PowerShell.Utility, which has
# been observed failing to resolve in the minimal PowerShell session vmrun creates in a guest.
# [IO.File] has no module dependency and cannot fail that way.
[IO.File]::WriteAllText($OutFile, ($lines -join "`r`n"), (New-Object Text.UTF8Encoding $true))

# companion HTML reports (much richer than text for GPO settings)
$base = [IO.Path]::ChangeExtension($OutFile, $null).TrimEnd('.')
if ($inDomain) { gpresult /h "${base}-gpresult.html" /f 2>&1 | Out-Null }
if ($isDC) {
    try {
        Import-Module GroupPolicy -ErrorAction Stop
        Get-GPOReport -All -ReportType Html -Path "${base}-gporeport.html" -ErrorAction Stop
    } catch {}
}

Write-Host ""
Write-Host "  Report written: $OutFile" -ForegroundColor Green
Write-Host "  Size: $([math]::Round((Get-Item $OutFile).Length/1KB,1)) KB   Elapsed: $([int]$sw.Elapsed.TotalSeconds)s"
Get-ChildItem "${base}-*.html" -ErrorAction SilentlyContinue | ForEach-Object {
    Write-Host "  Also wrote: $($_.FullName)"
}
Write-Host ""
