@echo off
REM ============================================================================
REM  FocusLock - temporarily DISABLE the blocker (dev convenience).
REM
REM  Double-click this file. It self-elevates (approve the UAC prompt), then:
REM    1. disables the "FocusLock Guardian" scheduled task (stops the ~1-min
REM       auto-revive),
REM    2. stops the running supervisor (supervisor.cjs), and
REM    3. stops the service listening on port 47615.
REM
REM  Turn it back on by double-clicking enable-blocker.bat.
REM ============================================================================

REM --- self-elevate ----------------------------------------------------------
net session >nul 2>&1
if %errorlevel% NEQ 0 (
    echo   Requesting administrator rights...
    powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b
)

echo(
echo   Disabling FocusLock blocker...
echo(

REM --- 1. stop the scheduled task reviving everything ------------------------
schtasks /Change /TN "FocusLock Guardian" /DISABLE >nul 2>nul
schtasks /End    /TN "FocusLock Guardian"          >nul 2>nul

REM --- 2. kill the supervisor so it stops respawning the service -------------
powershell -NoProfile -Command "Get-CimInstance Win32_Process -Filter \"Name='node.exe'\" | Where-Object { $_.CommandLine -like '*supervisor.cjs*' } | ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }"

REM --- 3. stop the service on port 47615 ------------------------------------
for /f "tokens=5" %%a in ('netstat -ano ^| findstr :47615 ^| findstr LISTENING') do taskkill /F /PID %%a >nul 2>nul

timeout /t 2 >nul
netstat -ano | findstr :47615 | findstr LISTENING >nul 2>nul
if errorlevel 1 (
    echo   [OK] FocusLock blocker is now OFF.
) else (
    echo   [!] Something is still listening on 47615 - it may have just restarted.
    echo       Run this again, or check Task Scheduler for "FocusLock Guardian".
)
echo(
echo   Re-enable any time by double-clicking enable-blocker.bat
echo(
pause
