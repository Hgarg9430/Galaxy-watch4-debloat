@echo off
title Watch4 debloat BATCH 2 - heavy background apps (reversible)
cd /d "%~dp0"
set ADB=platform-tools\adb.exe
if not exist "%ADB%" set ADB=adb.exe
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
