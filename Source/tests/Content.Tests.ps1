$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
$installer = Split-Path -Parent $PSScriptRoot
. (Join-Path $installer 'core/State.ps1')
. (Join-Path $installer 'core/Content.ps1')
function Assert-UaiFixture($condition, $name) { if (!$condition) { throw "Fixture failed: $name" } }
function Assert-UaiError([scriptblock]$body, $message) {
    try { $null = & $body } catch { if ($_.Exception.Message -like "*$message*") { return }; throw }
    throw "Expected failure: $message"
}
$base = Join-Path $installer ('uai-content-test-' + [guid]::NewGuid().ToString('N'))
$state = Join-Path $base 'state'
$project = Join-Path $base 'fixture'
[void][IO.Directory]::CreateDirectory($project)
try {
    $registry = Import-InstallerContent $installer
    $adapter = [pscustomobject]@{id='fixture'; skills=[pscustomobject]@{ project='.agents/skills' }; rules=[pscustomobject]@{ project='AGENTS.md' }; mcp=[pscustomobject]@{ project='.mcp.json'; format='json-mcpServers' }}
    $registry.Adapters = @($registry.Adapters) + $adapter
    $argsCommon = @{ Registry=$registry; StateRoot=$state }
    $argsWrite = @{ Adapter=$adapter; Scope='Project'; ProjectPath=$project; Consent=$true }
    $all = @(Invoke-InstallerContent -Action List @argsCommon)
    Assert-UaiFixture ($all.Count -ge 30) 'registry entries'
    $one = @(Invoke-InstallerContent -Action List -Item static-artifact-review @argsCommon)
    Assert-UaiFixture ($one.Count -eq 1 -and $one[0].category -eq 'Reverse Engineering') 'exact list filter'
    foreach ($documented in $registry.Adapters) {
        if (Get-ContentValue (Get-ContentValue $documented 'skills') 'project') {
            $preview = Invoke-InstallerContent -Action Enable -Item static-artifact-review @argsCommon -Adapter $documented -ProjectPath $project -DryRun
            Assert-UaiFixture ($preview.State -eq 'WouldEnable') "documented skills path $($documented.id)"
        }
        if (Get-ContentValue (Get-ContentValue $documented 'rules') 'project') {
            $preview = Invoke-InstallerContent -Action Enable -Item lean-engineering @argsCommon -Adapter $documented -ProjectPath $project -DryRun
            Assert-UaiFixture ($preview.State -eq 'WouldEnable') "documented rule path $($documented.id)"
        }
        if (Get-ContentValue (Get-ContentValue $documented 'mcp') 'project') {
            $preview = Invoke-InstallerContent -Action Enable -Item openai-docs-mcp @argsCommon -Adapter $documented -ProjectPath $project -DryRun
            Assert-UaiFixture ($preview.State -eq 'WouldEnable') "documented MCP path $($documented.id)"
        }
    }
    $stagePlan = @(Invoke-InstallerContent -Action Stage -Item @($all.id) @argsCommon -DryRun)
    Assert-UaiFixture ($stagePlan.Count -eq $all.Count -and ![IO.Directory]::Exists($state)) 'dry run staging creates nothing'
    $staged = @(Invoke-InstallerContent -Action Stage -Item @($all.id) @argsCommon)
    $bundledCount = @($all | Where-Object availability -eq 'bundled').Count
    Assert-UaiFixture (@($staged | Where-Object State -eq 'Staged').Count -eq $bundledCount) 'stage all bundled content and only bundled content'
    Assert-UaiError { Invoke-InstallerContent -Action Enable -Item focused-debugging @argsCommon -Adapter $adapter -ProjectPath $project } 'Use -Consent'
    $preview = Invoke-InstallerContent -Action Enable -Item focused-debugging @argsCommon @argsWrite -DryRun
    Assert-UaiFixture (!([IO.File]::Exists($preview.Path))) 'dry run activation'
    $enabled = Invoke-InstallerContent -Action Enable -Item focused-debugging @argsCommon @argsWrite
    Assert-UaiFixture ([IO.File]::Exists($enabled.Path)) 'installed skill exists'
    $originalTime = (Get-Item -LiteralPath $enabled.Path).LastWriteTimeUtc
    $null = Invoke-InstallerContent -Action Enable -Item focused-debugging @argsCommon @argsWrite
    Assert-UaiFixture ((Get-Item -LiteralPath $enabled.Path).LastWriteTimeUtc -eq $originalTime) 'idempotent activation'
    $nextRoot = Join-Path $base 'next-release'
    $entry = $registry.Index['focused-debugging']
    $previousRoot = $registry.Root
    $previousHash = $entry.sha256
    [void][IO.Directory]::CreateDirectory((Join-Path $nextRoot 'skills/focused-debugging'))
    $revised = Join-Path $nextRoot $entry.relativePath
    $oldText = [IO.File]::ReadAllText($enabled.Path)
    [IO.File]::WriteAllText($revised, $oldText + [Environment]::NewLine + 'Fixture release note.', [Text.UTF8Encoding]::new($false))
    $registry.Root = $nextRoot
    $entry.version = '1.0.1'
    $entry.sha256 = Get-ContentFileHash $revised
    $updated = Invoke-InstallerContent -Action Update -Item focused-debugging @argsCommon @argsWrite
    Assert-UaiFixture ($updated.Version -eq '1.0.1' -and ((Get-ContentFileHash $enabled.Path) -eq $entry.sha256)) 'managed skill updated'
    Assert-UaiFixture ((Get-ContentFileHash (Join-Path $state "content-history/$previousHash.bin")) -eq $previousHash) 'history matches original managed bytes'
    $registry.Root = $previousRoot
    $enabledMcp = Invoke-InstallerContent -Action Enable -Item openai-docs-mcp @argsCommon @argsWrite
    $remote = Read-InstallerJson $enabledMcp.Path
    Assert-UaiFixture ($remote.mcpServers.openaiDeveloperDocs.url -eq 'https://developers.openai.com/mcp') 'MCP payload'
    $existing = Join-Path $project 'AGENTS.md'
    [IO.File]::WriteAllText($existing, 'user data')
    Assert-UaiError { Invoke-InstallerContent -Action Enable -Item lean-engineering @argsCommon @argsWrite } 'user configuration preserved'
    Assert-UaiFixture ([IO.File]::ReadAllText($existing) -eq 'user data') 'preserve existing rules bytes'
    Assert-UaiError { Invoke-InstallerContent -Action Enable -Item github-mcp @argsCommon @argsWrite } 'Review-only'
    $search = @(Invoke-InstallerContent -Action Search -Item accessibility @argsCommon)
    Assert-UaiFixture ($search.id -contains 'accessible-ui-review') 'local registry search'
    $simulated = Invoke-InstallerContent -Action Search -Item 'coding' @argsCommon -Online -DryRun
    Assert-UaiFixture ($simulated.Host -eq 'api.github.com') 'online dry run'
    Write-ContentBytes $enabled.Path ([Text.Encoding]::UTF8.GetBytes('user changed the skill')) (Get-ContentFileHash $enabled.Path)
    $pony = Invoke-InstallerContent -Action Enable -Item ponytail @argsCommon @argsWrite
    Assert-UaiFixture ([IO.File]::ReadAllText($pony.Path).Contains('name: ponytail')) 'enable Ponytail'
    Invoke-InstallerContent -Action Update -Item ponytail @argsCommon @argsWrite | Out-Null
    $cave = Invoke-InstallerContent -Action Enable -Item caveman @argsCommon @argsWrite
    Assert-UaiFixture ([IO.File]::ReadAllText($cave.Path).Contains('Default mode: Smart')) 'default mode'
    foreach ($style in 'Ultra','Normal','Smart') {
        Invoke-InstallerContent -Action Update -Item caveman -ReplyMode $style @argsCommon @argsWrite | Out-Null
        Invoke-InstallerContent -Action Update -Item caveman @argsCommon @argsWrite | Out-Null
        Assert-UaiFixture ([IO.File]::ReadAllText($cave.Path).Contains("Default mode: $style")) "retain $style"
    }
    $disabled = @(Invoke-InstallerContent -Action DisableAll @argsCommon -Consent)
    Assert-UaiFixture (![IO.File]::Exists($pony.Path)) 'remove managed Ponytail'
    Assert-UaiFixture (@($disabled | Where-Object State -eq 'Conflict').Count -eq 1) 'bulk disable detected modification'
    Assert-UaiFixture (![IO.File]::Exists($enabledMcp.Path)) 'bulk disable removed owned MCP config'
    Assert-UaiFixture ([IO.File]::ReadAllText($enabled.Path) -eq 'user changed the skill') 'bulk disable preserved user modification'
    Assert-UaiFixture (@(Get-InstallerContentStatus -StateRoot $state)[0].State -eq 'Conflict') 'status distinguishes user edits'
    "Content fixtures passed on PowerShell $($PSVersionTable.PSVersion)."
} finally {
    $absolute = [IO.Path]::GetFullPath($base)
    $temp = [IO.Path]::GetFullPath($installer).TrimEnd([IO.Path]::DirectorySeparatorChar)
    if ([IO.Path]::GetDirectoryName($absolute) -eq $temp -and [IO.Path]::GetFileName($absolute) -match '^uai-content-test-[a-f0-9]{32}$') {
        Remove-Item -LiteralPath $absolute -Recurse -Force
    }
}

