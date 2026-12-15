# Embedded as one command in the generated BAT. Only the manifest's files are removed.
$ErrorActionPreference='Stop'
Add-Type -AssemblyName System.IO.Compression.FileSystem
Add-Type -AssemblyName System.IO.Compression
$text=[IO.File]::ReadAllText($env:UAI_SELF)
$marker='::UAI-ARCHIVE'
$start=$text.LastIndexOf($marker,[StringComparison]::Ordinal)
if ($start -lt 0) { throw 'Installer archive missing.' }
$data=[Convert]::FromBase64String($text.Substring($start+$marker.Length))
$sha=[Security.Cryptography.SHA256]::Create()
$hash=[BitConverter]::ToString($sha.ComputeHash($data)).Replace('-','')
$sha.Dispose()
if ($hash -ne '@@HASH@@') { throw 'Installer archive failed SHA-256 verification.' }
if ($env:UAI_SESSION -notmatch '^AI-Ultimate-[0-9a-f]{8}(-[0-9a-f]{4}){3}-[0-9a-f]{12}$') { throw 'Invalid session name.' }
$root=[IO.Path]::GetFullPath([IO.Path]::Combine($env:TEMP,$env:UAI_SESSION))
if ($root -ne [IO.Path]::GetFullPath($env:UAI_HOME)) { throw 'Invalid session path.' }
$stream=[IO.MemoryStream]::new($data,$false)
$zip=[IO.Compression.ZipArchive]::new($stream,[IO.Compression.ZipArchiveMode]::Read)
$expectedCount=$zip.Entries.Count
$remove=$env:UAI_OPERATION -eq 'clean'
if (!$remove) { New-Item -ItemType Directory -Path $root -ErrorAction Stop | Out-Null }
$folders=@{}
$files=@()
try {
    foreach ($entry in $zip.Entries) {
        $path=$root
        foreach ($part in $entry.FullName.Split('/')) {
            if ($part -notmatch '^[a-zA-Z0-9_-][a-zA-Z0-9_.-]*$') { throw 'Invalid file in installer archive.' }
            if ([IO.File]::GetAttributes($path) -band [IO.FileAttributes]::ReparsePoint) { throw 'Session directory redirected.' }
            $folders[$path]=$true
            $path=[IO.Path]::Combine($path,$part)
            if ($path -ne [IO.Path]::Combine($root,$entry.FullName.Replace('/','\')) -and !$remove) { [void][IO.Directory]::CreateDirectory($path) }
        }
        if (!$remove) { [IO.Compression.ZipFileExtensions]::ExtractToFile($entry,$path,$false) }
        $files+=$path
    }
} finally {
    $zip.Dispose()
    $stream.Dispose()
    if ($remove -or $files.Count -ne $expectedCount) {
        foreach ($file in $files) { [IO.File]::Delete($file) }
        foreach ($folder in ($folders.Keys | Sort-Object Length -Descending)) { [IO.Directory]::Delete($folder,$false) }
    }
}
