[Home](../README.md) › [Docs](README.md) › **Swift Runtime**

# Swift Runtime & Interoperability in Tweaks

> [!NOTE]
> *Research and ecosystem verification date: December 2026.*

iOS apps increasingly use Swift and SwiftUI instead of [Objective-C](objective-c-runtime.md). Unlike Objective-C, Swift does not route every call through `objc_msgSend`, so inspecting or hooking Swift targets requires knowing which dispatch mechanism the compiler emitted.

## Swift Method Dispatch Mechanisms

1. **Direct / Static Dispatch**: Final classes, `struct` methods, `enum` methods, and `private` functions resolve at compile time. There is no Objective-C selector to hook; interception requires inline function hooking (`MSHookFunction` / [ElleKit](jailbreak-architecture.md)) on the symbol address.
2. **Vtable (Witness Table) Dispatch**: Non-final class methods and protocol methods dispatch through virtual method tables (`vtable`) or protocol witness tables (`PWT`).
3. **Dynamic (`@objc dynamic`) Dispatch**: Methods marked `@objc dynamic` (or subclasses of `NSObject` / `UIViewController` overrides like `viewDidLoad`) go through Objective-C message dispatch and can be hooked directly with [Logos](logos-fundamentals.md) `%hook`.

## Swift Symbol Mangling

Swift encodes module name, type name, function name, and parameter/return types into a mangled symbol name (starting with `_$s` or `$s` in Swift 5+).

Example:
- Mangled: `_$s9MyAppCore14SessionManagerC11isLoggedInSbyF`
- Demangled (via `swift demangle` or `xcrun swift-demangle`):
  `MyAppCore.SessionManager.isLoggedIn() -> Swift.Bool`

You can demangle symbols on macOS or Linux (with Swift installed):
```bash
swift demangle '_$s9MyAppCore14SessionManagerC11isLoggedInSbyF'
```

## Writing Tweaks in Swift: Orion and Jinx

Logos (`.x`/`.xm`) cannot parse `.swift` files. Two Swift frameworks target different workflows:

### 1. Orion (Theos Swift DSL)

[**Orion**](https://orion.theos.dev/) provides `ClassHook<Target>` for writing type-safe Swift tweaks directly in Theos:

```swift
import Orion

class ViewControllerHook: ClassHook<UIViewController> {
    func viewDidAppear(_ animated: Bool) {
        orig.viewDidAppear(animated)
        print("[MySwiftTweak] viewDidAppear called on \(target)")
    }
}
```

- Create `<TweakName>-Bridging-Header.h` to expose Objective-C headers to Swift.
- In `Makefile`, list `.swift` files in `<TweakName>_FILES` and set `<TweakName>_SWIFTFLAGS = -swift-version 5`.
- In `control`, include the Swift runtime dependency if targeting older iOS versions:
  `Depends: firmware (>= 12.2) | ${LIBSWIFT}` (iOS 12.2+ bundles the Swift ABI-stable runtime in `/usr/lib/swift/`).

### 2. Jinx (`@convention(c)` Protocol Hooks)

Jinx builds over [ElleKit](jailbreak-architecture.md) using protocol-based `Hook` and `HookGroup` structs with `@convention(c)` function pointers and `@_cdecl("jinx_entry")` entry points ([Tutorial 13 Lesson 04](../tutorials/13-entitlement-gates-and-storekit/04-satella-anatomy-and-observer-indirection.md)).

## Limitations & Gotchas

- **Inlining (`-O` / Whole-Module Optimization)**: Compiler optimization and `@inlinable` framework properties often inline small `Bool` getters directly into callers (`ldrb w8, [x0, #0x28]; and w0, w8, #1; ret`). Always check with `otool -tV` whether callers `bl` to the getter symbol before hooking ([Tutorial 13 Lesson 01](../tutorials/13-entitlement-gates-and-storekit/01-recon-and-gate-taxonomy.md)).
- **`@Published` & SwiftUI State**: Setting a `@Published` backing key via KVC (`setValue:forKey:`) does not emit `objectWillChange`; target the setter or wrapper.
- **Async `static` properties**: Swift `async` entry points use `AsyncFunctionPointer` structs and are brittle to hook directly; prefer hooking the calling wrapper method.
- **PAC on `arm64e`**: Function pointers in Swift vtables are [PAC](glossary.md)-signed on `arm64e`; always use [ElleKit](jailbreak-architecture.md)/libhooker APIs rather than manually overwriting raw function pointers.

> [!TIP]
> Before hooking a single-instruction Swift `Bool` getter, check call sites with `otool -tV`. If callers inline the field load instead of emitting `bl`, hook the enclosing decision method instead.

## Further Reading

- [Tutorial 08: Swift Interoperability & Orion](../tutorials/08-swift-interoperability/README.md): write Swift hooks using Orion's `%hook` syntax.
- [Tutorial 13: Entitlement Gates & StoreKit Analysis](../tutorials/13-entitlement-gates-and-storekit/README.md): inspect Swift getters, witness tables, and `@convention(c)` Jinx hooks in practice.
- [Objective-C Runtime](objective-c-runtime.md): target `@objc dynamic` members via `MSHookMessageEx`.
- [Runtime Instrumentation](runtime-instrumentation.md): choose between `MSHookFunction`, `fishhook`, and Frida for Swift binaries.

---

← Previous: [Objective-C Runtime](objective-c-runtime.md) · [Docs Hub](README.md) · Next: [Runtime Instrumentation](runtime-instrumentation.md) →
