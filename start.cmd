@echo off
setlocal
if /I "%~1"=="switch" set "STARTAI_RUN=switch"
if /I "%~1"=="scoop" set "STARTAI_RUN=scoop"
if /I "%~1"=="local" set "STARTAI_RUN=local"
if /I "%~1"=="code" set "STARTAI_RUN=code"
if /I "%~1"=="cloud" set "STARTAI_RUN=cloud"
powershell.exe -NoProfile -File "%~dp0site\start.ps1"
if errorlevel 1 pause
