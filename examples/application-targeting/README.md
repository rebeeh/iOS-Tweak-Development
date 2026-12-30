# Example 02: Application-Specific Targeting

Demonstrates how to target multiple specific applications using `.plist` bundle filters, identify the host process at runtime, and conditionally initialize separate `%group` hooks.

> [!NOTE]
> Untested locally in this Linux authoring environment; verify compilation with Theos and an iOS SDK.

## Files

- `Makefile` — Rootless-ready Makefile.
- `control` — Debian package metadata.
- `AppTargeting.plist` — Filters for `com.apple.Preferences` and `com.apple.mobilesafari`.
- `Tweak.x` — Separates `SettingsHooks` and `SafariHooks` groups.

## Build & Install

```bash
make clean package THEOS_PACKAGE_SCHEME=rootless
```

Install the `.deb` via `make install` or Sileo/Zebra, then open **Settings** or **Safari**.

## Expected Output

```text
[AppTargeting] Loaded in Preferences (com.apple.Preferences)
[AppTargeting] Settings root view controller loaded.
```
