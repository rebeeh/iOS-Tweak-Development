[Home](../README.md) › **Documentation**

# Documentation Hub

Structured technical guides covering iOS internals, jailbreak architecture, Theos build pipelines, Objective-C/Swift runtimes, instrumentation, and packaging.

> [!TIP]
> New to tweak development? Start with the **Foundations** guides below in order, then move to [Tutorials](../tutorials/README.md) and [Examples](../examples/README.md).

## Foundations & Architecture

| Guide | Topics Covered |
| :--- | :--- |
| [Introduction](introduction.md) | What a tweak is, high-level injection flow, 2025–2026 ecosystem snapshot |
| [iOS Architecture](ios-architecture.md) | Hardware/PAC, XNU, `dyld`, Mach-O segments, TXM, FairPlay, entitlements, sandbox |
| [Jailbreak Architecture](jailbreak-architecture.md) | Dopamine, `palera1n`, Procursus, Sileo/Zebra, ElleKit vs. legacy engines |
| [Rootful vs. Rootless](rootful-vs-rootless.md) | `/var/jb`, Signed System Volume (SSV), `THEOS_PACKAGE_SCHEME`, `<rootless.h>` |

## Toolchain & Project Scaling

| Guide | Topics Covered |
| :--- | :--- |
| [Development Environment](development-environment.md) | Installing Theos on macOS/Linux/WSL2/iOS, `$THEOS/sdks`, `ldid`, `iproxy` |
| [Theos Architecture](theos-architecture.md) | Build pipeline, `$THEOS` layout, Makefile variables, build commands |
| [Advanced Project Organization](advanced-project-organization.md) | Modular `Headers/`/`Shared/`/`Modules/`, `SUBPROJECTS`, `library.mk`, `layout/`, `.lproj` |
| [Packaging & Distribution](packaging.md) | `control`, filter `.plist` keys, `.deb` installation, jailed `.ipa` notes |

## Runtimes, Hooking & Instrumentation

| Guide | Topics Covered |
| :--- | :--- |
| [Logos Fundamentals](logos-fundamentals.md) | `%hook`, `%orig`, `%group`, `%init`, `%ctor`, `%new`, `%property`, `%hookf`, `_TtC` note |
| [Objective-C Runtime](objective-c-runtime.md) | `Class`, `SEL`, `IMP`, `<objc/runtime.h>` APIs, type encodings |
| [Swift Runtime](swift-runtime.md) | Dispatch mechanisms, symbol mangling, `Orion`, `Jinx`, inlining & PAC gotchas |
| [Runtime Instrumentation](runtime-instrumentation.md) | Static/dynamic tools, Frida on rootless, `fishhook`, RASP & security mechanisms |

## Debugging & Reference

| Guide | Topics Covered |
| :--- | :--- |
| [Debugging](debugging.md) | `HBLogDebug`, `os_log`, `iproxy` + `debugserver` + LLDB, `.ips` logs, Safe Mode |
| [Troubleshooting](troubleshooting.md) | Build, packaging, injection, rootless path, Swift/StoreKit, and PAC fixes |
| [Glossary](glossary.md) | Cross-linked definitions of core iOS, Mach-O, StoreKit, and Theos terms |

<details>
<summary>Sequential reading order (15 guides)</summary>

1. [Introduction](introduction.md) → [iOS Architecture](ios-architecture.md) → [Jailbreak Architecture](jailbreak-architecture.md) → [Rootful vs. Rootless](rootful-vs-rootless.md)
2. [Development Environment](development-environment.md) → [Theos Architecture](theos-architecture.md) → [Advanced Project Organization](advanced-project-organization.md)
3. [Logos Fundamentals](logos-fundamentals.md) → [Objective-C Runtime](objective-c-runtime.md) → [Swift Runtime](swift-runtime.md) → [Runtime Instrumentation](runtime-instrumentation.md)
4. [Debugging](debugging.md) → [Packaging & Distribution](packaging.md) → [Troubleshooting](troubleshooting.md) → [Glossary](glossary.md)

</details>

---

**Start Here:** [Introduction →](introduction.md) · **Related Sections:** [Tutorials Index](../tutorials/README.md) · [Example Projects](../examples/README.md) · [Architecture Diagrams](../diagrams/README.md) · [Curated Resources](../resources/README.md)
