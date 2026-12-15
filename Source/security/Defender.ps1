# Local, non-remediating Defender scans. Keep scanner diagnostics out of the installer log.
function Get-InstallerDefenderBinary {
    Import-Module (Join-Path $PSHOME 'Modules/Microsoft.PowerShell.Security/Microsoft.PowerShell.Security.psd1') -ErrorAction Stop
    $platform = Join-Path ([Environment]::GetFolderPath('CommonApplicationData')) 'Microsoft\Windows Defender\Platform'
    $versions = Get-ChildItem -LiteralPath $platform -Directory -ErrorAction SilentlyContinue |
        Where-Object { $_.Name -match '^\d+\.\d+\.\d+\.\d+(?:-\d+)?$' } |
        Sort-Object { [version]($_.Name.Split('-')[0]) } -Descending
    $folders = @($versions | ForEach-Object FullName)
    $folders += Join-Path ([Environment]::GetFolderPath('ProgramFiles')) 'Windows Defender'
    foreach ($folder in $folders) {
        $binary = Join-Path $folder 'MpCmdRun.exe'
        if (![IO.File]::Exists($binary)) { continue }
        Assert-InstallerPlainPath $binary
        $signature = Microsoft.PowerShell.Security\Get-AuthenticodeSignature -LiteralPath $binary -ErrorAction Stop
        $info = [Diagnostics.FileVersionInfo]::GetVersionInfo($binary)
        if ($signature.Status -ne 'Valid' -or
            $signature.SignerCertificate.Subject -notmatch '(?:^|,\s*)O=Microsoft Corporation(?:,|$)' -or
            $info.OriginalFilename -ne 'MpCmdRun.exe' -or $info.CompanyName -ne 'Microsoft Corporation') {
            throw 'ตรวจสอบลายเซ็น Microsoft ของ MpCmdRun.exe ไม่ผ่าน'
        }
        return $binary
    }
}

function Get-InstallerScanTarget([string]$Path) {
    if ([string]::IsNullOrWhiteSpace($Path) -or $Path -match '^[\\/]{2}|["*?\x00-\x1f]') {
        throw 'กรุณาระบุไฟล์หรือโฟลเดอร์ในเครื่อง'
    }
    $absolute = [IO.Path]::GetFullPath($Path).TrimEnd('\','/')
    if ($absolute -notmatch '^[A-Za-z]:\\[^:]+$' -or [IO.DriveInfo]::new($absolute.Substring(0,3)).DriveType -eq 'Network') {
        throw 'เลือกไฟล์หรือโฟลเดอร์ในเครื่องโดยไม่เลือกทั้งไดรฟ์'
    }
    Assert-InstallerPlainPath $absolute
    if ([IO.File]::Exists($absolute)) { return $absolute }
    if (![IO.Directory]::Exists($absolute)) { throw 'ไม่พบไฟล์หรือโฟลเดอร์ที่เลือก' }

    # Refuse junctions before traversing them. A scan of a bundle must stay inside that bundle.
    $pending = [Collections.Generic.Stack[string]]::new()
    $pending.Push($absolute)
    $hasFiles = $false
    while ($pending.Count) {
        foreach ($child in [IO.Directory]::EnumerateFileSystemEntries($pending.Pop())) {
            $attributes = [IO.File]::GetAttributes($child)
            if ($attributes -band [IO.FileAttributes]::ReparsePoint) { throw 'พบลิงก์หรือจุดเปลี่ยนเส้นทางในโฟลเดอร์' }
            if ($attributes -band [IO.FileAttributes]::Directory) { $pending.Push($child) }
            else { $hasFiles = $true }
        }
    }
    if (!$hasFiles) { throw 'ไม่มีไฟล์ให้สแกนในโฟลเดอร์นี้' }
    $absolute
}

function Invoke-InstallerDefenderCommand([string]$Binary, [string]$TargetPath) {
    $start = [Diagnostics.ProcessStartInfo]::new()
    $start.FileName = $Binary
    $start.WorkingDirectory = [IO.Path]::GetDirectoryName($Binary)
    $start.Arguments = '-Scan -ScanType 3 -DisableRemediation -File "' + $TargetPath + '"'
    $start.UseShellExecute = $false
    $start.CreateNoWindow = $true
    $start.RedirectStandardOutput = $true
    $start.RedirectStandardError = $true
    $process = [Diagnostics.Process]::Start($start)
    try {
        $stdout = $process.StandardOutput.ReadToEndAsync()
        $stderr = $process.StandardError.ReadToEndAsync()
        $process.WaitForExit()
        [pscustomobject]@{
            Code = $process.ExitCode
            Output = $stdout.GetAwaiter().GetResult()
            ErrorText = $stderr.GetAwaiter().GetResult()
        }
    } finally { $process.Dispose() }
}

function Invoke-InstallerScan {
    [CmdletBinding()]
    param([string]$Path = $env:UAI_SELF)
    $ErrorActionPreference = 'Stop'
    if (!$PSBoundParameters.ContainsKey('Path') -and !$Path) {
        $project = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
        $Path = Join-Path $project 'INSTALL.bat'
    }
    $result = [pscustomobject]@{ State='Error'; Detail=''; Path=$Path; ExitCode=$null }
    try {
        $result.Path = Get-InstallerScanTarget $Path
    } catch {
        $result.Detail = "ตรวจสอบพาธไม่ได้  $($_.Exception.Message)"
        return $result
    }
    try {
        $binary = Get-InstallerDefenderBinary
        if (!$binary) {
            $result.State = 'Unavailable'
            $result.Detail = 'ไม่พบโปรแกรมสแกน Microsoft Defender ในเครื่อง'
            return $result
        }
    } catch {
        $result.Detail = "ยืนยันตัวโปรแกรม Microsoft Defender ไม่สำเร็จ  $($_.Exception.Message)"
        return $result
    }
    try {
        $scan = Invoke-InstallerDefenderCommand $binary $result.Path
        $result.ExitCode = $scan.Code
        # Code 2 is ambiguous. Only an explicit detection can justify reporting a threat.
        if ($scan.Output -match '(?im)^\s*Threat(?:\s+Name)?\s*:\s*\S|^\s*[1-9]\d*\s+threats?\s+(?:detected|found)\b') {
            $result.State = 'Threat'
            $result.Detail = 'Defender รายงานภัยคุกคาม โปรดหยุดใช้ไฟล์และตรวจสอบด้วย Windows Security'
        } elseif ($scan.Code -eq 0 -and ![string]::IsNullOrWhiteSpace($scan.Output) -and
            [string]::IsNullOrWhiteSpace($scan.ErrorText) -and
            $scan.Output -notmatch '(?im)^\s*(?:error|failed|scan failed|scan canceled|scan cancelled|usage:)' -and
            ([IO.File]::Exists($result.Path) -or [IO.Directory]::Exists($result.Path))) {
            $result.State = 'Clean'
            $result.Detail = 'Microsoft Defender สแกนเสร็จและไม่รายงานภัยคุกคามในเป้าหมายนี้'
        } elseif ($scan.Code -eq 2) {
            $result.Detail = 'Defender ส่งรหัส 2 อาจพบภัยคุกคามหรือสแกนผิดพลาด โปรดตรวจสอบใน Windows Security'
        } else {
            $result.Detail = "ยืนยันผลการสแกนไม่ได้ (รหัส $($scan.Code)) โปรดตรวจสิทธิ์และสถานะ Microsoft Defender"
        }
    } catch {
        $result.Detail = 'เรียก Microsoft Defender ไม่สำเร็จ โปรดตรวจสิทธิ์และสถานะการป้องกันใน Windows Security'
    }
    $result
}
