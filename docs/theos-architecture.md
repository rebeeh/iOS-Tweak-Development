[Home](../README.md) › [Docs](README.md) › **Theos Architecture**

# Theos Architecture & Build System

[**Theos**](https://theos.dev/) is a cross-platform build system based on GNU Make, designed for creating iOS tweaks, applications, preference bundles, and command-line tools.

## Build Pipeline

Diagram source: [theos-build-flow.mmd](../diagrams/theos-build-flow.mmd).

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

- `$THEOS/bin/`: Helper scripts (`nic.pl` project generator, [`logos.pl`](logos-fundamentals.md) preprocessor).
- `$THEOS/makefiles/`: Core Make rules (`common.mk`, `tweak.mk`, `bundle.mk`, `tool.mk`, `aggregate.mk`).
- `$THEOS/sdks/`: iOS SDKs (`iPhoneOS16.5.sdk`, etc.).
- `$THEOS/include/`: Community headers (`substrate.h`, [`rootless.h`](rootful-vs-rootless.md#writing-path-safe-code-with-rootlessh), `HBLog.h`, [Orion](swift-runtime.md#1-orion-theos-swift-dsl) headers).
- `$THEOS/lib/`: Stub libraries (`libsubstrate.tbd`, `libhooker`, `Orion.framework`).
- `$THEOS/templates/`: Project templates used by `$THEOS/bin/nic.pl`.

## Essential Makefile Variables

| Variable | Purpose | Example |
| :--- | :--- | :--- |
| `THEOS_PACKAGE_SCHEME` | Enables [rootless](rootful-vs-rootless.md) `/var/jb` packaging | `THEOS_PACKAGE_SCHEME = rootless` |
| `TARGET` | Platform, compiler, SDK version, min iOS | `TARGET := iphone:clang:latest:15.0` |
| `ARCHS` | CPU architectures to build | `ARCHS = arm64 arm64e` |
| `INSTALL_TARGET_PROCESSES` | Processes restarted after `make install` | `INSTALL_TARGET_PROCESSES = SpringBoard` |
| `TWEAK_NAME` | Name of the output `.dylib` | `TWEAK_NAME = MyTweak` |
| `<Name>_FILES` | Source files (`.x`, `.xm`, `.m`, `.mm`, `.swift`) | `MyTweak_FILES = Tweak.x Utils.m` |
| `<Name>_CFLAGS` | Objective-C/C compiler flags | `MyTweak_CFLAGS = -fobjc-arc` |
| `<Name>_FRAMEWORKS` | Public Apple frameworks to link | `MyTweak_FRAMEWORKS = UIKit Foundation` |
| `<Name>_PRIVATE_FRAMEWORKS` | Private Apple frameworks to link | `MyTweak_PRIVATE_FRAMEWORKS = Preferences` |
| `SUBPROJECTS` | Nested projects (e.g., [preference bundles](../tutorials/09-preferences-and-settings/README.md)) | `SUBPROJECTS += prefs` |

## Common Build Commands

```bash
make                         # Compile only
make package                 # Compile and package into packages/*.deb
make package FINALPACKAGE=1  # Release build (strips debug symbols, sets DEBUG=0)
make do                      # Compile, package, install via SSH, and restart target process
make clean                   # Remove .theos/ build artifacts
```

> [!TIP]
> Omit `FINALPACKAGE=1` during development so `HBLogDebug` remains active; enable `FINALPACKAGE=1` when verifying release packaging (see [Tutorial 11: Packaging & Installation](../tutorials/11-packaging-and-installation/README.md)).

## Further Reading

- [Tutorial 03: Understanding Makefiles](../tutorials/03-understanding-makefiles/README.md)
- [Advanced Project Organization](advanced-project-organization.md)
- [Logos Fundamentals](logos-fundamentals.md)
- [Packaging & Distribution](packaging.md)
