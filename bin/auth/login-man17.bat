@echo off
setlocal
rem Compatibility wrapper. Prefer login-aws-profile-man17.bat.
call "%~dp0login-aws-profile-man17.bat"
exit /b %errorlevel%
