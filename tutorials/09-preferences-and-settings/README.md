# Tutorial 09: Preferences & Settings Bundles

## What You Will Learn

- How PreferenceLoader integrates custom tweak settings into the iOS Settings app.
- How to structure a `SUBPROJECTS` preference bundle (`PSListController` + `Root.plist`).
- How to read preferences and react to live preference changes via Darwin notifications.

## Prerequisites

- Completed [Tutorial 03: Understanding Makefiles](../03-understanding-makefiles/README.md).
- `preferenceloader` installed on the target device (via Procursus/Sileo/Zebra).

## Concept Explanation

A preference bundle is a separate `.bundle` compiled via `bundle.mk` and installed into `/var/jb/Library/PreferenceLoader/Preferences/` (rootless) or `/Library/PreferenceLoader/Preferences/` (rootful). When the user opens **Settings**, PreferenceLoader renders your `Root.plist` using `PSListController`, saves values via `NSUserDefaults` / `CFPreferences`, and posts a Darwin notification so your tweak can reload settings without a respring.

## Project Structure

```text
PrefsTweak/
├── Makefile
├── control
├── PrefsTweak.plist
├── Tweak.x
└── prefs/
    ├── Makefile
    ├── AcademyPrefsListController.h
    ├── AcademyPrefsListController.m
    └── Resources/
        ├── Info.plist
        └── Root.plist
```

A complete working project is in [examples/preferences-example](../../examples/preferences-example/README.md).

## Implementation

### Root `Makefile` (Excerpt)
```makefile
export THEOS_PACKAGE_SCHEME = rootless
export TARGET = iphone:clang:latest:15.0

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = PrefsTweak
PrefsTweak_FILES = Tweak.x
PrefsTweak_CFLAGS = -fobjc-arc

include $(THEOS_MAKE_PATH)/tweak.mk
SUBPROJECTS += prefs
include $(THEOS_MAKE_PATH)/aggregate.mk
```

### `prefs/Makefile`
```makefile
include $(THEOS)/makefiles/common.mk

BUNDLE_NAME = AcademyPrefs
AcademyPrefs_FILES = AcademyPrefsListController.m
AcademyPrefs_FRAMEWORKS = UIKit
AcademyPrefs_PRIVATE_FRAMEWORKS = Preferences
AcademyPrefs_INSTALL_PATH = /Library/PreferenceLoader/Preferences
AcademyPrefs_CFLAGS = -fobjc-arc

include $(THEOS_MAKE_PATH)/bundle.mk
```

### Reading Preferences in `Tweak.x`
```objc
#import <Foundation/Foundation.h>
#import <HBLog.h>

static BOOL gEnabled = YES;

static void LoadPreferences(void) {
    NSUserDefaults *prefs = [[NSUserDefaults alloc] initWithSuiteName:@"com.academy.prefstweak"];
    id val = [prefs objectForKey:@"isEnabled"];
    gEnabled = val ? [val boolValue] : YES;
    HBLogDebug(@"[PrefsTweak] Reloaded preferences: isEnabled=%d", gEnabled);
}

static void PreferencesChangedCallback(CFNotificationCenterRef center, void *observer,
                                       CFStringRef name, const void *object, CFDictionaryRef userInfo) {
    LoadPreferences();
}

%ctor {
    LoadPreferences();
    CFNotificationCenterAddObserver(
        CFNotificationCenterGetDarwinNotifyCenter(),
        NULL,
        PreferencesChangedCallback,
        CFSTR("com.academy.prefstweak/ReloadPrefs"),
        NULL,
        CFNotificationSuspensionBehaviorDeliverImmediately
    );
    %init;
}
```

## Code Explanation

- `export THEOS_PACKAGE_SCHEME = rootless` passes the rootless scheme down to `SUBPROJECTS`.
- `AcademyPrefs_INSTALL_PATH = /Library/PreferenceLoader/Preferences`: Theos automatically prefixes `/var/jb` when `THEOS_PACKAGE_SCHEME = rootless` is active.
- `NSUserDefaults` with `initWithSuiteName:@"com.academy.prefstweak"` reads the preferences domain matching `Root.plist`'s `<key>defaults</key>`.
- `CFNotificationCenterGetDarwinNotifyCenter()` listens for the `PostNotification` string defined in `Root.plist` so changes apply immediately.

## Building

```bash
make clean package THEOS_PACKAGE_SCHEME=rootless
```

## Installation

Ensure `control` includes `Depends: mobilesubstrate (>= 0.9.5000), preferenceloader`. Install via `make install` or Sileo/Zebra and respring.

## Expected Output

1. Open **Settings** → scroll down to **AcademyPrefs**.
2. Toggle **Enable Tweak**; Console.app immediately logs `[PrefsTweak] Reloaded preferences: isEnabled=0` (or `1`).

## Troubleshooting

- **Settings entry missing**: Confirm `preferenceloader` is installed on the device and `AcademyPrefs.bundle` was staged into `/var/jb/Library/PreferenceLoader/Preferences/` (rootless).
- **"There was an error loading the preference bundle"**: Usually an architecture mismatch (`arm64e` vs `arm64`) or missing `Info.plist` `NSPrincipalClass` matching `AcademyPrefsListController`.

## Further Reading

- [examples/preferences-example](../../examples/preferences-example/README.md)
- [Tutorial 10: Debugging](../10-debugging/README.md)
