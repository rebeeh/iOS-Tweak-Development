# Tutorial 08: Swift Interoperability & Orion

## What You Will Learn

- How Swift method dispatch differs from Objective-C (`@objc dynamic`, vtables, static dispatch).
- How to demangle Swift symbols (`_$s...`).
- How to configure a Theos `Makefile` and bridging header for Swift tweaks using **Orion**.

## Prerequisites

- Completed [Tutorial 07: Runtime Inspection](../07-runtime-inspection/README.md).
- Read [Swift Runtime](../../docs/swift-runtime.md).

## Concept Explanation

Logos (`.x` / `.xm`) only preprocesses Objective-C and C++. When targeting Swift code—or writing your tweak in Swift—you have two main paths:
1. **Hooking `@objc` / `UIKit` subclasses**: These still use Objective-C message dispatch and can be hooked with either Logos or **Orion**.
2. **Writing pure Swift tweaks with Orion**: Orion is Theos's Swift hooking DSL (`ClassHook<TargetClass>`), letting you write type-safe Swift hooks compiled with `swiftc`.

## Project Structure

```text
SwiftTweak/
├── Makefile
├── control
├── SwiftTweak.plist
├── SwiftTweak-Bridging-Header.h
└── Tweak.swift
```

## Implementation

### `Makefile`
```makefile
THEOS_PACKAGE_SCHEME = rootless
TARGET := iphone:clang:latest:15.0
ARCHS = arm64 arm64e
INSTALL_TARGET_PROCESSES = Preferences

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = SwiftTweak

SwiftTweak_FILES = Tweak.swift
SwiftTweak_SWIFTFLAGS = -swift-version 5

include $(THEOS_MAKE_PATH)/tweak.mk
```

### `SwiftTweak-Bridging-Header.h`
```objc
#import <UIKit/UIKit.h>
```

### `Tweak.swift`
```swift
import Orion
import UIKit

class ViewControllerHook: ClassHook<UIViewController> {
    func viewDidAppear(_ animated: Bool) {
        orig.viewDidAppear(animated)
        NSLog("[SwiftTweak] %@ appeared", String(describing: type(of: target)))
    }
}
```

## Code Explanation

- `<TweakName>-Bridging-Header.h` is automatically detected by Theos and exposes Objective-C headers to `swiftc`.
- `ClassHook<UIViewController>` in Orion declares a hook on `UIViewController`.
- `orig.viewDidAppear(animated)` calls the original implementation, and `target` refers to the hooked `UIViewController` instance.
- In `control`, add `Depends: firmware (>= 12.2) | ${LIBSWIFT}` so older devices without system Swift libraries install the runtime dependency.

## Building

```bash
make clean package THEOS_PACKAGE_SCHEME=rootless
```
*(Requires a Swift-capable Theos toolchain; macOS with Xcode is recommended for Swift tweaks.)*

## Installation

Install the `.deb` via `make install` or Sileo/Zebra and launch the target app (e.g., Settings).

## Expected Output

```text
[SwiftTweak] PSUIPrefsListController appeared
```

## Troubleshooting

- **Swift symbol not visible to Objective-C**: Non-`@objc` Swift methods use vtable or static dispatch. Demangle symbols with `swift demangle '<symbol>'` and use `MSHookFunction` / Frida if you need to hook pure Swift functions.
- **Bridging header not found**: Ensure the filename matches `<TWEAK_NAME>-Bridging-Header.h` or set `<TweakName>_BRIDGING_HEADER` explicitly in `Makefile`.

## Further Reading

- [Swift Runtime](../../docs/swift-runtime.md)
- [Tutorial 09: Preferences & Settings](../09-preferences-and-settings/README.md)
