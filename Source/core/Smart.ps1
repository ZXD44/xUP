# Windows discovery reads program metadata only. Never run the applications to identify them.
function Get-LocalInventory {
    $installed=@()
    if ($Target -eq 'Windows') {
        $roots=@('HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall',
            'HKLM:\Software\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall',
            'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall')
        $installed=@(Get-ChildItem -Path $roots -ErrorAction SilentlyContinue |
            ForEach-Object { [pscustomobject]@{Name=$_.GetValue('DisplayName'); Version=$_.GetValue('DisplayVersion')} } |
            Where-Object Name)
    }
    $dirs=@()
    $extensions=@()
    if ($Target -eq 'Windows') {
        Refresh-InstallerPath
        $dirs=@(($env:Path -split ';') + @("$HOME\.local\bin","$HOME\.bun\bin","$HOME\.cargo\bin","$HOME\scoop\shims","$env:APPDATA\npm","$env:LOCALAPPDATA\Microsoft\WinGet\Links") | Sort-Object -Unique)
        foreach ($editor in '.vscode','.vscode-insiders','.vscode-oss','.cursor','.windsurf','.kiro','.trae','.antigravity') {
            $extensions+=@(Get-ChildItem -LiteralPath (Join-Path $HOME "$editor\extensions") -Directory -ErrorAction SilentlyContinue)
        }
    }
    foreach ($package in $script:packages.Values) {
        $provider=Get-Provider $package
        $row=[pscustomobject]@{id=$package.id; name=$package.name; status='Unchecked'; version=''; provider=$provider.kind}
        if ($Target -eq 'Windows') {
            $row.status=if ($provider) { 'Missing' } else { 'Manual' }
            $candidates=@($package.detectPaths)
            foreach ($dir in $dirs) {
                if (!$dir -or $dir -notmatch '^[a-zA-Z]:\\' -or $dir -match '\\WindowsApps\\OpenAI\.CodexPrimaryRuntime') { continue }
                foreach ($cmd in $package.commands) {
                    if ($cmd -in @('python','python3') -and $dir -like '*\WindowsApps') { continue }
                    foreach ($suffix in @('.exe','.cmd','.bat','.ps1')) { $candidates+=[IO.Path]::Combine($dir,$cmd+$suffix) }
                }
            }
            foreach ($path in $candidates) {
                if (!$path) { continue }
                $full=[Environment]::ExpandEnvironmentVariables($path)
                if (![IO.File]::Exists($full)) { continue }
                $row.status='Detected'
                try { $row.version=[Diagnostics.FileVersionInfo]::GetVersionInfo($full).ProductVersion } catch { $row.version='' }
                break
            }
            if ($package.id -eq 'wsl2') { $row.status='Unchecked'; $row.version='' }
        }
        if ($Target -eq 'Windows') {
            foreach ($name in $package.displayNames) {
                $match=$installed | Where-Object Name -Like $name | Select-Object -First 1
                if ($match) { $row.status='Detected'; $row.version=$match.Version; break }
            }
            if ($package.appxName) {
                $app=Get-ItemProperty -Path "HKCU:\Software\Classes\Local Settings\Software\Microsoft\Windows\CurrentVersion\AppModel\Repository\Packages\$($package.appxName)_*" -ErrorAction SilentlyContinue | Select-Object -First 1
                if ($app) { $row.status='Detected'; $row.version=($app.PSChildName -split '_')[1] }
            }
            if ($package.extensionId) {
                $ext=$extensions | Where-Object { $_.Name -match ('^'+[regex]::Escape($package.extensionId)+'-\d+\.') } | Select-Object -First 1
                if ($ext) { $row.status='Detected'; $row.version=$ext.Name.Substring($package.extensionId.Length+1) }
            }
            if ($row.status -ne 'Detected') {
                foreach ($pattern in $package.detectPathPatterns) {
                    $expanded=[Environment]::ExpandEnvironmentVariables($pattern)
                    if (Test-Path -Path $expanded -PathType Leaf -ErrorAction SilentlyContinue) { $row.status='Detected'; break }
                }
            }
        }
        $row
    }
}

function Get-SmartAdapters($Registry,$Inventory) {
    $seen=@{}
    foreach ($row in $Inventory) {
        if ($row.status -notin @('Installed','Detected')) { continue }
        $adapter=$Registry.Adapters | Where-Object id -eq $row.id | Select-Object -First 1
        $folder=$adapter.skills.global
        if ($folder -and !$seen.ContainsKey($folder)) {
            $seen[$folder]=$true
            $adapter
        }
    }
}

function Invoke-BundleScan {
    $paths=@($script:sourceRoot)
    if ($env:UAI_SELF) { $paths+=$env:UAI_SELF }
    foreach ($path in $paths) {
        if ($DryRun) { "จะสแกน $path"; continue }
        $result=Invoke-InstallerScan -Path $path
        "$($result.State)  $($result.Detail)  $path"
        if ($result.State -ne 'Clean') { throw 'หยุดดำเนินการ เนื่องจากยืนยันผลสแกนไม่ได้หรือพบภัยคุกคาม' }
    }
}

function Invoke-SmartSkills($Registry,$Adapters,[switch]$ManagedOnly,[string]$ReplyMode,[string]$SkillId) {
    $skills=@($Registry.Items | Where-Object { $_.kind -eq 'skill' -and $_.availability -eq 'bundled' })
    if ($SkillId) { $skills=@($skills | Where-Object id -eq $SkillId); if (!$skills) { throw "Missing skill: $SkillId" } }
    if ($ReplyMode) { $skills=@($skills | Where-Object id -eq 'caveman'); "Caveman / $ReplyMode" }
    $receipts=Read-ContentReceipts $StateRoot
    $completed=0
    $blocked=0
    foreach ($adapter in $Adapters) {
        "เอเจนต์ $($adapter.id)  $($adapter.skills.global)"
        foreach ($entry in $skills) {
            try {
                $destination=Resolve-ContentDestination $adapter $entry Global ''
                $owned=$receipts.entries | Where-Object path -eq $destination.Path | Select-Object -First 1
                if ($ManagedOnly -and !$owned) { continue }
                $verb=if ($owned) {'Update'} else {'Enable'}
                $outcome=Invoke-InstallerContent -ReplyMode $ReplyMode -Action $verb -Registry $Registry -Item $entry.id -StateRoot $StateRoot -Adapter $adapter -Scope Global -Consent:$script:approved -DryRun:$DryRun
                $completed++
                $outcome
            } catch {
                $blocked++
                Write-Warning "$($entry.id) - $($_.Exception.Message)"
            }
        }
    }
    "สกิลที่ตรวจหรือดำเนินการสำเร็จ $completed รายการ  ติดปัญหา $blocked รายการ"
    if ($blocked) { throw "พบสกิลที่ติดตั้งหรืออัปเดตไม่ได้ $blocked รายการ ตรวจข้อความด้านบน" }
}

function Invoke-DetectedUpdates($Inventory) {
    $agy=Join-Path $env:LOCALAPPDATA 'agy\bin\agy.exe'
    if ([IO.File]::Exists($agy)) {
        if ($DryRun) { 'จะตรวจอัปเดต agy ด้วยคำสั่งของ Google' }
        else {
            Import-Module (Join-Path $PSHOME 'Modules/Microsoft.PowerShell.Security/Microsoft.PowerShell.Security.psd1') -ErrorAction Stop
            $signature=Microsoft.PowerShell.Security\Get-AuthenticodeSignature -LiteralPath $agy
            if ($signature.Status -ne 'Valid' -or $signature.SignerCertificate.Subject -notmatch 'CN=Google LLC,') { throw 'ลายเซ็น agy ไม่ผ่านการตรวจสอบ' }
            $check=Invoke-InstallerScan -Path $agy
            if ($check.State -ne 'Clean') { throw $check.Detail }
            $result=Invoke-Native $agy @('update')
            if ($result.code -ne 0) { throw "agy update ล้มเหลว $($result.code)" }
            $result.output.Trim()
        }
    }
    foreach ($row in $Inventory) {
        $package=$script:packages[$row.id]
        if ($row.status -ne 'Detected' -or $package.category -ne 'Agents' -or $package.windows.kind -ne 'winget' -or (Get-Receipt $row.id)) { continue }
        if ($row.id -eq 'antigravity-cli' -and [IO.File]::Exists($agy)) { continue }
        if ($DryRun) { "จะตรวจอัปเดต $($row.name) ผ่าน WinGet"; continue }
        $before=Get-PackageState $package
        if ($before.status -ne 'Installed') { "ข้าม $($row.id) เพราะ WinGet ยืนยันแพ็กเกจไม่ได้"; continue }
        $result=Invoke-PackageProvider $package $package.windows Update
        if ($result.code -notin @(0,-1978335189)) { throw "WinGet อัปเดต $($row.id) ไม่สำเร็จ ($($result.code))" }
        $after=Get-PackageState $package
        if ($after.status -ne 'Installed') { throw "ยืนยันรุ่นหลังอัปเดต $($row.id) ไม่ได้" }
        "$($row.name)  $($before.version) -> $($after.version)"
    }
}

function Invoke-SmartOperation([string]$Mode) {
    if ($Target -ne 'Windows') { throw 'ใช้เมนูขั้นสูงสำหรับแพ็กเกจใน WSL' }
    $registry=Import-InstallerContent -ProjectRoot $script:sourceRoot
    $inventory=@(Get-LocalInventory)
    $adapters=@(Get-SmartAdapters $registry $inventory)
    foreach ($row in $inventory) {
        if ($row.status -eq 'Detected' -and $script:packages[$row.id].category -eq 'Agents') {
            $adapter=$registry.Adapters | Where-Object id -eq $row.id | Select-Object -First 1
            if (!$adapter.skills.global) { "ตรวจพบ $($row.id) แต่ไม่มีพาธสกิลระดับผู้ใช้ที่ยืนยันได้ จึงข้าม" }
        }
    }
    if ($Mode -eq 'Ponytail') {
        if (!$adapters) { throw 'ไม่พบเอเจนต์ที่รองรับสกิลระดับผู้ใช้' }
        Invoke-SmartSkills $registry $adapters -SkillId ponytail
        return
    }
    if ($Mode -eq 'Caveman') {
        if (!$adapters) { throw 'ไม่พบเอเจนต์ที่รองรับสกิลระดับผู้ใช้' }
        Invoke-SmartSkills $registry $adapters -ReplyMode $CavemanMode
        return
    }
    $script:ledger=Get-InstallerLedger
    $errors=@()
    if ($Mode -eq 'SmartUpdate') {
        $ids=@($script:ledger.entries | Where-Object { $_.target -eq 'Windows' -and $_.status -eq 'managed' } | ForEach-Object id)
        $plan=@(Get-PackagePlan $ids | Where-Object id -in $ids)
        if (!$DryRun) { New-InstallerBackup -SelectedFiles @() }
        $packageAction='Update'
        try { Invoke-DetectedUpdates $inventory } catch { $errors+=$_.Exception.Message }
    } else {
        $ids=@($script:profiles.Smart.items)
        if (!$adapters) { $ids+='codex' }
        $plan=@(Get-PackagePlan $ids)
        $packageAction='Install'
    }
    if ($Mode -eq 'SkillsAll') { $plan=@() }
    if ($plan.Count) {
        try { Invoke-PackagePlan $plan $packageAction }
        catch { $errors+=$_.Exception.Message }
        if (!$DryRun) { $adapters=@(Get-SmartAdapters $registry @(Get-LocalInventory)) }
    }
    if (!$adapters) {
        if (!$DryRun) { $errors+='ไม่พบเอเจนต์ที่รองรับสกิลระดับผู้ใช้' }
        else { 'จะตรวจหาเอเจนต์อีกครั้งหลังติดตั้ง' }
    } else {
        Invoke-SmartSkills $registry $adapters -ManagedOnly:($Mode -eq 'SmartUpdate')
    }
    if ($errors) { throw ($errors -join ' / ') }
}

function Show-SmartHome {
    $registry=Import-InstallerContent -ProjectRoot $script:sourceRoot
    $inventory=@(Get-LocalInventory)
    $agents=@($inventory | Where-Object { $_.status -eq 'Detected' -and $script:packages[$_.id].category -eq 'Agents' })
    $skills=@($registry.Items | Where-Object { $_.availability -eq 'bundled' -and $_.kind -eq 'skill' })
    $saved=@(Get-InstallerContentStatus -StateRoot $StateRoot)
    $active=@($saved | Where-Object { $_.State -eq 'Enabled' -and $_.Id -in $skills.id } | Select-Object -ExpandProperty Id -Unique)
    $agentText = (@($agents | ForEach-Object { if ($_.id -eq 'antigravity-cli') {'agy'} else {$_.id} }) -join ', ')
    if (!$agentText) { $agentText = 'ยังไม่พบ (จะติดตั้ง Codex CLI ให้อัตโนมัติ)' }
    Write-Host ''
    Write-Host '  :: xUP v0.0.1  —  by ZirconX (github.com/ZXD44)' -ForegroundColor Cyan
    Write-Host '  ------------------------------------------------------------------------' -ForegroundColor DarkGray
    Write-Host ("  status   agents: {0}  |  skills: {1}/{2} active" -f $agentText, $active.Count, $skills.Count) -ForegroundColor Gray
    Write-Host '  ------------------------------------------------------------------------' -ForegroundColor DarkGray
    Write-Host '  [1] ติดตั้งชุดครบ + สกิลทั้งหมด (แนะนำ)' -ForegroundColor Green
    Write-Host '  [2] ถอนรายการที่ตัวติดตั้งดูแล (uninstall)' -ForegroundColor Yellow
    Write-Host '  [3] อัปเดตแพ็กเกจและสกิล (update)' -ForegroundColor White
    Write-Host '  [4] ตรวจเครื่อง / ซ่อมแซม (doctor)' -ForegroundColor White
    Write-Host '  [5] ดูสกิลและโปรแกรมที่ติดตั้ง (list)' -ForegroundColor White
    Write-Host '  [6] เลือกติดตั้งเอง (custom)' -ForegroundColor White
    Write-Host '  [7] สำรอง / กู้คืน (backup)' -ForegroundColor White
    Write-Host '  [8] เมนูขั้นสูง (advanced)' -ForegroundColor White
    Write-Host ''
    Write-Host '  extras:' -ForegroundColor DarkCyan
    Write-Host '  ├─ [P] ponytail   ติดตั้งหรืออัปเดตให้ทุกเอเจนต์ที่รองรับ' -ForegroundColor Cyan
    Write-Host '  ├─ [C] caveman    ตั้งโหมดความยาวคำตอบ (Normal / Smart / Ultra)' -ForegroundColor Cyan
    Write-Host '  └─ [9] scan       สแกนไวรัส (Microsoft Defender)' -ForegroundColor Cyan
    Write-Host '  [0] ออกจากโปรแกรม (exit)' -ForegroundColor DarkGray
    Write-Host '  ------------------------------------------------------------------------' -ForegroundColor DarkGray
    if ($DryRun) { Write-Host '  [!] dry-run mode (จำลองการทำงาน)' -ForegroundColor Yellow }
    $choice=Read-Host '  zxd44@xUP:~$'
    if ($choice -match '^0[1-9]$') { $choice=$choice.Substring(1) }
    if (!$choice -or $choice -in @('0','00')) { return 'Exit' }
    try {
    switch ($choice) {
        '1' {
            Write-Host ('เครื่องมือ  '+($script:profiles.Smart.items -join ', '))
            $destinations=@(Get-SmartAdapters $registry $inventory)
            if (!$destinations) { Write-Host 'จะเพิ่ม Codex CLI หากยังไม่มีเอเจนต์ที่รองรับ' }
            foreach ($adapter in $destinations) { Write-Host "$($adapter.id)  $($adapter.skills.global)" }
            Write-Host "สกิล $($skills.Count) รายการ ใช้ได้ทุกโปรเจกต์ในบัญชีนี้"
            Invoke-Action SmartInstall 3>&1 | Show-MenuResult
        }
        '2' { Invoke-MenuSelection 18 }
        '3' { Write-Host 'รวม agy จาก Google และเอเจนต์ที่ WinGet ยืนยันได้ แม้ติดตั้งไว้ก่อนหน้านี้'; Invoke-Action SmartUpdate 3>&1 | Show-MenuResult }
        '4' { Show-MenuPackages Check; if ((Read-Host 'พิมพ์ 1 เพื่อซ่อมแซม หรือ Enter เพื่อกลับ') -eq '1') { Invoke-MenuSelection 15 } }
        '5' {
            foreach ($row in Get-LocalInventory | Where-Object status -eq 'Detected') { Write-Host "$($row.id)   $($row.name)   $($row.version)" }
            foreach ($record in $saved) { Write-Host "$($record.Agent)   $($record.Id)   $($record.Version)   $($script:menuStates[$record.State])   $($record.Path)" }
        }
        '6' { Invoke-MenuSelection 3 }
        '7' { $option=Read-Host '[1] สำรอง  [2] กู้คืน'; if ($option -eq '1') { Invoke-MenuSelection 16 } elseif ($option -eq '2') { Invoke-MenuSelection 17 } }
        '8' { return 'Advanced' }
        'P' {
            foreach ($adapter in Get-SmartAdapters $registry $inventory) { Write-Host "$($adapter.id)  $($adapter.skills.global)" }
            Invoke-Action Ponytail 3>&1 | Show-MenuResult
        }
        'C' {
            $pick=Read-Host '[1] Normal  [2] Smart Saver (แนะนำ)  [3] Ultra Saver  [Enter] กลับ'
            if ($pick -match '^[123]$') {
                $CavemanMode=@('Normal','Smart','Ultra')[([int]$pick - 1)]
                Write-Host "Caveman / $CavemanMode"
                Invoke-Action Caveman 3>&1 | Show-MenuResult
            }
        }
        '9' { Invoke-Action Scan | Show-MenuResult }
        default { Invoke-MenuSelection $choice }
    }
    } catch { Write-Host (Get-MenuMessage $_.Exception.Message) -ForegroundColor Yellow }
}
