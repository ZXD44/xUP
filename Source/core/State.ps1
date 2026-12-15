
function Read-InstallerJson {
    param([string]$Path)
    $parsed=Get-Content -LiteralPath $Path -Raw -Encoding UTF8 -ErrorAction Stop | ConvertFrom-Json -ErrorAction Stop
    $parsed
}

function Write-InstallerJson {
    param([string]$Path, $Value)
    $temporary = "$Path.$([guid]::NewGuid().ToString('N')).tmp"
    try {
        [IO.File]::WriteAllText($temporary, (ConvertTo-Json -InputObject $Value -Depth 32), [Text.UTF8Encoding]::new($false))
        if ([IO.File]::Exists($Path)) { [IO.File]::Replace($temporary, $Path, [NullString]::Value) }
        else { [IO.File]::Move($temporary, $Path) }
    } finally {
        if ([IO.File]::Exists($temporary)) { [IO.File]::Delete($temporary) }
    }
}

function Assert-InstallerPlainPath {
    param([string]$Path)
    $current = [IO.Path]::GetFullPath($Path)
    while ($current) {
        $entry = Get-Item -LiteralPath $current -Force -ErrorAction SilentlyContinue
        if ($entry -and ($entry.Attributes -band [IO.FileAttributes]::ReparsePoint)) {
            throw "Reparse point refused: $current"
        }
        $current = [IO.Path]::GetDirectoryName($current)
    }
}

function Get-InstallerLedger {
    $file = Join-Path $StateRoot 'packages.json'
    Assert-InstallerPlainPath $file
    if (Test-Path -LiteralPath $file) {
        $ledger = Read-InstallerJson $file
        if ($ledger.schema -ne 1) { throw 'Unsupported package ledger schema.' }
        return $ledger
    }
    [pscustomobject]@{ schema = 1; entries = @() }
}

function Save-InstallerLedger {
    Write-InstallerJson (Join-Path $StateRoot 'packages.json') $script:ledger
}

function Write-InstallerLog {
    param([string]$Message)
    if ($script:logFile) {
        Add-Content -LiteralPath $script:logFile -Encoding UTF8 -Value ('{0:o} {1}' -f [DateTimeOffset]::Now, $Message)
    }
}

function Get-InstallerStateFiles {
    param([string]$Root)
    foreach ($name in @('packages.json', 'content-state.json', 'content-receipts.json')) {
        $file = Join-Path $Root $name
        Assert-InstallerPlainPath $file
        if (Test-Path -LiteralPath $file -PathType Leaf) { Get-Item -LiteralPath $file }
    }
}

function Get-SnapshotHash([string]$Path) {
    $sha=[Security.Cryptography.SHA256]::Create()
    try {
        $stream=[IO.File]::OpenRead($Path)
        try { [BitConverter]::ToString($sha.ComputeHash($stream)).Replace('-','') }
        finally { $stream.Dispose() }
    } finally { $sha.Dispose() }
}

function New-InstallerBackup {
    param([string[]]$SelectedFiles=$ConfigFile)
    if ($DryRun) { 'Would snapshot installer receipts and any explicitly selected configuration files.'; return }
    $root = Join-Path $StateRoot 'backups'
    Assert-InstallerPlainPath $root
    $folder = Join-Path $root ((Get-Date -Format 'yyyyMMdd-HHmmss') + '-' + [guid]::NewGuid().ToString('N').Substring(0,8))
    [void][IO.Directory]::CreateDirectory($folder)
    $records = @(
        foreach ($file in @(Get-InstallerStateFiles $StateRoot)) {
            # Ownership receipts cannot be resurrected by restore. Keep them as a review record.
            $copy=Join-Path $folder $file.Name
            [IO.File]::Copy($file.FullName,$copy)
            [pscustomobject]@{ name = $file.Name; sha256 = Get-SnapshotHash $copy }
        }
        foreach ($original in $SelectedFiles) {
            $absolute = [IO.Path]::GetFullPath($original)
            Assert-InstallerPlainPath $absolute
            $file = Get-Item -LiteralPath $absolute -ErrorAction Stop
            if ($file.PSIsContainer) { throw "Select an individual configuration file: $absolute" }
            $name = 'config-' + [guid]::NewGuid().ToString('N') + '.bin'
            $copy = Join-Path $folder $name
            [IO.File]::Copy($absolute,$copy)
            [pscustomobject]@{ name = $name; destination = $absolute; sha256 = Get-SnapshotHash $copy }
        }
    )
    Write-InstallerJson (Join-Path $folder 'snapshot.json') ([pscustomobject]@{ schema = 1; files = $records })
    "Backup saved to $folder"
}

function Restore-InstallerBackup {
    if (!$BackupPath) { throw 'Supply -BackupPath for the snapshot directory.' }
    if (!$ConfigFile) { throw 'Supply the original paths to restore with -ConfigFile. Package receipts in backups are audit records.' }
    $root = [IO.Path]::GetFullPath($BackupPath)
    Assert-InstallerPlainPath $root
    $index = Join-Path $root 'snapshot.json'
    Assert-InstallerPlainPath $index
    $snapshot = Read-InstallerJson $index
    if ($snapshot.schema -ne 1) { throw 'Unsupported snapshot schema.' }
    $plan = @(
        foreach ($selected in $ConfigFile) {
            $dest = [IO.Path]::GetFullPath($selected)
            Assert-InstallerPlainPath $dest
            $entries = @($snapshot.files | Where-Object { $_.destination -eq $dest })
            if ($entries.Count -ne 1 -or $entries[0].name -notmatch '^config-[a-f0-9]{32}\.bin$') {
                throw "Backup has no unique payload for $dest"
            }
            $source = Join-Path $root $entries[0].name
            Assert-InstallerPlainPath $source
            if ((Get-SnapshotHash $source) -ne $entries[0].sha256) { throw 'Backup integrity check failed.' }
            $exists = [IO.File]::Exists($dest)
            if ($exists -and !$Replace) { throw "File exists. Use -Replace to snapshot and replace it: $dest" }
            if (![IO.Directory]::Exists([IO.Path]::GetDirectoryName($dest))) { throw "Restore parent directory is missing: $dest" }
            [pscustomobject]@{ source=$source; dest=$dest; exists=$exists; hash=$entries[0].sha256 }
        }
    )
    if ($DryRun) { $plan | Select-Object dest, exists; return }
    # Snapshot any live files before the first replacement. A partial restore can be retried.
    $existing = @($plan | Where-Object exists | ForEach-Object dest)
    if ($existing) {
        New-InstallerBackup -SelectedFiles $existing
    }
    foreach ($step in $plan) {
        $temporary = $step.dest + '.' + [guid]::NewGuid().ToString('N') + '.tmp'
        try {
            [IO.File]::Copy($step.source, $temporary)
            if ((Get-SnapshotHash $temporary) -ne $step.hash) { throw 'Backup changed during restore.' }
            if ($step.exists) { [IO.File]::Replace($temporary, $step.dest, [NullString]::Value) }
            else { [IO.File]::Move($temporary, $step.dest) }
            "Restored $($step.dest)"
        } finally {
            if ([IO.File]::Exists($temporary)) { [IO.File]::Delete($temporary) }
        }
    }
}
