[CmdletBinding()]
param()
$ErrorActionPreference='Stop'
Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem
$source=Split-Path -Parent $PSScriptRoot
$destination=Join-Path (Split-Path -Parent $source) 'INSTALL.bat'
. (Join-Path $source 'core/State.ps1')
. (Join-Path $source 'core/Content.ps1')

# Keep local state, development tools, tests and unregistered files out of the bundle.
$paths=@(
    'SETUP.ps1','core/State.ps1','core/Packages.ps1','core/Content.ps1','core/Menu.ps1','core/Smart.ps1','security/Defender.ps1',
    'adapters/agents.json','manifests/agents.json','manifests/tools.json',
    'manifests/content.json','profiles/profiles.json',
    'reports/COMPATIBILITY.md','reports/TOKEN-OPTIMIZATION.md'
)
$registry=Import-InstallerContent -ProjectRoot $source
foreach ($item in $registry.Items) {
    if ($item.availability -eq 'bundled' -and $item.kind -in @('skill','rule')) {
        $payload=Join-ContentPath $source $item.relativePath
        if ((Get-ContentFileHash $payload) -ne $item.sha256) { throw "Content changed: $($item.id)" }
        $paths+=$item.relativePath
    }
}
$buffer=[IO.MemoryStream]::new()
try {
    $archive=[IO.Compression.ZipArchive]::new($buffer,[IO.Compression.ZipArchiveMode]::Create,$true)
    try {
        foreach ($relative in ($paths | Sort-Object -Unique)) {
            $absolute=Join-ContentPath $source $relative
            $entry=$archive.CreateEntry($relative.Replace('\','/'))
            $entry.LastWriteTime=[DateTimeOffset]::new(2000,1,1,0,0,0,[TimeSpan]::Zero)
            $inputStream=[IO.File]::OpenRead($absolute)
            try {
                $entryStream=$entry.Open()
                try { $inputStream.CopyTo($entryStream) }
                finally { $entryStream.Dispose() }
            } finally { $inputStream.Dispose() }
        }
    } finally { $archive.Dispose() }
    $bytes=$buffer.ToArray()
} finally { $buffer.Dispose() }

$bootstrap=Get-Content -LiteralPath (Join-Path $PSScriptRoot 'Archive.ps1') -Encoding UTF8
$lines=$bootstrap | ForEach-Object { $_.Trim() } | Where-Object { $_ -and !$_.StartsWith('#') }
$command=($lines -join '; ').Replace('{; ','{ ').Replace('; }',' }').Replace('}; }','} }')
$command=$command.Replace('@@HASH@@',(Get-ContentHash $bytes))
if ($command -match '["%]' -or $command.Length -gt 7400) { throw 'Bootstrap exceeds the limits of a quoted batch command.' }
[void][scriptblock]::Create($command)
$template=[IO.File]::ReadAllText((Join-Path $PSScriptRoot 'Launcher.bat.in'))
$encoded=[Convert]::ToBase64String($bytes,[Base64FormattingOptions]::InsertLineBreaks)
$launcher=$template.Replace('@@ARCHIVE_SCRIPT@@',$command).Replace('@@DATA@@',$encoded)
$temporary=$destination+'.'+[guid]::NewGuid().ToString('N')+'.tmp'
try {
    [IO.File]::WriteAllText($temporary,($launcher -replace '\r?\n', [Environment]::NewLine),[Text.Encoding]::ASCII)
    if ([IO.File]::Exists($destination)) { [IO.File]::Replace($temporary,$destination,[NullString]::Value) }
    else { [IO.File]::Move($temporary,$destination) }
} finally { if ([IO.File]::Exists($temporary)) { [IO.File]::Delete($temporary) } }
Get-Item -LiteralPath $destination | Select-Object FullName,Length
