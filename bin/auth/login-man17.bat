@echo off
setlocal
call "%~dp0..\_run_pwsh.bat" Login-AWS man17
exit /b %errorlevel%
