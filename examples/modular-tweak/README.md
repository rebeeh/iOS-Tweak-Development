# Example 07: Modular Tweak Architecture

Demonstrates how to organize a larger tweak across multiple `.x` and `.m` files, clean headers, shared utilities, and modular `%group` initialization.

> [!NOTE]
> Untested locally in this Linux authoring environment; verify compilation with Theos and an iOS SDK.

## Project Layout

```text
modular-tweak/
├── Makefile
├── control
├── ModularTweak.plist
├── README.md
└── src/
    ├── Tweak.x
    ├── Modules/
    │   ├── BannerModule.h
    │   └── BannerModule.x
    └── Utils/
        ├── DeviceInfo.h
        └── DeviceInfo.m
```

## Build & Install

```bash
make clean package THEOS_PACKAGE_SCHEME=rootless
```
