@echo off
chcp 65001 >nul
setlocal

taskkill /F /FI "WINDOWTITLE eq AntigravityZhPatchDaemon*" >nul 2>nul
wmic process where "commandline like '%%antigravity-zh-patch.js%%'" call terminate >nul 2>nul

REM Remove injected CDP flags from user shortcuts (Desktop / Start Menu)
powershell -NoProfile -ExecutionPolicy Bypass -Command ^
  "$ws = New-Object -ComObject WScript.Shell; " ^
  "$roots = @([Environment]::GetFolderPath('Desktop'), [Environment]::GetFolderPath('Programs')); " ^
  "foreach ($r in $roots) { " ^
  "  if (Test-Path $r) { " ^
  "    Get-ChildItem -Path $r -Recurse -Filter 'Antigravity.lnk' -ErrorAction SilentlyContinue | ForEach-Object { " ^
  "      $s = $ws.CreateShortcut($_.FullName); " ^
  "      $s.Arguments = ($s.Arguments -replace '\s*--remote-debugging-address=127\.0\.0\.1\b', '' -replace '\s*--remote-debugging-port=\d+\b', '').Trim(); " ^
  "      $s.Save(); " ^
  "    } " ^
  "  } " ^
  "}" >nul 2>nul

set "INSTALL_DIR=%USERPROFILE%\.antigravity-zh-cdp"
if exist "%INSTALL_DIR%" rmdir /s /q "%INSTALL_DIR%"

echo [信息] Antigravity Chinese CDP 守护进程已停止并清理完成。
endlocal
