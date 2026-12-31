[Home](../README.md) › [Docs](README.md) › **Packaging & Distribution**

# Packaging & Distribution

[Theos](theos-architecture.md) packages tweaks into standard Debian (`.deb`) archives using `dpkg-deb`. Understanding the `control` file, filter `.plist`, and installation paths prevents most packaging errors.

## 1. The `control` File

Every tweak project requires a `control` file in the project root:

```text
Package: com.academy.helloworld
Name: HelloWorld
Version: 1.0.0
Architecture: iphoneos-arm
Description: A minimal educational Hello World tweak.
Maintainer: iOS Tweak Academy
Author: iOS Tweak Academy
Section: Tweaks
Depends: mobilesubstrate (>= 0.9.5000)
```

> [!NOTE]
> When `THEOS_PACKAGE_SCHEME = rootless` is set, Theos automatically overrides `Architecture:` to `iphoneos-arm64` during packaging (see [Rootful vs. Rootless](rootful-vs-rootless.md)). Keep `Architecture: iphoneos-arm` in your source `control` file if you want the same project to build for both rootful and rootless.

## 2. Target Filter `.plist`

Alongside `MyTweak.dylib`, Theos installs `MyTweak.plist` into `DynamicLibraries/`. The injector reads this plist to decide which processes load your `.dylib`.

### Filter by Bundle Identifier (Recommended)
```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
	<key>Filter</key>
	<dict>
		<key>Bundles</key>
		<array>
			<string>com.apple.springboard</string>
		</array>
	</dict>
</dict>
</plist>
```

### Filter by Executable Name
```xml
<key>Filter</key>
<dict>
	<key>Executables</key>
	<array>
		<string>MobileSafari</string>
	</array>
</dict>
```

### Filter by Loaded Classes
```xml
<key>Filter</key>
<dict>
	<key>Classes</key>
	<array>
		<string>UIViewController</string>
	</array>
</dict>
```

> [!TIP]
> Verify your `.deb` directory layout before shipping with `dpkg-deb -c packages/*.deb`—rootless tweaks must stage under `./var/jb/Library/MobileSubstrate/DynamicLibraries/`.

## 3. Installing `.deb` Packages on Device

### Option A: Automated via Theos (`make do`)
Requires OpenSSH on the device and `THEOS_DEVICE_IP` / `THEOS_DEVICE_PORT` configured (see [Development Environment](development-environment.md)):
```bash
export THEOS_DEVICE_IP=localhost
export THEOS_DEVICE_PORT=2222
make clean package install THEOS_PACKAGE_SCHEME=rootless
```

### Option B: Manual Transfer + Sileo / Zebra (No SSH Required)
1. Build the `.deb` on your host: `make package THEOS_PACKAGE_SCHEME=rootless`
2. Transfer the `.deb` from `packages/` to your iPhone (AirDrop, iCloud Drive, or `scp`).
3. Open the `.deb` in **Files.app** → Share → **Sileo** (or **Zebra**) and tap **Get / Install**.

### Option C: Direct `dpkg` via Terminal / SSH
- **Rootless & Rootful ([Procursus](jailbreak-architecture.md#bootstrap-architecture-procursus))**:
  ```bash
  sudo dpkg -i /path/to/package.deb
  # Restart SpringBoard (respring)
  sbreload
  ```
  *(If `sbreload` is not available, use `killall -9 SpringBoard`.)*

## 4. Non-Jailbroken (Jailed) `.ipa` Packaging Overview

On non-jailbroken devices (`TrollStore` / `TrollFools` or sideloading), tweaks are packaged inside `Payload/<App>.app/Frameworks/` via `insert_dylib` or `optool` and re-signed with `codesign` or [`ldid`](development-environment.md#3-packaging--signing-tools). Changing the Team ID breaks original `keychain-access-groups` and App Group entitlements unless preserved, as `TrollFools` does ([Tutorial 13 Lesson 04](../tutorials/13-entitlement-gates-and-storekit/04-satella-anatomy-and-observer-indirection.md#6-preference-gates--jailed-packaging)).

## Pre-Release Verification Checklist

- [ ] Filter `.plist` narrows injection to exact target bundle IDs or executables (not broad wildcard bundles).
- [ ] Built `.deb` uses `THEOS_PACKAGE_SCHEME=rootless` (`/var/jb/...`) for modern iOS 15+ devices.
- [ ] `dpkg-deb -c packages/*.deb` confirms expected file permissions, install paths, and absence of stray host artifacts.
- [ ] `FINALPACKAGE=1 make clean package` strips debug-only logs before distribution.

## Further Reading

- [Tutorial 05: Targeting Applications](../tutorials/05-targeting-applications/README.md): write tight bundle and executable filter plists.
- [Tutorial 11: Packaging & Installation](../tutorials/11-packaging-and-installation/README.md): inspect `.deb` control metadata and maintainer scripts.
- [Advanced Project Organization](advanced-project-organization.md): package preference bundles alongside tweak binaries.
- [Troubleshooting Guide](troubleshooting.md): resolve `dpkg` architecture mismatches and signing errors.

---

← Previous: [Debugging Guide](debugging.md) · [Docs Hub](README.md) · Next: [Troubleshooting Guide](troubleshooting.md) →
