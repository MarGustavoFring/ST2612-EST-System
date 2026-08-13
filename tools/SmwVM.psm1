<#
  SmwVM.psm1 — host-side vmrun harness for driving VMware Workstation guests.

      Import-Module "D:\DCDF Year 2\DCDF Y2 S1\SMW\EST Prep\tools\SmwVM.psm1" -Force

  Core idea: vmrun's runProgramInGuest does NOT return the guest's stdout, so every
  helper here redirects output to a file inside the guest and then copies it back
  to the host. That gives us real command output we can read.

  Requirements in the guest:
    * VMware Tools installed and running
    * A guest account with local Administrator rights (for elevated work)
#>

$script:VmrunCandidates = @(
    "${env:ProgramFiles(x86)}\VMware\VMware Workstation\vmrun.exe",
    "$env:ProgramFiles\VMware\VMware Workstation\vmrun.exe",
    "${env:ProgramFiles(x86)}\VMware\VMware VIX\vmrun.exe",
    "$env:ProgramFiles\VMware\VMware VIX\vmrun.exe"
)

function Get-Vmrun {
    <#  .SYNOPSIS Locate vmrun.exe.  #>
    if ($script:VmrunPath -and (Test-Path $script:VmrunPath)) { return $script:VmrunPath }
    foreach ($c in $script:VmrunCandidates) {
        if ($c -and (Test-Path $c)) { $script:VmrunPath = $c; return $c }
    }
    $cmd = Get-Command vmrun.exe -ErrorAction SilentlyContinue
    if ($cmd) { $script:VmrunPath = $cmd.Source; return $cmd.Source }
    throw "vmrun.exe not found. Install VMware Workstation or set `$script:VmrunPath manually."
}

function Invoke-Vmrun {
    <#
      .SYNOPSIS Raw vmrun invocation. Returns stdout lines; throws on non-zero exit.
      .PARAMETER AllowNonZero
        Do NOT throw on a non-zero exit code. Required for `runProgramInGuest`, which
        propagates the *guest program's* exit code -- a PowerShell script in the guest that
        emits any error record exits 1, even though it ran and wrote its output file
        perfectly well. Throwing there discards good output.
    #>
    param(
        [Parameter(ValueFromRemainingArguments)][string[]]$Args,
        [switch]$AllowNonZero
    )
    $exe = Get-Vmrun
    $out = & $exe @Args 2>&1
    $script:LastVmrunExitCode = $LASTEXITCODE
    if ($LASTEXITCODE -ne 0 -and -not $AllowNonZero) {
        throw "vmrun failed (exit $LASTEXITCODE): $($out -join "`n")"
    }
    $out
}

function Get-SmwRunningVM {
    <#  .SYNOPSIS List currently running VMs (their .vmx paths).  #>
    (Invoke-Vmrun list) | Where-Object { $_ -match '\.vmx$' }
}

function Find-SmwVM {
    <#
      .SYNOPSIS Search the filesystem for .vmx files.
      .EXAMPLE  Find-SmwVM -Root 'D:\' -Filter '*EST*'
    #>
    param(
        [string[]]$Root = @('D:\', 'C:\Users\ethan'),
        [string]$Filter = '*.vmx'
    )
    foreach ($r in $Root) {
        if (Test-Path $r) {
            Get-ChildItem -Path $r -Filter $Filter -Recurse -File -ErrorAction SilentlyContinue |
                Where-Object { $_.FullName -notmatch '\\AppData\\Local\\Temp\\' } |
                Select-Object FullName, Length, LastWriteTime
        }
    }
}

function New-SmwVMSession {
    <#
      .SYNOPSIS Create a session object bundling the vmx path, guest credentials and
                (for an encrypted VM) the VM encryption password.
      .PARAMETER VmPassword
        The VM *encryption* password -- required when the .vmx is an encrypted VM, which is
        how the ST2612 exam VM is distributed (locked until a passkey is handed out ~10 min
        before the test). This maps to vmrun's global -vp flag and is completely separate
        from the guest OS credentials (-gu/-gp).
      .EXAMPLE
        $vm = New-SmwVMSession -Vmx 'D:\exam.vmx' -User locadmin -Password '1qwer$#@!' -VmPassword '<passkey>'
    #>
    param(
        [Parameter(Mandatory)][string]$Vmx,
        [Parameter(Mandatory)][string]$User,
        [Parameter(Mandatory)][string]$Password,
        [string]$VmPassword
    )
    if (-not (Test-Path $Vmx)) { throw "VMX not found: $Vmx" }
    [pscustomobject]@{
        PSTypeName = 'Smw.VMSession'
        Vmx        = (Resolve-Path $Vmx).Path
        User       = $User
        Password   = $Password
        VmPassword = $VmPassword
    }
}

function Get-SmwBaseArgs {
    <#  .SYNOPSIS Build the standard vmrun global argument prefix for a session.
        Order matters: -T ws [-vp <vmpw>] [-gu <user> -gp <pw>]  #>
    param([Parameter(Mandatory)]$Session, [switch]$NoGuestCreds)
    $a = @('-T', 'ws')
    if ($Session.VmPassword) { $a += @('-vp', $Session.VmPassword) }
    if (-not $NoGuestCreds)  { $a += @('-gu', $Session.User, '-gp', $Session.Password) }
    $a
}

function Test-SmwVMEncrypted {
    <#  .SYNOPSIS Report whether a .vmx is an encrypted VM (needs -vp before it will start).  #>
    param([Parameter(Mandatory)][string]$Vmx)
    if (-not (Test-Path $Vmx)) { throw "VMX not found: $Vmx" }
    $txt = Get-Content $Vmx -Raw -ErrorAction SilentlyContinue
    [pscustomobject]@{
        Vmx           = $Vmx
        Encrypted     = [bool]($txt -match 'encryption\.keySafe|encryption\.data')
        EncryptionTag = ([regex]::Match($txt, 'encryption\.\w+')).Value
    }
}

function Start-SmwVM {
    param([Parameter(Mandatory)]$Session, [switch]$Nogui)
    $mode = if ($Nogui) { 'nogui' } else { 'gui' }
    $a = Get-SmwBaseArgs -Session $Session -NoGuestCreds
    Invoke-Vmrun @a start $Session.Vmx $mode
}

function Stop-SmwVM {
    param([Parameter(Mandatory)]$Session, [switch]$Hard)
    $mode = if ($Hard) { 'hard' } else { 'soft' }
    $a = Get-SmwBaseArgs -Session $Session -NoGuestCreds
    Invoke-Vmrun @a stop $Session.Vmx $mode
}

function Wait-SmwGuestReady {
    <#  .SYNOPSIS Block until VMware Tools in the guest responds (or timeout).  #>
    param([Parameter(Mandatory)]$Session, [int]$TimeoutSeconds = 300)
    $exe = Get-Vmrun
    $a   = Get-SmwBaseArgs -Session $Session
    $deadline = (Get-Date).AddSeconds($TimeoutSeconds)
    while ((Get-Date) -lt $deadline) {
        & $exe @a listProcessesInGuest $Session.Vmx *>$null
        if ($LASTEXITCODE -eq 0) { return $true }
        Start-Sleep -Seconds 5
    }
    throw "Guest did not become ready within $TimeoutSeconds seconds. Check VMware Tools and credentials."
}

function Test-SmwGuest {
    <#
      .SYNOPSIS Health check that distinguishes "VMware Tools missing" from "wrong credentials".
      .DESCRIPTION
        `listProcessesInGuest` fails identically for both causes, which makes diagnosis guesswork
        under exam pressure. `checkToolsState` needs NO guest credentials, so testing it first
        separates the two cleanly and tells you exactly which problem you have.
    #>
    param([Parameter(Mandatory)]$Session)
    $exe = Get-Vmrun
    $result = [ordered]@{
        Vmx        = $Session.Vmx
        Running    = $false
        ToolsState = $null
        ToolsOK    = $false
        CredsOK    = $false
        GuestOS    = $null
        Message    = ''
    }
    $result.Running = (Get-SmwRunningVM) -contains $Session.Vmx
    if (-not $result.Running) { $result.Message = 'VM is not running. Use Start-SmwVM.'; return [pscustomobject]$result }

    # Step 1: Tools state - no credentials involved, so a failure here is unambiguous.
    $state = (& $exe -T ws checkToolsState $Session.Vmx 2>&1 | Out-String).Trim()
    $result.ToolsState = $state
    $result.ToolsOK    = ($state -match 'running')
    if (-not $result.ToolsOK) {
        $result.Message = "VMware Tools is '$state', not running. Guest automation is unavailable - " +
                          "install/start VMware Tools, or use the manual collector (Fallback B)."
        return [pscustomobject]$result
    }

    # Step 2: credentials. Tools is confirmed up, so any failure now is definitely the credentials.
    $a = Get-SmwBaseArgs -Session $Session
    & $exe @a listProcessesInGuest $Session.Vmx *>$null
    if ($LASTEXITCODE -ne 0) {
        $result.Message = "VMware Tools is running, but the guest credentials were rejected " +
                          "('$($Session.User)'). Check the username - a domain controller often " +
                          "uses a renamed admin account. Try DOMAIN\user, user@fqdn, or .\user."
        return [pscustomobject]$result
    }
    $result.CredsOK = $true
    try {
        $os = Invoke-SmwGuestCommand -Session $Session -Command '(Get-CimInstance Win32_OperatingSystem).Caption'
        if ($os) { $result.GuestOS = $os.Trim() }
    } catch { $result.GuestOS = "(command path failed: $($_.Exception.Message))" }
    $result.Message = 'OK - guest reachable, credentials valid.'
    [pscustomobject]$result
}

function Copy-SmwToGuest {
    param(
        [Parameter(Mandatory)]$Session,
        [Parameter(Mandatory)][string]$HostPath,
        [Parameter(Mandatory)][string]$GuestPath
    )
    if (-not (Test-Path $HostPath)) { throw "Host file not found: $HostPath" }
    $a = Get-SmwBaseArgs -Session $Session
    Invoke-Vmrun @a copyFileFromHostToGuest $Session.Vmx (Resolve-Path $HostPath).Path $GuestPath
}

function Copy-SmwFromGuest {
    param(
        [Parameter(Mandatory)]$Session,
        [Parameter(Mandatory)][string]$GuestPath,
        [Parameter(Mandatory)][string]$HostPath
    )
    $dir = Split-Path $HostPath -Parent
    if ($dir -and -not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
    $a = Get-SmwBaseArgs -Session $Session
    Invoke-Vmrun @a copyFileFromGuestToHost $Session.Vmx $GuestPath $HostPath
}

function Invoke-SmwGuestCommand {
    <#
      .SYNOPSIS  Run a PowerShell command inside the guest and return its output as a string.
      .DESCRIPTION
        vmrun cannot pipe stdout back, so the command is written to a temp .ps1 in the guest,
        executed with output redirected to a temp file, and that file is copied to the host.
      .PARAMETER Elevated
        Runs via `-activeWindow -interactive`, which executes in the interactive session.
        For true elevation the guest user must be an admin AND UAC must not block it;
        the most reliable route is a guest account in Administrators with UAC admin-approval
        satisfied, or scheduling the command as SYSTEM (see -AsSystem).
      .EXAMPLE
        Invoke-SmwGuestCommand -Session $vm -Command 'Get-ADUser -Filter * | Select Name'
    #>
    param(
        [Parameter(Mandatory)]$Session,
        [Parameter(Mandatory, ParameterSetName = 'Cmd')][string]$Command,
        [Parameter(Mandatory, ParameterSetName = 'File')][string]$ScriptFile,
        [switch]$Elevated,
        [switch]$AsSystem,
        [int]$TimeoutSeconds = 900
    )

    $stamp     = [guid]::NewGuid().ToString('N').Substring(0, 8)
    $gScript   = "C:\Windows\Temp\smw_$stamp.ps1"
    $gOut      = "C:\Windows\Temp\smw_$stamp.out"
    $hostTmp   = Join-Path $env:TEMP "smw_$stamp"

    # --- stage the script into the guest
    # PREAMBLE: the minimal PowerShell session vmrun creates has been observed with module
    # autoloading broken -- Core cmdlets resolve, but anything from Microsoft.PowerShell.Utility
    # (Out-File, Select-Object, Format-*) or CimCmdlets (Get-CimInstance) throws
    # CommandNotFoundException. Verified on a Windows 10 guest 2026-07-31. Forcing autoload on
    # and explicitly importing the core module set makes guest scripts behave normally.
    $preamble = @'
$PSModuleAutoLoadingPreference = 'All'
foreach ($m in 'Microsoft.PowerShell.Management','Microsoft.PowerShell.Utility',
               'Microsoft.PowerShell.Security','CimCmdlets') {
    Import-Module $m -ErrorAction SilentlyContinue -Force
}
$ErrorActionPreference = 'Continue'

'@

    if ($PSCmdlet.ParameterSetName -eq 'File') {
        if (-not (Test-Path $ScriptFile)) { throw "Script not found: $ScriptFile" }
        $body  = [IO.File]::ReadAllText((Resolve-Path $ScriptFile).Path)
        $local = "$hostTmp.ps1"
        [IO.File]::WriteAllText($local, ($preamble + $body), (New-Object Text.UTF8Encoding $false))
        Copy-SmwToGuest -Session $Session -HostPath $local -GuestPath $gScript
        Remove-Item $local -Force -ErrorAction SilentlyContinue
    } else {
        $local = "$hostTmp.ps1"
        # UTF8 without BOM keeps PowerShell 5.x happy
        [IO.File]::WriteAllText($local, ($preamble + $Command), (New-Object Text.UTF8Encoding $false))
        Copy-SmwToGuest -Session $Session -HostPath $local -GuestPath $gScript
        Remove-Item $local -Force -ErrorAction SilentlyContinue
    }

    # --- build the runner
    # Two hard-won constraints, both verified against a live Windows 10 guest:
    #  1. Launch through cmd.exe, NEVER powershell.exe directly -- vmrun's runProgramInGuest
    #     silently fails to execute powershell.exe as the program on some guests.
    #  2. Let CMD perform the redirect (`> file 2>&1`) rather than piping to Out-File inside
    #     the guest session. Out-File lives in Microsoft.PowerShell.Utility and has been
    #     observed failing to resolve in the minimal session vmrun creates; cmd redirection
    #     is a shell primitive and always works.
    $psRun = "powershell.exe -NoProfile -ExecutionPolicy Bypass -File `"$gScript`" > `"$gOut`" 2>&1"

    $exe  = Get-Vmrun
    $argv = Get-SmwBaseArgs -Session $Session

    # If the vmrun session is ALREADY elevated there is nothing to escape, so skip the whole
    # scheduled-task dance. Observed on the EST VM 2026-08-05: the session ran as an elevated
    # SMW\estadmin (IsInRole(Administrator) = True) yet -AsSystem still threw, because schtasks
    # failed for an unrelated reason. That wrongly pushed the caller to the one-click UAC fallback.
    if ($AsSystem) {
        $probe = "([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent())" +
                 ".IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)"
        try {
            $alreadyAdmin = (Invoke-SmwGuestCommand -Session $Session -Command $probe) -match 'True'
        } catch { $alreadyAdmin = $false }
        if ($alreadyAdmin) {
            Write-Verbose 'Session is already elevated - running directly instead of via a SYSTEM task.'
            $AsSystem = $false
        }
    }

    if ($AsSystem) {
        # Run as SYSTEM via a one-shot scheduled task, to escape a UAC-filtered token.
        #
        # LIMITATION (verified on a Windows 10 guest 2026-07-31): creating a /RU SYSTEM task
        # ITSELF requires an elevated token, so this cannot bootstrap elevation from a standard
        # user context -- it is chicken-and-egg. It works only when the vmrun-launched process
        # is already elevated, which in practice means UAC is disabled in the guest or the
        # account is the built-in Administrator with admin-approval-mode off.
        # We therefore verify the task exists and FAIL FAST rather than polling for a file
        # that will never appear.
        $task     = "SMWEnum_$stamp"
        $trAction = 'cmd.exe /c ' + ($psRun -replace '"', '\"')
        $reg      = "schtasks /Create /TN $task /SC ONCE /ST 00:00 /RU SYSTEM /RL HIGHEST /F /TR `"$trAction`""

        Invoke-Vmrun @argv runProgramInGuest $Session.Vmx 'C:\Windows\System32\cmd.exe' "/c $reg" -AllowNonZero | Out-Null
        & $exe @argv runProgramInGuest $Session.Vmx 'C:\Windows\System32\cmd.exe' "/c schtasks /Query /TN $task" *>$null
        if ($LASTEXITCODE -ne 0) {
            foreach ($g in $gScript, $gOut) {
                Invoke-Vmrun @argv deleteFileInGuest $Session.Vmx $g -AllowNonZero 2>$null | Out-Null
            }
            throw ("-AsSystem failed: could not create a SYSTEM scheduled task in the guest. " +
                   "Creating one requires an already-elevated token, so this route cannot " +
                   "bootstrap elevation through UAC. Options: (1) re-run WITHOUT -AsSystem for " +
                   "non-elevated data; (2) disable UAC in the guest; (3) run " +
                   "tools\guest\Collect-SMW.ps1 manually from an elevated PowerShell inside the VM.")
        }

        Invoke-Vmrun @argv runProgramInGuest $Session.Vmx 'C:\Windows\System32\cmd.exe' "/c schtasks /Run /TN $task" -AllowNonZero | Out-Null
        # poll for the output file
        $deadline = (Get-Date).AddSeconds($TimeoutSeconds)
        do {
            Start-Sleep -Seconds 3
            & $exe @argv fileExistsInGuest $Session.Vmx $gOut *>$null
            $done = ($LASTEXITCODE -eq 0)
        } while (-not $done -and (Get-Date) -lt $deadline)
        Invoke-Vmrun @argv runProgramInGuest $Session.Vmx 'C:\Windows\System32\cmd.exe' "/c schtasks /Delete /TN $task /F" -AllowNonZero 2>$null | Out-Null
    } else {
        if ($Elevated) { $argv += @('-activeWindow', '-interactive') }
        Invoke-Vmrun @argv runProgramInGuest $Session.Vmx 'C:\Windows\System32\cmd.exe' `
            "/c $psRun" -AllowNonZero | Out-Null
    }

    # --- retrieve
    $hostOut = "$hostTmp.out"
    try {
        Copy-SmwFromGuest -Session $Session -GuestPath $gOut -HostPath $hostOut
        $text = Get-Content $hostOut -Raw -ErrorAction SilentlyContinue
    } catch {
        $text = "[ERROR] Could not retrieve guest output: $($_.Exception.Message)"
    }

    # --- clean up both sides
    foreach ($g in $gScript, $gOut) {
        Invoke-Vmrun @argv deleteFileInGuest $Session.Vmx $g 2>$null | Out-Null
    }
    Remove-Item $hostOut -Force -ErrorAction SilentlyContinue

    $text
}

function Initialize-SmwExamVM {
    <#
      .SYNOPSIS
        Extract the password-protected exam VM zip and get it ready to boot. One command.
      .DESCRIPTION
        The EST VM ships as SMW2627S1EST.zip, ZipCrypto-encrypted, ~7.5 GB compressed /
        ~14.7 GB extracted. Its files sit at the ARCHIVE ROOT (w2022ms.vmx, w2022ms.vmdk, ...)
        with no containing folder, so it MUST be extracted into a dedicated directory or it
        scatters across the destination. This function handles that, verifies the result, and
        reports whether the .vmx carries VMware encryption on top of the zip password.
      .EXAMPLE
        Initialize-SmwExamVM -Password '<from lecturer>'
      .EXAMPLE
        Initialize-SmwExamVM -Password '<pw>' -DestRoot 'D:\ExamVM' -Force
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][string]$Password,
        [string]$ZipPath  = (Join-Path $PSScriptRoot '..\SMW2627S1EST.zip'),
        [string]$DestRoot = (Join-Path $PSScriptRoot '..\ExamVM'),
        [switch]$Force
    )

    if (-not (Test-Path $ZipPath)) { throw "Zip not found: $ZipPath" }
    $ZipPath = (Resolve-Path $ZipPath).Path

    # locate a 7-Zip binary (handles ZipCrypto and AES; VMware ships 7za.exe)
    $sevenZip = @(
        'C:\Program Files\7-Zip\7z.exe',
        'C:\Program Files (x86)\7-Zip\7z.exe',
        "${env:ProgramFiles(x86)}\VMware\VMware Workstation\7za.exe",
        "$env:ProgramFiles\VMware\VMware Workstation\7za.exe"
    ) | Where-Object { Test-Path $_ } | Select-Object -First 1
    if (-not $sevenZip) { throw '7-Zip not found. Install 7-Zip, or extract manually.' }

    # space check -- need the extracted size plus headroom for the running VM
    $needBytes = 16GB
    $driveRoot = [IO.Path]::GetPathRoot((Resolve-Path (Split-Path $DestRoot -Parent) -ErrorAction SilentlyContinue).Path)
    if (-not $driveRoot) { $driveRoot = [IO.Path]::GetPathRoot($ZipPath) }
    $free = (Get-PSDrive -Name $driveRoot.TrimEnd(':\') -ErrorAction SilentlyContinue).Free
    if ($free -and $free -lt $needBytes) {
        throw ("Only {0:N1} GB free on $driveRoot; need ~16 GB to extract plus room to run." -f ($free/1GB))
    }

    if (Test-Path $DestRoot) {
        if ($Force) { Remove-Item $DestRoot -Recurse -Force }
        else {
            $existing = Get-ChildItem $DestRoot -Filter *.vmx -Recurse -ErrorAction SilentlyContinue
            if ($existing) {
                Write-Host "[!] Already extracted at $DestRoot - reusing. Use -Force to redo." -ForegroundColor Yellow
                return Get-Item $existing[0].FullName
            }
        }
    }
    New-Item -ItemType Directory -Path $DestRoot -Force | Out-Null
    $DestRoot = (Resolve-Path $DestRoot).Path

    Write-Host "[*] Extracting (~14.7 GB, expect several minutes)..." -ForegroundColor Cyan
    $sw = [Diagnostics.Stopwatch]::StartNew()
    # -y assume yes, -p password, -o output dir (no space after -o)
    & $sevenZip x $ZipPath "-p$Password" "-o$DestRoot" -y 2>&1 | ForEach-Object {
        if ($_ -match 'Wrong password|Data Error|ERROR') { Write-Host "    $_" -ForegroundColor Red }
    }
    $sw.Stop()

    $vmx = Get-ChildItem $DestRoot -Filter *.vmx -Recurse -ErrorAction SilentlyContinue | Select-Object -First 1
    if (-not $vmx) {
        throw ("Extraction produced no .vmx. Most likely the password is wrong. " +
               "Re-run with the correct password and -Force.")
    }

    $vmdk = Get-ChildItem $DestRoot -Filter *.vmdk -Recurse | Measure-Object -Property Length -Sum
    Write-Host ("[+] Extracted in {0:N0}s -> {1}" -f $sw.Elapsed.TotalSeconds, $vmx.FullName) -ForegroundColor Green
    Write-Host ("    VMDK total: {0:N2} GB" -f ($vmdk.Sum/1GB))

    $enc = Test-SmwVMEncrypted -Vmx $vmx.FullName
    if ($enc.Encrypted) {
        Write-Host "[!] The .vmx is ALSO VMware-encrypted - you will need the VM encryption password too." -ForegroundColor Yellow
        Write-Host "    Pass it as: New-SmwVMSession ... -VmPassword '<passkey>'"
    } else {
        Write-Host "[+] .vmx is NOT VMware-encrypted - no -VmPassword needed." -ForegroundColor Green
    }

    Write-Host ""
    Write-Host "NEXT:" -ForegroundColor Cyan
    Write-Host "  `$vm = New-SmwVMSession -Vmx '$($vmx.FullName)' -User 'dcadmin' -Password '1qwer`$#@!'"
    Write-Host "  Start-SmwVM -Session `$vm; Wait-SmwGuestReady -Session `$vm; Test-SmwGuest -Session `$vm"
    Write-Host ""
    Get-Item $vmx.FullName
}

function Invoke-SmwCollectElevated {
    <#
      .SYNOPSIS
        Fully-elevated collection with exactly one click from the user.
      .DESCRIPTION
        vmrun cannot obtain an elevated token by itself (creating a SYSTEM task to escape UAC
        itself requires elevation). This function works around that with the minimum possible
        human involvement:
          1. stages Collect-SMW.ps1 + RunMe-Elevated.cmd into the guest,
          2. launches the .cmd in the guest's interactive session, which raises a UAC prompt,
          3. the user clicks "Yes" ONCE on the VM's screen,
          4. polls for the report and copies it back to the host automatically.
        Nothing is installed and no security setting is changed in the guest.
      .EXAMPLE
        Invoke-SmwCollectElevated -Session $vm
    #>
    param(
        [Parameter(Mandatory)]$Session,
        [string]$OutDir = (Join-Path $PSScriptRoot '..\exam\evidence'),
        [switch]$Deep,
        [switch]$Quick,
        [int]$TimeoutSeconds = 600
    )

    $collector = Join-Path $PSScriptRoot 'guest\Collect-SMW.ps1'
    $launcher  = Join-Path $PSScriptRoot 'guest\RunMe-Elevated.cmd'
    foreach ($f in $collector, $launcher) {
        if (-not (Test-Path $f)) { throw "Missing required file: $f" }
    }
    if (-not (Test-Path $OutDir)) { New-Item -ItemType Directory -Path $OutDir -Force | Out-Null }
    $OutDir = (Resolve-Path $OutDir).Path

    $exe  = Get-Vmrun
    $argv = Get-SmwBaseArgs -Session $Session

    Write-Host "[*] Staging collector + elevated launcher into the guest..." -ForegroundColor Cyan
    Copy-SmwToGuest -Session $Session -HostPath $collector -GuestPath 'C:\Windows\Temp\Collect-SMW.ps1'
    Copy-SmwToGuest -Session $Session -HostPath $launcher  -GuestPath 'C:\Windows\Temp\RunMe-Elevated.cmd'

    # remove any stale report so we don't retrieve a previous run
    Invoke-Vmrun @argv deleteFileInGuest $Session.Vmx 'C:\SMW-ENUM.txt' -AllowNonZero 2>$null | Out-Null

    $flags = @(); if ($Deep) { $flags += '-Deep' }; if ($Quick) { $flags += '-Quick' }

    Write-Host ""
    Write-Host "  ==> LOOK AT THE VM WINDOW NOW AND CLICK 'YES' ON THE UAC PROMPT" -ForegroundColor Yellow
    Write-Host ""

    Invoke-Vmrun @argv runProgramInGuest $Session.Vmx -activeWindow -interactive `
        'C:\Windows\System32\cmd.exe' "/c C:\Windows\Temp\RunMe-Elevated.cmd $($flags -join ' ')" `
        -AllowNonZero | Out-Null

    Write-Host "[*] Waiting for the report (up to $TimeoutSeconds s)..." -ForegroundColor Cyan
    $deadline = (Get-Date).AddSeconds($TimeoutSeconds)
    $found = $false
    do {
        Start-Sleep -Seconds 5
        & $exe @argv fileExistsInGuest $Session.Vmx 'C:\SMW-ENUM.txt' *>$null
        $found = ($LASTEXITCODE -eq 0)
    } while (-not $found -and (Get-Date) -lt $deadline)

    if (-not $found) {
        throw ("Timed out waiting for C:\SMW-ENUM.txt. Either the UAC prompt was not accepted, " +
               "or the collector failed. Check the VM's screen.")
    }

    $stamp  = Get-Date -Format 'yyyyMMdd-HHmmss'
    $vmName = [IO.Path]::GetFileNameWithoutExtension($Session.Vmx)
    $dest   = Join-Path $OutDir "$vmName-$stamp-ELEVATED.txt"
    Copy-SmwFromGuest -Session $Session -GuestPath 'C:\SMW-ENUM.txt' -HostPath $dest

    foreach ($extra in 'SMW-ENUM-gpresult.html', 'SMW-ENUM-gporeport.html') {
        $suffix = $extra -replace '^SMW-ENUM-', ''
        try {
            Copy-SmwFromGuest -Session $Session -GuestPath "C:\$extra" `
                -HostPath (Join-Path $OutDir "$vmName-$stamp-$suffix")
        } catch {}
    }

    Write-Host "[+] Elevated report saved: $dest" -ForegroundColor Green
    Get-Item $dest
}

function Install-SmwRSAT {
    <#
      .SYNOPSIS  Install the RSAT Active Directory PowerShell tools in the guest if missing.
      .DESCRIPTION
        Needed when the target is a member server or client without the ActiveDirectory module.
        NOTE: this CHANGES the guest. Ethan confirmed installation is acceptable provided it does
        not affect the answers -- adding management tools does not alter AD/GPO/DNS configuration.
        Always report that you did it. Requires internet access in the guest for the client path.
      .EXAMPLE  Install-SmwRSAT -Session $vm
    #>
    param([Parameter(Mandatory)]$Session)

    $cmd = @'
$r = [ordered]@{ Before = $null; Action = $null; After = $null; Error = $null }
$r.Before = [bool](Get-Module -ListAvailable ActiveDirectory)
if ($r.Before) { $r.Action = 'already present' }
else {
  try {
    if (Get-Command Install-WindowsFeature -ErrorAction SilentlyContinue) {
      # Windows Server
      $r.Action = 'Install-WindowsFeature RSAT-AD-PowerShell'
      Install-WindowsFeature RSAT-AD-PowerShell -ErrorAction Stop | Out-Null
    } else {
      # Windows 10/11 client
      $r.Action = 'Add-WindowsCapability Rsat.ActiveDirectory'
      Get-WindowsCapability -Online -Name 'Rsat.ActiveDirectory*' |
        Where-Object State -ne 'Installed' |
        ForEach-Object { Add-WindowsCapability -Online -Name $_.Name -ErrorAction Stop | Out-Null }
    }
  } catch { $r.Error = $_.Exception.Message }
}
$r.After = [bool](Get-Module -ListAvailable ActiveDirectory)
[pscustomobject]$r | Format-List
'@
    Invoke-SmwGuestCommand -Session $Session -Command $cmd -AsSystem
}

function Invoke-SmwEvidence {
    <#
      .SYNOPSIS  Run a command in the guest and capture clean, transcribable evidence.
      .DESCRIPTION
        Built for exam questions of the form "perform X and show the output" or
        "what does command Y return". Returns the command and its output together, trims
        console noise, and appends the pair to exam/evidence/evidence-log.md so every
        answer can be traced back to what actually produced it.
      .PARAMETER Label
        Short description used as the heading in the evidence log (e.g. 'Q7 domain admins').
      .EXAMPLE
        Invoke-SmwEvidence -Session $vm -Label 'Q3 password policy' `
          -Command 'Get-ADDefaultDomainPasswordPolicy | Format-List'
    #>
    param(
        [Parameter(Mandatory)]$Session,
        [Parameter(Mandatory)][string]$Command,
        [string]$Label = 'evidence',
        [string]$EvidenceDir = (Join-Path $PSScriptRoot '..\exam\evidence'),
        [switch]$AsSystem
    )

    $raw = Invoke-SmwGuestCommand -Session $Session -Command $Command -AsSystem:$AsSystem

    # trim leading/trailing blank lines and trailing whitespace, keep internal structure
    $clean = ($raw -split "`r?`n" |
        ForEach-Object { $_.TrimEnd() }) -join "`n"
    $clean = $clean -replace '^(\s*\n)+', '' -replace '(\n\s*)+$', ''

    if (-not (Test-Path $EvidenceDir)) { New-Item -ItemType Directory -Path $EvidenceDir -Force | Out-Null }
    $log = Join-Path $EvidenceDir 'evidence-log.md'
    $stamp = Get-Date -Format 'HH:mm:ss'

    $entry = @"

## $Label  _( $stamp )_

**Command**
``````powershell
$Command
``````

**Output**
``````
$clean
``````
"@
    Add-Content -Path $log -Value $entry -Encoding UTF8

    [pscustomobject]@{
        Label   = $Label
        Command = $Command
        Output  = $clean
        Lines   = ($clean -split "`n").Count
        LoggedTo= $log
    }
}

function Invoke-SmwCollect {
    <#
      .SYNOPSIS  Push Collect-SMW.ps1 into the guest, run it, and pull the report back.
      .EXAMPLE
        $vm = New-SmwVMSession -Vmx $vmx -User locadmin -Password '1qwer$#@!'
        Invoke-SmwCollect -Session $vm -OutDir 'D:\...\EST Prep\exam\evidence'
    #>
    param(
        [Parameter(Mandatory)]$Session,
        [string]$OutDir = (Join-Path $PSScriptRoot '..\exam\evidence'),
        [switch]$Deep,
        [switch]$Quick,
        [switch]$AsSystem,
        [int]$TimeoutSeconds = 1200
    )

    $collector = Join-Path $PSScriptRoot 'guest\Collect-SMW.ps1'
    if (-not (Test-Path $collector)) { throw "Collector not found at $collector" }
    if (-not (Test-Path $OutDir))    { New-Item -ItemType Directory -Path $OutDir -Force | Out-Null }
    $OutDir = (Resolve-Path $OutDir).Path

    Write-Host "[*] Staging collector into guest..." -ForegroundColor Cyan
    Copy-SmwToGuest -Session $Session -HostPath $collector -GuestPath 'C:\Windows\Temp\Collect-SMW.ps1'

    $flags = @()
    if ($Deep)  { $flags += '-Deep' }
    if ($Quick) { $flags += '-Quick' }
    $cmd = "& 'C:\Windows\Temp\Collect-SMW.ps1' -OutFile 'C:\Windows\Temp\SMW-ENUM.txt' $($flags -join ' ')"

    Write-Host "[*] Running collector inside guest (this can take 1-3 minutes)..." -ForegroundColor Cyan
    $null = Invoke-SmwGuestCommand -Session $Session -Command $cmd -AsSystem:$AsSystem -TimeoutSeconds $TimeoutSeconds

    $stamp  = Get-Date -Format 'yyyyMMdd-HHmmss'
    $vmName = [IO.Path]::GetFileNameWithoutExtension($Session.Vmx)
    $dest   = Join-Path $OutDir "$vmName-$stamp.txt"

    Write-Host "[*] Retrieving report..." -ForegroundColor Cyan
    Copy-SmwFromGuest -Session $Session -GuestPath 'C:\Windows\Temp\SMW-ENUM.txt' -HostPath $dest

    foreach ($extra in 'SMW-ENUM-gpresult.html', 'SMW-ENUM-gporeport.html') {
        $suffix   = $extra -replace '^SMW-ENUM-', ''
        $destHtml = Join-Path $OutDir "$vmName-$stamp-$suffix"
        try {
            Copy-SmwFromGuest -Session $Session -GuestPath "C:\Windows\Temp\$extra" -HostPath $destHtml
            Write-Host "[+] Also retrieved: $destHtml" -ForegroundColor Green
        } catch {}
    }

    Write-Host "[+] Report saved: $dest" -ForegroundColor Green
    Get-Item $dest
}

Export-ModuleMember -Function Get-Vmrun, Invoke-Vmrun, Get-SmwRunningVM, Find-SmwVM,
    New-SmwVMSession, Get-SmwBaseArgs, Test-SmwVMEncrypted, Start-SmwVM, Stop-SmwVM,
    Wait-SmwGuestReady, Test-SmwGuest, Copy-SmwToGuest, Copy-SmwFromGuest,
    Invoke-SmwGuestCommand, Invoke-SmwCollect, Invoke-SmwCollectElevated,
    Install-SmwRSAT, Invoke-SmwEvidence, Initialize-SmwExamVM
