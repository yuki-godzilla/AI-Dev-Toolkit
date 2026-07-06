@echo off
setlocal
rem Compatibility wrapper. Prefer login-aws-profile-prod2-ba.bat.
call "%~dp0login-aws-profile-prod2-ba.bat"
exit /b %errorlevel%
