@echo off
rem AGY_PROVIDER_WRAPPER
set "SCRIPT_PATH=%~dp0..\share\agy-providers\agy.ps1"
if not exist "%SCRIPT_PATH%" set "SCRIPT_PATH=%~dp0agy.ps1"
powershell -NoProfile -ExecutionPolicy Bypass -File "%SCRIPT_PATH%" %*
exit /b %ERRORLEVEL%