@echo off
title Helper V2
cd /d "%~dp0"
chcp 65001 >nul
setlocal EnableExtensions

set "APPDIR=%~dp0winapp"
set "EXE=%APPDIR%\abi-merchant-helper.exe"
set "ZIP=%TEMP%\Helper-V2-win64.zip"
set "REPO=vmorozzz32/Helper-V2"
set "ASSET=Helper-V2-win64.zip"

if not exist "%EXE%" goto :download
goto :patch

:download
echo Helper V2: downloading Windows app...
echo.

REM Prefer gh if available
where gh >nul 2>&1
if %errorlevel%==0 (
  gh release download -R %REPO% -p %ASSET% -O "%ZIP%" --clobber
  if errorlevel 1 goto :download_curl
  goto :unzip
)

:download_curl
where curl >nul 2>&1
if %errorlevel%==0 (
  curl -fsSL -o "%ZIP%" "https://github.com/%REPO%/releases/latest/download/%ASSET%"
  if errorlevel 1 goto :download_ps
  goto :unzip
)

:download_ps
powershell -NoProfile -ExecutionPolicy Bypass -Command ^
  "try { Invoke-WebRequest -Uri 'https://github.com/%REPO%/releases/latest/download/%ASSET%' -OutFile '%ZIP%' -UseBasicParsing } catch { Write-Host $_; exit 1 }"
if errorlevel 1 (
  echo.
  echo ERROR: could not download %ASSET%
  echo Install from: https://github.com/%REPO%/releases
  pause
  exit /b 1
)

:unzip
if not exist "%ZIP%" (
  echo ERROR: zip not found: %ZIP%
  pause
  exit /b 1
)
echo Extracting...
if exist "%APPDIR%" rmdir /s /q "%APPDIR%"
mkdir "%APPDIR%" >nul 2>&1
powershell -NoProfile -ExecutionPolicy Bypass -Command ^
  "Expand-Archive -LiteralPath '%ZIP%' -DestinationPath '%APPDIR%' -Force"
if errorlevel 1 (
  echo ERROR: failed to unpack zip
  pause
  exit /b 1
)
if not exist "%EXE%" (
  echo ERROR: exe missing after unpack: %EXE%
  pause
  exit /b 1
)

:patch
echo Applying Helper V2 UI patches...
if exist "%~dp0index.html" copy /y "%~dp0index.html" "%APPDIR%\ui\index.html" >nul
if exist "%~dp0i18n.js" copy /y "%~dp0i18n.js" "%APPDIR%\ui\i18n.js" >nul
if exist "%~dp0js\odds.js" copy /y "%~dp0js\odds.js" "%APPDIR%\ui\js\odds.js" >nul
if exist "%~dp0js\main.js" copy /y "%~dp0js\main.js" "%APPDIR%\ui\js\main.js" >nul
if exist "%~dp0js\recognition.js" copy /y "%~dp0js\recognition.js" "%APPDIR%\ui\js\recognition.js" >nul
if exist "%~dp0js\screen.js" copy /y "%~dp0js\screen.js" "%APPDIR%\ui\js\screen.js" >nul
if exist "%~dp0js\map.js" copy /y "%~dp0js\map.js" "%APPDIR%\ui\js\map.js" >nul
if exist "%~dp0audio.js" copy /y "%~dp0audio.js" "%APPDIR%\ui\audio.js" >nul
if exist "%~dp0library.js" copy /y "%~dp0library.js" "%APPDIR%\ui\library.js" >nul
if exist "%~dp0vision.js" copy /y "%~dp0vision.js" "%APPDIR%\ui\vision.js" >nul
if exist "%~dp0ocr.js" copy /y "%~dp0ocr.js" "%APPDIR%\ui\ocr.js" >nul

echo Starting Helper V2...
start "" "%EXE%"
exit /b 0
