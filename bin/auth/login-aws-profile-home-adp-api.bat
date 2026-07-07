@echo off
setlocal
call "%~dp0..\_run_pwsh.bat" Login-AWS Home-ADP-API
exit /b %errorlevel%
