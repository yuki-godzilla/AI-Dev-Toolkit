@echo off
setlocal
call "%~dp0..\_run_pwsh.bat" Get-Profiles
exit /b %errorlevel%
