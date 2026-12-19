@echo off
setlocal
set "PLUGIN_DIR=%~dp0"
if "%PLUGIN_DIR:~-1%"=="\" set "PLUGIN_DIR=%PLUGIN_DIR:~0,-1%"

where dsh >nul 2>&1
if errorlevel 1 (
  echo dsh command not found in PATH.
  echo Use the dsh command bundled with DeepSeek Harness Desktop, or register it via
  echo the desktop app menu: App -^> Manage dsh Command...
  echo See INSTALL.md for details.
  exit /b 1
)

echo Installing dsh-task-toast-summary into the desktop profile...
dsh plugin --profile desktop add "%PLUGIN_DIR%"
if errorlevel 1 (
  echo Installation failed. See INSTALL.md for manual steps.
  exit /b 1
)
echo Done. Fully quit and restart DeepSeek Harness Desktop.
endlocal
