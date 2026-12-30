# iOS Tweak Development Academy

A comprehensive, practical, beginner-to-advanced open-source learning resource for **iOS jailbreak tweak development** and **runtime analysis** using **Theos**, **Logos**, **Objective-C**, **Swift (Orion & Jinx)**, **Frida**, and **LLDB**.

**Philosophy:** `Learn → Understand → Build → Test → Debug → Improve`

> [!NOTE]
> *Ecosystem & tooling research verified as of December 2026.* Example tweak projects in this repository were authored as educational references and were **not** compiled or executed on a physical device in the authoring environment; always verify builds with your local [Theos + iOS SDK toolchain](docs/development-environment.md).

---

## Why This Repository Exists

Most iOS tweak tutorials online are fragmented, outdated (assuming legacy rootful `/Library` paths or Cydia Substrate on iOS 12–14), or skip the underlying runtime mechanics. This repository provides a structured, modern curriculum covering **rootless (`/var/jb`)** and **rootful** architectures, **ElleKit**, **Procursus**, **Sileo/Zebra**, and authorized runtime inspection across **iOS 15–26**.

## How Tweaks Work (Overview)

See the source diagram in [tweak-loading-flow.mmd](diagrams/tweak-loading-flow.mmd).

```mermaid
flowchart TD
    A["Process Launch (SpringBoard or App)"] --> B["dyld Loads Binary & System Frameworks"]
    B --> C["Tweak Injector Loaded (ElleKit / libhooker / Substitute / Substrate)"]
    C --> D["Scan Tweak Directory"]
    D --> E{"Rootless or Rootful?"}
    E -->|Rootless| F["/var/jb/Library/MobileSubstrate/DynamicLibraries"]
    E -->|Rootful| G["/Library/MobileSubstrate/DynamicLibraries"]
    F --> H["Read .plist Filter Files"]
    G --> H
    H --> I{"Bundle ID / Executable / Class Match?"}
    I -->|No| J["Skip Tweak for This Process"]
    I -->|Yes| K["dlopen(Tweak.dylib)"]
    K --> L["Execute %ctor / __attribute__((constructor))"]
    L --> M["%init() Registers Hooks with Hooking Engine"]
    M --> N["Target Methods / Functions Redirected"]
```

---

## Quick Start

1. **Install Theos & iOS SDKs** (see [Tutorial 01](tutorials/01-getting-started/README.md) or [Development Environment](docs/development-environment.md)):
   ```bash
   export THEOS=~/theos
   bash -c "$(curl -fsSL https://raw.githubusercontent.com/theos/theos/master/bin/install-theos)"
   git clone https://github.com/theos/sdks.git $THEOS/sdks
   ```
2. **Build the Hello World Example (Rootless)**:
   ```bash
   cd examples/hello-world
   make clean package THEOS_PACKAGE_SCHEME=rootless
   ```
3. **Install on Device**:
   - Via SSH/`iproxy`: `make install THEOS_PACKAGE_SCHEME=rootless`
   - Without SSH: Transfer the `.deb` from `packages/` to your iPhone and open it in **Sileo** or **Zebra**.

---

## Learning Roadmap & Tutorials

Browse the full [Tutorials Index](tutorials/README.md).

### Beginner Level
| # | Tutorial | Key Topics |
| :-: | :--- | :--- |
| 01 | [Getting Started](tutorials/01-getting-started/README.md) | Installing Theos on macOS/Linux/WSL2, `$THEOS/sdks`, `nic.pl` |
| 02 | [Your First Tweak](tutorials/02-first-tweak/README.md) | `Tweak.x`, `%hook`, `%orig`, `%ctor`, `HBLogDebug` |
| 03 | [Understanding Makefiles](tutorials/03-understanding-makefiles/README.md) | Dual rootless/rootful builds, frameworks, `CFLAGS` |
| 04 | [Logos Basics](tutorials/04-logos-basics/README.md) | `%group`, `%init`, `%new`, `%property`, categories |

### Intermediate Level
| # | Tutorial | Key Topics |
| :-: | :--- | :--- |
| 05 | [Targeting Applications](tutorials/05-targeting-applications/README.md) | `.plist` filters, `CFBundleIdentifier`, multi-app `%group` |
| 06 | [Method Hooking](tutorials/06-method-hooking/README.md) | Class/instance methods, `%hookf`, `fishhook`, hook conflicts |
| 07 | [Runtime Inspection](tutorials/07-runtime-inspection/README.md) | `<objc/runtime.h>`, `class_copyMethodList`, type encodings |
| 08 | [Swift Interoperability](tutorials/08-swift-interoperability/README.md) | Swift dispatch, symbol mangling, **Orion**, bridging headers |

### Advanced & Production Workflow
| # | Tutorial | Key Topics |
| :-: | :--- | :--- |
| 09 | [Preferences & Settings](tutorials/09-preferences-and-settings/README.md) | `PSListController`, `Root.plist`, Darwin notifications |
| 10 | [Debugging](tutorials/10-debugging/README.md) | `os_log`, `iproxy` + `debugserver` + **LLDB**, **Frida**, `.ips` logs |
| 11 | [Packaging & Installation](tutorials/11-packaging-and-installation/README.md) | `FINALPACKAGE=1`, `dpkg-deb` verification, Sileo/Zebra/`dpkg` |
| 12 | [Advanced Project Organization](tutorials/12-advanced-project-organization/README.md) | `Headers/`, `Shared/`, `Modules/`, `SUBPROJECTS`, `layout/`, `.lproj` |
| 13 | [Entitlement Gates & StoreKit Analysis](tutorials/13-entitlement-gates-and-storekit/README.md) | Gate triage, StoreKit 1/2, `Satella` anatomy, TLS pinning, `AppAttest` limits |

---

## Practical Example Projects

See the [Examples Index](examples/README.md) and reusable starter [Templates](templates/README.md).

| Project | Description |
| :--- | :--- |
| [hello-world](examples/hello-world/README.md) | Minimal `SpringBoard` hook with dual rootless/rootful Makefile |
| [application-targeting](examples/application-targeting/README.md) | Multi-app bundle filtering (`Settings` & `Safari`) with `%group` |
| [class-inspector](examples/class-inspector/README.md) | Enumerates classes, methods, properties, and ivars safely |
| [method-inspector](examples/method-inspector/README.md) | Inspects method encodings, return types, and argument types |
| [structured-logger](examples/structured-logger/README.md) | Release-safe `os_log` subsystem wrapper |
| [preferences-example](examples/preferences-example/README.md) | Complete `SUBPROJECTS` PreferenceLoader bundle + live reload |
| [modular-tweak](examples/modular-tweak/README.md) | Multi-file architecture with `Modules/` and `Utils/` |

---

## Core Documentation & Architecture Guides

Browse the [Documentation Hub](docs/README.md) or jump straight to a guide:

- [Introduction](docs/introduction.md) — Ecosystem overview and philosophy
- [iOS Architecture](docs/ios-architecture.md) — XNU, `dyld`, Mach-O, code signing, TXM, entitlements, sandbox
- [Jailbreak Architecture](docs/jailbreak-architecture.md) — Dopamine, palera1n, Procursus, ElleKit vs. legacy engines
- [Rootful vs. Rootless](docs/rootful-vs-rootless.md) — `/var/jb`, `THEOS_PACKAGE_SCHEME`, `<rootless.h>`
- [Development Environment](docs/development-environment.md) — Toolchain setup & compatibility matrix
- [Theos Architecture](docs/theos-architecture.md) — Build pipeline & Makefile variables
- [Advanced Project Organization](docs/advanced-project-organization.md) — Scaling large tweaks (`Headers/`, `Shared/`, `SUBPROJECTS`, `layout/`)
- [Logos Fundamentals](docs/logos-fundamentals.md) — Complete directive reference
- [Objective-C Runtime](docs/objective-c-runtime.md) — `libobjc` APIs and type encodings
- [Swift Runtime](docs/swift-runtime.md) — Dispatch, mangling, Orion, and Jinx
- [Runtime Instrumentation](docs/runtime-instrumentation.md) — Frida, `fishhook`, Mach-O inspection, security mechanisms
- [Debugging](docs/debugging.md) — `os_log`, LLDB, Safe Mode, crash analysis
- [Packaging](docs/packaging.md) — `control`, filter `.plist`, installation methods
- [Troubleshooting](docs/troubleshooting.md) — Common build, runtime, and PAC errors
- [Glossary](docs/glossary.md) — Key terminology

---

## Rootless vs. Rootful Compatibility Overview

| Setting | Rootless (iOS 15–26 Standard) | Rootful (Legacy / Special Cases) |
| :--- | :--- | :--- |
| **Jailbreak Prefix** | `/var/jb` | `/` |
| **Tweak Directory** | `/var/jb/Library/MobileSubstrate/DynamicLibraries/` | `/Library/MobileSubstrate/DynamicLibraries/` |
| **Makefile Flag** | `THEOS_PACKAGE_SCHEME = rootless` | Omitted |
| **`.deb` Architecture** | `iphoneos-arm64` | `iphoneos-arm` |
| **Hooking Engine** | **ElleKit** | Cydia Substrate / Substitute / libhooker |

---

## Repository Structure

```text
ios-tweak-development/
├── docs/          # Architecture, runtime, and workflow reference guides
├── tutorials/     # 13-module beginner-to-advanced curriculum
├── examples/      # 7 complete educational tweak projects
├── templates/     # 5 reusable starter templates (basic, rootless, rootful, prefs, modular)
├── diagrams/      # Mermaid (.mmd) architecture diagrams
├── resources/     # Verified official docs, repos, and tools
└── .github/       # Issue/PR templates and CI validation workflow
```

## Contributing & Security

- Please read [CONTRIBUTING.md](CONTRIBUTING.md) and our [Code of Conduct](CODE_OF_CONDUCT.md) before submitting a PR.
- All security and runtime-inspection content is strictly for **authorized research, compatibility testing, and education** — see [SECURITY.md](SECURITY.md).
- See [Curated Resources](resources/README.md) and [Architecture Diagrams](diagrams/README.md) for external references and visual diagrams.
- Licensed under the [MIT License](LICENSE).
