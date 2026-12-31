[Home](../README.md) › [Docs](README.md) › **iOS Architecture**

# iOS Architecture for Tweak Developers

Before writing tweaks, you need to understand how iOS boots, maps binaries, and isolates processes. Most early tweak bugs (failed injections, `SIGKILL` crashes, or permission errors) come from crossing one of those boundaries.

## Core Layers of iOS

1. **Hardware & Secure Enclave**: Handles cryptographic keys, [Pointer Authentication Codes (PAC)](glossary.md) on `arm64e` (A12 and newer), and hardware-backed memory protections such as **TXM (Trusted Execution Monitor)** on A17+ / iOS 17+.
2. **XNU Kernel**: Hybrid kernel (Mach + BSD) managing virtual memory, processes, threads, IPC (Mach ports), and system calls.
3. **System Daemons & `launchd`**: PID 1 (`launchd`) spawns all system services (`SpringBoard`, `backboardd`, `mediaserverd`) and enforces entitlements and sandbox profiles.
4. **Dynamic Linker (`dyld`)**: Loads Mach-O executables, resolves shared libraries from the `dyld_shared_cache`, and runs module initializers (`__mod_init_func`).
5. **Runtime & Frameworks**:
   - **[Objective-C Runtime](objective-c-runtime.md) (`libobjc.A.dylib`)**: Dynamic message dispatch (`objc_msgSend`), class metadata, selectors, and categories.
   - **[Swift Runtime](swift-runtime.md)**: Static/vtable/witness-table dispatch, mangled symbols, and Objective-C bridging (`@objc`).
   - **UIKit / SwiftUI / Foundation**: High-level UI and system frameworks.

## Mach-O Binary Format

Every iOS app, framework, and tweak `.dylib` is a **Mach-O** (Mach Object) binary. Key segments and load commands include:

| Region / Command | Contents | Relevance to Tweak Developers |
| :--- | :--- | :--- |
| `__TEXT.__text` | Executable machine code | Function hook & inline patch target |
| `__TEXT.__cstring` / `__const` | Constant strings and literals | Recon via `strings`, Swift metadata pointers |
| `__DATA` / `__DATA_CONST` | Globals, ObjC class/selector refs, GOT (`__nl_symbol_ptr`) | `fishhook` / GOT rebinding & runtime metadata |
| `__AUTH` / `__AUTH_CONST` | `arm64e` authenticated pointers (`__auth_got`) | PAC-aware function pointers & vtables |
| `__LINKEDIT` | Symbol/string tables, `LC_CODE_SIGNATURE`, dyld fixups | `nm`, `swift demangle`, code signature |
| `LC_ENCRYPTION_INFO_64` | [FairPlay](glossary.md) encryption (`cryptid = 1`) | Kernel decrypts pages at runtime; static inspection requires runtime dumping |

> [!TIP]
> On **A17+ / iOS 17+ with TXM**, `__TEXT` pages are hardware-signed and `mprotect(PROT_WRITE)` alone can fault. In-memory code patching requires `vm_protect(..., VM_PROT_READ | VM_PROT_WRITE | VM_PROT_COPY)` to create a private copy-on-write page; see [Tutorial 13 Lesson 01](../tutorials/13-entitlement-gates-and-storekit/01-recon-and-gate-taxonomy.md) and [Lesson 02](../tutorials/13-entitlement-gates-and-storekit/02-local-state-entitlement-overrides.md).

## Code Signing, Entitlements, and the Sandbox

- **Code Signing**: iOS requires every executable and `.dylib` mapped into a process to carry a valid code signature. On jailbroken devices, ad-hoc signing via [`ldid`](development-environment.md#3-packaging--signing-tools) (or `codesign`) satisfies the kernel and [AMFI](glossary.md) (Apple Mobile File Integrity) patches provided by the jailbreak.
- **Entitlements**: Key-value XML plists embedded in a binary's code signature (`com.apple.security.app-sandbox`, `task_for_pid-allow`, `platform-application`, `com.apple.security.application-groups`, `keychain-access-groups`).
- **Sandbox**: Third-party App Store apps run inside a strict container (`/var/mobile/Containers/Data/Application/<UUID>/`) and cannot read or write arbitrary system paths. A tweak loaded into a sandboxed app inherits that app's sandbox restrictions.

> [!IMPORTANT]
> Because a tweak runs inside the target process, a tweak injected into `SpringBoard` has broad system privileges, whereas a tweak injected into a third-party app is constrained by that app's sandbox. Never assume a tweak can read arbitrary files from `/var/mobile/` inside a sandboxed app.

## Further Reading

- [Jailbreak Architecture](jailbreak-architecture.md): how modern bootstraps and ElleKit inject `.dylib` tweaks at launch.
- [Rootful vs. Rootless](rootful-vs-rootless.md): why iOS 15+ tweaks stage files under `/var/jb` instead of `/`.
- [Objective-C Runtime](objective-c-runtime.md): inspect classes, selectors, and dynamic dispatch with `objc_msgSend`.
- [Swift Runtime](swift-runtime.md): vtable dispatch, witness tables, and `@inlinable` property inlining.
- [Runtime Instrumentation](runtime-instrumentation.md): compare `MSHookFunction`, `fishhook`, and Frida tracing.
- [Tutorial 13: Gate Recon & Binary Layout](../tutorials/13-entitlement-gates-and-storekit/01-recon-and-gate-taxonomy.md): practice reading Mach-O disassembly and stripped Swift symbols on a real binary.

---

← Previous: [Introduction](introduction.md) · [Docs Hub](README.md) · Next: [Jailbreak Architecture](jailbreak-architecture.md) →
