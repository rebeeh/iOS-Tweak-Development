# Tutorial 03: Understanding Theos Makefiles

## What You Will Learn

- How Theos `Makefile` includes (`common.mk`, `tweak.mk`, `bundle.mk`, `aggregate.mk`) work.
- How to write a single `Makefile` that supports both **rootless** and **rootful** builds.
- How to link public and private Apple frameworks, set compiler flags, and configure `SUBPROJECTS`.

## Prerequisites

- Completed [Tutorial 02: Building Your First Tweak](../02-first-tweak/README.md).

## Concept Explanation

Theos Makefiles are declarative: you define variables *before* including Theos's `.mk` files, and Theos generates all compiler, linker, signing, and packaging rules. Variable placement matters—settings like `THEOS_PACKAGE_SCHEME`, `TARGET`, and `ARCHS` must be set **before** `include $(THEOS)/makefiles/common.mk`.

## Project Structure

```text
DualTargetTweak/
├── Makefile
├── control
├── DualTargetTweak.plist
└── src/
    ├── Tweak.x
    └── Helper.m
```

## Implementation

```makefile
# Conditional rootless vs. rootful configuration
ifeq ($(THEOS_PACKAGE_SCHEME),rootless)
    ARCHS = arm64 arm64e
    TARGET := iphone:clang:latest:15.0
else
    ARCHS = arm64 arm64e
    TARGET := iphone:clang:latest:14.0
endif

INSTALL_TARGET_PROCESSES = SpringBoard

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = DualTargetTweak

DualTargetTweak_FILES = src/Tweak.x src/Helper.m
DualTargetTweak_CFLAGS = -fobjc-arc -I./src -Wall -Wextra
DualTargetTweak_FRAMEWORKS = UIKit Foundation
DualTargetTweak_PRIVATE_FRAMEWORKS = SpringBoardServices

include $(THEOS_MAKE_PATH)/tweak.mk
```

## Code Explanation

- `ifeq ($(THEOS_PACKAGE_SCHEME),rootless)`: Selects appropriate `TARGET` iOS deployment version depending on whether you pass `THEOS_PACKAGE_SCHEME=rootless`.
- `DualTargetTweak_FILES`: Lists all source files. You can mix `.x`, `.xm`, `.m`, `.mm`, `.c`, and `.swift`.
- `DualTargetTweak_CFLAGS`: Enables Automatic Reference Counting (`-fobjc-arc`), adds `./src` to header search paths (`-I./src`), and enables compiler warnings (`-Wall -Wextra`).
- `_FRAMEWORKS` / `_PRIVATE_FRAMEWORKS`: Links Apple frameworks from `$THEOS/sdks`.
- `INSTALL_TARGET_PROCESSES`: Tells `make install` to restart `SpringBoard` automatically after installing the `.deb`.

## Building

```bash
# Build rootless .deb
make clean package THEOS_PACKAGE_SCHEME=rootless

# Build rootful .deb
make clean package
```

## Installation

```bash
make install THEOS_PACKAGE_SCHEME=rootless
```
Or install the generated `.deb` from `packages/` via Sileo/Zebra.

## Expected Output

- Rootless build outputs `packages/*_iphoneos-arm64.deb` with binaries staged under `/var/jb/Library/MobileSubstrate/DynamicLibraries/`.
- Rootful build outputs `packages/*_iphoneos-arm.deb` with binaries staged under `/Library/MobileSubstrate/DynamicLibraries/`.

## Troubleshooting

- **Settings ignored**: Make sure `THEOS_PACKAGE_SCHEME`, `TARGET`, and `ARCHS` appear **above** `include $(THEOS)/makefiles/common.mk`.
- **Missing header in `src/`**: Add `-I./src` (or `-I./include`) to `<TweakName>_CFLAGS`.

## Further Reading

- [Theos Architecture](../../docs/theos-architecture.md)
- [Rootful vs. Rootless](../../docs/rootful-vs-rootless.md)
- [Tutorial 04: Logos Basics](../04-logos-basics/README.md)
