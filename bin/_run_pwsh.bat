@echo off
setlocal

set "SCRIPT_DIR=%~dp0"
for %%I in ("%SCRIPT_DIR%..") do set "TOOLKIT_ROOT=%%~fI"

where pwsh >nul 2>&1
if errorlevel 1 (
    echo [AiDevToolkit] PowerShell 7 ^(pwsh^) was not found on PATH.
    exit /b 1
)

set "AIDT_COMMAND=%*"

pwsh -NoLogo -NoProfile -ExecutionPolicy Bypass -Command ^
  "$ErrorActionPreference = 'Stop';" ^
  "Set-Location -LiteralPath $env:TOOLKIT_ROOT;" ^
  "if (Get-Module -ListAvailable -Name 'AiDevToolkit') {" ^
  "  Import-Module AiDevToolkit -Force;" ^
  "} else {" ^
  "  Import-Module (Join-Path $env:TOOLKIT_ROOT 'AiDevToolkit.psm1') -Force;" ^
  "}" ^
  "& ([scriptblock]::Create($env:AIDT_COMMAND))"

exit /b %errorlevel%
