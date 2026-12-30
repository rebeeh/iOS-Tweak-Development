# Swift Runtime & Interoperability in Tweaks

*Research and ecosystem verification date: December 2026.*

Modern iOS apps increasingly use **Swift** and **SwiftUI** instead of Objective-C. Unlike Objective-C, Swift does not send every call through `objc_msgSend`. Understanding how Swift dispatches methods is essential when inspecting or hooking Swift-based targets.

## Swift Method Dispatch Mechanisms

1. **Direct / Static Dispatch**: Final classes, `struct` methods, `enum` methods, and `private` functions are resolved at compile time. There is no Objective-C selector to hook; hooking requires inline function hooking (`MSHookFunction` / ElleKit) on the symbol address.
2. **Vtable (Witness Table) Dispatch**: Non-final class methods and protocol methods dispatch through virtual method tables (`vtable`) or protocol witness tables (`PWT`).
3. **Dynamic (`@objc dynamic`) Dispatch**: Methods marked `@objc dynamic` (or subclasses of `NSObject` / `UIViewController` overrides like `viewDidLoad`) participate in Objective-C message dispatch and **can be hooked directly with Logos `%hook`**.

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

## Writing Tweaks in Swift with Orion

Logos (`.x`/`.xm`) cannot parse `.swift` files. To write hooks in Swift, Theos supports **Orion**, a Swift DSL for tweak development:

```swift
import Orion

class ViewControllerHook: ClassHook<UIViewController> {
    func viewDidAppear(_ animated: Bool) {
        orig.viewDidAppear(animated)
        print("[MySwiftTweak] viewDidAppear called on \(target)")
    }
}
```

### Bridging Header & Makefile Setup
- Create `<TweakName>-Bridging-Header.h` to expose Objective-C headers to Swift.
- In `Makefile`, list `.swift` files in `<TweakName>_FILES` and set `<TweakName>_SWIFTFLAGS = -swift-version 5`.
- In `control`, include the Swift runtime dependency if targeting older iOS versions:
  `Depends: firmware (>= 12.2) | ${LIBSWIFT}` (iOS 12.2+ bundles the Swift ABI-stable runtime in `/usr/lib/swift/`).

## Limitations & Gotchas

- **ABI Stability & Struct Layouts**: Accessing pure Swift structs from Objective-C is not directly supported; bridge through `@objc` wrappers or inspect via `swift-demangle` + LLDB/Frida.
- **Inlining**: Aggressive Swift compiler optimization (`-O`) may inline small functions completely, leaving no function prologue to hook.
- **PAC on `arm64e`**: Function pointers in Swift vtables are PAC-signed on `arm64e`; always use ElleKit/libhooker APIs rather than manually overwriting raw function pointers.
