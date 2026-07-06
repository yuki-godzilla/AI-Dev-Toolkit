@echo off
setlocal
rem Compatibility wrapper. Prefer start-claude-profile-man17.bat.
call "%~dp0start-claude-profile-man17.bat"
exit /b %errorlevel%
