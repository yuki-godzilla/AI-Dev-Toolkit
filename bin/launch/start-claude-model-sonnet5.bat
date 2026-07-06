@echo off
setlocal
call "%~dp0..\_run_pwsh.bat" Start-Claude -Model sonnet5
exit /b %errorlevel%
