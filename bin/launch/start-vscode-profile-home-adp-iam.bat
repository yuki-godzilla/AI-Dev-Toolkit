@echo off
setlocal
call "%~dp0..\_run_pwsh.bat" Start-VSCode -Profile Home-ADP-IAM
exit /b %errorlevel%
