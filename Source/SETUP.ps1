
[CmdletBinding()]
param(
    [ValidateSet('Menu','SmartInstall','SmartUpdate','SkillsAll','Ponytail','Caveman','Inventory','Scan','List','Install','Stage','Update','Check','Repair','Backup','Restore','Uninstall','TokenReport','Compatibility','Search','ContentList','ContentStatus','ContentStage','Enable','Disable','ContentUpdate','InstallWsl')]
    [string]$Action='Menu',
    [ValidateSet('Normal','Smart','Ultra')][string]$CavemanMode='Smart',
    [ValidateSet('Minimal','Recommended','Token Saver','Developer','Full Stack','UI/UX Designer','Security','Enterprise','Ultimate','Custom')]
    [string]$Profile='Recommended',
    [ValidateSet('Windows','WSL')][string]$Target='Windows',
    [ValidatePattern('^[A-Za-z0-9._-]+$')][string]$Distro,
    [string[]]$Item,
    [string]$Category,
    [string]$Agent,
    [ValidateSet('Global','Project')][string]$Scope='Project',
    [string]$ProjectPath,
    [string]$StateRoot=(Join-Path ([Environment]::GetFolderPath('LocalApplicationData')) 'AI-Ultimate-Installer'),
    [string[]]$ConfigFile,
    [string]$BackupPath,
    [switch]$Replace,
    [switch]$DryRun,
    [switch]$Silent,
    [switch]$Consent,
    [switch]$IncludeOptional,
    [switch]$Online,
    [ValidateRange(1,5)][int]$Retries=2,
    [ValidatePattern('^https?://[A-Za-z0-9.-]+(?::[0-9]{1,5})?/?$')][string]$Proxy
)
$ErrorActionPreference='Stop'
if ($PSVersionTable.PSVersion -lt [version]'5.1') { throw 'PowerShell 5.1 or newer is required.' }
. (Join-Path $PSScriptRoot 'core/State.ps1')
. (Join-Path $PSScriptRoot 'core/Packages.ps1')
. (Join-Path $PSScriptRoot 'core/Content.ps1')

$script:sourceRoot=$PSScriptRoot
. (Join-Path $PSScriptRoot 'core/Smart.ps1')
. (Join-Path $PSScriptRoot 'security/Defender.ps1')
function Read-Catalog {
    $script:packages=[ordered]@{}
    foreach ($path in @('manifests/tools.json','manifests/agents.json')) {
        foreach ($entry in (Read-InstallerJson (Join-Path $PSScriptRoot $path))) {
            if ($entry.id -cnotmatch '^[a-z0-9][a-z0-9-]*$' -or $script:packages.Contains($entry.id)) { throw "Invalid or duplicate catalog ID: $($entry.id)" }
            if ($entry.source -notmatch '^https://') { throw "Invalid source for $($entry.id)" }
            foreach ($candidate in @($entry.windows,$entry.wsl) | Where-Object { $_ }) {
                if ($candidate.kind -notin @('winget','apt','npm','vscode-extension') -or $candidate.package -notmatch '^(?:@[a-zA-Z0-9._-]+/)?[a-zA-Z0-9][a-zA-Z0-9.+_-]*$') {
                    throw "Invalid provider for $($entry.id)"
                }
            }
            $script:packages.Add($entry.id,$entry)
        }
    }
    $script:profiles=Read-InstallerJson (Join-Path $PSScriptRoot 'profiles/profiles.json')
}

function Get-Selection {
    if ($Item) { return $Item }
    if ($Category) { return @($script:packages.Values | Where-Object category -eq $Category | ForEach-Object id) }
    if ($Profile -eq 'Ultimate') { return @($script:packages.Keys) }
    $script:profiles.PSObject.Properties[$Profile].Value.items
}

function Request-Consent($Description) {
    if ($DryRun -or $Consent) { return }
    if ($Silent -or !$script:interactive) { throw "Consent required for $Description. Review the dry run, then pass -Consent." }
    Confirm-MenuAction $Description
}

function Invoke-NetworkCheck {
    if (!$Online -or $DryRun) { return }
    Request-Consent 'requests to the public package registries'
    foreach ($endpoint in @('https://cdn.winget.microsoft.com/cache','https://registry.npmjs.org/')) {
        $options=@{Uri=$endpoint;Method='Head';TimeoutSec=10;UseBasicParsing=$true}
        if ($Proxy) { $options.Proxy=$Proxy }
        try {
            $response=Invoke-WebRequest @options
            [pscustomobject]@{endpoint=$endpoint; status=[int]$response.StatusCode}
        } catch {
            [pscustomobject]@{endpoint=$endpoint; status='No successful response'}
        }
    }
}

function Invoke-ContentAction([string]$Operation) {
    if ($Target -eq 'WSL' -and $Operation -in @('Enable','Disable','DisableAll','Update')) {
        throw 'Native adapter configuration is available for Windows. WSL package operations are independent.'
    }
    $registry=Import-InstallerContent -ProjectRoot $PSScriptRoot
    $adapter=$null
    if ($Agent) {
        if ($Agent -eq 'agy') { $Agent='antigravity-cli' }
        $adapter=$registry.Adapters | Where-Object id -eq $Agent | Select-Object -First 1
        if (!$adapter) { throw "Unknown adapter: $Agent" }
    }
    $params=@{
        Action=$Operation; Item=$Item; Registry=$registry; StateRoot=$StateRoot; Adapter=$adapter
        ProjectPath=$ProjectPath; Scope=$Scope; DryRun=$DryRun; Consent=($Consent -or $script:approved)
    }
    if ($Proxy) { $params.Proxy=$Proxy }
    if ($Online) { $params.Online=$true }
    if ($Category) {
        $list=@(Invoke-InstallerContent -Action List -Registry $registry -StateRoot $StateRoot)
        $selected=@($list | Where-Object category -eq $Category)
        if ($Operation -eq 'List') { return $selected }
        if (!$Item) { $params.Item=@($selected | ForEach-Object id) }
    }
    Invoke-InstallerContent @params
}

function Invoke-Action([string]$Operation) {
    $script:approved=$false
    $script:logFile=$null
    $script:wslDistro=$null
    $script:aptReady=$false
    if ($Operation -eq 'Install' -and $Profile -eq 'Ultimate' -and !$Item -and !$Category) { $Operation='Stage' }
    $targetsPackages=$Operation -in @('Install','Stage','Update','Repair','Uninstall','Check','List')
    if ($targetsPackages -and !$DryRun -and $Target -eq 'WSL') { Initialize-Wsl }
    $writes=$Operation -in @('SmartInstall','SmartUpdate','SkillsAll','Ponytail','Caveman','Install','Stage','Update','Repair','Uninstall','Backup','Restore','ContentStage','Enable','Disable','ContentUpdate','InstallWsl')
    $lock=$null
    try {
        if (($writes -or ($Operation -eq 'Search' -and $Online)) -and !$DryRun) {
            Request-Consent $Operation
            $script:approved=$true
            if ($Operation -in @('SmartInstall','SmartUpdate','SkillsAll','Ponytail','Caveman')) { Invoke-BundleScan }
        }
        Assert-InstallerPlainPath $StateRoot
        if ($writes -and !$DryRun) {
            [void][IO.Directory]::CreateDirectory($StateRoot)
            $lockPath=Join-Path $StateRoot '.lock'
            Assert-InstallerPlainPath $lockPath
            try { $lock=[IO.File]::Open($lockPath,'OpenOrCreate','ReadWrite','None') }
            catch { throw 'Could not lock the state directory. Close other installer sessions and verify permissions.' }
            $logDir=Join-Path $StateRoot 'logs'
            Assert-InstallerPlainPath $logDir
            [void][IO.Directory]::CreateDirectory($logDir)
            $script:logFile=Join-Path $logDir ((Get-Date -Format yyyyMMdd-HHmmss)+'-'+[guid]::NewGuid().ToString('N')+'.log')
            Write-InstallerLog "$Operation on $Target"
        }
        switch ($Operation) {
            Scan { Invoke-BundleScan }
            Inventory { Get-LocalInventory }
            {$_ -in @('SmartInstall','SmartUpdate','SkillsAll','Ponytail','Caveman')} { Invoke-SmartOperation $Operation }
            {$_ -in @('List','Check')} {
                if ($Operation -eq 'Check') {
                    if ($Target -eq 'Windows' -and !(Find-App 'winget.exe')) { Write-Warning 'WinGet unavailable. Obtain Microsoft App Installer before automated package operations.' }
                    Invoke-NetworkCheck | Format-Table -AutoSize
                }
                $selection=if ($Item -or $Category) { @(Get-Selection) } else { @($script:packages.Keys) }
                foreach ($id in $selection) {
                    if (!$script:packages.Contains($id)) { throw "Unknown package: $id" }
                    Get-PackageState $script:packages[$id] -Offline:($DryRun -or $Operation -eq 'List' -or !$Online)
                }
            }
            {$_ -in @('Install','Stage','Update','Repair','Uninstall')} {
                $script:ledger=Get-InstallerLedger
                if ($Operation -in @('Install','Stage')) {
                    $ids=@(Get-Selection)
                    if (!$ids.Count) { throw 'Select at least one package with -Item.' }
                    $plan=@(Get-PackagePlan $ids)
                } else {
                    $ids=if ($Item) { $Item } else {
                        @($script:ledger.entries | Where-Object {$_.target -eq $Target -and [string]$_.distro -eq [string]$script:wslDistro} | ForEach-Object id)
                    }
                    $plan=@(Get-PackagePlan $ids | Where-Object id -in $ids)
                    if ($Operation -eq 'Uninstall') { [array]::Reverse($plan) }
                }
                if ($Operation -in @('Update','Repair','Uninstall') -and !$DryRun -and $plan.Count) { New-InstallerBackup -SelectedFiles @() }
                if ($Operation -eq 'Uninstall' -and !$Item -and $Target -eq 'Windows') { Invoke-ContentAction DisableAll }
                if ($Operation -eq 'Stage' -and $Profile -eq 'Ultimate' -and !$Item -and !$Category -and $Target -eq 'Windows') {
                    $contentRegistry=Import-InstallerContent -ProjectRoot $PSScriptRoot
                    $bundled=@($contentRegistry.Items | Where-Object availability -eq 'bundled' | ForEach-Object id)
                    foreach ($staged in (Invoke-InstallerContent -Action Stage -Item $bundled -Registry $contentRegistry -StateRoot $StateRoot -DryRun:$DryRun)) {
                        "Stage content $($staged.Id) [$($staged.State)]"
                    }
                }
                if ($plan.Count) { Invoke-PackagePlan $plan $Operation }
                else { 'No managed packages selected.' }
            }
            Backup { New-InstallerBackup }
            Restore { Restore-InstallerBackup }
            TokenReport { Get-Content -LiteralPath (Join-Path $PSScriptRoot 'reports/TOKEN-OPTIMIZATION.md') -Encoding UTF8 }
            Compatibility { Get-Content -LiteralPath (Join-Path $PSScriptRoot 'reports/COMPATIBILITY.md') -Encoding UTF8 }
            Search { Invoke-ContentAction Search }
            ContentList { Invoke-ContentAction List }
            ContentStatus { Invoke-ContentAction Status }
            ContentStage { Invoke-ContentAction Stage }
            Enable { Invoke-ContentAction Enable }
            Disable { Invoke-ContentAction Disable }
            ContentUpdate { Invoke-ContentAction Update }
            InstallWsl {
                $distribution=if ($Distro) { $Distro } else { 'Ubuntu' }
                if ($DryRun) { "Would run wsl --install -d $distribution --no-launch"; break }
                if ((Invoke-Native wsl.exe @('--install','-d',$distribution,'--no-launch')).code -ne 0) {
                    throw 'WSL setup failed. See Microsoft WSL installation guidance for elevation, version and reboot requirements.'
                }
                'WSL setup command completed. Restart if prompted, then launch and initialize the distribution.'
            }
        }
    } finally {
        if ($lock) { $lock.Dispose() }
    }
}

try {
    if ($Action -ne 'Search') { $Item=@($Item -split ',' | ForEach-Object { $_.Trim() } | Where-Object { $_ }) }
    $StateRoot=[IO.Path]::GetFullPath($StateRoot)
    if ($ProjectPath) { $ProjectPath=[IO.Path]::GetFullPath($ProjectPath) }
    $ConfigFile=@($ConfigFile | Where-Object { $_ } | ForEach-Object { [IO.Path]::GetFullPath($_) } | Select-Object -Unique)
    if ($BackupPath) { $BackupPath=[IO.Path]::GetFullPath($BackupPath) }
    if ($Agent -eq 'agy') { $Agent='antigravity-cli' }
    if ($Action -ne 'Search') { $Item=@($Item | ForEach-Object { if ($_ -eq 'agy') {'antigravity-cli'} else {$_} }) }
    Refresh-InstallerPath
    Read-Catalog
    if ($Action -eq 'Menu') {
        if ($Silent) { throw 'Choose a specific action when using -Silent.' }
        . (Join-Path $PSScriptRoot 'core/Menu.ps1')
        if ([Console]::IsInputRedirected) { [Console]::InputEncoding=[Text.UTF8Encoding]::new($false) }
        if ([Console]::IsOutputRedirected) { [Console]::OutputEncoding=[Text.UTF8Encoding]::new($false) }
        Show-Menu
    } else { Invoke-Action $Action }
} catch {
    [Console]::Error.WriteLine($_.Exception.Message)
    exit 1
}
