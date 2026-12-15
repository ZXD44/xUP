# Content operations run under the installer's exclusive mutation lock.

function Get-ContentValue {
    param($Object, [string]$Name)
    if ($Object -and $Object.PSObject.Properties[$Name]) { $Object.$Name }
}

function Join-ContentPath {
    param([string]$Root, [string]$Relative)
    $segments = $Relative -split '[\\/]'
    foreach ($segment in $segments) {
        if ($segment -notmatch '^[A-Za-z0-9_.-]+$' -or
            $segment -in '.', '..' -or $segment.EndsWith('.') -or
            $segment -match '^(CON|PRN|AUX|NUL|COM[1-9]|LPT[1-9])(\.|$)') {
            throw 'Unsafe path component in content metadata.'
        }
    }
    $absolute = [IO.Path]::GetFullPath($Root)
    foreach ($segment in $segments) { $absolute = Join-Path $absolute $segment }
    Assert-InstallerPlainPath $absolute
    $absolute
}

function Import-InstallerContent {
    param([Parameter(Mandatory)][string]$ProjectRoot)
    $root = [IO.Path]::GetFullPath($ProjectRoot)
    $items = Read-InstallerJson (Join-ContentPath $root 'manifests/content.json')
    $index = @{}
    foreach ($item in $items) {
        if ($item.id -cnotmatch '^[a-z0-9]+(?:-[a-z0-9]+)*$' -or $index.ContainsKey($item.id)) {
            throw 'Invalid or duplicate content catalog ID.'
        }
        if ($item.kind -notin 'skill', 'rule', 'mcp', 'hook' -or $item.availability -notin 'bundled', 'review') {
            throw "Unsupported content kind or availability for $($item.id)."
        }
        if ($item.availability -eq 'bundled') {
            if ($item.version -notmatch '^\d+\.\d+\.\d+$') { throw "Invalid content version for $($item.id)." }
            if ($item.kind -in 'skill', 'rule' -and $item.sha256 -notmatch '^[a-fA-F0-9]{64}$') {
                throw "Missing SHA-256 for $($item.id)."
            }
        }
        $index.Add($item.id, $item)
    }
    $adapterPath = Join-ContentPath $root 'adapters/agents.json'
    $adapters = @()
    if ([IO.File]::Exists($adapterPath)) { $adapters = Read-InstallerJson $adapterPath }
    # Native Windows Hermes defaults to LocalAppData. Keep writes inside the user profile.
    $hermes = $adapters | Where-Object id -eq 'hermes'
    if ($hermes -and $env:OS -eq 'Windows_NT') {
        $native = Join-Path $env:LOCALAPPDATA 'hermes'
        $data = if ($env:HERMES_HOME) { $env:HERMES_HOME } elseif ([IO.Directory]::Exists($native)) { $native } else { Join-Path $HOME '.hermes' }
        $prefix = $HOME.TrimEnd('\') + '\'
        if ($data -match '^[a-zA-Z]:[\\/]' -and [IO.Path]::GetFullPath($data).StartsWith($prefix,[StringComparison]::OrdinalIgnoreCase)) {
            $part = [IO.Path]::GetFullPath($data).Substring($prefix.Length).TrimEnd('\','/').Replace('\','/')
            $hermes.skills.global = '$HOME/' + $part + '/skills'
        } else { $hermes.skills.global = $null }
    }
    [pscustomobject]@{ Root = $root; Items = @($items); Index = $index; Adapters = @($adapters) }
}

function Get-ContentHash {
    param([byte[]]$Bytes)
    $sha = [Security.Cryptography.SHA256]::Create()
    try { [BitConverter]::ToString($sha.ComputeHash($Bytes)).Replace('-', '') }
    finally { $sha.Dispose() }
}

function Get-ContentFileHash {
    param([string]$Path)
    Assert-InstallerPlainPath $Path
    if ([IO.Directory]::Exists($Path)) { throw "Expected a file, found a directory: $Path" }
    if ([IO.File]::Exists($Path)) { Get-SnapshotHash $Path }
}

function Get-ContentPayload {
    param($Registry, $Entry, [string]$Format)
    if ($Entry.kind -eq 'mcp') {
        # Allow only the reviewed public documentation endpoint and known inert config formats.
        if ($Entry.endpoint -cne 'https://developers.openai.com/mcp' -or
            $Entry.serverName -cne 'openaiDeveloperDocs') { throw 'MCP endpoint is outside the activation allowlist.' }
        switch ($Format) {
            'toml-mcp-servers' { $text = ('[mcp_servers.{0}]' -f $Entry.serverName) + "`n" + ('url = "{0}"' -f $Entry.endpoint) }
            { $_ -in 'json-mcpServers', 'json-mcpServers-url' } {
                $lines = @('{', '  "mcpServers": {', ('    "{0}": {{' -f $Entry.serverName))
                if ($_ -eq 'json-mcpServers') { $lines += '      "type": "http",' }
                $lines += @(('      "url": "{0}"' -f $Entry.endpoint), '    }', '  }', '}')
                $text = $lines -join "`n"
            }
            'remote-descriptor' { $text = '{{"type":"http","url":"{0}"}}' -f $Entry.endpoint }
            default { throw 'Unknown MCP configuration format.' }
        }
        return ,([Text.Encoding]::UTF8.GetBytes($text + "`n"))
    }
    $source = Join-ContentPath $Registry.Root $Entry.relativePath
    [byte[]]$bytes = [IO.File]::ReadAllBytes($source)
    if ((Get-ContentHash $bytes) -ne $Entry.sha256) { throw "Content checksum failed for $($Entry.id)." }
    if ($Entry.kind -eq 'skill') {
        $text = [Text.Encoding]::UTF8.GetString($bytes)
        $expected = [regex]::Escape($Entry.id)
        if ($text -cnotmatch "(?s)\A---\r?\nname: $expected\r?\ndescription: [^\r\n]+\r?\n---\r?\n") {
            throw "Invalid SKILL.md frontmatter for $($Entry.id)."
        }
    }
    return ,$bytes
}

function Write-ContentBytes {
    param([string]$Path, [byte[]]$Bytes, [string]$PreviousHash)
    Assert-InstallerPlainPath $Path
    [void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($Path))
    $temporary = "$Path.$([guid]::NewGuid().ToString('N')).tmp"
    try {
        [IO.File]::WriteAllBytes($temporary, $Bytes)
        $actualHash = Get-ContentFileHash $Path
        if ("$actualHash" -ne "$PreviousHash") {
            throw "Content changed during the operation: $Path"
        }
        if ($PreviousHash) { [IO.File]::Replace($temporary, $Path, [NullString]::Value) }
        else { [IO.File]::Move($temporary, $Path) }
    } finally {
        if ([IO.File]::Exists($temporary)) { [IO.File]::Delete($temporary) }
    }
}

function Stage-ContentEntry {
    param($Registry, $Entry, [string]$StateRoot, [switch]$DryRun)
    [byte[]]$payload = Get-ContentPayload $Registry $Entry 'remote-descriptor'
    $filename = switch ($Entry.kind) {
        'mcp' { 'remote.json' }
        'rule' { 'RULE.md' }
        'skill' { 'SKILL.md' }
    }
    $path = Join-ContentPath $StateRoot "content-library/$($Entry.id)/$($Entry.version)/$filename"
    $hash = Get-ContentHash $payload
    $previous = Get-ContentFileHash $path
    if ($previous -and $previous -ne $hash) { throw "Cached version differs from the catalog: $($Entry.id) $($Entry.version)." }
    if (!$previous -and !$DryRun) { Write-ContentBytes $path $payload }
    [pscustomobject]@{ Id = $Entry.id; Version = $Entry.version; State = $(if ($previous) { 'Staged' } elseif ($DryRun) { 'WouldStage' } else { 'Staged' }); Path = $path }
}

function Resolve-ContentDestination {
    param($Adapter, $Entry, [string]$Scope, [string]$ProjectPath)
    if (!$Adapter) { throw 'Select an agent with a documented content path.' }
    $section = switch ($Entry.kind) {
        'skill' { Get-ContentValue $Adapter 'skills' }
        'rule' { Get-ContentValue $Adapter 'rules' }
        'mcp' { Get-ContentValue $Adapter 'mcp' }
    }
    $relative = Get-ContentValue $section $Scope.ToLowerInvariant()
    if (!$relative) { throw "$($Adapter.id) has no writable $Scope path for $($Entry.kind)." }
    $format = Get-ContentValue $section 'format'
    if ($Scope -eq 'Project') {
        if (!$ProjectPath -or ![IO.Path]::IsPathRooted($ProjectPath) -or ![IO.Directory]::Exists($ProjectPath)) {
            throw 'Use -ProjectPath with an existing absolute project directory.'
        }
        $base = [IO.Path]::GetFullPath($ProjectPath)
    } else {
        if (!$relative.StartsWith('$HOME/', [StringComparison]::Ordinal)) {
            throw 'Global adapter paths must be relative to the current home directory.'
        }
        $relative = $relative.Substring(6)
        $base = $HOME
    }
    if ($Entry.kind -eq 'skill') { $relative += "/$($Entry.id)/SKILL.md" }
    [pscustomobject]@{ Path = Join-ContentPath $base $relative; Format = $format }
}

function Read-ContentReceipts {
    param([string]$StateRoot)
    $path = Join-ContentPath $StateRoot 'content-receipts.json'
    if ([IO.File]::Exists($path)) {
        $file = Read-InstallerJson $path
        if ($file.schema -ne 1) { throw 'Unsupported content receipt schema.' }
        return $file
    }
    [pscustomobject]@{ schema = 1; entries = @() }
}

function Save-ContentReceipts {
    param([string]$StateRoot, $Receipts)
    $path = Join-ContentPath $StateRoot 'content-receipts.json'
    [void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($path))
    Write-InstallerJson $path $Receipts
}

function Get-InstallerContentStatus {
    param([Parameter(Mandatory)][string]$StateRoot)
    $receipts = Read-ContentReceipts $StateRoot
    foreach ($receipt in $receipts.entries) {
        $status = try {
            $live = Get-ContentFileHash $receipt.path
            if (!$live) { 'Missing' }
            elseif ($live -eq $receipt.hash -or $live -eq $receipt.pendingHash) { 'Enabled' }
            else { 'Conflict' }
        } catch { 'Conflict' }
        [pscustomobject]@{
            Id = $receipt.id
            Agent = $receipt.agent
            Scope = $receipt.scope
            Version = $receipt.version
            State = $status
            Path = $receipt.path
        }
    }
}

function Remove-ContentReceipt {
    param($Receipts, $Receipt, [string]$StateRoot)
    $Receipts.entries = @($Receipts.entries | Where-Object { $_.path -ne $Receipt.path })
    Save-ContentReceipts $StateRoot $Receipts
}

function Disable-ContentEntry {
    param($Registry, $Receipts, $Receipt, [string]$StateRoot, [switch]$DryRun)
    $entry = $Registry.Index[$Receipt.id]
    $adapter = $Registry.Adapters | Where-Object id -eq $Receipt.agent | Select-Object -First 1
    if (!$entry -or $Receipt.scope -notin 'Global', 'Project') { throw 'Content receipt cannot be matched to current catalog metadata.' }
    $destination = Resolve-ContentDestination $adapter $entry $Receipt.scope $Receipt.projectPath
    $path = $destination.Path
    if ($path -ne $Receipt.path) { throw 'Content receipt does not match current adapter path.' }
    $live = Get-ContentFileHash $path
    if ($live -and $live -ne $Receipt.hash -and $live -ne $Receipt.pendingHash) {
        throw "Content changed outside the installer. File preserved: $path"
    }
    $directory = [IO.Path]::GetDirectoryName($path)
    if ($entry.kind -eq 'skill' -and $live -and
        @([IO.Directory]::EnumerateFileSystemEntries($directory)).Count -ne 1) {
        throw "The skill directory has additional user content. Directory preserved: $directory"
    }
    if (!$DryRun) {
        if ($live) {
            if ((Get-ContentFileHash $path) -ne $live) {
                throw "Content changed during removal. File preserved: $path"
            }
            [IO.File]::Delete($path)
        }
        if ($entry.kind -eq 'skill' -and [IO.Directory]::Exists($directory)) {
            if (@([IO.Directory]::EnumerateFileSystemEntries($directory)).Count -eq 0) { [IO.Directory]::Delete($directory) }
        }
        Remove-ContentReceipt $Receipts $Receipt $StateRoot
    }
    [pscustomobject]@{ Id = $Receipt.id; State = $(if ($DryRun) { 'WouldDisable' } else { 'Disabled' }); Path = $path }
}

function Resolve-ContentItems {
    param($Registry, [string[]]$Ids, $Resolved, $Visiting)
    foreach ($id in $Ids) {
        if (!$Registry.Index.ContainsKey($id)) { throw "Unknown content ID: $id" }
        if ($Resolved.Contains($id)) { continue }
        if (!$Visiting.Add($id)) { throw "Circular content dependency: $id" }
        $entry = $Registry.Index[$id]
        $dependencies = Get-ContentValue $entry 'dependencies'
        if ($dependencies) { Resolve-ContentItems $Registry $dependencies $Resolved $Visiting }
        [void]$Visiting.Remove($id)
        [void]$Resolved.Add($id)
        $entry
    }
}

function Search-ContentCatalog {
    param($Registry, [string[]]$Item, [switch]$Online, [switch]$Consent, [switch]$DryRun, [string]$Proxy)
    $query = ($Item -join ' ').Trim()
    if (!$Online) {
        if (!$query) { return $Registry.Items }
        return $Registry.Items | Where-Object { "$($_.id) $($_.name) $($_.summary) $($_.category)" -match [regex]::Escape($query) }
    }
    if ($query.Length -lt 2 -or $query.Length -gt 120) { throw 'Enter a public GitHub repository search query of 2 to 120 characters.' }
    if ($DryRun) { return [pscustomobject]@{ State = 'WouldSearch'; Host = 'api.github.com' } }
    if (!$Consent) { throw 'Use -Consent to send the supplied public search query to GitHub.' }
    $request = @{
        Uri              = 'https://api.github.com/search/repositories?q=' + [uri]::EscapeDataString("$query topic:agent-skills") + '&sort=stars&order=desc&per_page=15'
        Headers          = @{ Accept = 'application/vnd.github+json' }
        UserAgent        = 'AI-Ultimate-Installer'
        TimeoutSec       = 15
        MaximumRedirection = 0
        UseBasicParsing  = $true
        ErrorAction      = 'Stop'
    }
    if ($Proxy) { $request.Proxy = $Proxy }
    try { $result = Invoke-RestMethod @request }
    catch { throw 'GitHub search failed. Try again later or use offline catalog search.' }
    foreach ($repository in $result.items) {
        [uri]$url = $null
        if (![uri]::TryCreate($repository.html_url, [UriKind]::Absolute, [ref]$url) -or
            $url.Host -ne 'github.com' -or $url.Scheme -ne 'https') { continue }
        [pscustomobject]@{ Id = $repository.full_name; Name = $repository.name; Category = 'coding-skills'; Availability = 'review'; Stars = $repository.stargazers_count; Source = $url.AbsoluteUri }
    }
}

function Invoke-InstallerContent {
    [CmdletBinding()]
    param(
        [string]$ReplyMode,
        [Parameter(Mandatory)][ValidateSet('List','Stage','Enable','Disable','DisableAll','Update','Search','Status')][string]$Action,
        [string[]]$Item,
        [Parameter(Mandatory)]$Registry,
        [Parameter(Mandatory)][string]$StateRoot,
        $Adapter,
        [string]$ProjectPath,
        [ValidateSet('Global','Project')][string]$Scope = 'Project',
        [switch]$DryRun,
        [switch]$Consent,
        [switch]$Online,
        [string]$Proxy
    )
    if ($Action -eq 'List') {
        if ($Item) { return $Registry.Items | Where-Object { $_.id -in $Item } }
        return $Registry.Items
    }
    if ($Action -eq 'Status') { return Get-InstallerContentStatus -StateRoot $StateRoot }
    if ($Action -eq 'Search') { return Search-ContentCatalog $Registry $Item -Online:$Online -Consent:$Consent -DryRun:$DryRun -Proxy $Proxy }
    if (!$DryRun -and $Action -in 'Enable', 'Disable', 'DisableAll', 'Update' -and
        ($Action -ne 'Update' -or $Adapter) -and !$Consent) {
        throw 'Use -Consent for changes to agent or project configuration.'
    }
    $receipts = Read-ContentReceipts $StateRoot
    if ($Action -eq 'DisableAll') {
        foreach ($saved in @($receipts.entries)) {
            try { Disable-ContentEntry $Registry $receipts $saved $StateRoot -DryRun:$DryRun }
            catch {
                Write-Warning $_.Exception.Message
                [pscustomobject]@{ Id = $saved.id; State = 'Conflict'; Path = $saved.path }
            }
        }
        return
    }
    if (!$Item) { throw 'Select one or more content IDs with -Item.' }
    if ($Action -in 'Disable', 'Update') {
        $entries = @(
            foreach ($id in ($Item | Select-Object -Unique)) {
                if (!$Registry.Index.ContainsKey($id)) { throw "Unknown content ID: $id" }
                $Registry.Index[$id]
            }
        )
    } else {
        $resolved = [Collections.Generic.HashSet[string]]::new([StringComparer]::OrdinalIgnoreCase)
        $visiting = [Collections.Generic.HashSet[string]]::new([StringComparer]::OrdinalIgnoreCase)
        $entries = @(Resolve-ContentItems $Registry $Item $resolved $visiting)
    }
    $isStaging = $Action -eq 'Stage' -or ($Action -eq 'Update' -and !$Adapter)
    foreach ($entry in $entries) {
        if ($entry.availability -ne 'bundled') {
            if ($isStaging) { [pscustomobject]@{ Id = $entry.id; State = 'Review'; Source = $entry.source }; continue }
            throw "Review-only catalog entry: $($entry.id)."
        }
        if ($isStaging) {
            Stage-ContentEntry $Registry $entry $StateRoot -DryRun:$DryRun
            continue
        }
        $destination = Resolve-ContentDestination $Adapter $entry $Scope $ProjectPath
        $path = $destination.Path
        $receipt = $receipts.entries | Where-Object path -eq $path | Select-Object -First 1
        if ($receipt -and $receipt.id -ne $entry.id) { throw "Destination is managed for $($receipt.id): $path" }
        if ($Action -eq 'Disable') {
            if ($receipt) { Disable-ContentEntry $Registry $receipts $receipt $StateRoot -DryRun:$DryRun }
            else { [pscustomobject]@{ Id = $entry.id; State = 'Unmanaged'; Path = $path } }
            continue
        }
        $otherIds = @(Get-ContentValue $entry 'conflicts')
        foreach ($otherId in $otherIds) {
            if ($otherId -in $entries.id -or @($receipts.entries | Where-Object {
                $_.id -eq $otherId -and $_.agent -eq $Adapter.id -and
                    ($_.scope -eq 'Global' -or $_.projectPath -eq $ProjectPath)
            }).Count) { throw "Content conflict: $($entry.id) and $otherId." }
        }
        [byte[]]$payload = Get-ContentPayload $Registry $entry $destination.Format
        if ($entry.id -eq 'caveman') {
            $selected = if ($ReplyMode) { $ReplyMode } else { Get-ContentValue $receipt 'mode' }
            if (!$selected) { $selected = 'Smart' }
            if ($selected -isnot [string] -or $selected -notin 'Normal','Smart','Ultra') { throw 'Invalid Caveman mode' }
            $template = [Text.Encoding]::UTF8.GetString($payload)
            if (!$template.Contains('Default mode: Smart')) { throw 'Invalid Caveman template' }
            $payload = [Text.Encoding]::UTF8.GetBytes($template.Replace('Default mode: Smart',"Default mode: $selected"))
        }
        $hash = Get-ContentHash $payload
        $live = Get-ContentFileHash $path
        if ($live -and (!$receipt -or ($live -ne $receipt.hash -and $live -ne $receipt.pendingHash))) {
            throw "Existing or changed user configuration preserved: $path"
        }
        $directory = [IO.Path]::GetDirectoryName($path)
        if ($entry.kind -eq 'skill' -and [IO.Directory]::Exists($directory) -and
            @([IO.Directory]::EnumerateFileSystemEntries($directory)).Count -gt [int][bool]$live) {
            throw "Existing skill directory preserved: $directory"
        }
        if ($Action -eq 'Enable' -and $live -and $live -ne $hash) { throw "Use Update to replace the managed version of $($entry.id)." }
        if ($Action -eq 'Update' -and !$receipt) { throw "Content is unmanaged. Enable it first: $($entry.id)." }
        if ($receipt -and [version]$receipt.version -gt [version]$entry.version) { throw "Catalog is older than the managed content: $($entry.id)." }
        if ($DryRun) {
            [pscustomobject]@{ Id = $entry.id; State = $(if ($live -eq $hash) { 'Enabled' } else { "Would$Action" }); Path = $path }
            continue
        }
        if ($live -ne $hash -or !$receipt -or $receipt.hash -ne $hash -or $receipt.pendingHash) {
            Stage-ContentEntry $Registry $entry $StateRoot | Out-Null
            if ($live -and $live -ne $hash) {
                [byte[]]$old = [IO.File]::ReadAllBytes($path)
                if ((Get-ContentHash $old) -ne $live) { throw "Content changed during backup: $path" }
                $history = Join-ContentPath $StateRoot "content-history/$live.bin"
                $stored = Get-ContentFileHash $history
                if (!$stored) { Write-ContentBytes $history $old }
                elseif ($stored -ne $live) { throw "Saved managed content failed validation: $history" }
            }
            if (!$receipt) {
                $receipt = [pscustomobject]@{
                    id = $entry.id
                    agent = $Adapter.id
                    scope = $Scope
                    projectPath = $(if ($Scope -eq 'Project') { [IO.Path]::GetFullPath($ProjectPath) })
                    path = $path
                    version = $entry.version
                    hash = $null
                    pendingHash = $null
                }
                $receipts.entries = @($receipts.entries) + $receipt
            }
            $receipt.hash = $live
            $receipt.pendingHash = $hash
            if ($entry.id -eq 'caveman') { $receipt | Add-Member -NotePropertyName mode -NotePropertyValue $selected -Force }
            Save-ContentReceipts $StateRoot $receipts
            if ($live -ne $hash) { Write-ContentBytes $path $payload $live }
            if ((Get-ContentFileHash $path) -ne $hash) { throw "Content verification failed after writing: $path" }
            $receipt.hash = $hash
            $receipt.version = $entry.version
            $receipt.pendingHash = $null
            Save-ContentReceipts $StateRoot $receipts
        }
        [pscustomobject]@{ Id = $entry.id; Version = $entry.version; State = 'Enabled'; Path = $path }
    }
}

