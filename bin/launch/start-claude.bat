@echo off
setlocal
call "%~dp0..\_run_pwsh.bat" Start-Claude
exit /b %errorlevel%
