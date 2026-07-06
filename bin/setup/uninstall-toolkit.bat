@echo off
setlocal
set "SCRIPT_DIR=%~dp0"
for %%I in ("%SCRIPT_DIR%..\..") do set "TOOLKIT_ROOT=%%~fI"

where pwsh >nul 2>&1
if errorlevel 1 (
    echo [AiDevToolkit] PowerShell 7 ^(pwsh^) was not found on PATH.
    exit /b 1
)

pwsh -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%TOOLKIT_ROOT%\powershell\Uninstall.ps1"
exit /b %errorlevel%
