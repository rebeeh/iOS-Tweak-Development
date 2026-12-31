[Home](../README.md) › [Docs](README.md) › **Advanced Project Organization**

# Advanced Project Organization for Large Tweaks

> [!NOTE]
> *Research and ecosystem verification date: December 2026.*

Small tweaks fit cleanly in a single `Tweak.x`. Once a project grows past a few hundred lines or targets multiple processes (`SpringBoard`, an app, and a Preferences bundle), keeping everything in one file slows rebuilds, duplicates `@interface` declarations, and complicates `%group` initialization.

This guide covers the project patterns used by [Theos](theos-architecture.md) (`theos.dev`) and multi-process open-source tweaks such as `Choicy`, `Crane`, and `SafariPlus`.

---

## The Three Scaling Tiers

See also the [Repository Layout Diagram](../diagrams/project-structure.png).

```mermaid
flowchart TD
    A["Single-File Tweak (Tweak.x)"] -->|"Grows > 300 lines or multiple features"| B["Tier 1: Modular Single-Dylib (Headers/ + Shared/ + Modules/)"]
    B -->|"Targets multiple processes (e.g. SpringBoard + Safari + Prefs)"| C["Tier 2: SUBPROJECTS + aggregate.mk"]
    C -->|"Shared core logic across multiple dylibs"| D["Tier 3: Shared library.mk / framework.mk + layout/ + Localizations"]
```

---

## Tier 1: Modular Single-Dylib (`Headers/`, `Shared/`, `Modules/`)

When your tweak injects into **one process** (or shares one `.dylib`), separate concerns by language and responsibility:

```text
MyAdvancedTweak/
├── Makefile
├── control
├── MyAdvancedTweak.plist
├── Headers/                    # Reverse-engineered / private Apple @interfaces
│   ├── SpringBoard.h
│   └── SBIconController.h
├── Shared/                     # Pure ObjC/C/Swift helpers (no Logos)
│   ├── TweakPreferences.h
│   ├── TweakPreferences.m
│   ├── TweakLogger.h
│   └── TweakLogger.m
├── Modules/                    # Feature-scoped Logos hooks
│   ├── DockModule.h
│   ├── DockModule.x
│   ├── LockScreenModule.h
│   └── LockScreenModule.x
└── Tweak.x                     # Entry point: %ctor + module orchestration
```

### Why Separate `Shared/` (`.m`) from `Modules/` (`.x`)?
- **Faster builds**: Files in `Shared/` are pure [Objective-C](objective-c-runtime.md) (`.m`) or C, so `logos.pl` does not need to preprocess them.
- **Cleaner testing & reuse**: Utilities like preference readers, [`os_log` wrappers](../examples/structured-logger/README.md), and geometry helpers have zero [Logos](logos-fundamentals.md) coupling.
- **No inline `@interface` clutter**: Private class declarations live in `Headers/` and are imported via `-I$(THEOS_PROJECT_DIR)/Headers` in `Makefile`.

### Sharing `%group` and `%init` Across Multiple `.x` Files

Logos processes each `.x` / `.xm` file as an independent translation unit, so a `%group` defined in `DockModule.x` is not directly visible to `%init(...)` in `Tweak.x`.

**Recommended Pattern (Wrapper Functions):**
1. Declare an initialization function in `Modules/DockModule.h`:
   ```objc
   #import <Foundation/Foundation.h>
   void InitDockModule(void);
   ```
2. Define `%group` and the wrapper in `Modules/DockModule.x`:
   ```objc
   #import "DockModule.h"
   #import "../Headers/SBIconController.h"

   %group DockHooks
   %hook SBIconController
   // hooks...
   %end
   %end

   void InitDockModule(void) {
       if (%c(SBIconController) != nil) {
           %init(DockHooks);
       }
   }
   ```
3. Call `InitDockModule()` from `Tweak.x`'s `%ctor`.

**Alternative (`.xmi` Hook Splitting):**
Renaming `Tweak.x` to `Tweak.xmi` and `#include`-ing `.xm` files merges them into one Logos translation unit. While supported by Theos, Theos documentation generally recommends **separate `.x`/`.m` files + `.h` headers** for better incremental compile times and cleaner isolation.

---

## Tier 2: Multi-Process `SUBPROJECTS` (`aggregate.mk`)

When a tweak modifies **multiple distinct processes** (for example, `SpringBoard`, `MobileSafari`, and a [`Preferences`](../tutorials/09-preferences-and-settings/README.md) bundle), compiling everything into separate subprojects keeps each process's `.dylib` minimal and isolated:

```text
MultiProcessTweak/
├── Makefile                    # Root Makefile using SUBPROJECTS + aggregate.mk
├── control                     # Single .deb metadata for the whole suite
├── SharedCore/                 # Optional library.mk or framework.mk
│   ├── Makefile
│   └── ...
├── SpringBoard/                # Subproject 1 -> SpringBoardHooks.dylib
│   ├── Makefile
│   ├── SpringBoardHooks.plist
│   └── Tweak.x
├── TargetApp/                  # Subproject 2 -> TargetAppHooks.dylib
│   ├── Makefile
│   ├── TargetAppHooks.plist
│   └── Tweak.x
└── Preferences/                # Subproject 3 -> MyPrefs.bundle
    ├── Makefile
    ├── MyPrefsListController.m
    └── Resources/
        ├── Info.plist
        ├── Root.plist
        ├── en.lproj/Localizable.strings
        └── es.lproj/Localizable.strings
```

### Root `Makefile`
```makefile
export THEOS_PACKAGE_SCHEME ?= rootless
export ARCHS = arm64 arm64e
export TARGET := iphone:clang:latest:15.0

include $(THEOS)/makefiles/common.mk

SUBPROJECTS += SpringBoard TargetApp Preferences

include $(THEOS_MAKE_PATH)/aggregate.mk
```

> [!IMPORTANT]
> Always `export` shared variables (`THEOS_PACKAGE_SCHEME`, `ARCHS`, `TARGET`) in the root `Makefile` so every subproject inherits the exact same build configuration.

---

## Tier 3: Shared Libraries (`library.mk`), `layout/`, and Localization

### 1. Sharing Code Across Subprojects (`library.mk` / `framework.mk`)
- **`library.mk`**: Compiles a shared `.dylib` (or static `.a` archive) that multiple subprojects can link against without duplicating object code.
- **`framework.mk`**: Compiles a `.framework` bundle when you need bundled headers and resources alongside shared code.

### 2. Custom Filesystem Staging (`layout/`)
Theos stages any files placed in `$(THEOS_PROJECT_DIR)/layout/` directly into the `.deb` package:
- `layout/Library/Application Support/MyTweak/config.plist` → automatically staged under `/var/jb/Library/Application Support/MyTweak/` when `THEOS_PACKAGE_SCHEME = rootless` (see [Rootful vs. Rootless](rootful-vs-rootless.md)).
- `layout/DEBIAN/postinst` and `layout/DEBIAN/prerm` → Debian maintainer scripts (must have executable permissions, e.g., `chmod 0755`).

### 3. Localization (`.lproj/Localizable.strings`)
Inside `Preferences/Resources/` (or a custom resource bundle), add language folders (`en.lproj/`, `zh-CN.lproj/`, `es.lproj/`) containing `Localizable.strings`. PreferenceLoader automatically resolves localized keys referenced in `Root.plist`.

---

## Naming & Organization Checklist

| Element | Best Practice |
| :--- | :--- |
| **Root `control` & `Makefile`** | Keep a single [`control`](packaging.md#1-the-control-file) at the repo root; use `export` for `THEOS_PACKAGE_SCHEME` |
| **Logos files (`.x` / `.xm`)** | Split by feature or target class; use `.x` unless C++ is required |
| **Private headers (`Headers/`)** | Never duplicate `@interface` blocks across `.x` files; centralize in `Headers/` |
| **Pure ObjC/Swift (`Shared/`)** | Keep preferences, logging, and helpers out of `.x` files |
| **`.plist` filters** | One [`.plist`](packaging.md#2-target-filter-plist) per `.dylib`, named identically to `TWEAK_NAME` |
| **Wildcards in `Makefile`** | `$(wildcard Modules/*.x)` scales cleanly, or list files explicitly for strict ordering |

## Further Reading

- [Tutorial 12: Organizing Advanced Tweaks](../tutorials/12-advanced-project-organization/README.md): build a multi-file tweak with aggregate subprojects and preferences.
- [Tutorial 13: Entitlement Gates & StoreKit Analysis](../tutorials/13-entitlement-gates-and-storekit/README.md): apply multi-module hook organization to real entitlement and StoreKit targets.
- [Example 07: Modular Tweak](../examples/modular-tweak/README.md): reference project structure for headers, hooks, and preference bundles.
- [Theos Architecture](theos-architecture.md): how `SUBPROJECTS` and `common.mk` resolve build stages.
- [Packaging & Distribution](packaging.md): bundle preference resources and filter plists inside one `.deb`.

---

← Previous: [Theos Architecture](theos-architecture.md) · [Docs Hub](README.md) · Next: [Logos Fundamentals](logos-fundamentals.md) →
