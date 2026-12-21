@echo off
set "SCRIPT_PATH=%~dp0..\share\agy-vilao-proxy\agy-vilao.ps1"
if not exist "%SCRIPT_PATH%" set "SCRIPT_PATH=%~dp0agy-vilao.ps1"
powershell -NoProfile -ExecutionPolicy Bypass -File "%SCRIPT_PATH%" %*
exit /b %ERRORLEVEL%