@echo off
setlocal
rem Compatibility wrapper. Prefer start-claude-model-sonnet46.bat.
call "%~dp0start-claude-model-sonnet46.bat"
exit /b %errorlevel%
