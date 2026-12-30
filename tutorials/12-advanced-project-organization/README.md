# Tutorial 12: Organizing Files in Advanced Tweaks

## What You Will Learn

- How to scale a tweak from a single `Tweak.x` to a clean, maintainable multi-module architecture.
- How to separate private `Headers/`, pure Objective-C `Shared/` utilities, and Logos `Modules/`.
- How to structure multi-process tweaks using `SUBPROJECTS` and `aggregate.mk`.
- How to stage static assets (`layout/`) and multi-language preference strings (`.lproj`).

## Prerequisites

- Completed [Tutorial 03: Understanding Makefiles](../03-understanding-makefiles/README.md) and [Tutorial 09: Preferences & Settings](../09-preferences-and-settings/README.md).
- Read [Advanced Project Organization](../../docs/advanced-project-organization.md).

## Concept Explanation

In real-world tweaks (like `Choicy`, `Crane`, or `SafariPlus`), putting all hooks, private headers, preference readers, and UI controllers into one `Tweak.x` makes debugging and collaboration painful. Instead, organize code by **responsibility** and **target process**:

1. **`Headers/`**: Private Apple class declarations (compiled via `-I./Headers`).
2. **`Shared/`**: Pure Objective-C (`.m`) helpers—preferences, logging, caching.
3. **`Modules/`**: Feature-scoped Logos (`.x`) files, each exposing an `Init*Module()` function.
4. **`SUBPROJECTS`**: Separate sub-Makefiles for `SpringBoard`, target apps, and `Preferences/`.

## Project Structure

```text
AdvancedTweak/
├── Makefile
├── control
├── AdvancedTweak.plist
├── Headers/
│   └── SpringBoardPrivate.h
├── Shared/
│   ├── AcademyPrefs.h
│   └── AcademyPrefs.m
├── Modules/
│   ├── StatusBarModule.h
│   └── StatusBarModule.x
└── Tweak.x
```

A working single-process modular example is in [examples/modular-tweak](../../examples/modular-tweak/README.md).

## Implementation

### `Makefile`
```makefile
export THEOS_PACKAGE_SCHEME ?= rootless
export ARCHS = arm64 arm64e
export TARGET := iphone:clang:latest:15.0
INSTALL_TARGET_PROCESSES = SpringBoard

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = AdvancedTweak

AdvancedTweak_FILES = \
    Tweak.x \
    $(wildcard Modules/*.x) \
    $(wildcard Shared/*.m)

AdvancedTweak_CFLAGS = -fobjc-arc -I$(THEOS_PROJECT_DIR)/Headers -Wall -Wextra
AdvancedTweak_FRAMEWORKS = UIKit Foundation

include $(THEOS_MAKE_PATH)/tweak.mk
```

### `Modules/StatusBarModule.h` & `Modules/StatusBarModule.x`
```objc
// Modules/StatusBarModule.h
#import <Foundation/Foundation.h>
void InitStatusBarModule(void);
```

```objc
// Modules/StatusBarModule.x
#import "StatusBarModule.h"
#import "SpringBoardPrivate.h"
#import "../Shared/AcademyPrefs.h"
#import <HBLog.h>

%group StatusBarHooks

%hook SpringBoard
- (void)applicationDidFinishLaunching:(id)application {
    %orig;
    if ([AcademyPrefs isEnabled]) {
        HBLogDebug(@"[AdvancedTweak:StatusBar] Active on launch.");
    }
}
%end

%end // StatusBarHooks

void InitStatusBarModule(void) {
    if (%c(SpringBoard) != nil) {
        %init(StatusBarHooks);
    }
}
```

### `Tweak.x`
```objc
#import <Foundation/Foundation.h>
#import <HBLog.h>
#import "Shared/AcademyPrefs.h"
#import "Modules/StatusBarModule.h"

%ctor {
    [AcademyPrefs reload];
    InitStatusBarModule();
    HBLogDebug(@"[AdvancedTweak] All modules initialized.");
}
```

## Code Explanation

- `$(wildcard Modules/*.x) $(wildcard Shared/*.m)`: Automatically picks up new modules and utilities without editing the `Makefile` every time.
- `-I$(THEOS_PROJECT_DIR)/Headers`: Allows any file in `Modules/` or `Shared/` to `#import "SpringBoardPrivate.h"` cleanly without relative `../../` paths.
- `InitStatusBarModule()`: Bridges Logos's per-file `%group` scope so `Tweak.x` controls initialization order from a single `%ctor`.

## Building

```bash
make clean package THEOS_PACKAGE_SCHEME=rootless
```
*(Note: Not compiled in this repository's Linux authoring environment; verify with your local Theos + iOS SDK toolchain.)*

## Installation

Install via `make install THEOS_PACKAGE_SCHEME=rootless` or open the `.deb` in Sileo/Zebra, then respring (`sbreload`).

## Expected Output

```text
[AdvancedTweak:StatusBar] Active on launch.
[AdvancedTweak] All modules initialized.
```

## Troubleshooting

- **`%group` symbol undefined across files**: Remember `%group` is local to one `.x` file. Always expose an `Init*Module(void)` C function in the module's `.h` file.
- **New file not compiled when using `$(wildcard ...)`**: GNU Make evaluates wildcards when reading the `Makefile`; run `make clean package` after adding new files.

## Further Reading

- [Advanced Project Organization](../../docs/advanced-project-organization.md)
- [Example 07: Modular Tweak](../../examples/modular-tweak/README.md)
- [Theos Architecture](../../docs/theos-architecture.md)
- [Tutorial 13: Entitlement Gates & StoreKit Analysis](../13-entitlement-gates-and-storekit/README.md)
