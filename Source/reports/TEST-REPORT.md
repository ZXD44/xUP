# Test report

V2 validation on 14 December 2026 (Asia/Bangkok) covered the actual Windows user context. Defender returned Clean for the standalone BAT, extracted runtime, installed skill directories and signed agy executable. The two destinations each had 52 enabled skill files with verified hashes. The Google updater reported version 1.5.30 current. WinGet reported no available upgrade for the six tracked packages or the detected Antigravity IDE. This pass did not install the optional additional development packages. Agent UI rendering requires separate client verification.

The original isolated test ran on 13 December 2026 (Asia/Bangkok) from the Windows development host. Windows PowerShell 5.1.26100.10248 and PowerShell 7.7.0 were available. The host registry reported Windows 26H2, build 26300. The installer detected existing Git, Node.js, ripgrep and Codex. WinGet was unavailable on the effective PATH. Windows had a WSL launcher, and `wsl.exe --list --verbose` reported that the WSL subsystem was not installed.

| Verification | Result |
|---|---|
| Installer fixture on Windows PowerShell 5.1 | 36 checks passed, including parsing the Thai menu |
| Installer fixture on PowerShell 7.7 | 36 checks passed, including parsing the Thai menu |
| Thai interactive menu | The copied BAT displayed Thai labels and package previews. Numeric skill and profile choices, the adapter table, cancellation and confirmation with ยืนยัน passed. The fixture verified UTF-8 through redirected input and output. Font rendering in individual terminal applications was outside this test. |
| Content fixture on Windows PowerShell 5.1 and PowerShell 7.7 | Passed on both shells |
| Batch entry points | All seven executed their dry-run paths through Cmd.exe. The terminal menu rendered and exited through option 00 in the advanced menu. |
| Offline plans and detection | Recommended and Ultimate previewed without state changes. WSL preview resolved Linux Node before Codex without starting WSL. Local detection reported installed executables independently of WinGet. |
| Backup and restore | Created a fixture backup, preserved an occupied target without explicit replacement, replaced it after consent, and rejected a corrupted snapshot. |
| Package lifecycle | A simulated provider verified dependency planning, existing-package protection, idempotency, failure journaling, resume and ownership checks on uninstall. |
| Adapter integration | Codex static artifact skill and Antigravity CLI documentation MCP produced the expected project paths in CLI dry runs. The content fixture previewed all supported project destinations. |
| Content lifecycle | Fixtures staged reviewed bundled content, checked consent, recorded versions, updated managed content, verified saved previous bytes, and preserved edited skills and existing rules. Offline search and online search preview passed. |

Reproduce from the Source directory.

```powershell
powershell.exe -NoProfile -File .\tests\Installer.Tests.ps1
powershell.exe -NoProfile -File .\tests\Content.Tests.ps1
pwsh.exe -NoProfile -File .\tests\Installer.Tests.ps1
pwsh.exe -NoProfile -File .\tests\Content.Tests.ps1
pwsh.exe -NoProfile -File .\tests\Standalone.Tests.ps1
```

The package tests use a simulated provider. Warnings for a deliberately failed package operation and user-edited fixture are expected. Tests wrote only temporary package and project fixtures. They did not install packages, start third-party Agents, enable WSL, use a real proxy, or modify user settings.

## Single-file distribution

The standalone test passed when invoked from both Windows PowerShell 5.1 and PowerShell 7.7. The BAT selects its own runtime. Two simultaneous launches ran in isolated directories. The checks used a local bundled skill and previewed external package installation.

The standalone fixture copies the generated BAT into a fresh directory without the source tree. It tests the default menu, recommended and Token Saver previews, uninstall preview, error code forwarding, and management of a bundled skill inside a disposable project. It cancels the first removal, confirms the second and checks that a pre-existing user file survives. A deliberately damaged archive must fail SHA-256 validation. The fixture also checks for temporary session folders after each exit.

## Open validation

- Clean Windows 10/11 VMs and managed enterprise systems. App Installer bootstrap, permissions, real upgrades and repair behavior, reboots, and vendor removal side effects need live verification.
- Linux installation and APT behavior on an actual WSL2 distro. APT removal requires manual package-manager review.
- Real WinGet, npm and VS Code Marketplace downloads, proxy behavior, package license consent and first-run CLI health.
- Real Agents loading staged skills, project trust prompts, network access to the public documentation MCP and remote GitHub skill discovery.
- End-to-end measured token savings. The [optimization report](TOKEN-OPTIMIZATION.md) distinguishes upstream figures and methodology from local tests.
