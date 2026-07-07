@echo off
setlocal
call "%~dp0..\_run_pwsh.bat" Login-AWS Home-ADP-IAM
exit /b %errorlevel%
