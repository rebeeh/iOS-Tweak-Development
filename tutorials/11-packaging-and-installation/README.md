# Tutorial 11: Complete Packaging, Installation, and Release Workflow

## What You Will Learn

- The end-to-end checklist from source code to a release-ready `.deb` package.
- How to verify `.deb` contents and paths before installing on a device.
- How to install tweaks with or without SSH across rootless and rootful environments.

## Prerequisites

- Completed [Tutorial 10: Debugging](../10-debugging/README.md).
- Read [Packaging & Distribution](../../docs/packaging.md).

## Concept Explanation

Before sharing a tweak or installing it on a daily-driver device, always build a clean **release** package (`FINALPACKAGE=1`), inspect the `.deb` payload to confirm files are staged under `/var/jb/...` (for rootless) or `/...` (for rootful), and verify dependencies in `control`.

## Project Structure

```text
MyReleaseTweak/
├── Makefile
├── control
├── MyReleaseTweak.plist
├── Tweak.x
└── packages/
    └── com.academy.myreleasetweak_1.0.0_iphoneos-arm64.deb
```

## Implementation

### 1. Clean Release Build
```bash
# Rootless release build
make clean package FINALPACKAGE=1 THEOS_PACKAGE_SCHEME=rootless

# Rootful release build
make clean package FINALPACKAGE=1
```

### 2. Inspect the `.deb` Payload Before Installing
```bash
dpkg-deb --info packages/*.deb
dpkg-deb --contents packages/*.deb
```

Verify that for rootless builds:
- `Architecture` is `iphoneos-arm64`.
- `.dylib` and `.plist` reside under `./var/jb/Library/MobileSubstrate/DynamicLibraries/`.

## Code Explanation

- `FINALPACKAGE=1` disables `DEBUG` macros (stripping `HBLogDebug`) and enables compiler optimizations/stripping.
- `dpkg-deb --contents` lists every file path inside the archive so you can catch rootful/rootless path mistakes before they ever touch a device.

## Building

Run `make clean package FINALPACKAGE=1 THEOS_PACKAGE_SCHEME=rootless` from your project root.

## Installation

### Method 1: Over USB / SSH (`iproxy`)
```bash
iproxy 2222 22 &
export THEOS_DEVICE_IP=localhost
export THEOS_DEVICE_PORT=2222
make install THEOS_PACKAGE_SCHEME=rootless
```

### Method 2: Manual Install via Sileo or Zebra (No SSH)
1. Copy the `.deb` from `packages/` to your iPhone (AirDrop, iCloud, or HTTP local server).
2. Tap the `.deb` in **Files** → **Share** → **Sileo** (or **Zebra**) → **Install**.
3. Respring when prompted.

### Method 3: On-Device Terminal (`dpkg`)
```bash
sudo dpkg -i /var/mobile/Downloads/com.academy.myreleasetweak_1.0.0_iphoneos-arm64.deb
sbreload
```

## Expected Output

- `dpkg-deb --info` prints valid metadata (`Package`, `Version`, `Architecture: iphoneos-arm64`, `Depends`).
- After installation and respring, the tweak appears in Sileo/Zebra's **Installed** tab and loads cleanly into its target process.

## Troubleshooting

- **Architecture mismatch in Sileo/dpkg**: You installed a rootful (`iphoneos-arm`) `.deb` on a rootless (`iphoneos-arm64`) device, or vice versa. Rebuild with the matching `THEOS_PACKAGE_SCHEME`.
- **Respring required**: If you modified a `SpringBoard` tweak or PreferenceBundle, run `sbreload` (or `killall -9 SpringBoard`) so the new `.dylib` loads into memory.

## Further Reading

- [Packaging & Distribution](../../docs/packaging.md)
- [Rootful vs. Rootless](../../docs/rootful-vs-rootless.md)
- [Troubleshooting Guide](../../docs/troubleshooting.md)
