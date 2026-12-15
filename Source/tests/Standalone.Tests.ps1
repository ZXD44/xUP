$ErrorActionPreference='Stop'
$source=Split-Path -Parent $PSScriptRoot
$release=Join-Path (Split-Path -Parent $source) 'INSTALL.bat'
$fixture=Join-Path $PSScriptRoot ('uai portable '+[guid]::NewGuid().ToString('N'))
$portable=Join-Path $fixture 'Only installer.bat'
$project=Join-Path $fixture 'sample project'
$state=Join-Path $fixture 'state'
$scratch=Join-Path $fixture 'session temp'
$originalPath=$env:Path
$originalHermes=$env:HERMES_HOME
$originalTemp=$env:TEMP
$previousOutput=[Console]::OutputEncoding
$OutputEncoding=[Text.UTF8Encoding]::new($false)
[void][IO.Directory]::CreateDirectory($fixture)
Copy-Item -LiteralPath $release -Destination $portable
[void][IO.Directory]::CreateDirectory($scratch)
[void][IO.Directory]::CreateDirectory($project)

function Invoke-PortableFixture {
    param([string[]]$Options,[string]$Pattern,[string[]]$Answers,[switch]$ExpectFailure)
    $ErrorActionPreference='Continue'
    $PSNativeCommandUseErrorActionPreference=$false
    if ($Answers) { $output=$Answers | & $portable @Options 2>&1 | Out-String }
    else { $output=& $portable @Options 2>&1 | Out-String }
    if (($LASTEXITCODE -ne 0) -ne [bool]$ExpectFailure -or $output -notmatch $Pattern) {
        throw "Unexpected standalone result for $Options - $output"
    }
    if (@([IO.Directory]::EnumerateFileSystemEntries($scratch) | Where-Object { [IO.Path]::GetFileName($_) -like 'AI-Ultimate-*' }).Count) {
        throw 'Session files remain after exit.'
    }
    "PASS $Options"
}

try {
    $env:TEMP=$scratch
    $env:Path="$fixture;$env:Path"
    $env:HERMES_HOME=Join-Path $HOME ('hermes-test-'+[guid]::NewGuid().ToString('N'))
    [IO.File]::WriteAllText((Join-Path $fixture 'hermes.cmd'),'exit /b 1')
    [Console]::OutputEncoding=$OutputEncoding
    Invoke-PortableFixture -Options @() -Answers @('00') -Pattern '\[2\] ถอนรายการ'
    Invoke-PortableFixture -Options @('-DryRun','-StateRoot',$state) -Answers @('8','01','18','00','00') -Pattern 'ติดตั้ง codex[\s\S]+ไม่มีแพ็กเกจ'
    Invoke-PortableFixture -Options @('-DryRun','-StateRoot',$state) -Answers @('8','07','2','focused-debugging','codex',$project,'20','23','2','00','00') -Pattern 'จะเปิดใช้งาน\s+focused-debugging[\s\S]+codex\s+สกิล \(ผู้ใช้\)[\s\S]+ติดตั้ง git'
    Invoke-PortableFixture -Options @('-Action','Inventory','-StateRoot',$state) -Pattern 'hermes\s+name\s*:\s*Hermes Agent\s+status\s*:\s*Detected'
    Invoke-PortableFixture -Options @('-Action','Enable','-Agent','hermes','-Scope','Global','-Item','ponytail','-DryRun','-StateRoot',$state) -Pattern 'ponytail\s+WouldEnable'
    if (Test-Path -LiteralPath $env:HERMES_HOME) { throw 'Hermes preview wrote files.' }
    if (Test-Path -LiteralPath $state) { throw 'Dry run created persistent state.' }
    Invoke-PortableFixture -Options @('-Action','Install','-Profile','Token Saver','-DryRun','-StateRoot',$state) -Pattern 'Stage|Install rtk'
    Invoke-PortableFixture -Options @('-Action','Install','-Item','bad-package','-DryRun','-StateRoot',$state) -Pattern 'Unknown package' -ExpectFailure
    Invoke-PortableFixture -Options @('-Action','Enable','-Item','focused-debugging','-Agent','codex','-ProjectPath',$project,'-Consent','-StateRoot',$state) -Pattern 'Enabled'
    $managed=Join-Path $project '.agents/skills/focused-debugging/SKILL.md'
    if (![IO.File]::Exists($managed)) { throw 'Missing fixture skill.' }
    $existing=Join-Path $project 'AGENTS.md'
    [IO.File]::WriteAllText($existing,'existing user file')
    Invoke-PortableFixture -Options @('-StateRoot',$state) -Answers @('2','NO','00') -Pattern 'จะปิดใช้งาน[\s\S]+ยกเลิกแล้ว'
    if (![IO.File]::Exists($managed)) { throw 'Cancelled removal affected the fixture.' }
    Invoke-PortableFixture -Options @('-StateRoot',$state) -Answers @('2','ยืนยัน','00') -Pattern 'ปิดใช้งานแล้ว'
    if ([IO.File]::Exists($managed) -or [IO.File]::ReadAllText($existing) -ne 'existing user file') { throw 'Incorrect content removal.' }
    $text=[IO.File]::ReadAllText($portable)
    $offset=$text.LastIndexOf('::UAI-ARCHIVE')+'::UAI-ARCHIVE'.Length+2
    $changed=if ($text[$offset] -eq 'A') { 'B' } else { 'A' }
    [IO.File]::WriteAllText($portable,$text.Remove($offset,1).Insert($offset,$changed),[Text.Encoding]::ASCII)
    Invoke-PortableFixture -Options @('-Action','List') -Pattern 'SHA-256 verification' -ExpectFailure
    'Standalone fixture passed.'
} finally {
    [Console]::OutputEncoding=$previousOutput
    $env:Path=$originalPath
    $env:HERMES_HOME=$originalHermes
    $env:TEMP=$originalTemp
    $resolved=(Resolve-Path -LiteralPath $fixture).ProviderPath
    if ($resolved -eq $fixture -and [IO.Path]::GetFileName($resolved) -match '^uai portable [a-f0-9]{32}$' -and
        [IO.Path]::GetDirectoryName($resolved) -eq $PSScriptRoot) {
        Remove-Item -LiteralPath $resolved -Recurse -Force
    }
}
