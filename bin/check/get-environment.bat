@echo off
setlocal
call "%~dp0..\_run_pwsh.bat" Get-Environment
exit /b %errorlevel%
