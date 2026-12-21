@echo off
setlocal
set "STARTAI_RUN=local"
set "STARTAI_CACHE=%~dp0cache"
set "STARTAI_OFFLINE=1"
powershell.exe -NoProfile -File "%~dp0site\start.ps1"
if errorlevel 1 pause
