# Tutorial 02: Building Your First Tweak

## What You Will Learn

- How a minimal Logos tweak is structured (`Makefile`, `control`, `.plist`, `Tweak.x`).
- How to hook a `SpringBoard` method using `%hook` and `%orig`.
- How to log safely using `HBLogDebug`.
- How to compile, package, and install your `.deb` on a rootless or rootful device.

## Prerequisites

- Completed [Tutorial 01: Getting Started](../01-getting-started/README.md) with Theos and `$THEOS/sdks` installed.

## Concept Explanation

A tweak needs four files to build and load:
1. **`Makefile`**: Tells Theos what to compile and which package scheme (`rootless` or rootful) to use.
2. **`control`**: Debian package metadata (package ID, version, maintainer, dependencies).
3. **`MyTweak.plist`**: Filter telling ElleKit/Substrate which process(es) should load the `.dylib`.
4. **`Tweak.x`**: Logos source file containing your hooks and `%ctor`.

## Project Structure

```text
HelloWorld/
├── Makefile
├── control
├── HelloWorld.plist
└── Tweak.x
```

A complete, ready-to-build copy of this project is in [examples/hello-world](../../examples/hello-world/README.md).

## Implementation

### `Makefile`
```makefile
THEOS_PACKAGE_SCHEME = rootless
TARGET := iphone:clang:latest:15.0
INSTALL_TARGET_PROCESSES = SpringBoard

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = HelloWorld

HelloWorld_FILES = Tweak.x
HelloWorld_CFLAGS = -fobjc-arc

include $(THEOS_MAKE_PATH)/tweak.mk
```

### `HelloWorld.plist`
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

### `Tweak.x`
```objc
#import <UIKit/UIKit.h>
#import <HBLog.h>

%hook SpringBoard

- (void)applicationDidFinishLaunching:(id)application {
    %orig;
    HBLogDebug(@"[HelloWorld] SpringBoard finished launching!");
}

%end

%ctor {
    HBLogDebug(@"[HelloWorld] Tweak loaded into SpringBoard.");
    %init;
}
```

## Code Explanation

- `%hook SpringBoard` targets the main `SpringBoard` class.
- `- (void)applicationDidFinishLaunching:(id)application` intercepts `SpringBoard`'s launch completion callback.
- `%orig;` calls Apple's original implementation **first** so SpringBoard finishes initializing normally.
- `HBLogDebug(...)` emits a debug-level message to `os_log`.
- `%ctor` runs when `HelloWorld.dylib` is loaded and calls `%init;` to activate the hooks.

## Building

From the `HelloWorld/` directory:
```bash
# Rootless (iOS 15+ Dopamine / palera1n)
make clean package THEOS_PACKAGE_SCHEME=rootless

# Rootful (legacy iOS 14 and earlier)
make clean package THEOS_PACKAGE_SCHEME=
```
*(Note: Not compiled in this repository's Linux authoring environment; verify with your local Theos setup.)*

## Installation

- **Via SSH / `iproxy`**:
  ```bash
  export THEOS_DEVICE_IP=localhost
  export THEOS_DEVICE_PORT=2222
  make install THEOS_PACKAGE_SCHEME=rootless
  ```
- **Without SSH (Sileo / Zebra)**: Copy `packages/com.academy.helloworld_1.0.0_iphoneos-arm64.deb` to your device and open it with Sileo or Zebra, then respring (`sbreload`).

## Expected Output

When viewing device logs (Console.app with **Include Debug Messages** enabled, or `idevicesyslog`):
```text
[HelloWorld] Tweak loaded into SpringBoard.
[HelloWorld] SpringBoard finished launching!
```

## Troubleshooting

- **Nothing appears in logs**: Ensure you did not pass `FINALPACKAGE=1` (which disables `HBLogDebug`), and that **Include Debug Messages** is enabled in Console.app.
- **Tweak doesn't load**: Double-check `HelloWorld.plist` matches `TWEAK_NAME` (`HelloWorld`) and contains `com.apple.springboard`.

## Further Reading

- [Logos Fundamentals](../../docs/logos-fundamentals.md)
- [Tutorial 03: Understanding Makefiles](../03-understanding-makefiles/README.md)
