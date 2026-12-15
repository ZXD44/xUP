# xUP v0.0.1 — Source & Technical Reference

## One-file edition

Copy **[INSTALL.bat](../INSTALL.bat)** by itself to a Windows PC. Double-click it and choose **1** for SmartInstall, **2** to review and remove managed items, **3** for SmartUpdate, **5** for inventory, **8** for the original advanced menu or **9** for a Defender scan. The interactive menu opens in Thai. Enter **ยืนยัน** or **YES** to confirm a change, or press Enter to cancel at the confirmation prompt. Command-line flags, package IDs and automation output retain their existing names. The installer stores management records under the current Windows user, so run it with the same account to uninstall. Commands below assume your shell is in the folder containing the standalone file.

The launcher checks the embedded ZIP using SHA-256, extracts runtime files into a unique folder in the user's temporary directory and removes them on normal exit. Package downloads still require the corresponding providers and network access. The checksum detects archive corruption. Verify the origin of the BAT itself before running it.

The **Source** folder contains editable code, reports and tests. Run `.\Source\build\Build.ps1` after source changes to regenerate the standalone file. The original seven shortcuts live in `Source\launchers` and use the editable source directly.

A modular PowerShell installer for Windows 10/11 with an optional WSL2 package target. Open `INSTALL.bat` for the terminal menu. Windows PowerShell 5.1 is sufficient to start. WinGet from [Microsoft App Installer](https://learn.microsoft.com/en-us/windows/package-manager/winget/) provides most Windows packages. If WinGet is missing, install or repair App Installer through Microsoft's instructions and run the installer again.

## V2 commands

Use -Action Inventory for local discovery, including agy. SmartInstall adds the 12-tool Smart profile and all bundled skills to discovered, documented user-level destinations. SkillsAll limits changes to skills. SmartUpdate handles managed packages and managed global skills on detected adapters, plus confirmed WinGet agents and the signed Google agy updater at its standard user location. Updating an external application does not transfer uninstall ownership. Smart actions require Windows and a successful Defender scan of the runtime and launcher. The scan excludes subsequent vendor downloads and the rest of the machine. Use -DryRun to preview or -Consent to apply. Review the [skill catalog](reports/SKILLS.md) and the [adapter matrix](reports/COMPATIBILITY.md). Shared directories receive one copy per skill. Advanced menu actions and traditional CLI profiles remain available.

Ponytail includes the core MIT skill only. Use `$ponytail` in Codex or `/ponytail` in agy. Choose lite, full (default), ultra or off. Press **P** or run `.\INSTALL.bat -Action Ponytail -Consent` to scan and install or update this skill across detected supported clients. For one specific agent, run `.\INSTALL.bat -Action Scan` first, then `.\INSTALL.bat -Action Enable -Item ponytail -Agent codex -Scope Global -Consent` after a clean scan. Substitute `antigravity-cli` for agy. SmartUpdate only updates already managed skills.

## First run

```powershell
.\INSTALL.bat -Action Install -Profile Recommended -DryRun
.\INSTALL.bat -Action Install -Profile Recommended -Consent
.\INSTALL.bat -Action Check -DryRun
```

`-Consent` authorizes the selected changes and accepts source or package terms where WinGet requires it. In the menu, the installer asks before changes. Use `-Silent -Consent` for unattended operation. Vendor installers can still request elevation, restart, first-time setup, or authentication. The batch files use process-scoped RemoteSigned. If Windows marks a downloaded copy as Internet-origin, inspect and unblock the reviewed files where appropriate. Managed enterprise policy still applies.

| Profile | Selection |
|---|---|
| Minimal | Git and ripgrep |
| Recommended | Git, ripgrep, fd and Codex |
| Token Saver | Git, ripgrep, fd and RTK, invoked manually |
| Developer | Runtimes, common CLI tools and VS Code |
| Full Stack | Developer tools plus pnpm; optional Docker Desktop |
| UI/UX Designer | Node.js, pnpm, VS Code and search tools |
| Security | Git, ripgrep, jq, Gitleaks and OSV-Scanner |
| Enterprise | Git, ripgrep, PowerShell 7, jq and 7-Zip |
| Ultimate | Stages supported WinGet installers, npm packages and bundled content |
| Custom | Installs the package IDs supplied with `-Item` |

Git and ripgrep are the minimal baseline. Heavy or machine-wide items such as Docker Desktop, Visual Studio Build Tools and the x64 Visual C++ runtime require `-IncludeOptional`. WSL setup uses a separate command. Optional CLI, IDE and extension choices are listed in [the registry](manifests/agents.json) and [compatibility matrix](reports/COMPATIBILITY.md).

```powershell
.\INSTALL.bat -Action List -Category Agents
.\INSTALL.bat -Action Install -Item git,ripgrep -DryRun
.\INSTALL.bat -Action Stage -Profile Ultimate -Consent
.\INSTALL.bat -Action Check -Online -Consent -Proxy http://proxy.example:8080
```

The full catalog includes manual and detect-only entries. Offline checks use local commands and documented executable paths. Online checks also query package managers for package identity and version. Ultimate stages through supported providers. It needs those providers available, including a suitable Node.js/npm runtime for npm staging. VS Code Marketplace items and APT packages have no staging implementation. WinGet copies installers to the state directory. Windows npm stages to the state directory cache. WSL npm uses its distro cache. Staged files do not constitute a portable offline installer.

## WSL2

```powershell
.\INSTALL.bat -Action InstallWsl -Distro Ubuntu -DryRun
.\INSTALL.bat -Action InstallWsl -Distro Ubuntu -Consent
.\INSTALL.bat -Action Install -Target WSL -Distro Ubuntu -Profile Minimal -DryRun
```

Initialize the distro and reboot if Windows requests it. APT support targets Debian/Ubuntu-style distros with signed sources and noninteractive sudo for the APT commands. A compatible user-managed Node.js/npm install is required for Linux npm tools. Install Linux packages using their own provider plans. Windows Agent configuration adapters use Windows paths. Configure APT proxy inside the distro. [Microsoft WSL instructions](https://learn.microsoft.com/en-us/windows/wsl/install)

## Skills, rules, MCP and binary inspection

```powershell
.\INSTALL.bat -Action ContentList -Category coding-skills
.\INSTALL.bat -Action Search -Item debugging
.\INSTALL.bat -Action ContentStage -Item static-artifact-review -Consent
.\INSTALL.bat -Action Enable -Item static-artifact-review -Agent codex -Scope Project -ProjectPath "C:\work\my-project" -DryRun
.\INSTALL.bat -Action Enable -Item static-artifact-review -Agent codex -Scope Project -ProjectPath "C:\work\my-project" -Consent
.\INSTALL.bat -Action List -Category "Reverse Engineering"
.\INSTALL.bat -Action Install -Item ilspy,pe-bear,detect-it-easy -DryRun
```

Use `ContentStatus` to inspect managed configuration and `Disable` to remove a selected item with the same adapter and scope. `ContentUpdate` stages or updates an item from the currently checked-out catalog, depending on whether you selected an adapter. Project operations require an existing project directory. `lean-engineering` supplies concise global or project rules where the adapter defines the destination. Existing or edited files are preserved. GitHub discovery is opt-in with `-Online -Consent` and transmits the supplied search term. Review-only tools have no automated activation. The public OpenAI Docs MCP template requires separate consent and a supported project adapter. Its requests go to OpenAI when a client uses the server.

The defensive reverse-engineering skill is for local static inspection of authorized artifacts, including hashes, signatures, metadata and dependency provenance. ILSpy, PE-bear and Detect It Easy are opt-in WinGet selections. Ghidra, Sigcheck, Process Monitor, JADX and the WebAssembly Binary Toolkit have reference entries. Advanced option 07 includes two reviewed REA_Skill adaptations, `rea-artifact-format` and `rea-bug-fix`. Both are text-only and work independently of the upstream MCP and hooks. To remove these two from the Codex user scope, run `.\INSTALL.bat -Action Disable -Item rea-artifact-format,rea-bug-fix -Agent codex -Scope Global -Consent`.

## Maintenance and configuration recovery

```powershell
.\INSTALL.bat -Action Update -DryRun
.\INSTALL.bat -Action Repair -DryRun
.\INSTALL.bat -Action Backup -ConfigFile "C:\work\my-project\AGENTS.md" -Consent
.\INSTALL.bat -Action Restore -BackupPath "C:\path\to\snapshot" -ConfigFile "C:\work\my-project\AGENTS.md" -DryRun -Replace
.\INSTALL.bat -Action Uninstall -Item repomix -DryRun
```

Windows state defaults to `%LOCALAPPDATA%\AI-Ultimate-Installer`. Override it with `-StateRoot` for fixtures or alternative storage. Backups keep package and content receipts for review and copy only configuration files you name. Confirm the snapshot path in the output. Restore requires the original file path, verifies the snapshot hash, and uses `-Replace` to authorize replacement of a live file after backing it up. A snapshot may contain credentials if you select a file that contains them. Keep snapshots in a private directory. For multiple configuration paths, call `SETUP.ps1` from PowerShell and pass a string array.

Update, repair and uninstall use installer receipts. A transaction with uncertain ownership stops for manual review. Retrying install resumes missing or unfinished items when absence is verifiable. To undo a newly installed package, select it explicitly for uninstall. To undo a config change, disable the managed content or restore a selected snapshot. Provider operations may require a vendor-specific recovery path. APT removal remains manual because removal can affect dependent packages.

## Project references

- [Research and provenance](reports/RESEARCH.md)
- [Compatibility matrix](reports/COMPATIBILITY.md)
- [Token optimization and overlap](reports/TOKEN-OPTIMIZATION.md)
- [Security design and limits](security/SECURITY.md)
- [Test results and environment gaps](reports/TEST-REPORT.md)
- [คู่มือภาษาไทย](README-TH.md)
