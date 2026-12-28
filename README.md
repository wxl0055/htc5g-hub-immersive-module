# Global Immersive (policy_control)

Minimal Magisk module for the HTC 5G Hub (Android 9, Magisk 31.1).

## Versions

- **v1.1** (`versionCode 2`): current source in this repository and `dist/immersive_full_policy-v1.1.zip`; adds the 5-second watcher described below.
- **v1.0** (`versionCode 1`): initial one-shot version; its ZIP is retained as `dist/immersive_full_policy-v1.0.zip`.

As of 2026-12-28, the HTC 5G Hub had v1.0 installed and enabled. v1.1 is provided as source and ZIP; it was not installed on the Hub as part of this repository import.

## What it does

After Android has finished booting, `service.sh` runs one command:

```sh
settings put global policy_control "immersive.full=*"
```

This is the same global immersive policy that was manually validated on this device. It makes the status bar and navigation bar hide when an app is opened, while swiping from the screen edges can reveal them.

It does not modify SystemUI, framework, boot, or Zygisk, and it does not use LSPosed or any additional app.

## Install

In Magisk App: Modules -> Install from storage -> select the desired ZIP from `dist/` (v1.1 is the current version), then reboot.

## Verify

```sh
adb shell settings get global policy_control
```

Expected: `immersive.full=*`

Open a normal app; the status bar and navigation bar should be hidden. Swipe from the screen edge to show them temporarily.

## Automatic re-application

HTC's home-screen mode switch can clear `policy_control` after Android has booted. Starting with v1.1, `service.sh` stays running and checks:

```sh
cmd settings get global policy_control
```

every 5 seconds. If the value is not `immersive.full=*`, it writes it again. Detection and restoration should normally happen within about 5 seconds.

This also means the module will override any manual change to `policy_control` within about 5 seconds while it is active. To stop the watcher, disable or uninstall this module and reboot the device.

## Disable or uninstall

Disabling/removing the module stops the boot script from reapplying the setting on future boots. Because v1.1 also runs a watcher process, reboot the device after removing or disabling the module so the watcher stops. The setting itself is stored in `Settings.Global`, so removing the module does not clear the current setting automatically.

Before installing on another device, record its current value with:

```sh
adb shell settings get global policy_control
```

To restore the original state (no forced immersive policy), run:

```sh
adb shell settings delete global policy_control
```

The original policy values and full settings snapshots are in the backup directory created before the test.

## Notes

- On every boot, this module overwrites any existing `policy_control` value with `immersive.full=*`.
- The global setting was validated manually on the device before the module was created. The v1.0 module was subsequently installed and remained enabled on the HTC 5G Hub during the v1.0.0 driver deployment and acceptance on 2026-12-28. v1.1 is a later source revision and was not installed during that acceptance.
