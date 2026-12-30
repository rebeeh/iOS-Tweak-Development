# Tutorial 05: Targeting Applications & Process Filtering

## What You Will Learn

- How to find an app's `CFBundleIdentifier`.
- How `.plist` filters (`Bundles`, `Executables`, `Classes`) control tweak injection.
- How to verify the active process in `%ctor` for multi-app tweaks.

## Prerequisites

- Completed [Tutorial 04: Logos Basics](../04-logos-basics/README.md).
- Read [Packaging & Distribution](../../docs/packaging.md).

## Concept Explanation

Injecting a tweak into every process on iOS (`com.apple.UIKit`) wastes memory and risks destabilizing system daemons. Best practice is **strict scoping**: configure your `.plist` filter to load only into the exact bundle ID(s) or executable(s) you need, and perform secondary checks inside `%ctor` when supporting multiple apps.

## Project Structure

```text
AppTargeting/
├── Makefile
├── control
├── AppTargeting.plist
└── Tweak.x
```

A full example project is available in [examples/application-targeting](../../examples/application-targeting/README.md).

## Implementation

### `AppTargeting.plist`
```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
	<key>Filter</key>
	<dict>
		<key>Bundles</key>
		<array>
			<string>com.apple.Preferences</string>
			<string>com.apple.mobilesafari</string>
		</array>
	</dict>
</dict>
</plist>
```

### `Tweak.x`
```objc
#import <Foundation/Foundation.h>
#import <HBLog.h>

%group SettingsHooks
%hook PSUIPrefsListController
- (void)viewDidLoad {
    %orig;
    HBLogDebug(@"[AppTargeting] Settings root controller loaded.");
}
%end
%end

%group SafariHooks
%hook BrowserController
- (void)viewDidLoad {
    %orig;
    HBLogDebug(@"[AppTargeting] Safari controller loaded.");
}
%end
%end

%ctor {
    NSString *bundleID = [[NSBundle mainBundle] bundleIdentifier];
    NSString *processName = [[NSProcessInfo processInfo] processName];
    HBLogDebug(@"[AppTargeting] Loaded in %@ (%@)", processName, bundleID);

    if ([bundleID isEqualToString:@"com.apple.Preferences"]) {
        %init(SettingsHooks);
    } else if ([bundleID isEqualToString:@"com.apple.mobilesafari"]) {
        %init(SafariHooks);
    }
}
```

## Code Explanation

- `AppTargeting.plist` restricts `dlopen` to `com.apple.Preferences` (Settings) and `com.apple.mobilesafari` (Safari).
- `[[NSBundle mainBundle] bundleIdentifier]` identifies which app loaded the tweak.
- `[[NSProcessInfo processInfo] processName]` provides the executable name (useful for CLI tools or daemons that lack an `Info.plist` bundle ID).
- Separate `%group` blocks ensure Settings-only classes are never hooked inside Safari.

## Building

```bash
make clean package THEOS_PACKAGE_SCHEME=rootless
```

## Installation

Install via `make install THEOS_PACKAGE_SCHEME=rootless` or Sileo/Zebra, then open **Settings** and **Safari** (no respring is strictly required for app-only tweaks—just relaunch the target app).

## Expected Output

Opening Settings logs:
```text
[AppTargeting] Loaded in Preferences (com.apple.Preferences)
[AppTargeting] Settings root controller loaded.
```

## Troubleshooting

- **How to find an app's Bundle ID**: Inspect `/Applications/<App>.app/Info.plist` or `/var/containers/Bundle/Application/<UUID>/<App>.app/Info.plist` (`CFBundleIdentifier`), or run `frida-ps -Ua`.
- **Daemon has `nil` bundle ID**: Daemons often lack a bundle ID; filter by `<key>Executables</key>` in the `.plist` and check `processName` in `%ctor`.

## Further Reading

- [Packaging & Distribution](../../docs/packaging.md)
- [Tutorial 06: Method Hooking](../06-method-hooking/README.md)
