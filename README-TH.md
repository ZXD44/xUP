# xUP `v0.0.1`

> **ตัวติดตั้งสภาพแวดล้อม AI แบบไฟล์เดียวจบ (Windows & WSL2)** — ติดตั้ง อัปเดต ตรวจสอบ และจัดการ AI Agents, เครื่องมือ CLI และสกิลกว่า 54 รายการผ่าน [INSTALL.bat](INSTALL.bat)

[![Version](https://img.shields.io/badge/version-0.0.1-06b6d4?style=flat-square)](#)
[![Platform](https://img.shields.io/badge/platform-Windows%2010%2F11%20%7C%20WSL2-0078d4?style=flat-square)](#)
[![Author](https://img.shields.io/badge/author-ZirconX%20(ZXD44)-181717?style=flat-square&logo=github)](https://github.com/ZXD44)
[![License: MIT](https://img.shields.io/badge/license-MIT-green?style=flat-square)](LICENSE)

[English README](README.md)

---

## จุดเด่น

- **ไฟล์เดียวพกพาสะดวก**: คัดลอกเฉพาะ [INSTALL.bat](INSTALL.bat) ไปวางเครื่องไหนก็รันได้ทันทีบน Windows 10/11
- **UI ข้อความสไตล์ Linux**: เมนูเทอร์มินัลอ่านง่าย (`::`, `├─`, `└─`, `zxd44@xUP:~$`) ไม่มีกรอบเส้นขวาเบี้ยวกับสระภาษาไทย
- **SmartInstall / SmartUpdate**: ตรวจจับเอเจนต์ในเครื่องอัตโนมัติ (`agy`, Codex CLI, Hermes ฯลฯ) พร้อมติดตั้งเครื่องมือ 12 รายการและสกิลทั้งหมด
- **ปลอดภัยและตรวจสอบได้**:
  - ตรวจ **SHA-256** ของไฟล์บีบอัดภายในก่อนแตกไฟล์ทุกครั้ง
  - สแกนด้วย **Microsoft Defender** ก่อนติดตั้งหรืออัปเดต
  - รองรับ `-DryRun` จำลองการทำงานก่อนแก้ไขจริง
  - เก็บไฟล์ที่ผู้ใช้แก้ไขเองไว้ และมีระบบ **Backup / Restore**
- **รองรับ WSL2**: ติดตั้ง Ubuntu/Debian และเครื่องมือผ่าน APT/npm ได้

---

## เริ่มใช้งานด่วน

1. คัดลอก **[INSTALL.bat](INSTALL.bat)** ไปวางในโฟลเดอร์ที่ต้องการ
2. ดับเบิลคลิกเพื่อเปิดเมนู หรือรันผ่าน PowerShell / Windows Terminal:

| เมนู | คำสั่ง | หน้าที่ |
|---|---|---|
| `1` | **install** | ติดตั้งชุดครบ 12 เครื่องมือ + เปิดสกิลทั้งหมด (แนะนำ) |
| `2` | **uninstall** | แสดงรายการและถอนสิ่งที่ตัวติดตั้งดูแล (เก็บไฟล์ผู้ใช้ไว้) |
| `3` | **update** | อัปเดตแพ็กเกจ, สกิล, เอเจนต์ที่ WinGet ยืนยันได้ และ `agy` |
| `4` | **doctor** | ตรวจสภาพเครื่องและเลือกซ่อมแซม |
| `5` | **list** | ดูโปรแกรม เอเจนต์ และพาธสกิลที่ตรวจพบ |
| `6` | **custom** | เลือกติดตั้งแพ็กเกจเอง |
| `7` | **backup** | สำรอง หรือ กู้คืนการตั้งค่า |
| `8` | **advanced** | เมนูขั้นสูง 24 รายการ (โปรไฟล์, MCP, WSL2, RE tools) |
| `P` | **ponytail** | ติดตั้ง/อัปเดตสกิล Ponytail ให้ทุกเอเจนต์ที่รองรับ |
| `C` | **caveman** | ตั้งค่าความสั้นของคำตอบ (`Normal` / `Smart` / `Ultra`) |
| `9` | **scan** | สแกนตัวติดตั้งด้วย Microsoft Defender |

### ตัวอย่างคำสั่ง CLI

```powershell
.\INSTALL.bat -Action Inventory
.\INSTALL.bat -Action SmartInstall -DryRun
.\INSTALL.bat -Action SmartUpdate -DryRun
.\INSTALL.bat -Action Ponytail -Consent
.\INSTALL.bat -Action Scan
.\INSTALL.bat -Action InstallWsl -Distro Ubuntu -DryRun
```

---

## การพัฒนาต่อจากซอร์ส

แก้ไขโค้ดในโฟลเดอร์ `Source/` แล้วสั่ง build ใหม่ด้วย:

```powershell
.\Source\build\Build.ps1
```

อ่านรายละเอียดเชิงลึกทั้งหมดได้ที่ [Source/README-TH.md](Source/README-TH.md) และ [Source/reports/SKILLS.md](Source/reports/SKILLS.md)

---

## เครดิต

พัฒนาโดย **ZirconX** ([github.com/ZXD44](https://github.com/ZXD44))  
เผยแพร่ภายใต้สัญญาอนุญาต [MIT License](LICENSE)
