@echo off
setlocal
call "%~dp0..\_run_pwsh.bat" Start-Claude -Profile Home-ADP
exit /b %errorlevel%
