<div align="center">

<h1>xUP</h1>

<p><strong>ตัวติดตั้งเครื่องมือ AI และ Dev Environment แบบไฟล์เดียวจบ สำหรับ Windows & WSL2</strong></p>

<p>
  <img src="https://img.shields.io/badge/version-0.0.1-06b6d4?style=for-the-badge" alt="Version 0.0.1" />
  <img src="https://img.shields.io/badge/Windows-10%20%2F%2011%20%7C%20WSL2-0078d4?style=for-the-badge" alt="Windows & WSL2" />
  <img src="https://img.shields.io/badge/by-ZirconX%20(ZXD44)-181717?style=for-the-badge&logo=github" alt="ZirconX" />
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-MIT-22c55e?style=for-the-badge" alt="MIT License" /></a>
</p>

<p>
  <a href="#-เริ่มใช้งานใน-3-ขั้นตอน">เริ่มใช้งาน</a> •
  <a href="#-เมนูหลักทำอะไรได้บ้าง">เมนูหลัก</a> •
  <a href="#-คำสั่งลัดผ่าน-cli">คำสั่ง CLI</a> •
  <a href="#-ถาม-ตอบ-qa">Q&A</a> •
  <a href="#%EF%B8%8F-สำหรับคนอยากแก้โค้ดต่อ">สำหรับนักพัฒนา</a>
</p>

</div>

---

## ทำไมต้อง xUP?

ลงเครื่องใหม่ทีไร ต้องมานั่งไล่ลง Git, Node, ripgrep, Codex CLI แล้วก็ต้องมานั่งก๊อปปี้ Skills / Rules ใส่ทีละโปรแกรมให้วุ่นวาย — **xUP** รวมทุกอย่างไว้ในไฟล์ **[INSTALL.bat](INSTALL.bat)** ไฟล์เดียว

- **โหลดไฟล์เดียวจบ** — ก๊อปไปวางเครื่องไหนก็ดับเบิลคลิกเปิดใช้ได้เลย
- **หน้าตาแบบ Linux CLI** — เมนูข้อความอ่านง่าย สีชัด ไม่มีกรอบเส้นขวาที่ชอบเพี้ยนกับสระภาษาไทย
- **สแกนเครื่องให้อัตโนมัติ** — เจอโปรแกรมไหน (`agy`, Codex CLI, Hermes ฯลฯ) ก็จัดวางสกิลให้ถูกที่ทันที
- **ปลอดภัยไว้ก่อน** — ตรวจ SHA-256 ของแพ็กเกจในตัวก่อนแตกไฟล์ มีสแกน Microsoft Defender และโหมด `-DryRun` ให้ดูผลก่อนลงจริง
- **ถอนออกสะอาด ไม่ทับของเดิม** — ไฟล์ที่คุณแก้เองจะถูกเก็บไว้ให้ พร้อมระบบ Backup / Restore

---

## 🚀 เริ่มใช้งานใน 3 ขั้นตอน

1. ดาวน์โหลด **[INSTALL.bat](https://github.com/ZXD44/xUP/releases/latest)** (หรือใช้ไฟล์จากโฟลเดอร์นี้)
2. **ดับเบิลคลิก** เปิดขึ้นมา (หรือรัน `.\INSTALL.bat` ใน Windows Terminal / PowerShell)
3. พิมพ์ **`1`** แล้วกด Enter เพื่อติดตั้งชุดเครื่องมือ 12 ตัวพร้อมสกิลทั้งหมด

> [!TIP]
> อยากลองดูก่อนว่าตัวติดตั้งจะทำอะไรบ้างโดยยังไม่แก้เครื่องจริง ให้รัน:
> `.\INSTALL.bat -Action SmartInstall -DryRun`

---

## 📋 เมนูหลักทำอะไรได้บ้าง

| กด | คำสั่ง | ใช้ทำอะไร |
| :---: | :--- | :--- |
| **`1`** | **Install** | ลงชุดเครื่องมือหลัก 12 รายการ + เปิดใช้สกิลทั้งหมด (แนะนำสำหรับเครื่องใหม่) |
| **`2`** | **Uninstall** | ดูรายการและถอนเฉพาะสิ่งที่ xUP ติดตั้งให้ (ไม่ยุ่งกับไฟล์ที่คุณแก้เอง) |
| **`3`** | **Update** | อัปเดตเครื่องมือ สกิล และเอเจนต์ในเครื่องให้เป็นเวอร์ชันล่าสุด |
| **`4`** | **Doctor** | เช็กสภาพเครื่อง ดูว่ามีตัวไหนพังหรือหาย แล้วกดซ่อมได้ทันที |
| **`5`** | **List** | ดูว่าในเครื่องมีเอเจนต์อะไรบ้าง และสกิลถูกวางไว้ที่โฟลเดอร์ไหน |
| **`6`** | **Custom** | เลือกจิ้มลงเฉพาะตัวที่อยากได้ |
| **`7`** | **Backup** | สำรองหรือกู้คืนไฟล์ตั้งค่าและประวัติการติดตั้ง |
| **`8`** | **Advanced** | เมนูขั้นสูง 24 อย่าง (เลือกโปรไฟล์, MCP, WSL2, เครื่องมือวิเคราะห์ไฟล์) |
| **`P`** | **Ponytail** | ลงหรืออัปเดตสกิล Ponytail (ช่วยเขียนโค้ดให้กระชับ) ให้ทุกเอเจนต์ |
| **`C`** | **Caveman** | ปรับระดับความสั้นของคำตอบ AI (`Normal` / `Smart` / `Ultra`) |
| **`9`** | **Scan** | สแกนไฟล์ตัวติดตั้งด้วย Microsoft Defender |

---

## 🎓 วิธีเรียกใช้สกิลหลังติดตั้ง

เมื่อติดตั้งเสร็จแล้ว เปิดโปรแกรม AI Agent ที่ใช้อยู่ (เช่น `agy` / Antigravity IDE หรือ Codex CLI) แล้วเรียกใช้สกิลได้ทันที:

- **ใน `agy` / Antigravity IDE** — พิมพ์ `/skills reload` เพื่อโหลดสกิลใหม่ จากนั้นเรียกใช้ด้วย `/` เช่น:
  - `/caveman` (หรือ `/caveman ultra`, `/caveman normal`) — ปรับให้ AI ตอบสั้น กระชับ ประหยัดโทเคน
  - `/ponytail` (หรือ `/ponytail lite`, `/ponytail ultra`, `/ponytail off`) — บังคับให้เขียนโค้ดน้อยที่สุด แก้เฉพาะจุด ไม่เขียนเผื่ออนาคต
- **ใน Codex CLI** — รีเฟรชหน้า Skills แล้วเรียกด้วย `$` เช่น `$ponytail` หรือพิมพ์สั่งในแชทตรงๆ เช่น `"ใช้ Caveman สรุปผลทดสอบ"`

---

## ⚡ คำสั่งลัดผ่าน CLI

ถ้าชอบพิมพ์คำสั่งตรงๆ ใน Terminal ก็เรียกใช้งานได้เหมือนกัน:

```powershell
# เช็กว่าในเครื่องมี AI Agent ตัวไหนบ้าง
.\INSTALL.bat -Action Inventory

# จำลองการติดตั้งชุดแนะนำดูก่อน
.\INSTALL.bat -Action SmartInstall -DryRun

# ลงเฉพาะบางตัว เช่น git กับ ripgrep
.\INSTALL.bat -Action Install -Item git,ripgrep -Consent

# ลงสกิล Ponytail ให้ทุกเอเจนต์ที่มี
.\INSTALL.bat -Action Ponytail -Consent

# ติดตั้ง Ubuntu บน WSL2
.\INSTALL.bat -Action InstallWsl -Distro Ubuntu -DryRun
```

---

## ❓ ถาม-ตอบ (Q&A)

<details>
<summary><strong>1. ปลอดภัยไหม? ทำไมเป็นไฟล์ .bat?</strong></summary>

ปลอดภัยและตรวจสอบได้ครับ ไฟล์ `INSTALL.bat` แค่เป็นตัวแตกโค้ด PowerShell ที่บีบอัดอยู่ข้างใน (มีตรวจ **SHA-256** ก่อนแตกไฟล์ทุกครั้ง) และมีเมนู `[9]` สแกนด้วย **Microsoft Defender** ก่อนทำงาน โค้ดทั้งหมดเปิดดูได้ในโฟลเดอร์ `Source/` หรือจะสั่ง build ใหม่เองด้วย `.\Source\build\Build.ps1` ก็ได้

</details>

<details>
<summary><strong>2. ถ้าในเครื่องลง Git, Node หรือตั้งค่า AI Agent ไว้แล้ว จะโดนทับไหม?</strong></summary>

ไม่ทับครับ xUP จะเช็กก่อนว่าเครื่องมีอะไรอยู่แล้วบ้าง โปรแกรมที่ลงไว้ก่อนจะไม่ถูกยึดสิทธิ์การถอน และไฟล์สกิล/คอนฟิกที่คุณแก้เองจะถูกเก็บไว้ให้ไม่เขียนทับ

</details>

<details>
<summary><strong>3. อยากลองดูก่อนว่าตัวติดตั้งจะทำอะไรบ้าง โดยยังไม่แก้เครื่องจริงได้ไหม?</strong></summary>

ได้ครับ ใช้แฟล็ก `-DryRun` เช่น `.\INSTALL.bat -Action SmartInstall -DryRun` ตัวติดตั้งจะจำลองขั้นตอนทั้งหมดให้ดูก่อนโดยไม่แก้ไฟล์หรือลงโปรแกรมจริง

</details>

<details>
<summary><strong>4. ดับเบิลคลิกแล้ว Windows SmartScreen เตือน ต้องทำยังไง?</strong></summary>

เป็นปกติของสคริปต์ที่ไม่ได้ซื้อใบรับรอง (Code Signing) หากดาวน์โหลดจาก GitHub Releases ให้ตรวจไฟล์ใน `Source/` ก่อน แล้วกด **More info → Run anyway** หรือจะ clone repo ไปรัน `.\Source\build\Build.ps1` สร้าง `INSTALL.bat` ขึ้นมาเองบนเครื่องก็ได้ครับ

</details>

<details>
<summary><strong>5. ถอนออกสะอาดไหม? ใช้แล้วอยากย้อนกลับทำยังไง?</strong></summary>

กดเมนู **`2` (Uninstall)** ได้เลย ระบบจะแสดงรายการก่อนและถอนเฉพาะสิ่งที่ xUP ติดตั้งให้ โดยไม่แตะไฟล์ที่คุณสร้างหรือแก้เอง และก่อนแก้ไขใหญ่ๆ แนะนำกดเมนู **`7` (Backup)** เก็บสำเนาไว้ก่อนได้ครับ

</details>

---

## 🛠️ สำหรับคนอยากแก้โค้ดต่อ

โค้ดทั้งหมดอยู่ในโฟลเดอร์ `Source/` แก้เสร็จแล้วสั่ง build ไฟล์ `INSTALL.bat` ใหม่ได้เลย:

```powershell
.\Source\build\Build.ps1
```

ดูรายละเอียดเชิงลึกเพิ่มเติมได้ที่ [คู่มือซอร์ส (TH)](Source/README-TH.md) หรือ [รายการสกิลทั้งหมด](Source/reports/SKILLS.md)

---

<div align="center">

พัฒนาโดย **ZirconX** ([github.com/ZXD44](https://github.com/ZXD44))  
เผยแพร่ภายใต้ [MIT License](LICENSE)

</div>
