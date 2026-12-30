# Theos Architecture & Build System

**Theos** is a cross-platform build system based on GNU Make, designed for creating iOS tweaks, applications, preference bundles, and command-line tools.

## Build Pipeline

```mermaid
flowchart LR
    A["Source Files (Tweak.x / .xm / .m / .swift)"] --> B["Logos Preprocessor (logos.pl)"]
    B --> C["Generated .m / .mm Source"]
    C --> D["Clang / Swiftc Cross-Compilation"]
    E["iOS SDK ($THEOS/sdks)"] --> D
    F["Makefile & THEOS_PACKAGE_SCHEME"] --> D
    D --> G["Mach-O Dynamic Library (.dylib)"]
    G --> H["ldid Ad-hoc Code Signing & Entitlements"]
    H --> I["Staging Directory (.theos/_ or /var/jb prefix)"]
    J["control & Filter .plist"] --> I
    I --> K["dpkg-deb Packaging"]
    K --> L["Output .deb Package"]
```

## Directory Layout of `$THEOS`

- `$THEOS/bin/`: Helper scripts (`nic.pl` project generator, `logos.pl` preprocessor).
- `$THEOS/makefiles/`: Core Make rules (`common.mk`, `tweak.mk`, `bundle.mk`, `tool.mk`, `aggregate.mk`).
- `$THEOS/sdks/`: iOS SDKs (`iPhoneOS16.5.sdk`, etc.).
- `$THEOS/include/`: Community headers (`substrate.h`, `rootless.h`, `HBLog.h`, Orion headers).
- `$THEOS/lib/`: Stub libraries (`libsubstrate.tbd`, `libhooker`, `Orion.framework`).
- `$THEOS/templates/`: Project templates used by `$THEOS/bin/nic.pl`.

## Essential Makefile Variables

| Variable | Purpose | Example |
| :--- | :--- | :--- |
| `THEOS_PACKAGE_SCHEME` | Enables rootless `/var/jb` packaging | `THEOS_PACKAGE_SCHEME = rootless` |
| `TARGET` | Platform, compiler, SDK version, min iOS | `TARGET := iphone:clang:latest:15.0` |
| `ARCHS` | CPU architectures to build | `ARCHS = arm64 arm64e` |
| `INSTALL_TARGET_PROCESSES` | Processes restarted after `make install` | `INSTALL_TARGET_PROCESSES = SpringBoard` |
| `TWEAK_NAME` | Name of the output `.dylib` | `TWEAK_NAME = MyTweak` |
| `<Name>_FILES` | Source files (`.x`, `.xm`, `.m`, `.mm`, `.swift`) | `MyTweak_FILES = Tweak.x Utils.m` |
| `<Name>_CFLAGS` | Objective-C/C compiler flags | `MyTweak_CFLAGS = -fobjc-arc` |
| `<Name>_FRAMEWORKS` | Public Apple frameworks to link | `MyTweak_FRAMEWORKS = UIKit Foundation` |
| `<Name>_PRIVATE_FRAMEWORKS` | Private Apple frameworks to link | `MyTweak_PRIVATE_FRAMEWORKS = Preferences` |
| `SUBPROJECTS` | Nested projects (e.g., preference bundles) | `SUBPROJECTS += prefs` |

## Common Build Commands

```bash
make                  # Compile only
make package          # Compile and package into packages/*.deb
make package FINALPACKAGE=1  # Release build (strips debug symbols, sets DEBUG=0)
make do               # Compile, package, install via SSH, and restart target process
make clean            # Remove .theos/ build artifacts
```
