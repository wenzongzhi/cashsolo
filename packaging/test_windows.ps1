# Disposable hosted runner only. Opt into the LAN task on the second install.
param([switch]$TestLan)
$ErrorActionPreference='Stop'
$packages=@(Get-Item dist/cashsolo_*_windows_x64.exe)
if ($packages.Count -ne 1) { throw 'Expected one CashSolo installer' }
$package=$packages[0].FullName
$data=Join-Path $env:ProgramData 'CashSolo'
if (Test-Path -LiteralPath $data) { throw 'Expected clean runner' }
$app=Join-Path $env:ProgramFiles 'CashSolo'
function Invoke-SetupSmoke([string]$File, [switch]$Lan) {
    $options=@('/VERYSILENT','/SUPPRESSMSGBOXES','/NORESTART')
    if ($Lan) { $options += '/TASKS=lan' }
    $process=Start-Process -FilePath $File -ArgumentList $options -WindowStyle Hidden -Wait -PassThru
    if ($process.ExitCode -ne 0) { throw 'Installer failed' }
}
foreach ($round in 1,2) {
    $enableLan=$TestLan -and $round -eq 2
    Invoke-SetupSmoke $package -Lan:$enableLan
    if ($TestLan) {
        $rule=Get-NetFirewallRule -Name 'CashSolo-LAN' -ErrorAction SilentlyContinue
        if (-not $enableLan -and $rule) { throw 'LAN rule must be opt-in' }
        if ($enableLan) {
            if (-not $rule -or $rule.DisplayName -ne 'CashSolo LAN' -or $rule.Profile -ne 'Private' -or
                $rule.Direction -ne 'Inbound' -or $rule.Action -ne 'Allow' -or $rule.Enabled -ne 'True') { throw 'Incorrect LAN rule' }
            $filter=$rule | Get-NetFirewallPortFilter
            if ($filter.Protocol -ne 'TCP' -or (($filter.LocalPort | Sort-Object) -join ',') -ne '3333,8000') { throw 'Incorrect LAN ports' }
            if ((($rule | Get-NetFirewallAddressFilter).RemoteAddress -join ',') -ne 'LocalSubnet') { throw 'Incorrect LAN scope' }
            if (($rule | Get-NetFirewallApplicationFilter).Program -ne "$app\cashsolo.exe") { throw 'Incorrect LAN executable' }
        }
    }
    if (-not (Test-Path -LiteralPath "$app\unins000.exe")) { throw 'Missing uninstaller' }
    & "$app\cashsolo.exe" status
    if ($LASTEXITCODE -ne 0) { throw 'Service failure' }
    Invoke-RestMethod http://127.0.0.1:8000/healthz
    Invoke-RestMethod http://127.0.0.1:8001/admin/api/v1/setup/status
    foreach ($name in 'CashSoloCore','CashSoloWeb') {
        $svc=Get-CimInstance Win32_Service -Filter "Name='$name'"
        if ($svc.State -ne 'Running' -or $svc.StartMode -ne 'Auto' -or $svc.StartName -ne "NT SERVICE\$name") { throw 'Service identity failure' }
        if ($svc.PathName -ne ('"' + (Join-Path $app "$name.exe") + '"')) { throw 'Incorrect service path quoting' }
    }
    if (-not (Get-Acl "$data\shared").AreAccessRulesProtected) { throw 'Unprotected IPC directory' }
    Restart-Service CashSoloWeb
    if ((Get-Service CashSoloCore).Status -ne 'Running') { throw 'Core interrupted' }
}
Invoke-SetupSmoke "$app\unins000.exe"
if (-not (Test-Path -LiteralPath "$data\web\web.db")) { throw 'Uninstall destroyed data' }
if (Get-Service -Name CashSoloCore,CashSoloWeb -ErrorAction SilentlyContinue) { throw 'Services remain' }
if ($TestLan -and (Get-NetFirewallRule -Name 'CashSolo-LAN' -ErrorAction SilentlyContinue)) { throw 'LAN rule remains' }
