@echo off
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0agy-4gauto.ps1" %*
exit /b %ERRORLEVEL%
