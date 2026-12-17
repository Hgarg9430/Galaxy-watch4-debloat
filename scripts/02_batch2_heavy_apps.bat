@echo off
title Watch4 debloat BATCH 2 - heavy background apps (reversible)
cd /d "%~dp0"
rem --- Find adb: beside scripts, one level up (repo layout), or PATH ---
set "ADB="
for %%P in ("%~dp0platform-tools\adb.exe" "%~dp0..\platform-tools\adb.exe" "%USERPROFILE%\Downloads\platform-tools\adb.exe") do (
  if not defined ADB if exist "%%~P" set "ADB=%%~P"
)
if not defined ADB (
  where adb.exe >nul 2>nul && set "ADB=adb.exe"
)
if not defined ADB (
  echo ADB not found. Put platform-tools beside the scripts folder, then re-run.
  pause
  exit /b 1
)
rem --- Refuse to run unless exactly ONE device is connected ---
rem (the dual-connection trap: adb refuses every command, nothing changes)
set /a DEVCOUNT=0
for /f "skip=1 tokens=2" %%S in ('"%ADB%" devices') do (
  if "%%S"=="device" set /a DEVCOUNT+=1
)
if not "%DEVCOUNT%"=="1" (
  echo.
  echo Expected exactly 1 connected device, found %DEVCOUNT%.
  echo If it says more than one, run:  adb disconnect
  echo then:  adb connect ^<connection IP:port from the watch^>
  echo then:  adb devices   ^(must list the watch exactly once^)
  echo Nothing was changed.
  pause
  exit /b 1
)
echo Batch 2: disabling heavy background apps. Reversible with the undo file.
echo.
for %%P in (
com.samsung.android.calendar
com.samsung.android.messaging
com.samsung.android.wearable.samsungaccount
com.samsung.android.batterysavingsettings
com.samsung.android.watch.weather
com.samsung.android.wear.voicerecorder
com.samsung.android.wear.calculator
com.microsoft.office.outlook
com.samsung.android.app.reminder
com.samsung.android.app.routines
com.samsung.android.watch.worldclock
com.samsung.android.watch.compass
com.samsung.android.watch.flashlight
com.samsung.android.mobileservice
com.samsung.android.wearable.music
com.samsung.android.mediacontroller
com.samsung.android.apps.wearable.recent
com.samsung.android.watch.appshortcuttile
com.google.android.configupdater
com.samsung.android.watch.runestone.app
com.samsung.android.watch.safety_assistance
com.samsung.android.service.health
com.google.android.wearable.healthservices
com.android.healthconnect.controller
com.samsung.android.watch.watchface.analogmodular
com.samsung.android.watch.watchface.digitalmodular
com.samsung.android.watch.watchface.simplecomplication
com.samsung.android.watch.watchface.emergency
) do (
  echo Disabling %%P
  "%ADB%" shell pm disable-user --user 0 %%P
)
echo.
echo Trimming caches
"%ADB%" shell pm trim-caches 999999999999
echo.
echo Batch 2 done. Restart the watch and test again.
pause
