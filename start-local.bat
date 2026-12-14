@echo off
cd /d "%~dp0"
echo Starting Rana Portfolio local preview...
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0start-server.ps1"
pause
