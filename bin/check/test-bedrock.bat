@echo off
setlocal
call "%~dp0..\_run_pwsh.bat" Test-Bedrock
exit /b %errorlevel%
