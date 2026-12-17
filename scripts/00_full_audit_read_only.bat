@echo off
setlocal EnableExtensions EnableDelayedExpansion
title Galaxy Watch4 full audit - READ ONLY
cd /d "%~dp0"

echo ============================================================
echo  Galaxy Watch4 FULL AUDIT - READ ONLY (use this instead of v1)
echo  This script changes NOTHING on your watch.
echo  It only reads model, software, battery, storage, RAM use,
echo  wake locks, animation/display settings and package names.
echo ============================================================
echo.

set "ADB="
for %%P in ("adb.exe" "%~dp0platform-tools\adb.exe" "%~dp0..\platform-tools\adb.exe" "%~dp0..\platform-tools\adb.exe" "%USERPROFILE%\Downloads\platform-tools\adb.exe" "%LOCALAPPDATA%\Android\Sdk\platform-tools\adb.exe") do (
  if not defined ADB if exist "%%~P" set "ADB=%%~P"
)
if not defined ADB (
  where adb.exe >nul 2>nul && set "ADB=adb.exe"
)
if not defined ADB (
  echo ADB was not found.
  echo.
  echo Download Android SDK Platform Tools from Google:
  echo https://developer.android.com/tools/adb.html
  echo.
  echo Unzip it so this file sits next to a folder named platform-tools,
  echo then run this file again.
  echo.
  pause
  exit /b 1
)

echo Using ADB: %ADB%
"%ADB%" version
echo.
echo On the watch first:
echo   1. Connect it to the same Wi-Fi as this desktop and charge it above 60 percent.
echo   2. Settings - About watch - Software information.
echo   3. Tap Software version 5 times to reveal Developer options.
echo   4. Settings - Developer options: turn ON ADB debugging,
echo      turn ON Wireless debugging, and turn ON "Turn off automatic Wi-Fi".
echo   5. Turn Bluetooth OFF on the watch during pairing/connecting,
echo      and keep the watch screen ON - otherwise Wi-Fi ADB drops.
echo      Turn Bluetooth back ON when finished.
echo.
set /p PAIR_NOW=Have you already paired this desktop with the watch? Type Y or N: 
if /i not "%PAIR_NOW%"=="Y" (
  echo.
  echo On the watch open Wireless debugging - Pair new device.
  echo Type the pairing address exactly as shown, for example 192.168.1.42:37123
  set /p PAIR_ADDR=Pairing IP:port: 
  if "!PAIR_ADDR!"=="" goto :badinput
  "%ADB%" pair !PAIR_ADDR!
  echo.
  echo If pairing succeeded, go back to the main Wireless debugging screen.
  echo The CONNECTION port there is different from the pairing port.
)

echo.
set /p CONNECT_ADDR=Connection IP:port from the main Wireless debugging screen: 
if "%CONNECT_ADDR%"=="" goto :badinput

"%ADB%" connect %CONNECT_ADDR%
echo.
"%ADB%" devices
echo.
echo If the watch asks you to allow debugging, allow it, then press any key.
pause >nul

set "OUT=%~dp0watch-inventory.txt"
> "%OUT%" echo Galaxy Watch inventory - generated %DATE% %TIME%
>>"%OUT%" echo Connection: %CONNECT_ADDR%
>>"%OUT%" echo.
>>"%OUT%" echo === Device ===
"%ADB%" -s %CONNECT_ADDR% shell getprop ro.product.manufacturer >> "%OUT%" 2>&1
"%ADB%" -s %CONNECT_ADDR% shell getprop ro.product.model >> "%OUT%" 2>&1
"%ADB%" -s %CONNECT_ADDR% shell getprop ro.build.version.release >> "%OUT%" 2>&1
"%ADB%" -s %CONNECT_ADDR% shell getprop ro.build.version.sdk >> "%OUT%" 2>&1
>>"%OUT%" echo.
>>"%OUT%" echo === Battery ===
"%ADB%" -s %CONNECT_ADDR% shell dumpsys battery >> "%OUT%" 2>&1
>>"%OUT%" echo.
>>"%OUT%" echo === Storage ===
"%ADB%" -s %CONNECT_ADDR% shell df /data >> "%OUT%" 2>&1
>>"%OUT%" echo.
>>"%OUT%" echo === Animation scales ===
>>"%OUT%" echo window_animation_scale
"%ADB%" -s %CONNECT_ADDR% shell settings get global window_animation_scale >> "%OUT%" 2>&1
>>"%OUT%" echo transition_animation_scale
"%ADB%" -s %CONNECT_ADDR% shell settings get global transition_animation_scale >> "%OUT%" 2>&1
>>"%OUT%" echo animator_duration_scale
"%ADB%" -s %CONNECT_ADDR% shell settings get global animator_duration_scale >> "%OUT%" 2>&1
>>"%OUT%" echo.
>>"%OUT%" echo === All packages ===
"%ADB%" -s %CONNECT_ADDR% shell pm list packages >> "%OUT%" 2>&1
>>"%OUT%" echo.
>>"%OUT%" echo === Disabled packages ===
"%ADB%" -s %CONNECT_ADDR% shell pm list packages -d >> "%OUT%" 2>&1
>>"%OUT%" echo.
>>"%OUT%" echo === Third-party packages ===
"%ADB%" -s %CONNECT_ADDR% shell pm list packages -3 >> "%OUT%" 2>&1

echo.
>>"%OUT%" echo.
>>"%OUT%" echo === RAM / meminfo ===
"%ADB%" -s %CONNECT_ADDR% shell dumpsys meminfo >> "%OUT%" 2>&1
>>"%OUT%" echo.
>>"%OUT%" echo === Running processes ===
"%ADB%" -s %CONNECT_ADDR% shell dumpsys activity processes >> "%OUT%" 2>&1
>>"%OUT%" echo.
>>"%OUT%" echo === Power / wake locks ===
"%ADB%" -s %CONNECT_ADDR% shell dumpsys power >> "%OUT%" 2>&1
>>"%OUT%" echo.
>>"%OUT%" echo === Battery stats (wakeups, background use) ===
"%ADB%" -s %CONNECT_ADDR% shell dumpsys batterystats >> "%OUT%" 2>&1
>>"%OUT%" echo.
>>"%OUT%" echo === Display / wake settings (filtered) ===
"%ADB%" -s %CONNECT_ADDR% shell settings list system > "%TEMP%\watch-settings-system.txt" 2>&1
findstr /I "screen_off doze ambient wake brightness" "%TEMP%\watch-settings-system.txt" >> "%OUT%" 2>&1
"%ADB%" -s %CONNECT_ADDR% shell settings list secure > "%TEMP%\watch-settings-secure.txt" 2>&1
findstr /I "doze ambient wake watch_face" "%TEMP%\watch-settings-secure.txt" >> "%OUT%" 2>&1
del "%TEMP%\watch-settings-system.txt" "%TEMP%\watch-settings-secure.txt" >nul 2>&1
>>"%OUT%" echo.
>>"%OUT%" echo === Package details (versions, install times, permissions) ===
"%ADB%" -s %CONNECT_ADDR% shell dumpsys package >> "%OUT%" 2>&1

echo Done. Nothing was changed on the watch.
echo Keep watch-inventory.txt for your own review before disabling anything.
echo It contains package names, model/software, RAM/battery-use stats and
echo filtered display settings - no messages, no health readings, no
echo passwords and no pairing code.
echo.
echo IMPORTANT: turn Wireless debugging and ADB debugging OFF on the watch now,
echo and turn Bluetooth back ON so it reconnects to your phone.
echo Leaving them on drains battery.
echo.
start "" notepad "%OUT%"
pause
exit /b 0

:badinput
echo.
echo No address entered. Nothing was changed.
pause
exit /b 1
