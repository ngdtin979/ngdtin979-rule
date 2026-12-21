@echo off
set "SCRIPT_PATH=%~dp0..\share\agy-4gauto-proxy\agy-4gauto.ps1"
if not exist "%SCRIPT_PATH%" set "SCRIPT_PATH=%~dp0agy-4gauto.ps1"
powershell -NoProfile -ExecutionPolicy Bypass -File "%SCRIPT_PATH%" %*
exit /b %ERRORLEVEL%