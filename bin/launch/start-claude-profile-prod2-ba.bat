@echo off
setlocal
call "%~dp0..\_run_pwsh.bat" Start-Claude -Profile prod2-BA
exit /b %errorlevel%
