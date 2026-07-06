@echo off
setlocal
call "%~dp0..\_run_pwsh.bat" Start-VSCode -Profile man17
exit /b %errorlevel%
