# Introduction to iOS Tweak Development

*Research and ecosystem verification date: December 2026.*

## What Is an iOS Jailbreak Tweak?

An iOS jailbreak tweak is a **dynamic library (`.dylib`)** injected into existing iOS processes—such as `SpringBoard` (the home screen and system UI manager) or third-party applications—to observe, extend, or modify their runtime behavior without modifying the original on-disk app binary.

Unlike standalone iOS apps distributed through the App Store or sideloading, tweaks operate inside the target process's address space. They use runtime mechanisms—primarily Objective-C message-dispatch hooking (`MSHookMessageEx`) and native C/Swift function hooking (`MSHookFunction`, `fishhook`)—to intercept method calls, inspect arguments, alter return values, or add new UI elements.

## How Tweaks Work at a High Level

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

1. **Injection**: When a target process starts, the jailbreak's tweak injector (such as **ElleKit** on modern rootless jailbreaks) loads into the process.
2. **Filtering**: The injector reads each tweak's companion `.plist` filter file (for example, `MyTweak.plist`) to decide whether the tweak should load into the current process based on bundle identifier, executable name, or loaded classes.
3. **Loading**: If the filter matches, the injector calls `dlopen()` on the tweak's `.dylib`.
4. **Initialization**: The tweak's constructor (`%ctor` in Logos) executes and registers hooks with the active hooking framework.
5. **Interception**: Whenever the target app calls a hooked method or function, execution routes through the tweak's replacement implementation, which can optionally invoke the original implementation via `%orig`.

## Modern Ecosystem Snapshot (2025–2026)

| Component | Current Standard | Legacy / Predecessor | Notes |
| :--- | :--- | :--- | :--- |
| **Build System** | **Theos** (master branch, rootless support) | Legacy Theos (pre-`THEOS_PACKAGE_SCHEME`) | Supports macOS, Linux, WSL, and on-device builds |
| **Preprocessor / DSL** | **Logos** (ObjC/C) & **Orion** (Swift) | CaptainHook (header-only macros) | Logos compiles `.x`/`.xm` to `.m`/`.mm` |
| **Hooking Engine** | **ElleKit** | Cydia Substrate, Substitute, libhooker | ElleKit is standard on Dopamine and palera1n |
| **Filesystem Layout** | **Rootless** (`/var/jb`) | Rootful (`/`) | Rootless is standard for iOS 15–18+ |
| **Bootstrap** | **Procursus** | Telesphoreo / Bingner (Elucubratus) | Supplies `dpkg`, `apt`, core CLI utilities |
| **Package Managers** | **Sileo**, **Zebra** | Cydia | Cydia is unmaintained for modern rootless setups |

## Philosophy of This Academy

**Learn → Understand → Build → Test → Debug → Improve**

- **Learn** the underlying iOS, Mach-O, Objective-C, and Swift runtime architecture before writing hooks.
- **Understand** why rootless paths, code signing, and entitlements behave the way they do.
- **Build** real, modular tweaks with clean Makefiles and target filters.
- **Test** safely in controlled environments using structured logging.
- **Debug** crashes, hook conflicts, and injection failures with `os_log`, LLDB, and Frida.
- **Improve** your architecture for maintainability and iOS version resilience.

## Next Steps

- Read [iOS Architecture](ios-architecture.md) and [Jailbreak Architecture](jailbreak-architecture.md).
- Compare [Rootful vs. Rootless](rootful-vs-rootless.md) before configuring your build environment.
- Jump into [Tutorial 01: Getting Started](../tutorials/01-getting-started/README.md).
