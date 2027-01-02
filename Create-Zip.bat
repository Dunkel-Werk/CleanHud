@echo off
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0Create-Zip.ps1"
exit /b %errorlevel%
