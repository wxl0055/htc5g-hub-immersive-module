# Global Immersive (policy_control)

Minimal Magisk module for the HTC 5G Hub (Android 9, Magisk 31.1).

## Versions

- **v1.1** (`versionCode 2`): current source in this repository and `dist/immersive_full_policy-v1.1.zip`; adds the 5-second watcher described below.
- **v1.0** (`versionCode 1`): initial one-shot version; its ZIP is retained as `dist/immersive_full_policy-v1.0.zip`.

On 2026-12-28, v1.0 was upgraded in place to v1.1 on the HTC 5G Hub with a normal reboot. v1.1 is the installed version.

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

## Deployment verification (2026-12-28)

- Installed from `dist/immersive_full_policy-v1.1.zip` through Magisk and rebooted normally on the HTC 5G Hub.
- After reboot: `module.prop` is `version=v1.1`, `versionCode=2`; `service.sh` SHA-256 is `f3eab6db863157f9a90723986c4859968a182fc994370d346db2354e3ecf6d66`.
- The watcher process was running: `/sbin/.magisk/busybox/busybox sh /data/adb/modules/immersive_full_policy/service.sh`.
- `settings get global policy_control` returned `immersive.full=*`.
- After `settings delete global policy_control`, the watcher restored `immersive.full=*` within about 4 seconds.
- After changing the value to `immersive.status=*`, the watcher restored `immersive.full=*` within about 3 seconds.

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

The pre-upgrade backup and original settings snapshots are kept outside this repository with the local device maintenance records.

## Notes

- On every boot, this module overwrites any existing `policy_control` value with `immersive.full=*`.
- The global setting was validated manually on the device before the module was created. v1.0 was installed first and remained enabled during the v1.0.0 driver deployment and acceptance; v1.1 was subsequently installed over it by Magisk on 2026-12-28 and verified as described above.
