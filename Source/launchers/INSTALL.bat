@echo off
setlocal
set "LAUNCHER=%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe"
if exist "%ProgramFiles%\PowerShell\7\pwsh.exe" set "LAUNCHER=%ProgramFiles%\PowerShell\7\pwsh.exe"
if "%~1"=="" goto menu
"%LAUNCHER%" -NoLogo -NoProfile -ExecutionPolicy RemoteSigned -File "%~dp0..\SETUP.ps1" %*
exit /b %ERRORLEVEL%
:menu
"%LAUNCHER%" -NoLogo -NoProfile -ExecutionPolicy RemoteSigned -File "%~dp0..\SETUP.ps1" -Action Menu %*
exit /b %ERRORLEVEL%
