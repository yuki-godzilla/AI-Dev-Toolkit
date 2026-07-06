@echo off
setlocal
call "%~dp0..\_run_pwsh.bat" Login-AWS prod2-BA
exit /b %errorlevel%
