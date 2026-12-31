[Home](../../README.md) › [Tutorials](../README.md) › [Module 13](README.md) › **Lesson 01**

# Lesson 01: Gate Recon, Binary Layout, and Triage

## Objective

- Inspect an `.ipa` bundle and Mach-O binary (`arm64` vs. `arm64e`, FairPlay encryption, entitlements, and linked frameworks) without extracting the archive first.
- Determine whether a Swift `Bool` entitlement getter is a real hookable symbol or has been inlined by whole-module optimization.
- Classify an entitlement gate using the 12-class taxonomy and five-question triage before writing any hook.

## Prerequisites

- [Tutorial 07: Runtime Inspection](../07-runtime-inspection/README.md)
- [Tutorial 08: Swift Interoperability](../08-swift-interoperability/README.md)
- [Module 13 Overview](README.md)

## Concept Explanation

### 1. IPA and Mach-O Layout for Entitlement Analysis

An `.ipa` is a standard ZIP archive containing `Payload/<App>.app/`. Inside the bundle, several regions matter directly for entitlement analysis:

| Mach-O Region | Contents | Role in Gate Recon |
| :--- | :--- | :--- |
| `__TEXT.__cstring` | C string literals | URLs, `NSUserDefaults` keys, SDK names |
| `__TEXT.__const` | Constant data, Swift metadata pointers | Epoch timestamps, vtable targets |
| `__TEXT.__text` | Executable machine code | Patch and hook sites |
| `__DATA_CONST.__got` | Non-lazy symbol pointers | `fishhook` / GOT rebinding targets |
| `__DATA_CONST.__auth_got` | `arm64e` authenticated GOT | PAC-aware rebinding |
| `__DATA.__objc_classlist` | Objective-C class metadata | `dsdump` / `class-dump` / Frida |
| `LC_ENCRYPTION_INFO_64` | [FairPlay](../../docs/glossary.md) flag (`cryptid = 1` if encrypted) | Indicates whether runtime dumping (`frida-ios-dump` / `bagbak`, see [Development Tools](../../resources/development-tools.md)) is needed |

On **A17+ / iOS 17+ with TXM** (Trusted Execution Monitor), `__TEXT` pages are hardware-signed, so `mprotect(PROT_WRITE)` alone can fault. In-memory code patching must use `vm_protect(mach_task_self(), addr, len, FALSE, VM_PROT_READ | VM_PROT_WRITE | VM_PROT_COPY)` to force a private copy-on-write page.

For static disassembly, thin fat binaries to the `arm64` slice (`lipo Foo.app/Foo -thin arm64 -output Foo.arm64`) unless you specifically need `arm64e` PAC instructions (`BLRAA`, `RETAA`, `PACIZA`).

### 2. How Swift Booleans Compile

Consider a typical entitlement property:

```swift
var isPro: Bool { return store.hasEntitlement }
```

- **Debug / unoptimized build:** The compiler emits a callable getter that branches (`bl`) to `hasEntitlement`.
- **Release build (whole-module optimization, `@inlinable`, or `internal`):** The getter is inlined into callers or reduced to a single field load:

```text
ldrb    w8, [x0, #0x28]
and     w0, w8, #1
ret
```

Key ABI consequences:

- If a getter is inlined at 40 call sites, hooking the getter symbol changes nothing. You must hook the underlying storage reader or patch each call site.
- A Swift `Bool` return value occupies bit 0 of `w0` (`mov w0, #1; ret` returns `true`).
- In structs/classes, `Bool` is `UInt8` at the ABI level (one byte at its field offset).
- `@inlinable` in a framework serializes the body into the client binary at compile time; hooking the framework's copy does not affect the client's inlined copy.

### 3. The 12-Class Gate Taxonomy

| # | Gate Class | Offline Viable | Typical Truth Source |
| :-: | :--- | :--- | :--- |
| 1 | Boolean getter | Yes | View-model or manager property |
| 2 | Plist / `UserDefaults` flag | Yes | App preferences plist |
| 3 | Keychain flag | Yes | `SecItemCopyMatching` item |
| 4 | App Group flag | Yes | Shared container plist |
| 5 | Hardcoded expiry | Yes | `__TEXT.__const` epoch or `Date` comparison |
| 6 | StoreKit 1 local receipt | Yes (degrading iOS 14+) | `StoreKit/receipt` ASN.1/DER |
| 7 | StoreKit 2 `VerificationResult` | Partially | `Transaction.currentEntitlements` JWS |
| 8 | Server validation | No | Backend API response |
| 9 | TLS pinning | N/A (transport guard) | `SecTrustEvaluate*`, `Alamofire`, `TrustKit` |
| 10 | Attestation | No | `AppAttest` / `DeviceCheck` |
| 11 | RASP / anti-tamper | N/A (runtime guard) | `ptrace`, `sysctl`, `_dyld_get_image_name` |
| 12 | Third-party SDK | Depends on backend | `RevenueCat`, `Superwall`, `Adapty`, etc. |

## Worked Example

Run a non-destructive recon pass on a decrypted `Foo.app/Foo` binary to locate candidate gates and check whether `isPro` is inlined:

```bash
# 1. Inspect IPA contents and Info.plist without extracting the archive
unzip -l target.ipa | head -50
plutil -p <(unzip -p target.ipa 'Payload/*.app/Info.plist') | head -80

# 2. Check linked frameworks (StoreKit, DeviceCheck, RevenueCat, Alamofire)
otool -L Foo.app/Foo | sed 's/(.*//'

# 3. Search Swift symbols and strings for entitlement indicators
nm -arch arm64 -j Foo.app/Foo | grep '^_\$s' | swift-demangle | grep -iE 'isPro|isPremium|entitle|hasSub'
strings -a Foo.app/Foo | grep -iE 'verifyReceipt|entitlement|appStoreReceiptURL'

# 4. Disassemble the candidate getter to check for inlining
otool -tV -arch arm64 Foo.app/Foo | grep -A6 '_$s6FooApp9AppModelC5isProSbvg'
```

If `otool -tV` shows `ldrb w8, [x0, #0x28]; and w0, w8, #1; ret` and callers branch to `_$s6FooApp9AppModelC5isProSbvg`, the getter is a real hookable symbol. If `nm` lists it but no `bl` targets it in `otool -tV`, it was inlined; move one abstraction level higher.

## Verify It Yourself

Run the following two checks against a sample binary (or your own test app):

1. `unzip -p target.ipa 'Payload/*.app/Info.plist' | plutil -p -` prints a dictionary containing `CFBundleIdentifier` and `CFBundleExecutable`.
2. `codesign -d --entitlements :- Foo.app/Foo` displays the embedded entitlements; verify whether `com.apple.security.application-groups` or `keychain-access-groups` are present before planning any re-sign.

## Exercise

Given the following recon output from a target binary `NotePro.app/NotePro`:

- `otool -L` lists `/System/Library/Frameworks/StoreKit.framework/StoreKit` and `/System/Library/Frameworks/DeviceCheck.framework/DeviceCheck`.
- `strings -a` shows `https://api.notepro.example/v2/entitlements` and `"jws"`.
- Intercepting the network request with a proxy causes the app to reject the entitlement check even when the response JSON is modified.

Using the five-question triage from the [Module 13 Overview](README.md), classify this target and state what outcome a client-side tweak can realistically achieve.

<details>
<summary>Solution</summary>

1. **Question 1 check:** `otool -L` includes `DeviceCheck` (which hosts `DCAppAttestService` on iOS 14+) **and** the gate fails when the entitlement call is intercepted.
2. **Classification:** Class 8 (Server validation) + Class 10 (Attestation), with Class 7 (StoreKit 2 JWS).
3. **Expected outcome:** Stop at Question 1. A client-side tweak can at best achieve a **partial result** (local UI state unlocked until the next server check or nonce-bound attestation challenge fails).

</details>

## Troubleshooting

- **`plutil -p` errors on `Info.plist`:** Check the glob path inside the `.ipa` with `unzip -l target.ipa`; some archives wrap bundles in a non-standard directory or contain nested `.appex` plugins.
- **`nm` prints almost nothing:** Release binaries strip local symbols; rely on `dsdump`, `__TEXT.__cstring`, and `__DATA.__objc_classlist` instead.

## Further Reading

- [Lesson 02: Local State Entitlement Overrides](02-local-state-entitlement-overrides.md): hook Swift `Bool` getters, byte offsets, `NSUserDefaults`, and Keychain lookups.
- [iOS Architecture](../../docs/ios-architecture.md): Mach-O segments, TXM memory protections, and sandbox boundaries.
- [Swift Runtime](../../docs/swift-runtime.md): why whole-module optimization inlines small getters.
- [Runtime Instrumentation](../../docs/runtime-instrumentation.md): dynamic inspection with Frida and `fishhook`.
- [Development Tools](../../resources/development-tools.md): installable static and runtime analysis tools.
- [Glossary](../../docs/glossary.md): definitions for FairPlay, PAC, TXM, and entitlements.

---

← Previous: [Module 13 Overview](README.md) · Next: [Lesson 02: Local State Entitlement Overrides](02-local-state-entitlement-overrides.md) →
