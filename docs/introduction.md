[Home](../README.md) › [Docs](README.md) › **Introduction**

# Introduction to iOS Tweak Development

> [!NOTE]
> *Research and ecosystem verification date: December 2026.*

## What Is an iOS Jailbreak Tweak?

An iOS jailbreak tweak is a **dynamic library (`.dylib`)** injected into existing iOS processes—such as `SpringBoard` (the home screen and system UI manager) or third-party applications—to observe, extend, or modify their runtime behavior without modifying the original on-disk app binary.

Unlike standalone iOS apps distributed through the App Store or sideloading, tweaks operate inside the target process's address space. They use runtime mechanisms—primarily Objective-C message-dispatch hooking (`MSHookMessageEx`) and native C/Swift function hooking (`MSHookFunction`, [`fishhook`](runtime-instrumentation.md#4-c-function-rebinding-fishhook))—to intercept method calls, inspect arguments, alter return values, or add new UI elements.

## How Tweaks Work at a High Level

Diagram source: [tweak-loading-flow.mmd](../diagrams/tweak-loading-flow.mmd).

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

1. **Injection**: When a target process starts, the jailbreak's tweak injector (such as [ElleKit](jailbreak-architecture.md#tweak-injection--hooking-frameworks) on modern rootless jailbreaks) loads into the process.
2. **Filtering**: The injector reads each tweak's companion [`.plist` filter file](packaging.md#2-target-filter-plist) (for example, `MyTweak.plist`) to decide whether the tweak should load into the current process based on bundle identifier, executable name, or loaded classes.
3. **Loading**: If the filter matches, the injector calls `dlopen()` on the tweak's `.dylib`.
4. **Initialization**: The tweak's constructor (`%ctor` in [Logos](logos-fundamentals.md)) executes and registers hooks with the active hooking framework.
5. **Interception**: Whenever the target app calls a hooked method or function, execution routes through the tweak's replacement implementation, which can optionally invoke the original implementation via `%orig`.

## Modern Ecosystem Snapshot (2025–2026)

| Component | Current Standard | Legacy / Predecessor | Notes |
| :--- | :--- | :--- | :--- |
| **Build System** | [**Theos**](theos-architecture.md) (`master` branch, rootless support) | Legacy Theos (pre-`THEOS_PACKAGE_SCHEME`) | Supports macOS, Linux, WSL2, and on-device builds |
| **Preprocessor / DSL** | [**Logos**](logos-fundamentals.md) (ObjC/C) & [**Orion** / **Jinx**](swift-runtime.md) (Swift) | CaptainHook (header-only macros) | Logos compiles `.x`/`.xm` to `.m`/`.mm` |
| **Hooking Engine** | [**ElleKit**](jailbreak-architecture.md#tweak-injection--hooking-frameworks) | Cydia Substrate, Substitute, libhooker | Standard on Dopamine and `palera1n` |
| **Filesystem Layout** | [**Rootless**](rootful-vs-rootless.md) (`/var/jb`) | Rootful (`/`) | Standard for iOS 15–26 |
| **Bootstrap** | [**Procursus**](jailbreak-architecture.md#bootstrap-architecture-procursus) | Telesphoreo / Bingner (Elucubratus) | Supplies `dpkg`, `apt`, core CLI utilities |
| **Package Managers** | **Sileo**, **Zebra** | Cydia | Cydia is unmaintained for modern rootless setups |

## Philosophy of This Academy

**Learn → Understand → Build → Test → Debug → Improve**

- **Learn** the underlying [iOS](ios-architecture.md), Mach-O, [Objective-C](objective-c-runtime.md), and [Swift](swift-runtime.md) runtime architecture before writing hooks.
- **Understand** why [rootless paths](rootful-vs-rootless.md), code signing, and entitlements behave the way they do.
- **Build** real, [modular tweaks](advanced-project-organization.md) with clean Makefiles and target filters.
- **Test** safely in controlled environments using [structured logging](../examples/structured-logger/README.md).
- **Debug** crashes, hook conflicts, and injection failures with [`os_log`, LLDB, and Frida](debugging.md).
- **Improve** your architecture for maintainability and iOS version resilience.

## Next Steps

- Continue to [iOS Architecture](ios-architecture.md) and [Jailbreak Architecture](jailbreak-architecture.md).
- Compare [Rootful vs. Rootless](rootful-vs-rootless.md) before configuring your [Development Environment](development-environment.md).
- Start hands-on lessons at [Tutorial 01: Getting Started](../tutorials/01-getting-started/README.md) or jump to [Tutorial 13: Entitlement Gates & StoreKit Analysis](../tutorials/13-entitlement-gates-and-storekit/README.md) once experienced.
