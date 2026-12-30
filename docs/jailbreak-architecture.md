[Home](../README.md) › [Docs](README.md) › **Jailbreak Architecture**

# Jailbreak Architecture & Hooking Ecosystem

> [!NOTE]
> *Research and ecosystem verification date: December 2026.*

This document explains how modern jailbreaks initialize, inject tweaks, and manage packages, and clearly distinguishes maintained tools from legacy ones.

## Jailbreak Types

- **Semi-untethered** (e.g., **Dopamine**, unc0ver, Taurine): The device boots normally into unjailbroken iOS. The user runs an app (typically installed via `TrollStore` or sideloading) to apply kernel/userspace patches and start the jailbreak environment.
- **Checkm8 / Semi-tethered** (e.g., **`palera1n`** on A8–A11): Uses a bootrom exploit via DFU mode from a computer to boot the device in a jailbroken state. Supports [rootless](rootful-vs-rootless.md) mode (recommended) and rootful mode on compatible versions.

## Bootstrap Architecture: Procursus

A **bootstrap** provides the Unix userland (`dpkg`, `apt`, `bash`/`zsh`, `coreutils`, `ldid`, `ssh`) needed to run tools and install `.deb` packages on iOS.

- **Procursus**: The modern, actively maintained, open-source bootstrap used by Dopamine, `palera1n`, Taurine, and Odyssey. Designed from the ground up with native rootless (`/var/jb`) support.
- **Legacy Bootstraps**: Cydia/Telesphoreo and Elucubratus (Bingner) are legacy rootful bootstraps for older jailbreaks (iOS 14 and earlier).

## Package Managers

- **Sileo**: Modern, fast package manager built for Procursus and rootless repositories.
- **Zebra**: Open-source package manager supporting both rootless and rootful repositories.
- **Cydia**: Legacy package manager; does not support modern rootless jailbreaks.

## Tweak Injection & Hooking Frameworks

See [hooking-architecture.mmd](../diagrams/hooking-architecture.mmd) for how these frameworks hook Objective-C and C/Swift functions.

| Framework | Creator | APIs Provided | Primary Jailbreaks | Status (2026) |
| :--- | :--- | :--- | :--- | :--- |
| **ElleKit** | Evelyn (`@evelyneee`) | Substrate API + libhooker API | Dopamine, `palera1n`, modern rootless | **Active / Current Standard** |
| **libhooker** | CoolStar | libhooker API + Substrate compat | Taurine, Odyssey | Legacy / Predecessor |
| **Substitute** | Comex / Pwn20wnd | Substrate API | unc0ver, older checkra1n | Legacy / Replaced |
| **Cydia Substrate** | Jay Freeman (saurik) | Original Substrate API (`MSHook*`) | Older rootful jailbreaks (up to iOS 14) | Legacy / Mostly Inactive |

> [!TIP]
> On top of **ElleKit**, Swift developers can use [**Orion**](swift-runtime.md#1-orion-theos-swift-dsl) (`ClassHook<T>`) or [**Jinx**](../tutorials/13-entitlement-gates-and-storekit/04-satella-anatomy-and-observer-indirection.md) (`@convention(c)` protocol hooks) to write type-safe Swift tweaks without Objective-C `.x` files.

### What ElleKit Does
1. **System-wide Injection**: Hooks into `launchd` / `dyld` (via `DYLD_INSERT_LIBRARIES` or jailbreak-specific injection daemons) so processes load `ellekit` at startup.
2. **Filter Evaluation**: Reads [`.plist` filter files](packaging.md#2-target-filter-plist) in `/var/jb/Library/MobileSubstrate/DynamicLibraries/` (rootless) to decide which tweaks to `dlopen`.
3. **Function & Method Hooking**: Implements `MSHookMessageEx` (Objective-C), `MSHookFunction` (C/Swift inline hooking with PAC support on `arm64e`), and `LH*` (libhooker) APIs.

## Process Injection Targets

- **SpringBoard Injection**: Targets `com.apple.springboard`. Controls the home screen, lock screen, control center, and app launching. A crash in a SpringBoard-injected tweak sends the device into [**Safe Mode**](debugging.md#3-crash-analysis--safe-mode).
- **Application-Specific Injection**: Targets a single app's bundle ID (e.g., `com.apple.mobilesafari`). Isolates risk and reduces memory overhead—see [Tutorial 05: Targeting Applications](../tutorials/05-targeting-applications/README.md).
- **Daemon Injection**: Targets background services (e.g., `backboardd`, `mediaserverd`). Requires extreme care; bugs can break system input or audio.

## Known Limitations

- Not every hooking API works identically across all iOS versions or `arm64e` PAC configurations.
- `MSFindSymbol` cannot resolve stripped local symbols without symbol tables or `dyld` shared cache resolution; modern tweaks often prefer pattern/offset resolution or Objective-C runtime hooks where possible.
- Always test on the exact target iOS version and jailbreak before claiming compatibility.

## Further Reading

- [Rootful vs. Rootless](rootful-vs-rootless.md)
- [Theos Architecture](theos-architecture.md)
- [Packaging & Distribution](packaging.md)
- [Official Documentation Links](../resources/official-documentation.md)
