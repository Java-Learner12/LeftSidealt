# LeftSide 0.1.0 (experimental)

This is a **first-stage prototype**, not the finished system-wide fix.

## What it attempts
When enabled, it clamps ordinary app `UIWindow` frames to the leftmost 55% of the screen. UIKit may then lay out some app content using the narrower window width.

## What it does NOT do
- Does not modify SpringBoard, lock screen, Control Center, notifications or system alerts.
- Does not guarantee every app will reflow correctly.
- Does not guarantee keyboard behavior.
- Does not fix damaged OLED pixels.
- Does not yet include a settings panel or automatic safe-mode switch.

## Device / jailbreak caveat
The target is arm64 rootless jailbreak packaging. The user's reported iOS 16.7.16 + Dopamine combination is not confirmed by this project. Build and install only if your jailbreak environment is known to support rootless tweaks.

## Build
Install Theos and an iOS SDK, then run:

```sh
make package
```

The resulting `.deb` is placed in `packages/`.

## Enable / disable
The tweak is deliberately **off by default**.

Enable (using NewTerm or SSH):
```sh
touch /var/mobile/Library/Preferences/com.leftside.enabled
```

Disable:
```sh
rm /var/mobile/Library/Preferences/com.leftside.enabled
```

Then force-quit and reopen a test app. A respring should not be needed for the preference-file toggle, but already-running apps may need to be relaunched.

## Important safety note
Test with one nonessential app first. Keep a way to remove the package from Sileo or disable it from a terminal. If an app becomes unusable, remove the enable file and relaunch it. This prototype intentionally avoids SpringBoard to reduce the chance of a boot-loop or unusable home screen.
