@echo off
title Helper V2
cd /d "%~dp0"
chcp 65001 >nul

REM 1) Already built release / debug binary
if exist "src-tauri\target\release\abi-merchant-helper.exe" (
  echo Starting Helper V2 (release)...
  start "" "src-tauri\target\release\abi-merchant-helper.exe"
  exit /b 0
)
if exist "src-tauri\target\debug\abi-merchant-helper.exe" (
  echo Starting Helper V2 (debug)...
  start "" "src-tauri\target\debug\abi-merchant-helper.exe"
  exit /b 0
)

REM 2) Tauri / Cargo installed — run from source (needs Rust + WebView2)
where cargo >nul 2>&1
if %errorlevel%==0 (
  where npm >nul 2>&1
  echo Starting Helper V2 via cargo tauri dev...
  echo First run may take a while (Rust build).
  pushd src-tauri
  cargo tauri dev
  set ERR=%errorlevel%
  popd
  exit /b %ERR%
)

REM 3) Fallback: UI preview only (no game capture / sound)
echo Cargo/Tauri not found — opening UI preview at http://127.0.0.1:8765/
echo Game capture needs a built .exe or Rust + "cargo tauri dev".
start "" "http://127.0.0.1:8765/"
powershell -NoProfile -ExecutionPolicy Bypass -Command ^
  "$root = (Resolve-Path '%~dp0').Path;" ^
  "$l = [Net.HttpListener]::new(); $l.Prefixes.Add('http://127.0.0.1:8765/'); $l.Start();" ^
  "Write-Host 'Helper V2 UI: http://127.0.0.1:8765/  (Ctrl+C to stop)';" ^
  "while ($l.IsListening) {" ^
  "  $c = $l.GetContext(); $req = $c.Request; $res = $c.Response;" ^
  "  $path = [Uri]::UnescapeDataString($req.Url.LocalPath.TrimStart('/'));" ^
  "  if ([string]::IsNullOrWhiteSpace($path)) { $path = 'index.html' };" ^
  "  $full = [IO.Path]::GetFullPath((Join-Path $root $path));" ^
  "  if (-not $full.StartsWith($root, [StringComparison]::OrdinalIgnoreCase) -or -not (Test-Path -LiteralPath $full -PathType Leaf)) {" ^
  "    $res.StatusCode = 404; $buf = [Text.Encoding]::UTF8.GetBytes('Not found'); $res.OutputStream.Write($buf,0,$buf.Length); $res.Close(); continue" ^
  "  };" ^
  "  $ext = [IO.Path]::GetExtension($full).ToLowerInvariant();" ^
  "  $types = @{ '.html'='text/html; charset=utf-8'; '.js'='text/javascript; charset=utf-8'; '.css'='text/css; charset=utf-8'; '.json'='application/json'; '.png'='image/png'; '.ico'='image/x-icon'; '.wav'='audio/wav'; '.svg'='image/svg+xml' };" ^
  "  $res.ContentType = $(if ($types.ContainsKey($ext)) { $types[$ext] } else { 'application/octet-stream' });" ^
  "  $bytes = [IO.File]::ReadAllBytes($full); $res.ContentLength64 = $bytes.Length; $res.OutputStream.Write($bytes,0,$bytes.Length); $res.Close()" ^
  "}"

exit /b 0
