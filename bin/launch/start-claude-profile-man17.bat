@echo off
setlocal
call "%~dp0..\_run_pwsh.bat" Start-Claude -Profile man17
exit /b %errorlevel%
