# iOS Architecture for Tweak Developers

Understanding how iOS boots, loads binaries, and isolates processes is essential before writing tweaks. Most tweak bugs—such as failed injections, `SIGKILL` crashes, or missing file permissions—stem from misunderstanding iOS security boundaries.

## Core Layers of iOS

1. **Hardware & Secure Enclave**: Handles cryptographic keys, Pointer Authentication Codes (PAC) on `arm64e` (A12 and newer), and hardware-backed memory protections.
2. **XNU Kernel**: Hybrid kernel (Mach + BSD) managing virtual memory, processes, threads, IPC (Mach ports), and system calls.
3. **System Daemons & `launchd`**: PID 1 (`launchd`) spawns all system services (`SpringBoard`, `backboardd`, `mediaserverd`) and enforces entitlements and sandbox profiles.
4. **Dynamic Linker (`dyld`)**: Loads Mach-O executables, resolves shared libraries from the `dyld_shared_cache`, and runs module initializers (`__mod_init_func`).
5. **Runtime & Frameworks**:
   - **Objective-C Runtime (`libobjc.A.dylib`)**: Dynamic message dispatch (`objc_msgSend`), class metadata, selectors, and categories.
   - **Swift Runtime**: Static/vtable/witness-table dispatch, mangled symbols, and Objective-C bridging (`@objc`).
   - **UIKit / SwiftUI / Foundation**: High-level UI and system frameworks.

## Mach-O Binary Format

Every iOS app, framework, and tweak `.dylib` is a **Mach-O** (Mach Object) binary. Key segments include:

- `__TEXT`: Read-only, executable machine code (`__text`) and constant strings (`__cstring`).
- `__DATA` / `__DATA_CONST`: Mutable global data, Objective-C class/selector references, and lazy/non-lazy symbol pointers (`__la_symbol_ptr`, `__nl_symbol_ptr`).
- `__AUTH` / `__AUTH_CONST` (`arm64e`): Pointer-authenticated tables used on modern Apple Silicon devices.
- `__LINKEDIT`: Symbol tables, string tables, code signature, and dyld fixup information.

## Code Signing, Entitlements, and the Sandbox

- **Code Signing**: iOS requires every executable and `.dylib` mapped into a process to have a valid code signature. On jailbroken devices, ad-hoc signing via `ldid` (or `codesign`) satisfies the kernel/AMFI (Apple Mobile File Integrity) patches provided by the jailbreak.
- **Entitlements**: Key-value XML plists embedded in a binary's code signature (`com.apple.security.app-sandbox`, `task_for_pid-allow`, `platform-application`).
- **Sandbox**: Third-party App Store apps run inside a strict container (`/var/mobile/Containers/Data/Application/<UUID>/`) and cannot read/write arbitrary system paths. A tweak loaded into a sandboxed app **inherits that app's sandbox restrictions**.

> [!IMPORTANT]
> Because a tweak runs inside the target process, a tweak injected into `SpringBoard` has broad system privileges, whereas a tweak injected into a third-party app is constrained by that app's sandbox. Never assume a tweak can read arbitrary files from `/var/mobile/` inside a sandboxed app.

## Further Reading

- [Jailbreak Architecture](jailbreak-architecture.md)
- [Rootful vs. Rootless](rootful-vs-rootless.md)
- [Objective-C Runtime](objective-c-runtime.md)
