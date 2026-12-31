[Home](../../README.md) › [Tutorials](../README.md) › [Module 13](README.md) › **Lesson 04**

# Lesson 04: Entitlement Tool Anatomy — Satella

## Objective

- Trace the architecture of `Satella` (`emt` branch, AGPL-3.0) across its entry guard, `@convention(c)` Swift hooks, receipt generator, and preference gates.
- Explain why `ObserverHook` and `SatellaObserver` indirection is mandatory to avoid duplicate `updatedTransactions:` callbacks and `NSInvalidArgumentException` crashes.
- Package a jailed dylib into an `.ipa` using `insert_dylib` and ad-hoc re-signing (`patch-mac.sh` / `patch-linux.sh`).

## Prerequisites

- [Lesson 03: StoreKit 1 & Receipt Synthesis](03-storekit1-and-receipt-synthesis.md)
- [Tutorial 08: Swift Interoperability](../08-swift-interoperability/README.md)
- [Tutorial 11: Packaging & Installation](../11-packaging-and-installation/README.md)

## Concept Explanation

### 1. Repository Layout

`Satella` (`github.com/Paisseon/Satella`, `emt` branch) separates its Swift Jinx hooks, helpers, and receipt builder cleanly:

```text
Tweak/Sources/Satella/
├── Tweak.swift                 # jinx_entry, ctor, path & preference guards
├── Hooks/
│   ├── CanPayHook.swift
│   ├── TransactionHook.swift
│   ├── ProductHook.swift
│   ├── ObserverHook.swift
│   ├── ReceiptHook.swift
│   ├── URLHook.swift
│   └── DyldHook.swift
├── Helpers/
│   ├── Preferences.swift
│   ├── SatellaObserver.swift
│   └── Globals.swift
Receipt/
├── ReceiptGenerator.swift
└── OldReceipt.swift
prefs/                          # PreferenceBundle
```

> [!NOTE]
> *Source note:* The hook bodies below are reconstructed from the `Satella` `emt` branch architecture; exact literals in individual versions may vary.

### 2. Entry Guard (`Tweak.swift`)

```swift
@_cdecl("jinx_entry")
public func jinx_entry() {
    guard CommandLine.arguments[0].hasPrefix("/var/containers/Bundle/Application"),
          Preferences.shouldInject() else { return }
    Tweak.ctor()
}
```

- `@_cdecl("jinx_entry")` exports an unmangled C symbol so Jinx's constructor can resolve it via `dlsym`.
- The path guard skips system daemons and `SpringBoard` (processes under `/var/jb/usr/libexec` are ignored).
- **Version note:** On `LiveContainer` and some `TrollStore` launchers, `argv[0]` may use `/private/var/containers` or a sandboxed path; widen the check to `hasPrefix("/var/containers") || hasPrefix("/private/var/containers")` if needed.
- `Preferences.shouldInject()` reads `com.paisseon.satella.plist` (master switch + per-app denylist).

### 3. `@convention(c)` StoreKit Hooks

Jinx hooks Objective-C selectors from Swift using `@convention(c)` function pointers:

- **`CanPayHook`:** Hooks `SKPaymentQueue.canMakePayments` with `@convention(c) () -> Bool` returning `true`.
- **`TransactionHook`:** Hooks four `SKPaymentTransaction` getters:
  - `transactionState`: `@convention(c) (SKPaymentTransaction) -> Int` returning `SKPaymentTransactionState.purchased.rawValue`. Returning raw `Int` is required because the Objective-C property is `NSInteger`, not a Swift enum.
  - `matchingIdentifier` and `transactionIdentifier`: `@convention(c) (SKPaymentTransaction) -> NSString` returning `UUID().uuidString as NSString` (note: per-call UUIDs break apps that compare two reads for equality; an associated-object cache avoids this).
  - `error`: `@convention(c) (SKPaymentTransaction) -> NSError?` returning `nil`.
- **`ProductHook`:** Hooks `SKProduct.price` (`@convention(c) (SKProduct) -> NSDecimalNumber`), returning `NSDecimalNumber(string: "0.01")` when `Preferences.isPriceZero()` is enabled.

### 4. Why `ObserverHook` Indirection Is Mandatory

`SKPaymentQueue` maintains a single list of transaction observers. If a tweak registers its own observer alongside the app's observer, the app receives duplicate `updatedTransactions:` deliveries, causing double unlocks, alerts, or `NSInvalidArgumentException` when the app calls `finishTransaction:` on a transaction the real queue does not own.

`ObserverHook` intercepts `SKPaymentQueue.add(_:)`:
1. Appends the app's real `observer` to `SatellaObserver.observers`.
2. Calls `orig0(queue, observer)`.
3. Registers `SatellaObserver.shared` on the queue and re-dispatches simulated transactions to the stored observers.

### 5. `ReceiptHook`, `URLHook`, and `DyldHook`

- **`ReceiptHook`:** Hooks `NSBundle.appStoreReceiptURL` to return a temporary file URL populated by `ReceiptGenerator.old(for:)`.
- **`URLHook`:** Hooks `NSURLSession.dataTask(with:completionHandler:)`. When `request.url?.absoluteString.hasSuffix("/verifyReceipt")` is true, it constructs a JSON response with `status: 0` and an `in_app` array and invokes `completionHandler` directly (dispatching on the main queue avoids synchronous-ordering assumptions).
- **`DyldHook`:** Hooks `_dyld_get_image_name` (`@convention(c) (UInt32) -> UnsafePointer<CChar>?`). When `Preferences.isStealth()` is enabled and the returned path contains `"Satella"`, it substitutes `"/usr/lib/libcrane.dylib"`. This only masks `_dyld_*` enumeration; `stat()` and `LC_LOAD_DYLIB` load-command scans still detect the dylib.

### 6. Preference Gates & Jailed Packaging

`Satella` gates each subsystem via `com.paisseon.satella.plist`: `isPriceZero`, `isObserver`, `isSideloaded`, `isStealth`, and `isReceipt` (with the `moj3ve` fork adding a `SKPaymentQueueClient.bundleIdentifier` denylist).

For non-jailbroken (jailed) injection, `patch-mac.sh` and `patch-linux.sh` extract the `.ipa`, copy `SatellaJailed.dylib` into `Payload/Foo.app/Frameworks/`, run `insert_dylib @executable_path/Frameworks/SatellaJailed.dylib`, strip `LC_CODE_SIGNATURE` from nested Mach-Os, and re-sign ad-hoc. Tools such as `Azula` (macOS, with code-signature slicing), `Esign` (on-device `@executable_path` + `Frameworks`), `TrollFools` (in-place `TrollStore` injection via `ChOma`), and `LiveContainer` (containerised execution) follow the same injection model ([Development Tools](../../resources/development-tools.md) and [Packaging](../../docs/packaging.md)). Note that `LSEnvironment` + `DYLD_INSERT_LIBRARIES` requires `get-task-allow` (ignored on App Store-signed iOS 15+ builds unless re-signed), and `dyld` does not expand `@rpath` in that environment variable.

| Capability / Limit | Jailbreak | `TrollStore` / `TrollFools` | Sideload (`Sideloadly` / `Azula` / `Esign`) | `LiveContainer` |
| :--- | :--- | :--- | :--- | :--- |
| **FairPlay decryption** | Native | N/A (needs decrypted IPA) | N/A | Handled internally |
| **Original entitlements** | Yes | Yes (preserves Team ID) | No | No |
| **App Groups** | Yes | Yes | Manual re-sign | No |
| **Keychain continuity** | Yes | Yes | No | No |
| **Extensions (`.appex`) run** | Yes | Yes | Yes | No |
| **Detectable** | Heavily | Lightly | Lightly | Heavily |

### 7. Other Researched Projects & How They Overrode Gates

Comparing `Satella` against its predecessors and sibling projects clarifies how StoreKit entitlement tooling evolved and where each approach stops working:

| Project / Pattern | Era / Scope | Mechanism Used | Why It Stopped / Ceiling |
| :--- | :--- | :--- | :--- |
| **iAPFree** | iOS 4–6 | `MobileSubstrate` hooks on `SKPaymentTransaction` | Pre-ARC; abandoned |
| **IAP Cracker** | iOS 5–7 | `MobileSubstrate` hooks + stand-in receipt server | Abandoned; Apple changed receipt shape |
| **LocalIAPStore** | iOS 7–10 | Substrate hooks + local receipt file replacement | Broke on iOS 11 receipt relocation |
| **ZonD80 repo** | iOS 8–12 | Distribution channel for legacy StoreKit 1 tools | Unmaintained |
| **Borodin's SSL proxy** (2012) | iOS 5 | Local MITM proxy rewriting `buy.itunes.apple.com` responses | Neutralised by TLS pinning and cryptographic receipt signing |
| **Satella** (`emt` / `moj3ve` fork) | iOS 12–16 | StoreKit 1 `Jinx` hook suite + DER receipt generator (`moj3ve` adds `SKPaymentQueueClient.bundleIdentifier` denylist) | StoreKit 2 (`Transaction.currentEntitlements`) and server-side validation |
| **iOSGods iAP Cracker** | Closed-source | Broad StoreKit 1 hook set | Same StoreKit 1 ceiling as `Satella` |
| **Per-app entitlement override tweaks** (e.g., `kkdjsh/ysb-prounlock-v2` pattern) | Single target app | Direct `%hook` on the app's own gate (e.g., `%hook TargetApp.ProManager { - (BOOL)isPro { return YES; } }`) | More reliable than generic StoreKit 1 tools for one target, but breaks whenever the app renames classes or moves checks server-side |

## Worked Example

Minimal Swift Jinx `TransactionHook` and `ObserverHook` skeleton:

```swift
import Foundation
import StoreKit

struct TransactionHook: HookGroup {
    typealias T0 = @convention(c) (SKPaymentTransaction) -> Int
    typealias T1 = @convention(c) (SKPaymentTransaction) -> NSString
    typealias T2 = @convention(c) (SKPaymentTransaction) -> NSString
    typealias T3 = @convention(c) (SKPaymentTransaction) -> NSError?

    let target0: any HookTarget = .init(cls: SKPaymentTransaction.self, sel: #selector(getter: SKPaymentTransaction.transactionState))
    let target1: any HookTarget = .init(cls: SKPaymentTransaction.self, sel: #selector(getter: SKPaymentTransaction.matchingIdentifier))
    let target2: any HookTarget = .init(cls: SKPaymentTransaction.self, sel: #selector(getter: SKPaymentTransaction.transactionIdentifier))
    let target3: any HookTarget = .init(cls: SKPaymentTransaction.self, sel: #selector(getter: SKPaymentTransaction.error))

    let replacement0: T0 = { _ in SKPaymentTransactionState.purchased.rawValue }
    let replacement1: T1 = { _ in UUID().uuidString as NSString }
    let replacement2: T2 = { _ in UUID().uuidString as NSString }
    let replacement3: T3 = { _ in nil }
}
```

Jailed dylib injection command sequence:

```bash
insert_dylib --inplace --strip-codesig --all-yes \
  @executable_path/Frameworks/SatellaJailed.dylib Payload/Foo.app/Foo
install_name_tool -add_rpath @executable_path/Frameworks Payload/Foo.app/Foo
codesign -f -s - --deep Payload/Foo.app
```

## Verify It Yourself

Verify that your re-signed `.app` has a valid ad-hoc signature and matching bundle identifier before packaging into an `.ipa` or `.tipa`:

```bash
codesign -dvvv Payload/Foo.app 2>&1 | grep -E 'Signature=|Identifier='
```

Confirm `Signature=adhoc` and that `Identifier=` matches `CFBundleIdentifier` in `Info.plist`.

## Exercise

An app using StoreKit 1 checks `transaction.transactionIdentifier` twice during its unlock flow and asserts that both reads return the exact same string. Using `Satella`'s `TransactionHook` above, what happens and how would you modify `replacement2` to fix it?

<details>
<summary>Solution</summary>

1. **Failure:** `Satella`'s `replacement2` calls `UUID().uuidString` on every getter invocation, so two consecutive reads return different UUIDs and fail the equality assertion.
2. **Fix:** Cache one UUID string per `SKPaymentTransaction` instance using `objc_setAssociatedObject` / `objc_getAssociatedObject` (keyed by a static `UInt8` pointer) so repeated reads on the same transaction object return a consistent identifier.

</details>

## Troubleshooting

- **Jinx entry never executes in `LiveContainer`:** `CommandLine.arguments[0]` does not start with `/var/containers/Bundle/Application`; widen the prefix guard.
- **App shows "already purchased" twice or crashes on `finishTransaction:`:** `isObserver` is disabled or `ObserverHook` is missing.

## Further Reading

- [Lesson 05: StoreKit 2, SDKs, and Network Interception](05-storekit2-sdk-and-mitm-routes.md): handle StoreKit 2 JWS checks and third-party SDKs.
- [Lesson 07: Limits & Server-Authoritative Design](07-limits-and-server-authoritative-design.md): architectural boundaries client tweaks cannot overcome.
- [Packaging](../../docs/packaging.md): filter plists, rootless `.deb` layouts, and jailed `.ipa` re-signing.
- [Development Tools](../../resources/development-tools.md): `Jinx`, `insert_dylib`, `optool`, and `TrollFools` notes.
- [Glossary](../../docs/glossary.md): definitions for `Jinx`, `PAC`, and `ldid`.

---

← Previous: [Lesson 03: StoreKit 1](03-storekit1-and-receipt-synthesis.md) · [Module 13 Overview](README.md) · Next: [Lesson 05: StoreKit 2 & SDKs](05-storekit2-sdk-and-mitm-routes.md) →
