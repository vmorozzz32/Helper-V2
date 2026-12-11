@echo off
title Helper V2
cd /d "%~dp0"
chcp 65001 >nul

REM 1) Built binary (after "cargo tauri build")
if exist "src-tauri\target\release\abi-merchant-helper.exe" (
  echo Starting Helper V2 (release)...
  start "" "%~dp0src-tauri\target\release\abi-merchant-helper.exe"
  exit /b 0
)
if exist "src-tauri\target\debug\abi-merchant-helper.exe" (
  echo Starting Helper V2 (debug)...
  start "" "%~dp0src-tauri\target\debug\abi-merchant-helper.exe"
  exit /b 0
)

REM 2) Only if "cargo tauri" is actually installed
where cargo >nul 2>&1
if %errorlevel%==0 (
  cargo tauri --version >nul 2>&1
  if %errorlevel%==0 (
    echo Starting Helper V2 via cargo tauri dev...
    echo First run may take a while.
    pushd "%~dp0src-tauri"
    cargo tauri dev
    set ERR=%errorlevel%
    popd
    exit /b %ERR%
  )
)

REM 3) UI preview (works without Rust) — game capture not available here
echo Opening Helper V2 UI preview...
echo For full capture you need Rust + WebView2, then: cargo install tauri-cli
echo.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0serve-ui.ps1"
exit /b %errorlevel%
