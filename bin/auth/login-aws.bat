@echo off
setlocal
call "%~dp0..\_run_pwsh.bat" Login-AWS
exit /b %errorlevel%
