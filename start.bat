@echo off
title Helper V2
cd /d "%~dp0"
chcp 65001 >nul

echo Helper V2 — UI preview
echo Open: http://127.0.0.1:8765/
echo Keep this window open. Close it to stop the server.
echo.

if not exist "%~dp0serve-ui.ps1" (
  echo ERROR: serve-ui.ps1 not found next to start.bat
  echo Path: %~dp0
  pause
  exit /b 1
)

powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0serve-ui.ps1"
set ERR=%errorlevel%
if not %ERR%==0 (
  echo.
  echo Failed with code %ERR%
  pause
)
exit /b %ERR%
