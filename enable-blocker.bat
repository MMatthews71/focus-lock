@echo off
REM ============================================================================
REM  FocusLock - re-ENABLE the blocker after disable-blocker.bat.
REM
REM  Double-click this file. It self-elevates (approve the UAC prompt), then:
REM    1. re-enables the "FocusLock Guardian" scheduled task, and
REM    2. runs it now, which starts the supervisor + service again.
REM ============================================================================

REM --- self-elevate ----------------------------------------------------------
net session >nul 2>&1
if %errorlevel% NEQ 0 (
    echo   Requesting administrator rights...
    powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b
)

echo(
echo   Re-enabling FocusLock blocker...
echo(

schtasks /Change /TN "FocusLock Guardian" /ENABLE >nul 2>nul
schtasks /Run    /TN "FocusLock Guardian"         >nul 2>nul

timeout /t 3 >nul
netstat -ano | findstr :47615 | findstr LISTENING >nul 2>nul
if errorlevel 1 (
    echo   [i] Not up yet - the guardian revives it within ~1 minute.
) else (
    echo   [OK] FocusLock blocker is back ON.
)
echo(
pause
