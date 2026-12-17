@echo off
title Watch4 debloat BATCH 1 - safe junk (reversible)
cd /d "%~dp0"
set ADB=platform-tools\adb.exe
if not exist "%ADB%" set ADB=adb.exe
echo Batch 1: disabling safe junk. Reversible with the undo file.
echo.
for %%P in (
com.samsung.android.bixby.agent
com.samsung.android.bixby.wakeup
com.samsung.android.intellivoiceservice
com.sec.android.diagmonagent
com.samsung.android.watch.selfdiagnostics
com.samsung.android.dqagent
com.sec.android.sdhms
com.skms.android.agent
com.sds.emm.cloud.knox.samsung
com.sec.android.easyMover
com.samsung.android.wear.smartswitchassistant
com.samsung.android.messagebackuprestore
com.google.android.apps.wearable.retailattractloop
com.samsung.android.oneconnect
com.samsung.android.scloud
com.samsung.android.watch.watchface.aremoji
com.samsung.android.watch.watchface.bitmoji
com.samsung.android.watch.watchface.endangeredanimal
com.samsung.android.watch.watchface.superfiction
com.samsung.android.watch.watchface.animal
com.samsung.android.watch.watchface.myphoto
com.samsung.android.watch.watchface.together
com.samsung.android.watch.watchface.livewallpaper
com.samsung.android.watch.watchface.mystyle
com.samsung.android.watch.watchface.tickingsound
com.samsung.sree
com.samsung.sree.spin
com.samsung.sree.digital
com.samsung.sree.classic
com.samsung.sree.countdown
com.samsung.android.watch.watchface.bespoke
com.samsung.android.watch.watchface.large
com.samsung.android.watch.watchface.dualwatch
com.samsung.android.watch.watchface.typography
com.samsung.android.watch.watchface.analoguefont
com.samsung.android.watch.watchface.digitalfont
com.samsung.android.watch.watchface.premiumanalog
com.samsung.android.watch.watchface.sportyclassic
com.samsung.android.watch.watchface.weather
com.samsung.android.watch.watchface.healthmodular
com.samsung.android.watch.watchface.basicdashboard
com.samsung.android.watch.watchface.companionhelper
com.samsung.android.video.wearable
com.samsung.android.wear.musictransfer
com.samsung.android.watch.cameracontroller
com.samsung.android.watch.budscontroller
com.samsung.android.gallery.watch
com.samsung.android.watch.batterytile
com.monotype.android.font.rosemary
com.monotype.android.font.cooljazz
com.monotype.android.font.chococooky
com.monotype.android.font.foundation
com.samsung.SMT
com.samsung.android.sdk.handwriting.watch
com.samsung.android.aircommandmanager
) do (
  echo Disabling %%P
  "%ADB%" shell pm disable-user --user 0 %%P
)
echo.
echo Setting animation scales to 0.5x
"%ADB%" shell settings put global window_animation_scale 0.5
"%ADB%" shell settings put global transition_animation_scale 0.5
"%ADB%" shell settings put global animator_duration_scale 0.5
echo.
echo Batch 1 done. Restart the watch, then check it feels normal.
pause
