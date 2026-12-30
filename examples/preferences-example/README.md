# Example 06: Preferences Tweak (PreferenceLoader Bundle)

Demonstrates a tweak paired with a `SUBPROJECTS` PreferenceLoader bundle (`PSListController` + `Root.plist`), reading configuration via `NSUserDefaults` and reacting live to Darwin notifications.

> [!NOTE]
> Untested locally in this Linux authoring environment; verify compilation with Theos and an iOS SDK.

## Files

- `Makefile` — Root Makefile building the tweak + `prefs/` subproject.
- `control` — Includes `preferenceloader` dependency.
- `PrefsExample.plist` — Targets `com.apple.springboard`.
- `Tweak.x` — Reads preferences and listens for `com.academy.prefsexample/ReloadPrefs`.
- `prefs/` — Preference bundle subproject (`AcademyPrefsListController`, `Root.plist`, `Info.plist`).

## Build & Install

```bash
make clean package THEOS_PACKAGE_SCHEME=rootless
```

Install via `make install` or Sileo/Zebra, respring, then open **Settings → AcademyPrefs**.
