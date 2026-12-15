# Thai presentation for the interactive installer. CLI identifiers stay stable.
$script:menuActions=@{
    Caveman='ติดตั้งหรือตั้งโหมด Caveman สำหรับเอเจนต์ที่พบ'
    SmartInstall='ติดตั้งชุดครบและเปิดใช้สกิล';SmartUpdate='อัปเดตรายการที่ดูแล';SkillsAll='เปิดใช้สกิลทั้งหมด'
    Install='ติดตั้ง'; Stage='ดาวน์โหลดและเตรียมไฟล์'; Update='อัปเดต'; Repair='ซ่อมแซม'
    Backup='สำรองการตั้งค่า'; Restore='กู้คืนการตั้งค่า'; Uninstall='ถอนการติดตั้ง'
    ContentStage='เก็บไว้ในคลัง'; Enable='เปิดใช้งาน'; Disable='ปิดใช้งาน'
    InstallWsl='ติดตั้ง WSL2'; Search='ส่งคำค้นไปยัง GitHub'
    'requests to the public package registries'='ตรวจการเชื่อมต่อคลังแพ็กเกจออนไลน์'
}
$script:menuStates=@{
    Installed='ติดตั้งแล้ว'; Detected='ตรวจพบ'; Missing='ยังไม่พบ'; Unknown='ตรวจสอบไม่ได้'
    Unchecked='ยังไม่ได้ตรวจ'; Manual='ติดตั้งเอง'; Enabled='เปิดใช้งานแล้ว'; Disabled='ปิดใช้งานแล้ว'
    Staged='เก็บไว้ในคลังแล้ว'; Review='ดูข้อมูลเท่านั้น'; Unmanaged='อยู่นอกการจัดการ'
    Conflict='พบการแก้ไข จึงเก็บไฟล์ไว้'; WouldStage='จะเก็บไว้ในคลัง'
    WouldEnable='จะเปิดใช้งาน'; WouldDisable='จะปิดใช้งาน'; WouldUpdate='จะอัปเดต'
    WouldSearch='จะค้นหาออนไลน์'
}
$script:menuProfiles=@{
    Smart='เครื่องมือชุดครบ'
    Minimal='เครื่องมือพื้นฐาน'; Recommended='ชุดแนะนำ'; 'Token Saver'='ประหยัดโทเคน'
    Developer='พัฒนาซอฟต์แวร์'; 'Full Stack'='พัฒนาเว็บครบชุด'; 'UI/UX Designer'='ออกแบบ UI/UX'
    Security='ความปลอดภัย'; Enterprise='งานองค์กร'; Ultimate='ดาวน์โหลดเก็บไว้'
}

function Confirm-MenuAction([string]$Operation) {
    $label=$script:menuActions[$Operation]
    Write-Host ''
    Write-Host ("  :: ยืนยันการ{0}" -f $label) -ForegroundColor Cyan
    if ($Item) { Write-Host ('  ├─ รายการ: ' + ($Item -join ', ')) -ForegroundColor White }
    if ($Operation -in @('Install','Stage','Update','SmartInstall','SmartUpdate')) {
        Write-Host '  └─ หมายเหตุ: รวมการยอมรับเงื่อนไขแพ็กเกจจาก WinGet' -ForegroundColor DarkGray
    }
    $answer=(Read-Host '  พิมพ์ y เพื่อยืนยัน (หรือ Enter เพื่อยกเลิก)').Trim()
    if ($answer -notmatch '^(y|yes|ยืนยัน)$') { throw 'ยกเลิกแล้ว' }
}

function Get-MenuMessage([string]$Message) {
    switch -Regex ($Message) {
        '^No managed packages selected' { return 'ไม่มีแพ็กเกจที่ตัวติดตั้งดูแลในรายการนี้' }
        '^WinGet unavailable' { return 'ไม่พบ WinGet กรุณาติดตั้งหรืออัปเดต App Installer จาก Microsoft Store' }
        '^Could not lock' { return 'เปิดแฟ้มข้อมูลไม่ได้ โปรดปิดตัวติดตั้งหน้าต่างอื่นแล้วตรวจสิทธิ์ของโฟลเดอร์' }
        '^Unknown package: (.+)' { return "ไม่พบรหัสแพ็กเกจ $($Matches[1])" }
        '^Unknown adapter: (.+)' { return "ไม่พบเอเจนต์ $($Matches[1]) ดูรหัสที่เมนู 20" }
        '^Unknown content ID: (.+)' { return "ไม่พบรหัสรายการ $($Matches[1])" }
        '^Review-only catalog entry: (.+)' { return "รายการนี้เปิดดูข้อมูลได้เท่านั้น  $($Matches[1])" }
        '^Select an agent' { return 'กรุณาเลือกรหัสเอเจนต์จากเมนู 20' }
        '^Use -ProjectPath' { return 'กรุณาระบุพาธเต็มของโฟลเดอร์โปรเจกต์ที่มีอยู่แล้ว' }
        '^(\S+) has no writable' { return "เอเจนต์ $($Matches[1]) ยังไม่รองรับการเขียนรายการนี้ในขอบเขตที่เลือก" }
        '^Existing or changed user configuration preserved: (.+)' { return "พบไฟล์เดิมหรือไฟล์ที่มีการแก้ไข จึงเก็บไว้ที่ $($Matches[1])" }
        '^Existing skill directory preserved: (.+)' { return "พบโฟลเดอร์สกิลเดิม จึงเก็บไว้ที่ $($Matches[1])" }
        '^Content changed outside the installer. File preserved: (.+)' { return "เก็บไฟล์ที่แก้ไขเองไว้ที่ $($Matches[1])" }
        '^Content checksum failed for (.+)' { return "ตรวจพบข้อมูลสกิลไม่ตรงกับค่า SHA-256  $($Matches[1])" }
        '^Backup saved to (.+)' { return "สำรองข้อมูลแล้วที่ $($Matches[1])" }
        '^Would snapshot' { return 'จะสำรองประวัติการติดตั้งและไฟล์ตั้งค่าที่เลือก' }
        '^Backup integrity check failed' { return 'ตรวจสอบสำเนาไม่ผ่าน กรุณาเลือกสำเนาอื่น' }
        '^Backup has no unique payload for (.+)' { return "ไม่พบสำเนาที่ตรงกับไฟล์ $($Matches[1]) เพียงรายการเดียว" }
        '^File exists. Use -Replace.+: (.+)' { return "พบไฟล์เดิม จึงยกเลิกการเขียนทับ $($Matches[1])" }
        '^Restored (.+)' { return "กู้คืนแล้ว  $($Matches[1])" }
        '^WSL is unavailable' { return 'ยังใช้งาน WSL ไม่ได้ โปรดเลือกเมนู 24 แล้วเปิด Linux เพื่อตั้งค่าครั้งแรก' }
        '^WSL setup failed' { return 'ติดตั้ง WSL ไม่สำเร็จ โปรดตรวจสิทธิ์ผู้ดูแลระบบ รุ่น Windows และการรีสตาร์ตที่ค้างอยู่' }
        '^WSL setup command completed' { return 'ส่งคำสั่งติดตั้ง WSL สำเร็จ รีสตาร์ตตามที่ Windows แจ้ง แล้วเปิด Linux เพื่อตั้งค่าครั้งแรก' }
        '^Would run (.+)' { return "จะเรียกคำสั่ง $($Matches[1])" }
        '^Native adapter configuration' { return 'โปรดเลือก Windows เมื่อตั้งค่าสกิล กฎ หรือ MCP' }
        '^(\S+) already available' { return "พบ $($Matches[1]) อยู่แล้ว ข้ามการติดตั้ง" }
        '^(\S+) already meets' { return "$($Matches[1]) เป็นรุ่นที่กำหนดแล้ว" }
        '^(\S+) skipped \(optional\)' { return "ข้าม $($Matches[1]) ซึ่งเป็นรายการเสริม" }
        '^(\S+) skipped \(no staging' { return "ข้าม $($Matches[1]) เพราะยังไม่รองรับการดาวน์โหลดเก็บไว้" }
        '^Stage content (\S+) \[(\w+)\]' { return "$($script:menuStates[$Matches[2]])  $($Matches[1])" }
        '^(\w+) (\S+) \[(\w+)\] (.*)' { return "$($script:menuActions[$Matches[1]]) $($Matches[2])  [$($script:menuStates[$Matches[3]])] $($Matches[4])" }
        '^(\w+) finished: (.+)' { return "$($script:menuActions[$Matches[1]]) $($Matches[2]) สำเร็จ" }
        '^(\d+) package operation' { return "ดำเนินการไม่สำเร็จ $($Matches[1]) รายการ" }
        '^(\S+) - Provider status is unavailable' { return "$($Matches[1])  ตรวจสถานะไม่ได้ โปรดตรวจตัวจัดการแพ็กเกจและแหล่งดาวน์โหลด" }
        '^(\S+) - A dependency failed' { return "$($Matches[1])  ติดตั้งเครื่องมือที่จำเป็นไม่สำเร็จ" }
        '^(\S+) - Provider returned code (-?\d+)' { return "$($Matches[1])  ตัวจัดการแพ็กเกจแจ้งรหัส $($Matches[2]) โปรดตรวจบันทึกของโปรแกรม" }
        '^(\S+) - No automated provider.+ See (\S+)' { return "$($Matches[1])  ต้องติดตั้งเอง ดูรายละเอียดที่ $($Matches[2])" }
        default { return $Message }
    }
}

function Show-MenuResult {
    process {
        if ($_ -is [Management.Automation.WarningRecord]) { Write-Host (Get-MenuMessage $_.Message) -ForegroundColor Yellow }
        elseif ($_ -is [string]) { Write-Host (Get-MenuMessage $_) }
        elseif ($_.dest) { Write-Host "จะกู้คืนไฟล์ $($_.dest)" }
        elseif ($_.State) {
            $stateLabel=$script:menuStates[$_.State]
            if (!$stateLabel) { $stateLabel=$_.State }
            Write-Host "$stateLabel  $($_.Id)  $($_.Path)"
        }
    }
}

function Show-MenuPackages([string]$Operation) {
    Write-Host ('{0,-25} {1,-18} {2}' -f 'รหัสแพ็กเกจ','สถานะ','ชื่อและเวอร์ชัน') -ForegroundColor Cyan
    Invoke-Action $Operation 3>&1 | ForEach-Object {
        if ($_ -is [Management.Automation.WarningRecord]) { Write-Host (Get-MenuMessage $_.Message) -ForegroundColor Yellow }
        elseif ($_.id) {
            $status=$script:menuStates[$_.status]
            $version=([string]$_.version -split '\s+')[0]
            Write-Host ('{0,-25} {1}   {2} {3}' -f $_.id,$status,$_.name,$version)
        }
        else { $_ | Out-Host }
    }
}

function Show-MenuContent($Entries) {
    if (!$Entries) { Write-Host 'ไม่พบรายการที่ตรงกับคำค้น'; return }
    foreach ($entry in $Entries) {
        $status=if ($entry.availability -eq 'bundled') { 'พร้อมใช้' } else { 'ดูข้อมูลเท่านั้น' }
        Write-Host ('{0,-29} {1}  [{2}]' -f $entry.id,$entry.name,$status)
    }
}

function Show-AgentSupport {
    Write-Host 'รหัสเอเจนต์             รายการที่ตัวติดตั้งตั้งค่าให้ได้' -ForegroundColor Cyan
    $registry=Import-InstallerContent -ProjectRoot (Split-Path -Parent $PSScriptRoot)
    foreach ($adapter in $registry.Adapters) {
        $features=@(
            foreach ($kind in @('skills','rules','mcp')) {
                $section=$adapter.$kind
                $label=@{skills='สกิล';rules='กฎ';mcp='MCP'}[$kind]
                if ($section.global) { "$label (ผู้ใช้)" }
                if ($section.project) { "$label (โปรเจกต์)" }
            }
        )
        if (!$features) { $features=@('ตั้งค่าเอง') }
        Write-Host ('{0,-22} {1}' -f $adapter.id,($features -join ', '))
    }
    Write-Host 'ดูรายงานฉบับเต็มภาษาอังกฤษด้วย INSTALL.bat -Action Compatibility'
}

function Read-MenuIds {
    $value=Read-Host 'พิมพ์รหัสรายการ คั่นด้วยจุลภาค หรือกด Enter เพื่อกลับ'
    $value -split ',' | ForEach-Object { $_.Trim() } | Where-Object { $_ } | Select-Object -Unique
}

function Invoke-MenuSelection([string]$Selection) {
    $Item=@()
    $Category=''
    $Agent=''
    $ProjectPath=''
    $Scope='Project'
    $operation=$null
    switch -Regex ($Selection) {
        '^0?1$' { $Profile='Recommended'; $operation='Install' }
        '^0?2$' { $Profile='Ultimate'; $operation='Stage' }
        '^0?[3456]$|^12$|^22$' {
            $categories=@{'3'='';'4'='Dependencies';'5'='Agents';'6'='Token';'12'='Security';'22'='Reverse Engineering'}
            $Category=$categories[[string][int]$Selection]
            Show-MenuPackages List
            $Item=@(Read-MenuIds)
            if (!$Item) { return }
            $Item=@($Item | ForEach-Object { if ($_ -eq 'agy') {'antigravity-cli'} else {$_} })
            $operation='Install'
        }
        '^0?[789]$|^1[01]$' {
            $groups=@{'7'=@('coding-skills');'8'=@('ui-skills');'9'=@('memory');'10'=@('mcp');'11'=@('hooks','rules')}
            $entries=@(Invoke-Action ContentList | Where-Object category -in $groups[[string][int]$Selection])
            Show-MenuContent $entries
            $choice=Read-Host '[1] เก็บไว้ในคลัง  [2] เปิดใช้งาน  [3] ปิดใช้งาน  [Enter] กลับ'
            if (!$choice) { return }
            $operation=@{'1'='ContentStage';'2'='Enable';'3'='Disable';Stage='ContentStage';Enable='Enable';Disable='Disable'}[$choice]
            if (!$operation) { throw 'เลือกหมายเลข 1 ถึง 3' }
            $Item=@(Read-MenuIds)
            if (!$Item) { return }
            if ($operation -ne 'ContentStage') {
                $Agent=Read-Host 'รหัสเอเจนต์ เช่น codex (ดูรหัสได้ที่เมนู 20)'
                $scopeChoice=Read-Host 'พิมพ์ 1 เพื่อใช้ทุกโปรเจกต์ของผู้ใช้นี้ หรือระบุพาธเต็มของโฟลเดอร์โปรเจกต์'
                if ($scopeChoice -in @('1','GLOBAL')) { $Scope='Global' }
                elseif ($scopeChoice) { $ProjectPath=$scopeChoice.Trim('"') }
                else { return }
            }
        }
        '^13$' { $operation='Update' }
        '^14$' { Show-MenuPackages Check }
        '^15$' { $operation='Repair' }
        '^16$' {
            $file=Read-Host 'พาธไฟล์ตั้งค่า หรือกด Enter เพื่อสำรองเฉพาะประวัติการติดตั้ง'
            $ConfigFile=@()
            if ($file) { $ConfigFile=@($file.Trim('"')) }
            $operation='Backup'
        }
        '^17$' {
            $BackupPath=Read-Host 'พาธโฟลเดอร์สำเนา'
            if (!$BackupPath) { return }
            $BackupPath=$BackupPath.Trim('"')
            $original=Read-Host 'พาธเดิมของไฟล์ตั้งค่าที่ต้องการกู้คืน'
            if (!$original) { return }
            $ConfigFile=@($original.Trim('"'))
            $Replace=((Read-Host '  เขียนทับไฟล์เดิม (สำรองก่อนทับ)? พิมพ์ y เพื่อยืนยัน [y/N]').Trim()) -match '^(y|replace|แทนที่)$'
            $operation='Restore'
        }
        '^18$' {
            if (!$DryRun) {
                Write-Host 'รายการที่เลือกถอนการติดตั้ง' -ForegroundColor Yellow
                & { $DryRun=$true; Invoke-Action Uninstall 3>&1 } | Show-MenuResult
            }
            $operation='Uninstall'
        }
        '^19$' {
            Write-Host 'แนวทางลดการใช้โทเคน' -ForegroundColor Cyan
            Write-Host 'ค้นหาไฟล์ด้วย ripgrep หรือ fd ก่อน แล้วอ่านเฉพาะส่วนที่เกี่ยวข้อง'
            Write-Host 'RTK ช่วยย่อผลลัพธ์จากเทอร์มินัล ตรวจผลฉบับเต็มเมื่อวิเคราะห์ข้อผิดพลาด'
            Write-Host 'Repomix ใช้รวมไฟล์ที่เลือก ควรตรวจข้อมูลลับก่อนแชร์'
            Write-Host 'หลีกเลี่ยงการย่อข้อมูลซ้ำหลายชั้น และรักษาคำสั่งส่วนต้นให้คงที่เพื่อใช้แคช'
            Write-Host 'ยังไม่มีผลวัดการประหยัดโทเคนบนเครื่องนี้'
            Write-Host 'ดูรายงานฉบับเต็มภาษาอังกฤษด้วย INSTALL.bat -Action TokenReport'
        }
        '^20$' { Show-AgentSupport }
        '^21$' {
            $Item=@(Read-Host 'พิมพ์คำค้นหรือรหัสสกิล')
            $entries=@(Invoke-Action Search)
            if ($Online) { $entries | Format-Table Id,Stars,Source -AutoSize | Out-Host }
            else { Show-MenuContent $entries }
        }
        '^23$' {
            $names=@($script:profiles.PSObject.Properties.Name | Where-Object { $_ -ne 'Custom' })
            for ($i=0; $i -lt $names.Count; $i++) {
                Write-Host ('[{0}] {1}  {2}' -f ($i+1),$script:menuProfiles[$names[$i]],$names[$i])
            }
            $choice=Read-Host 'เลือกหมายเลขหรือชื่อชุดติดตั้ง'
            if (!$choice) { return }
            if ($choice -match '^[1-9]$' -and [int]$choice -le $names.Count) { $choice=$names[[int]$choice-1] }
            if ($choice -notin $names) { throw 'ไม่พบชุดติดตั้งที่เลือก' }
            $Profile=$choice
            $operation='Install'
        }
        '^24$' { $operation='InstallWsl' }
        default { throw 'กรุณาเลือกหมายเลข 00 ถึง 24' }
    }
    if ($operation) { Invoke-Action $operation 3>&1 | Show-MenuResult }
}

function Show-Menu {
    $script:interactive=$true
    if ($Target -eq 'WSL') { Show-AdvancedMenu; return }
    while ($true) {
        try {
            $next=Show-SmartHome
            if ($next -eq 'Exit') { return }
            if ($next -eq 'Advanced') { Show-AdvancedMenu }
        } catch { Write-Host (Get-MenuMessage $_.Exception.Message) -ForegroundColor Yellow; return }
    }
}
function Show-AdvancedMenu {
    $script:interactive=$true
    $menu=@(
        'ออกจากโปรแกรม','ติดตั้งชุดแนะนำ','ดาวน์โหลดชุด Ultimate เก็บไว้','เลือกติดตั้งเอง','เครื่องมือพื้นฐาน','เอเจนต์ AI และ IDE',
        'เครื่องมือประหยัดโทเคน','สกิลเขียนโค้ด','สกิลออกแบบ UI/UX','หน่วยความจำและบริบท','เซิร์ฟเวอร์ MCP','ฮุกและกฎการทำงาน','ความปลอดภัยและการทดสอบ',
        'อัปเดตแพ็กเกจที่ดูแล','ตรวจสอบเครื่องมือ','ซ่อมแซมการติดตั้ง','สำรองการตั้งค่า','กู้คืนการตั้งค่า','ถอนการติดตั้ง',
        'รายงานการใช้โทเคน','การรองรับเอเจนต์','ค้นหาสกิล','วิเคราะห์โครงสร้างไฟล์','เลือกชุดติดตั้งอื่น','ติดตั้ง WSL2'
    )
    while ($true) {
        Write-Host ''
        Write-Host ("  :: xUP v0.0.1 [advanced]  |  target: {0}  —  by ZirconX (github.com/ZXD44)" -f $Target) -ForegroundColor Cyan
        Write-Host '  ------------------------------------------------------------------------' -ForegroundColor DarkGray
        Write-Host '  ติดตั้งและปรับแต่ง                     จัดการและตรวจสอบ' -ForegroundColor DarkCyan
        for ($index=1; $index -le 12; $index++) {
            $left='[{0:00}] {1}' -f $index,$menu[$index]
            $right='[{0:00}] {1}' -f ($index+12),$menu[$index+12]
            # Thai vowels and tone marks share the preceding console cell.
            $width=($left -replace '\p{Mn}','').Length
            Write-Host ('  '+$left+(' ' * [Math]::Max(1,36-$width))) -NoNewline -ForegroundColor $(if ($index -eq 1) {'Green'} else {'Gray'})
            Write-Host $right -ForegroundColor $(if ($index -eq 6) {'Yellow'} else {'Gray'})
        }
        Write-Host '  [00] กลับ / ออกจากโปรแกรม' -ForegroundColor DarkGray
        Write-Host '  ------------------------------------------------------------------------' -ForegroundColor DarkGray
        if ($DryRun) { Write-Host '  [!] dry-run mode (จำลองการทำงาน)' -ForegroundColor Yellow }
        $selection=Read-Host '  zxd44@xUP/advanced:~$'
        if ($null -eq $selection -or $selection -in @('0','00') -or (!$selection -and [Console]::IsInputRedirected)) { return }
        try { Invoke-MenuSelection $selection.Trim() }
        catch { Write-Host (Get-MenuMessage $_.Exception.Message) -ForegroundColor Yellow }
    }
}
