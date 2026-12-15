# xUP v0.0.1 — คู่มือซอร์สและคำสั่งเชิงลึก

คัดลอกเฉพาะ [INSTALL.bat](../INSTALL.bat) ไปใช้ได้ ดับเบิลคลิก เปิดเมนู แล้วเลือกหมายเลข พิมพ์ **ยืนยัน** หรือ **YES** เมื่อระบบแสดงรายการเปลี่ยนแปลง ใช้บัญชี Windows เดิมตอนถอน

| เมนู | ผลที่ได้ |
|---|---|
| 1 | ติดตั้งเครื่องมือพัฒนา 12 รายการตามโปรไฟล์ Smart พร้อมเปิดสกิลข้อความทั้งหมดที่ผ่านการตรวจสำหรับเอเจนต์ที่พบและรองรับพาธระดับผู้ใช้ เพิ่ม Codex CLI หากยังไม่พบปลายทาง |
| 2 | แสดงรายการก่อนถอนแพ็กเกจและสกิลที่ตัวติดตั้งดูแล รวมถึงรุ่นก่อนหน้า เก็บไฟล์ที่ผู้ใช้แก้เองไว้ |
| 3 | อัปเดตแพ็กเกจที่ดูแล สกิลระดับผู้ใช้ที่มีประวัติและเอเจนต์ที่พบ เอเจนต์เดิมที่ WinGet ยืนยันได้ และ agy ที่ติดตั้งในพาธมาตรฐานพร้อมลายเซ็น Google |
| 4 | ตรวจเครื่องและเลือกซ่อมแซม |
| 5 | ดูโปรแกรมที่ตรวจพบและชื่อ รุ่น สถานะ พาธของสกิลที่จัดการ |
| 6 | เลือกแพ็กเกจเอง |
| 7 | สำรองหรือกู้คืน |
| 8 | เมนูขั้นสูงแบบเดิม รวมการจัดการสกิลรายตัวใน 07 และดูขอบเขตของเอเจนต์ใน 20 |
| P | สแกนเครื่องและติดตั้งหรืออัปเดตเฉพาะ Ponytail ให้ทุกเอเจนต์ที่มีพาธรองรับ |
| 9 | สแกนตัวติดตั้งและไฟล์ที่แตกออกด้วย Microsoft Defender |
| 0 | ออก |

เมนู 1 และ 3 สแกนไฟล์ตัวติดตั้งก่อนเปลี่ยนแปลง หากยืนยันผลไม่ได้ ระบบจะหยุด การสแกนนี้ไม่ครอบคลุมทั้งเครื่องหรือทุกแพ็กเกจที่ดาวน์โหลดภายหลัง ตัวจัดการแพ็กเกจตรวจไฟล์ตามกลไกของตนเอง MCP, Hooks, WSL และโปรแกรมขนาดใหญ่เป็นตัวเลือกแยก

กด C เพื่อเลือก Caveman สำหรับเอเจนต์ที่ตรวจพบ เลือก 1 Normal, 2 Smart Saver (ค่าเริ่มต้น) หรือ 3 Ultra Saver เมื่อเรียกใช้สกิล เช่น “ใช้ Caveman สรุปผลทดสอบ” ระบบจะใช้โหมดที่บันทึกไว้

Ponytail ใช้ลดความซับซ้อนของโค้ด เรียกด้วย `$ponytail` ใน Codex หรือ `/ponytail` ใน agy ตามด้วย lite, full (ค่าเริ่มต้น), ultra หรือ off สำหรับเครื่องเดิมกด P หรือใช้เมนู 8 → 07 เพื่อเพิ่มเฉพาะ ponytail หรือใช้ SkillsAll เพื่อติดตั้งทั้งชุด เมนู 3 อัปเดตเฉพาะสกิลที่เคยติดตั้ง

สกิล 54 ชื่อรวมไฟล์ที่จัดทำเองและ REA ที่ปรับใช้ 2 รายการ ดู [รายการสกิล](reports/SKILLS.md) กับ [ตารางเอเจนต์](reports/COMPATIBILITY.md) สกิลชื่อเดียวกันที่ใช้ร่วมหลายโปรแกรมจะถูกวางเพียงครั้งเดียวต่อโฟลเดอร์ Codex ใช้ ~/.agents/skills ส่วน agy และ Antigravity IDE ใช้ ~/.gemini/config/skills ร่วมกัน รีเฟรชหน้า Skills ของ Codex หรือใช้ /skills reload ใน agy

ตัวอย่างคำสั่งในโฟลเดอร์ที่วางไฟล์

    .\INSTALL.bat -Action Inventory
    .\INSTALL.bat -Action Ponytail -DryRun
    .\INSTALL.bat -Action SmartInstall -DryRun
    .\INSTALL.bat -Action SkillsAll -Consent
    .\INSTALL.bat -Action SmartUpdate -DryRun
    .\INSTALL.bat -Action Scan
    .\INSTALL.bat -Action ContentStatus

โฟลเดอร์ Source เก็บซอร์ส คู่มือ และชุดทดสอบ รัน .\Source\build\Build.ps1 เพื่อสร้างไฟล์หลักใหม่ ทางลัดเดิมอยู่ใน Source\launchers คำสั่ง Install -Profile Recommended ยังใช้โปรไฟล์เดิมเพื่อรองรับสคริปต์ที่มีอยู่

## โปรไฟล์และเครื่องมือ

| โปรไฟล์ | รายการหลัก |
|---|---|
| Minimal | Git และ ripgrep |
| Recommended | Git, ripgrep, fd, Codex |
| Token Saver | Git, ripgrep, fd และ RTK ที่เรียกใช้เอง |
| Developer | Runtime และ CLI สำหรับงานพัฒนา รวม VS Code |
| Full Stack | เพิ่ม pnpm และเลือก Docker Desktop ได้ |
| UI/UX Designer | Node.js, pnpm, VS Code และเครื่องมือค้นไฟล์ |
| Security | Gitleaks, OSV-Scanner และ CLI พื้นฐาน |
| Enterprise | Git, ripgrep, PowerShell 7, jq และ 7-Zip |
| Ultimate | เตรียมดาวน์โหลดรายการที่รองรับและเก็บสกิลในคลังกลาง |
| Custom | เลือกรายการด้วย `-Item` |

```powershell
.\INSTALL.bat -Action List -Category Agents
.\INSTALL.bat -Action Install -Item git,ripgrep -DryRun
.\INSTALL.bat -Action Stage -Profile Ultimate -Consent
.\INSTALL.bat -Action Check -Online -Consent
```

Docker Desktop, Build Tools และ Visual C++ Runtime x64 เป็นตัวเลือกที่ต้องระบุ `-IncludeOptional` ใช้ `-Proxy http://proxy.example:8080` กับ WinGet หรือ npm ได้ สำหรับ VS Code และ APT ให้ตั้ง Proxy ที่ตัวโปรแกรมหรือ Distribution โปรไฟล์ Ultimate ใช้ผู้ให้บริการที่พร้อมอยู่แล้ว โดยเฉพาะ WinGet และ npm สำหรับดาวน์โหลด การ Stage ยังไม่ครอบคลุม APT หรือ VS Code Marketplace และคลังที่ดาวน์โหลดไม่ใช่ชุดติดตั้งออฟไลน์แบบสำเร็จรูป

## WSL2

```powershell
.\INSTALL.bat -Action InstallWsl -Distro Ubuntu -DryRun
.\INSTALL.bat -Action InstallWsl -Distro Ubuntu -Consent
.\INSTALL.bat -Action Install -Target WSL -Distro Ubuntu -Profile Minimal -DryRun
```

เปิด Distribution ครั้งแรกเพื่อตั้งค่าผู้ใช้และรีสตาร์ตเมื่อ Windows แจ้ง รองรับ APT ใน Debian/Ubuntu ที่มีแหล่งแพ็กเกจลงนามและให้เรียก APT ผ่าน sudo แบบไม่โต้ตอบ เครื่องมือ npm บน WSL ต้องมี Node.js/npm เวอร์ชันที่รองรับใน Distribution นั้น การกำหนด Skills และ Rules ผ่าน Adapter ใช้พาธของ Windows [เอกสาร WSL](https://learn.microsoft.com/en-us/windows/wsl/install)

## Skills, MCP และการวิเคราะห์ไบนารี

```powershell
.\INSTALL.bat -Action ContentList -Category coding-skills
.\INSTALL.bat -Action Search -Item debugging
.\INSTALL.bat -Action List -Category "Reverse Engineering"
.\INSTALL.bat -Action Install -Item ilspy,pe-bear,detect-it-easy -DryRun
.\INSTALL.bat -Action Enable -Item static-artifact-review -Agent codex -Scope Project -ProjectPath "C:\work\my-project" -DryRun
```

หลังตรวจพาธที่แสดงจาก Dry Run ให้เปลี่ยนเป็น `-Consent` เมื่อต้องการเปิดใช้จริง โฟลเดอร์โปรเจกต์ต้องมีอยู่แล้ว ใช้ `ContentStatus` ตรวจรายการ ใช้ `Disable` พร้อม Agent และ Scope เดิมเพื่อถอนรายการที่ยังคงตรงกับไฟล์ที่ตัวติดตั้งสร้าง `lean-engineering` เป็น Rules แบบกระชับสำหรับ Adapter ที่รองรับ ใช้ `Search -Online -Consent` เพื่อค้น GitHub โดยส่งเฉพาะข้อความค้นหาไปยัง GitHub

เพิ่มสกิล `static-artifact-review` สำหรับตรวจ hash, ลายเซ็น, โครงสร้างไฟล์และที่มาของไบนารีที่ได้รับอนุญาต ILSpy, PE-bear และ Detect It Easy เลือกติดตั้งได้ มีรายการอ้างอิง Ghidra, Sigcheck, Process Monitor, JADX และ WebAssembly Binary Toolkit เมนู 07 มีสกิลที่ปรับจาก REA_Skill สองรายการ ได้แก่ `rea-artifact-format` และ `rea-bug-fix` ทั้งคู่ทำงานจากไฟล์ข้อความ หากต้องการถอนเฉพาะสองสกิลนี้จาก Codex ระดับผู้ใช้ ให้รัน `.\INSTALL.bat -Action Disable -Item rea-artifact-format,rea-bug-fix -Agent codex -Scope Global -Consent` MCP และ Hooks เปิดใช้ตามขอบเขตที่ยืนยันจาก Adapter โดย MCP สำหรับอ่านเอกสารสาธารณะต้องได้รับความยินยอมแยก

## สำรอง กู้คืน และถอนการติดตั้ง

```powershell
.\INSTALL.bat -Action Update -DryRun
.\INSTALL.bat -Action Repair -DryRun
.\INSTALL.bat -Action Backup -ConfigFile "C:\work\my-project\AGENTS.md" -Consent
.\INSTALL.bat -Action Restore -BackupPath "C:\path\to\snapshot" -ConfigFile "C:\work\my-project\AGENTS.md" -Replace -DryRun
.\INSTALL.bat -Action Uninstall -Item repomix -DryRun
```

ข้อมูลตัวติดตั้งเก็บใน `%LOCALAPPDATA%\AI-Ultimate-Installer` หรือพาธที่ระบุใน `-StateRoot` การสำรองเก็บหลักฐานรายการที่จัดการ และคัดลอกเฉพาะไฟล์ที่ระบุเอง การกู้คืนตรวจ SHA-256 และใช้ `-Replace` เมื่อมีไฟล์เดิม โดยสำรองไฟล์ที่จะแทนที่ก่อน หากเลือกไฟล์ที่มีความลับ สำเนาจะมีข้อมูลเดียวกัน จึงควรเก็บในโฟลเดอร์ส่วนตัว หากต้องการเลือกหลายไฟล์ให้เรียก `SETUP.ps1` จาก PowerShell และส่งอาร์เรย์ของพาธ

Update, Repair และ Uninstall ใช้หลักฐานของรายการที่ตัวติดตั้งจัดการ หากยืนยันเจ้าของไม่ได้จะหยุดให้ตรวจสอบด้วยตัวจัดการแพ็กเกจเดิม การย้อนการติดตั้งทำได้ด้วยการถอนรายการที่ยืนยันเจ้าของได้ กู้ไฟล์จาก Snapshot หรือปิดใช้ Content ที่ตัวติดตั้งสร้าง การถอนแพ็กเกจ APT ต้องตรวจผลกระทบใน Distribution ด้วยตนเอง

- [รายงานการค้นคว้า](reports/RESEARCH.md)
- [ตารางความเข้ากันได้](reports/COMPATIBILITY.md)
- [รายงานการลด Token และเครื่องมือซ้ำซ้อน](reports/TOKEN-OPTIMIZATION.md)
- [รายงานความปลอดภัย](security/SECURITY.md)
- [ผลและข้อจำกัดการทดสอบ](reports/TEST-REPORT.md)
