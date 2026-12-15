# xUP `v0.0.1`

> **One-file Windows & WSL2 AI Environment Installer** — install, configure, update, and verify AI coding agents, CLI tools, and 54+ curated skills from a single portable [INSTALL.bat](INSTALL.bat).

[![Version](https://img.shields.io/badge/version-0.0.1-06b6d4?style=flat-square)](#)
[![Platform](https://img.shields.io/badge/platform-Windows%2010%2F11%20%7C%20WSL2-0078d4?style=flat-square)](#)
[![Shell](https://img.shields.io/badge/PowerShell-5.1%20%7C%207+-5391fe?style=flat-square)](#)
[![Author](https://img.shields.io/badge/author-ZirconX%20(ZXD44)-181717?style=flat-square&logo=github)](https://github.com/ZXD44)
[![License: MIT](https://img.shields.io/badge/license-MIT-green?style=flat-square)](LICENSE)

---

## Features

- **Single-File Portable Launcher**: Copy [INSTALL.bat](INSTALL.bat) anywhere on Windows 10/11 and double-click to launch.
- **Linux-Style Terminal UI**: Clean, distraction-free CLI menu (`::`, `├─`, `└─`, `zxd44@xUP:~$`) with Thai interactive prompts and color-coded status.
- **Smart Discovery & Setup (`SmartInstall` / `SmartUpdate`)**: Automatically detects installed AI agents (`agy` / Antigravity CLI, Codex CLI, Hermes Agent, etc.), installs the 12-tool Smart profile, and enables verified text skills.
- **54+ Curated Skills & Profiles**: Includes coding, UI/UX, debugging, security, `caveman` (token-saving responses), and `ponytail` (YAGNI/code simplification) skills.
- **Integrity & Safety First**:
  - Embedded archive verified via **SHA-256** before extraction.
  - **Microsoft Defender** pre-flight scan option (`[9]` or `-Action Scan`).
  - **Dry-Run** (`-DryRun`) previews every change before touching disk.
  - Preserves user-edited configs and supports snapshot **Backup / Restore** with integrity checks.
- **WSL2 Support**: Bootstrap Ubuntu/Debian distros and install Linux CLI packages via APT/npm.

---

## Quick Start

### Interactive Mode (Recommended)
1. Download or copy **[INSTALL.bat](INSTALL.bat)** to any folder.
2. Double-click `INSTALL.bat` (or run `.\INSTALL.bat` in PowerShell / Windows Terminal).
3. Choose an option from the menu:

| Key | Action | Description |
|---|---|---|
| `1` | **Install** | Install the 12-tool Smart profile + all bundled skills |
| `2` | **Uninstall** | Review and remove installer-managed packages & skills |
| `3` | **Update** | Update managed packages, global skills, WinGet agents & `agy` |
| `4` | **Doctor** | Check machine state and repair broken installations |
| `5` | **List** | View detected agents, packages, and managed skill paths |
| `6` | **Custom** | Pick individual packages to install |
| `7` | **Backup** | Snapshot or restore configuration and install state |
| `8` | **Advanced** | Full 24-item advanced menu (profiles, MCP, WSL2, RE tools) |
| `P` | **Ponytail** | Install/update the `ponytail` skill across supported agents |
| `C` | **Caveman** | Configure response brevity (`Normal` / `Smart` / `Ultra`) |
| `9` | **Scan** | Run Microsoft Defender scan on the launcher & runtime |

### CLI Automation

```powershell
# Preview SmartInstall without making changes
.\INSTALL.bat -Action SmartInstall -DryRun

# Discover local agents and tools
.\INSTALL.bat -Action Inventory

# Install a specific profile
.\INSTALL.bat -Action Install -Profile Recommended -Consent

# Install specific packages
.\INSTALL.bat -Action Install -Item git,ripgrep -DryRun

# Enable a skill for Codex in a project
.\INSTALL.bat -Action Enable -Item focused-debugging -Agent codex -Scope Project -ProjectPath "C:\work\my-app" -Consent

# WSL2 setup
.\INSTALL.bat -Action InstallWsl -Distro Ubuntu -DryRun
```

---

## Profiles

| Profile | Core Selection |
|---|---|
| `Smart` | 12-tool curated developer & AI CLI suite (default) |
| `Minimal` | Git, ripgrep |
| `Recommended` | Git, ripgrep, fd, Codex CLI |
| `Token Saver` | Git, ripgrep, fd, RTK |
| `Developer` | Runtimes, common CLI tools, VS Code |
| `Full Stack` | Developer + pnpm (+ optional Docker Desktop) |
| `UI/UX Designer` | Node.js, pnpm, VS Code, search tools |
| `Security` | Git, ripgrep, jq, Gitleaks, OSV-Scanner |
| `Enterprise` | Git, ripgrep, PowerShell 7, jq, 7-Zip |
| `Ultimate` | Stages supported WinGet/npm installers & bundled content |

---

## Project Structure

```text
.
├── INSTALL.bat           # Standalone SHA-256 verified self-extracting launcher
├── README.md             # English documentation
├── README-TH.md          # Thai documentation (คู่มือภาษาไทย)
├── LICENSE               # MIT License
└── Source/
    ├── SETUP.ps1         # Main CLI & action entry point
    ├── core/             # Menu.ps1, Smart.ps1, Packages.ps1, Content.ps1, State.ps1
    ├── build/            # Build.ps1, Archive.ps1, Launcher.bat.in
    ├── manifests/        # agents.json, tools.json, content.json
    ├── adapters/         # Agent config destination mappings
    ├── profiles/         # Profile definitions
    ├── skills/           # 54+ bundled SKILL.md modules
    ├── rules/            # Lean engineering rules
    ├── security/         # Defender scan integration
    ├── launchers/        # Legacy direct .bat shortcuts
    ├── reports/          # Compatibility, skill catalog, research & test reports
    └── tests/            # Installer, Content & Standalone verification suites
```

---

## Building from Source

After editing any file inside `Source/`, regenerate `INSTALL.bat` and run the verification suite:

```powershell
.\Source\build\Build.ps1
powershell -NoProfile -File .\Source\tests\Installer.Tests.ps1
powershell -NoProfile -File .\Source\tests\Content.Tests.ps1
powershell -NoProfile -File .\Source\tests\Standalone.Tests.ps1
```

For full technical details, see [Source/README.md](Source/README.md), [Skill Catalog](Source/reports/SKILLS.md), and [Compatibility Matrix](Source/reports/COMPATIBILITY.md).

---

## Credits

Created and maintained by **ZirconX** ([github.com/ZXD44](https://github.com/ZXD44)).
Licensed under the [MIT License](LICENSE).
