# Galaxy Watch4 Debloat — Minimal & Fast

A step-by-step, fully reversible debloat for the Samsung Galaxy Watch4 (Wear OS / One UI Watch), done over Wi-Fi ADB from a Windows PC. No root, no firmware flashing, nothing deleted — packages are **disabled**, and every batch ships with an undo script.

Tested on: Galaxy Watch4 44mm (SM-R870), Wear OS on Android 16, Windows 11 desktop.

## Why

The Watch4's Exynos W920 chip is fine. The lag comes from RAM: 1.5 GB total, with Samsung's background layer (Bixby, diagnostics, Smart Switch leftovers, novelty watch faces, duplicate apps) permanently resident. On the test watch, **233 packages** were installed and ~1.03 GB of 1.41 GB RAM was used at idle. Disabling 85 junk/heavy packages frees that RAM for the one thing you're actually doing.

What this does **not** do: it cannot strip One UI Watch and install clean Wear OS — One UI is baked into the firmware, the bootloader is locked, and no clean image exists for this watch. This gets ~90% of the clean feel by disabling Samsung's layer piece by piece.

Protected throughout: Galaxy Wearable phone connection, Bluetooth, notifications, calls, Play Store, Settings, Samsung Health core, Samsung Pay.

## Repo contents

```
scripts/
  00_full_audit_read_only.bat   Read-only inventory (changes nothing)
  01_batch1_safe_junk.bat       55 safe-junk packages + animation scales 0.5x
  01_batch1_undo.bat            Re-enable everything from batch 1
  02_batch2_heavy_apps.bat      28 heavy background apps + cache trim
  02_batch2_undo.bat            Re-enable everything from batch 2
LICENSE                         MIT
```

## Prerequisites

- Galaxy Watch4 and a Windows PC on the **same Wi-Fi network** (not a guest network)
- [Android SDK Platform-Tools](https://developer.android.com/tools/releases/platform-tools) downloaded and unzipped on the PC
- Watch charged above 60% (keep it on the charger during the process; test performance later off-charger, cooled down — a hot watch throttles and feels laggy regardless)

## Step 1 — Enable developer mode on the watch

1. **Settings → About watch → Software info**
2. Tap **Software version** 5 times, until it says developer mode is on

## Step 2 — Turn on wireless debugging

1. **Settings → Developer options** (now at the bottom of Settings)
2. Turn ON **ADB debugging**
3. Turn ON **Wireless debugging**, and open that row — note the **IP address & port** on the main screen (the *connection* address)
4. Turn **Bluetooth OFF** on the watch during pairing/connecting, and keep the screen awake — otherwise Wi-Fi ADB drops. Turn Bluetooth back ON when finished so Galaxy Wearable reconnects.

> Wireless debugging switches itself off after a restart or timeout. If it goes off, just turn it back on and note the **new** port — it changes every time. Don't tap "Forget" on the paired device; the saved pairing is what lets you reconnect without the code.

## Step 3 — Pair the PC with the watch (first time only)

1. Put the `platform-tools` folder **inside the repo folder** (beside the `scripts` folder) — the scripts look for `..\platform-tools\adb.exe` relative to `scripts\`, and also check `scripts\platform-tools\`, your Downloads folder, and PATH.
2. Open a terminal inside `platform-tools` (Shift + right-click → Open in Terminal).
3. On the watch: **Wireless debugging → Pair new device**. It shows a pairing IP:port and a 6-digit Wi-Fi pairing code. (This pairing port is *different* from the connection port in Step 2.)
4. In the terminal:

   ```
   .\adb pair <pairing IP:port>
   ```

   Type the 6-digit code when asked. Success looks like `Successfully paired to ...`.

## Step 4 — Connect

```
.\adb connect <connection IP:port from Step 2>
.\adb devices
```

The watch must appear **exactly once**, as `device`.

> **Troubleshooting — `adb.exe: more than one device/emulator`**
> The watch got connected twice (once by IP, once by auto-discovered name), and ADB then refuses *every* command — scripts appear to run but nothing changes. Fix:
>
> ```
> .\adb disconnect
> .\adb connect <connection IP:port>
> .\adb devices
> ```
>
> Confirm exactly one entry before running any batch. Always verify with the disabled-package count in Step 7 — never trust that a script "ran".

## Step 5 — Audit first (read-only)

Run `scripts/00_full_audit_read_only.bat`. It changes nothing; it writes `scripts/watch-inventory.txt` with model, software, battery, storage, RAM use, running processes, wake locks, animation scales, and the full package list. Review it before disabling anything — your package list may differ. That file is your personal device inventory: don't commit or share it (it's in `.gitignore`).

## Step 6 — Run the debloat batches

1. Double-click `scripts/01_batch1_safe_junk.bat`. The batch scripts refuse to run unless exactly one device is connected, so the dual-connection trap fails loudly instead of silently doing nothing. Each line should reply `Package ... new state: disabled-user`.
   - Batch 1 (55 packages): Bixby (agent, wakeup, voice service), diagnostics/telemetry, Smart Switch leftovers, SmartThings, Samsung Cloud, 25+ novelty watch faces (AR Emoji, Bitmoji, etc.), camera/Buds controllers, gallery, video player, decorative fonts. Also sets animation scales to 0.5x.
2. Double-click `scripts/02_batch2_heavy_apps.bat`.
   - Batch 2 (28 packages): Samsung Calendar, Samsung Messages (duplicate of Google Messages), Samsung account service, battery-saving settings, Weather, Voice Recorder, Calculator, Outlook, Reminder, Routines, World Clock, Compass, Flashlight, music services, health background services, heavy modular watch faces. Also trims caches.
   - Note: Samsung Calendar/Weather tiles stop working; phone-side Google Calendar/Weather notifications still sync. If you use the watch calculator/flashlight, remove those lines first.

## Step 7 — Verify

```
.\adb shell pm list packages -d
```

Expect **80+ lines** (85 on the test watch, including 2 that were already disabled). If you see only 2–3, the batches never reached the watch — see the dual-connection fix in Step 4 and re-run.

## Step 8 — Restart and finish on the watch

1. Restart the watch (hold both buttons until it reboots). Take it off the charger, Bluetooth ON, give it a few minutes to cool and settle before judging speed.
2. **Repoint the Bixby button:** Bixby is disabled but the shortcut still targets it, so long-press hangs. **Settings → Advanced features → Customize buttons → Home button → Press and hold → Power off menu** (or Google Assistant).
3. **Lightweight watch face:** the stock Minimal Analog face alone used 48 MB RAM on the test watch. Basic Clock or Simple Classic are far lighter. Avoid Facer/animated third-party faces on this chip.
4. **Tiles:** trim to 2–3 you actually use. Every tile is a mini-app kept in RAM.
5. **Always-on display:** off, for speed and battery. Raise-to-wake on.
6. Turn **Wireless debugging and ADB debugging OFF** when done — leaving them on drains battery.

## Undo

Run `01_batch1_undo.bat` and/or `02_batch2_undo.bat`, then restart the watch. Everything re-enables. A factory reset also undoes all of it.

## Still laggy?

Remaining big items are a judgement call, deliberately not in the batches:

- **Samsung Health core** (~43 MB + continuous sensors). If you keep it, set heart rate to "every 10 minutes while still" instead of continuous.
- **Samsung Pay** — remove only if you never pay from the watch.
- **Google Assistant** — remove for maximum speed; keep if you use voice commands.

Also check heat: a watch at ~39 °C on the charger throttles hard. Judge performance cool and off-charger.

## Safety notes

- `pm disable-user` only — nothing is uninstalled, the system partition is untouched, and every change is reversible.
- Do not disable: `com.samsung.android.wcs.extension`, `com.samsung.android.secondconnection`, `com.samsung.android.clientconnection` (Galaxy Wearable connection), Bluetooth, telephony, Play Store (`com.android.vending`), Settings, or your current watch face.
- Scripts are plain text — read them before running. If a download channel blocks `.bat` files, rename to `.txt` for transfer and back to `.bat` on the PC.

## Licence

MIT — see [LICENSE](LICENSE). Use, fork, and adapt for your own watch. Package lists were built from one SM-R870 inventory; verify against your own audit (Step 5) before running.
