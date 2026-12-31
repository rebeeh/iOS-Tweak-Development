[Home](../README.md) › [Docs](README.md) › **Rootful vs. Rootless**

# Rootful vs. Rootless Jailbreaks

> [!NOTE]
> *Research and ecosystem verification date: December 2026.*

Starting with iOS 15, Apple sealed the root system volume with SSV (Signed System Volume). Modifying `/` breaks the cryptographic seal and prevents the device from booting, so Dopamine and `palera1n` use a rootless architecture under `/var/jb`.

## Side-by-Side Comparison

| Aspect | Rootless (Modern Standard) | Rootful (Legacy / Special Cases) |
| :--- | :--- | :--- |
| **iOS Versions** | iOS 15–26 | iOS 14 and earlier (or `palera1n` rootful on A8–A11) |
| **Jailbreak Root Prefix** | `/var/jb` | `/` |
| **Tweak `.dylib` & `.plist` Path** | `/var/jb/Library/MobileSubstrate/DynamicLibraries/` | `/Library/MobileSubstrate/DynamicLibraries/` |
| **Preference Bundles Path** | `/var/jb/Library/PreferenceLoader/Preferences/` | `/Library/PreferenceLoader/Preferences/` |
| **CLI Binaries Path** | `/var/jb/usr/bin/`, `/var/jb/usr/sbin/` | `/usr/bin/`, `/usr/sbin/` |
| **Theos Makefile Variable** | `THEOS_PACKAGE_SCHEME = rootless` | Omitted (or empty) |
| **Package Architecture (`control`)** | `iphoneos-arm64` | `iphoneos-arm` |
| **Supported `ARCHS`** | `arm64 arm64e` | `armv7 armv7s arm64 arm64e` |
| **Library Linking** | Uses `@rpath` | Absolute paths |

## How Theos Handles Rootless (`THEOS_PACKAGE_SCHEME = rootless`)

When you set `THEOS_PACKAGE_SCHEME = rootless` in your `Makefile` (or pass it on the command line: `make package THEOS_PACKAGE_SCHEME=rootless`), [Theos](theos-architecture.md) automatically:

1. Sets `THEOS_PACKAGE_INSTALL_PREFIX = /var/jb`, staging all packaged files under `/var/jb` inside the `.deb`.
2. Sets the Debian architecture to `iphoneos-arm64` (standard for rootless [Procursus](jailbreak-architecture.md#bootstrap-architecture-procursus) packages).
3. Searches `$THEOS/lib/iphone/rootless` for libraries and frameworks.
4. Rewrites library install names to `@rpath` to comply with modern [`dyld`](ios-architecture.md) and rootless requirements.
5. Exposes `<rootless.h>` macros (`ROOT_PATH`, `ROOT_PATH_NS`) for compile-time path translation.

## Supporting Both Environments in One `Makefile`

```makefile
ifeq ($(THEOS_PACKAGE_SCHEME),rootless)
    ARCHS = arm64 arm64e
    TARGET = iphone:clang:latest:15.0
else
    ARCHS = arm64 arm64e
    TARGET = iphone:clang:latest:14.0
endif

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = MyTweak
MyTweak_FILES = Tweak.x
MyTweak_CFLAGS = -fobjc-arc

include $(THEOS_MAKE_PATH)/tweak.mk
```

Build commands:
- **Rootless**: `make clean package THEOS_PACKAGE_SCHEME=rootless`
- **Rootful**: `make clean package`

## Writing Path-Safe Code with `<rootless.h>`

> [!TIP]
> Hardcoding `/Library/...` or `/usr/bin/...` fails on rootless devices. Always wrap filesystem paths in `<rootless.h>` macros so a single codebase compiles cleanly for both rootless and rootful targets.

```objc
#import <rootless.h>

// C string path
const char *configPath = ROOT_PATH("/Library/Application Support/MyTweak/config.plist");

// Objective-C NSString path
NSString *bundlePath = ROOT_PATH_NS(@"/Library/Application Support/MyTweak/Assets.bundle");
```

- Under `THEOS_PACKAGE_SCHEME = rootless`, `ROOT_PATH("/Library/...")` expands to `"/var/jb/Library/..."`.
- Under rootful builds, it remains `"/Library/..."`.

> [!NOTE]
> User preference files written by `NSUserDefaults` / `CFPreferences` via PreferenceLoader are typically stored under `/var/mobile/Library/Preferences/` on both rootless and rootful devices. However, **inside sandboxed third-party apps**, direct filesystem reads of `/var/mobile/Library/Preferences/` may be blocked by the sandbox—use `NSUserDefaults` with `suiteName` or IPC mechanisms when targeting sandboxed apps.

## Further Reading

- [Tutorial 03: Understanding Makefiles](../tutorials/03-understanding-makefiles/README.md): configure `THEOS_PACKAGE_SCHEME = rootless` in your project `Makefile`.
- [Jailbreak Architecture](jailbreak-architecture.md): how Procursus and ElleKit load rootless tweaks from `/var/jb`.
- [Theos Architecture](theos-architecture.md): SDK search paths, headers, and build rules.
- [Packaging & Distribution](packaging.md): verify staged `/var/jb` paths inside built `.deb` archives.

---

← Previous: [Jailbreak Architecture](jailbreak-architecture.md) · [Docs Hub](README.md) · Next: [Development Environment](development-environment.md) →
