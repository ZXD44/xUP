
$ErrorActionPreference='Stop'
$repo=Split-Path $PSScriptRoot -Parent
$root=Join-Path ([IO.Path]::GetTempPath()) ('ai-ultimate-tests-'+[guid]::NewGuid().ToString('N'))
[void][IO.Directory]::CreateDirectory($root)
$runner=Join-Path $PSHOME $(if ($PSVersionTable.PSVersion.Major -eq 5) {'powershell.exe'} else {'pwsh.exe'})
$setup=Join-Path $repo 'SETUP.ps1'
$script:count=0

function Assert-Test([bool]$Condition,[string]$Message) {
    if (!$Condition) { throw $Message }
    $script:count++
    "PASS $Message"
}

function Run-Setup([string[]]$Arguments) {
    $ErrorActionPreference='Continue'
    $PSNativeCommandUseErrorActionPreference=$false
    $out=& $runner -NoProfile -File $setup @Arguments 2>&1 | Out-String
    [pscustomobject]@{ code=$LASTEXITCODE; text=$out }
}

foreach ($path in (Get-ChildItem -LiteralPath $repo -Recurse -File -Filter '*.ps1')) {
    $tokens=$null
    $parseErrors=$null
    [void][Management.Automation.Language.Parser]::ParseFile($path.FullName,[ref]$tokens,[ref]$parseErrors)
    Assert-Test (!$parseErrors) "PowerShell parses $($path.Name)"
}

$state=Join-Path $root 'state'
$result=Run-Setup @('-Action','Install','-DryRun','-Profile','Recommended','-StateRoot',$state)
Assert-Test ($result.code -eq 0 -and $result.text -match 'codex' -and !(Test-Path -LiteralPath $state)) 'Recommended dry run makes no state directory'
$result=Run-Setup @('-Action','Install','-DryRun','-Target','WSL','-Item','codex','-StateRoot',$state)
Assert-Test ($result.code -eq 0 -and $result.text -match '@openai/codex' -and $result.text -match 'Install node') 'WSL plan resolves Linux Node dependency offline'
$result=Run-Setup @('-Action','Install','-DryRun','-Profile','Ultimate','-StateRoot',$state)
Assert-Test ($result.code -eq 0 -and $result.text -match 'Stage' -and $result.text -match 'static-artifact-review') 'Ultimate dry run stages rather than enables content'
$result=Run-Setup @('-Action','Check','-DryRun','-Item','git','-StateRoot',$state)
Assert-Test ($result.code -eq 0 -and $result.text -match 'git') 'Local package check returns package status'
$result=Run-Setup @('-Action','Enable','-Item','static-artifact-review','-Agent','codex','-ProjectPath',$root,'-DryRun','-StateRoot',$state)
Assert-Test ($result.code -eq 0 -and $result.text -match 'WouldEnable' -and !(Test-Path -LiteralPath (Join-Path $root '.agents'))) 'CLI selects the Codex adapter and previews the defensive skill'
$result=Run-Setup @('-Action','Install','-Silent','-Item','git','-StateRoot',$state)
Assert-Test ($result.code -ne 0 -and $result.text -match 'Consent required' -and !(Test-Path -LiteralPath $state)) 'Unattended mutation needs prior consent'
$result=Run-Setup @('-Action','Install','-DryRun','-Item','not-a-package','-StateRoot',$state)
Assert-Test ($result.code -ne 0 -and $result.text -match 'Unknown package') 'Unknown package exits with a useful error'

$config=Join-Path $root 'app config.txt'
[IO.File]::WriteAllText($config,'original')
$backup=Run-Setup @('-Action','Backup','-Consent','-StateRoot',$state,'-ConfigFile',$config)
Assert-Test ($backup.code -eq 0 -and $backup.text -match 'Backup saved') 'Explicit configuration backup succeeds'
$snapshot=(Get-ChildItem -LiteralPath (Join-Path $state 'backups') -Directory | Select-Object -First 1).FullName
[IO.File]::WriteAllText($config,'user edit')
$restoreArgs=@('-Action','Restore','-Consent','-StateRoot',$state,'-BackupPath',$snapshot,'-ConfigFile',$config)
$restore=Run-Setup $restoreArgs
Assert-Test ($restore.code -ne 0 -and [IO.File]::ReadAllText($config) -eq 'user edit') 'Restore preserves an occupied file without Replace'
$restore=Run-Setup ($restoreArgs+'-Replace')
Assert-Test ($restore.code -eq 0 -and [IO.File]::ReadAllText($config) -eq 'original') 'Restore replaces an explicitly selected file from a validated snapshot'
$payload=Get-ChildItem -LiteralPath $snapshot -Filter 'config-*.bin' | Select-Object -First 1
[IO.File]::WriteAllText($payload.FullName,'tampered')
$restore=Run-Setup ($restoreArgs+'-Replace')
Assert-Test ($restore.code -ne 0 -and $restore.text -match 'integrity' -and [IO.File]::ReadAllText($config) -eq 'original') 'Restore rejects corrupted snapshots before mutation'

Push-Location -LiteralPath (Join-Path $repo 'launchers')
try {
    foreach ($launch in @('INSTALL','UPDATE','CHECK','REPAIR','BACKUP','RESTORE','UNINSTALL')) {
        $argsList=@('-DryRun','-StateRoot',$state)
        if ($launch -eq 'INSTALL') { $argsList=@('-Action','Check')+$argsList }
        if ($launch -in @('INSTALL','CHECK')) { $argsList+=@('-Item','git') }
        if ($launch -eq 'RESTORE') {
            $good=(Get-ChildItem -LiteralPath (Join-Path $state 'backups') -Directory | Where-Object FullName -ne $snapshot | Select-Object -First 1).FullName
            $argsList+=@('-BackupPath',$good,'-ConfigFile',$config,'-Replace')
        }
        $launchOutput=& "$launch.bat".Insert(0,'.\') @argsList 2>&1 | Out-String
        if ($LASTEXITCODE -ne 0) { throw "$launch.bat failed: $launchOutput" }
        Assert-Test $true "$launch.bat runs through its dry-run entry point"
    }
    '00' | & .\INSTALL.bat -Action Menu -DryRun -StateRoot $state | Out-Null
    Assert-Test ($LASTEXITCODE -eq 0) 'Terminal menu renders and exits via option 00'
} finally { Pop-Location }

. (Join-Path $repo 'core/State.ps1')
. (Join-Path $repo 'core/Packages.ps1')
$Target='Windows'
$StateRoot=$state
$IncludeOptional=$false
$Retries=1
$DryRun=$false
$script:ledger=Get-InstallerLedger
$script:tracked=@{ existing='1.0.0' }
$script:events=[Collections.Generic.List[string]]::new()
$script:providerFails=$false

function Refresh-InstallerPath {}
function Get-PackageState($Package,[switch]$Offline) {
    $installed=$script:tracked[$Package.id]
    $status=if ($installed) {'Installed'} else {'Missing'}
    [pscustomobject]@{status=$status;version=$installed}
}
function Invoke-PackageProvider($Package,$Provider,[string]$Operation) {
    $script:events.Add("$Operation $($Package.id)")
    if ($script:providerFails) { return @{code=1} }
    if ($Operation -eq 'Uninstall') { $script:tracked.Remove($Package.id) }
    else { $script:tracked[$Package.id]='1.0.0' }
    @{code=0}
}

$provider=@{kind='winget';package='Fixture.Valid'}
$existing=[pscustomobject]@{id='existing';name='Existing';windows=$provider;dependencies=@()}
$managed=[pscustomobject]@{id='managed';name='Managed';windows=$provider;dependencies=@()}
$failed=[pscustomobject]@{id='retry';name='Retry';windows=$provider;dependencies=@()}
$script:packages=[ordered]@{existing=$existing;managed=$managed;retry=$failed}
Invoke-PackagePlan @($existing,$managed) Install | Out-Null
Invoke-PackagePlan @($existing,$managed) Install | Out-Null
Assert-Test ($script:events.Count -eq 1 -and (Get-Receipt managed).status -eq 'managed' -and !(Get-Receipt existing)) 'Package installation is idempotent and existing packages remain unowned'
$script:providerFails=$true
$threw=$false
try { Invoke-PackagePlan @($failed) Install | Out-Null } catch { $threw=$true }
Assert-Test ($threw -and (Get-Receipt retry).status -eq 'pending') 'Failed install records an interrupted transition'
$script:providerFails=$false
$script:ledger=Get-InstallerLedger
Invoke-PackagePlan @($failed) Install | Out-Null
Assert-Test ((Get-Receipt retry).status -eq 'managed') 'Missing package resumes safely after reloading ledger'
$script:tracked['retry']='2.0.0'
$threw=$false
try { Invoke-PackagePlan @($failed) Uninstall | Out-Null } catch { $threw=$true }
Assert-Test ($threw -and $script:tracked['retry'] -eq '2.0.0') 'Removal preserves managed package with outside version change'
Invoke-PackagePlan @($managed,$existing) Uninstall | Out-Null
Assert-Test (!$script:tracked['managed'] -and $script:tracked['existing'] -eq '1.0.0') 'Removal affects only the verified managed package'
"Completed $script:count checks using fixture $root"
