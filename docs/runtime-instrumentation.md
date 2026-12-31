[Home](../README.md) › [Docs](README.md) › **Runtime Instrumentation**

# Runtime Instrumentation & Application Analysis

Runtime instrumentation lets developers and researchers observe an application while it runs: discovering classes, tracing method calls, and inspecting Mach-O structures in an authorized environment.

## 1. Static vs. Dynamic Analysis

| Technique | Tools | What It Reveals |
| :--- | :--- | :--- |
| **Mach-O & Symbol Inspection** | `otool -L`, `nm`, `strings`, `class-dump` / `dsdump` | Linked frameworks, Objective-C classes, Swift mangled symbols, entitlements |
| **Dynamic Instrumentation** | [**Frida**](https://frida.re/docs/ios/) (`frida-trace`, `frida -U`), `objection` | Live Objective-C/Swift calls, arguments, return values, memory inspection |
| **Interactive Debugging** | [**LLDB** + `debugserver`](debugging.md#2-interactive-debugging-with-lldb) | Breakpoints, register inspection (`x0`–`x30`), backtraces, instruction stepping |
| **C Function Rebinding** | [**fishhook**](https://github.com/facebook/fishhook) (`rebind_symbols`) | Intercepting imported C functions via `dyld` symbol tables |
| **Network Traffic Inspection** | `mitmproxy`, `Egern` | TLS pinning behavior, API schemas, signed JWS payloads |

See [Development & Inspection Tools](../resources/development-tools.md) for the complete tool reference.

## 2. Inspecting Objective-C & Swift Binaries

Before writing a tweak, inspect the target binary (after decrypting/extracting in an authorized test environment):

```bash
# List linked dynamic libraries
otool -L TargetApp

# Inspect Objective-C classes and selectors (using dsdump or class-dump)
dsdump --objc --swift TargetApp

# Demangle Swift symbols
nm -gU TargetApp | swift demangle
```

> [!TIP]
> On fat Mach-O binaries, thin to the `arm64` slice (`lipo TargetApp -thin arm64 -output TargetApp.arm64`) before loading into Ghidra or IDA unless you specifically need `arm64e` PAC encodings.

## 3. Frida on Rootless iOS

Frida 16.1.5+ (verified through 17.x) natively supports [rootless](rootful-vs-rootless.md) `/var/jb` paths (`/var/jb/usr/sbin/frida-server`).

### Quick Workflow
1. Install `frida` on your host: `pip install frida-tools`
2. Verify USB connection:
   ```bash
   frida-ps -U
   ```
3. Trace Objective-C methods matching a pattern:
   ```bash
   frida-trace -U -n "TargetApp" -m "-[*ViewController viewDid*]"
   ```
4. Attach a custom JavaScript agent (`frida -U -n "TargetApp" -l inspect.js`):
   ```javascript
   if (ObjC.available) {
       const cls = ObjC.classes.UIViewController;
       Interceptor.attach(cls["- viewDidAppear:"].implementation, {
           onEnter(args) {
               const instance = new ObjC.Object(args[0]);
               console.log("[Frida] viewDidAppear:", instance.$className);
           }
       });
   }
   ```

## 4. C Function Rebinding (`fishhook`)

`fishhook` rebinds external C symbols by modifying pointers in `__DATA,__la_symbol_ptr` and `__DATA,__nl_symbol_ptr` (or `__AUTH_CONST` variants where supported).

**When to use `fishhook` vs. `MSHookFunction` (ElleKit):**
- Use **[ElleKit](jailbreak-architecture.md) / `MSHookFunction`** for global inline hooking across all loaded images in a jailbroken process.
- Use **`fishhook`** when you only want to rebind imported C symbols for a specific [Mach-O](ios-architecture.md) image without inline instruction patching.
- **Limitation**: `fishhook` cannot hook `static` or unexported internal functions, and does not intercept calls made internally by other system frameworks unless those images are also rebound. On iOS 15+ with chained fixups, many binds are non-lazy, reducing `fishhook` coverage compared to `MSHookFunction`.

## 5. Application Security Mechanisms (Educational Overview)

Modern apps often implement defensive mechanisms ([RASP](glossary.md)) for integrity and compliance:

- **Jailbreak Detection**: Checking for `/var/jb`, `/Applications/Sileo.app`, `DYLD_INSERT_LIBRARIES`, or scanning `_dyld_get_image_name` and `stat()`.
- **Anti-Debugging**: Calling `ptrace(PT_DENY_ATTACH, ...)` or checking `sysctl` `P_TRACED` flags.
- **Code Signature & Integrity Checks**: Validating `LC_CODE_SIGNATURE` or [Mach-O](ios-architecture.md) `__TEXT` checksums at runtime.
- **DeviceCheck / App Attest & Remote Authorization**: Server-side cryptographic attestation and signed StoreKit 2 JWS validation ([Tutorial 13 Lesson 07](../tutorials/13-entitlement-gates-and-storekit/07-limits-and-server-authoritative-design.md)).

> [!IMPORTANT]
> Understanding these mechanisms helps researchers document app behavior and diagnose compatibility issues (such as why a debugging tool triggers a crash). Never use instrumentation to circumvent third-party authentication, payment, or subscription authorization systems; see [SECURITY.md](../SECURITY.md).

## Further Reading

- [Tutorial 10: Debugging Tweaks with Logs, LLDB, and Frida](../tutorials/10-debugging/README.md): capture live calls with Frida and attach LLDB over USB.
- [Tutorial 13: Entitlement Gates & StoreKit Analysis](../tutorials/13-entitlement-gates-and-storekit/README.md): trace entitlement and StoreKit calls end to end.
- [Debugging Guide](debugging.md): inspect `.ips` crash reports and recover from Safe Mode.
- [iOS Architecture](ios-architecture.md): review Mach-O symbol tables, `dyld` shared cache, and PAC internals.

---

← Previous: [Swift Runtime](swift-runtime.md) · [Docs Hub](README.md) · Next: [Debugging Guide](debugging.md) →
