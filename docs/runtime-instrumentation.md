# Runtime Instrumentation & Application Analysis

Runtime instrumentation allows developers and researchers to observe how an application behaves while running—discovering classes, tracing method calls, and inspecting Mach-O structures in an authorized research environment.

## 1. Static vs. Dynamic Analysis

| Technique | Tools | What It Reveals |
| :--- | :--- | :--- |
| **Mach-O & Symbol Inspection** | `otool -L`, `nm`, `strings`, `class-dump` / `dsdump` | Linked frameworks, Objective-C classes, Swift mangled symbols, entitlements |
| **Dynamic Instrumentation** | **Frida** (`frida-trace`, `frida -U`) | Live Objective-C/Swift calls, arguments, return values, memory inspection |
| **Interactive Debugging** | **LLDB** + `debugserver` | Breakpoints, register inspection (`x0`–`x30`), backtraces, instruction stepping |
| **C Function Rebinding** | **fishhook** (`rebind_symbols`) | Intercepting imported C functions via `dyld` symbol tables |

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

## 3. Frida on Rootless iOS

Frida **16.1.5+** natively supports rootless `/var/jb` paths (`/var/jb/usr/sbin/frida-server`).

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
- Use **ElleKit / `MSHookFunction`** for global inline hooking across all loaded images in a jailbroken process.
- Use **`fishhook`** when you only want to rebind imported C symbols for a specific Mach-O image without inline instruction patching.
- **Limitation**: `fishhook` cannot hook `static` or unexported internal functions, and does not intercept calls made internally by other system frameworks unless those images are also rebound.

## 5. Application Security Mechanisms (Educational Overview)

Modern apps often implement defensive mechanisms for integrity and compliance:

- **Jailbreak Detection**: Checking for `/var/jb`, `/Applications/Sileo.app`, `DYLD_INSERT_LIBRARIES`, or attempting `fork()` / `stat()` on restricted paths.
- **Anti-Debugging**: Calling `ptrace(PT_DENY_ATTACH, ...)` or checking `sysctl` `P_TRACED` flags.
- **Code Signature & Integrity Checks**: Validating `LC_CODE_SIGNATURE` or Mach-O `__TEXT` checksums at runtime.
- **DeviceCheck / App Attest & Remote Authorization**: Server-side cryptographic attestation and receipt/entitlement validation.

> [!IMPORTANT]
> Understanding these mechanisms helps researchers document app behavior and diagnose compatibility issues (such as why a debugging tool triggers a crash). Never use instrumentation to bypass third-party authentication, payment, or subscription authorization systems.
