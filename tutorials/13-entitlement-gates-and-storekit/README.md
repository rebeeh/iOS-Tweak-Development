[Home](../../README.md) › [Tutorials](../README.md) › **Module 13: Entitlement Gates & StoreKit Analysis**

# Tutorial 13: Entitlement Gates & StoreKit Analysis

**Estimated time:** 4.5 hours (7 lessons + capstone lab)  
**Level:** Advanced  
**Prerequisites:** [Tutorial 06: Method Hooking](../06-method-hooking/README.md), [Tutorial 07: Runtime Inspection](../07-runtime-inspection/README.md), [Tutorial 08: Swift Interoperability](../08-swift-interoperability/README.md), [Tutorial 10: Debugging](../10-debugging/README.md), [Tutorial 12: Advanced Project Organization](../12-advanced-project-organization/README.md)

---

## Learning Outcomes

By the end of this module, you will be able to:

1. Classify an application's entitlement gate using static Mach-O inspection and a five-question triage before writing any hook.
2. Override local entitlement storage (`Bool` getters, `NSUserDefaults`, Keychain, App Groups, `@Published` SwiftUI state, and monotonic/wall-clock checks) while accounting for inlining and re-signing ACLs.
3. Instrument StoreKit 1 (`SKPaymentQueue`, `SKPaymentTransaction`, `SKProduct`) and construct ASN.1/DER receipt payloads for local validation paths.
4. Dissect the architecture of a multi-hook Swift entitlement tool (`Satella`, `emt` branch), including `@_cdecl("jinx_entry")`, `@convention(c)` signatures, and `SatellaObserver` indirection.
5. Analyse StoreKit 2 (`VerificationResult<Transaction>`, `currentEntitlements` JWS), TLS pinning neutralisation, MITM response rewriting, and third-party subscription SDKs (`RevenueCat`, `Superwall`, `Adapty`, `Purchasely`, `Qonversion`, `Glassfy`, remote config).
6. Execute a realistic StoreKit 2 + server validation + pinning lab and identify exactly why client-side techniques reach a partial result against server-authoritative architectures and `AppAttest` / `DeviceCheck`.

---

## Entitlement Gate Decision Tree

![Entitlement Gate Decision Tree](../../diagrams/entitlement-gate-decision-tree.png)

<details>
<summary>Mermaid source &amp; full storage breakdown</summary>

```mermaid
flowchart TD
    A["Gate located"] --> B{"Client or server decides?"}
    B -->|Pure client| C{"Truth stored where?"}
    C -->|Bool / ivar / property| C1["Force getter or patch byte"]
    C -->|UserDefaults / plist| C2["Write key + hook reader"]
    C -->|Keychain| C3["Hook SecItemCopyMatching"]
    C -->|App Group| C4["Write shared plist"]
    C -->|Hardcoded date| C5["Patch const / hook Date"]
    C1 & C2 & C3 & C4 & C5 --> D["Works offline, survives until re-fetch"]
    B -->|"StoreKit 1 receipt, local check"| E{"Signature verified locally?"}
    E -->|No| E1["Construct receipt JSON / DER"]
    E -->|Yes, SecKeyVerifySignature| E2["Hook verify -> YES"]
    E1 & E2 --> F["Works, degrades on iOS 14+"]
    B -->|StoreKit 2 JWS| G{"Who verifies?"}
    G -->|Client only| G1["Hook getter / patch expiration"]
    G -->|Server re-validates| G2["Partial: UI unlocks, server disagrees"]
    B -->|Server-authoritative| H{"Attestation?"}
    H -->|No| H1["MITM + body rewrite"]
    H -->|Yes, App Attest| H2["Partial at best"]
    H1 --> I{"Response signed?"}
    I -->|No| I1["Works while proxy active"]
    I -->|Yes| I2["Fails unless re-signed"]
```

</details>

---

## Module Map

| # | Lesson | Techniques Covered | Est. Time |
| :-: | :--- | :--- | :-: |
| 01 | [Gate Recon, Binary Layout, and Triage](01-recon-and-gate-taxonomy.md) | IPA/Mach-O layout, FairPlay, TXM/PAC, Swift `Bool` compilation, 5-question triage | 35 min |
| 02 | [Local State Entitlement Overrides](02-local-state-entitlement-overrides.md) | Boolean getters, arm64 byte patches, `NSUserDefaults`, Keychain, App Groups, `@Published`, clock hooks | 45 min |
| 03 | [StoreKit 1 & Receipt Synthesis](03-storekit1-and-receipt-synthesis.md) | `SKPaymentQueue`, `SKPaymentTransaction`, `restoreCompletedTransactions`, ASN.1/DER receipts, `SecKeyVerifySignature` | 40 min |
| 04 | [Entitlement Tool Anatomy: Satella](04-satella-anatomy-and-observer-indirection.md) | `Jinx` `@_cdecl`, `@convention(c)` hooks, `SatellaObserver` indirection, `URLHook`, `DyldHook`, jailed packaging | 45 min |
| 05 | [StoreKit 2, SDKs, and Network Interception](05-storekit2-sdk-and-mitm-routes.md) | `VerificationResult`, TLS pinning neutralisation, MITM + `ETag` stripping, RevenueCat/Superwall/Adapty/Remote Config | 45 min |
| 06 | [Capstone Lab: StoreKit 2 + Server Validation + Pinning](06-capstone-lab-storekit2-server-pinning.md) | End-to-end lab ending in a **partial** result when server re-validates JWS + `AppAttest` | 35 min |
| 07 | [Limits & Server-Authoritative Design](07-limits-and-server-authoritative-design.md) | Server-authoritative entitlements, `AppAttest`/`DeviceCheck` nonces, `currentEntitlements` JWS, RASP overview | 25 min |

---

## Five-Question Pre-Analysis Triage

Before writing any tweak code, answer these five questions in order and stop at the first "yes":

1. Does `otool -L` show `DeviceCheck` or `AppAttest` and does the gate fail when you intercept the entitlement call? Expect a partial result at best (Lesson 07).
2. Is the entitlement response body signed (JWS, CMS, or HMAC header)? The server or client verifier will reject unsigned edits; expect a partial result (Lessons 05–06).
3. Does the app re-fetch entitlements on every foreground **and** on a timer? Patch both the cache and the reader/network path, or expect state reversion.
4. Does the gate live behind `Task { await ... }` on a Swift `static` async property? Hooking the raw `AsyncFunctionPointer` is brittle; target the app's own wrapper method (Lesson 05).
5. Is there a plain `Bool` getter in a view model? Start there first (Lesson 02).

> [!NOTE]
> *Version scope:* Examples target modern rootless iOS (iOS 15–26, `arm64`/`arm64e`, [ElleKit](../../docs/jailbreak-architecture.md), [Theos](../../docs/theos-architecture.md) 4.x, Frida 17.x, Jinx 1.3.x). Version-dependent or unverified behaviors are marked inline.
>
> *Authorized Research & Licensing:* All material in this module is governed by the repository's [MIT License](../../LICENSE) and [Security Policy](../../SECURITY.md), and is intended solely for authorized security research, defensive engineering, and testing applications you own or have explicit permission to audit. Referenced third-party open-source projects (such as `Satella`, AGPL-3.0) remain subject to their respective upstream licenses.

## Reference Guides & Tools

- [Glossary](../../docs/glossary.md): definitions for `App Attest`, `FairPlay`, `Jinx`, `JWS`, `RASP`, `StoreKit 1 / StoreKit 2`, and `TXM`.
- [Development & Inspection Tools](../../resources/development-tools.md): `Jinx`, `insert_dylib`, `optool`, `TrollStore`, `TrollFools`, `LiveContainer`, `frida-ios-dump`, `bagbak`, `objection`, `mitmproxy`, `Egern`, and `SSL Kill Switch 3`.
- [iOS Architecture](../../docs/ios-architecture.md): Mach-O, code signing, entitlements, and sandbox boundaries.
- [Swift Runtime](../../docs/swift-runtime.md): Swift dispatch, mangling, and Orion.
- [Runtime Instrumentation](../../docs/runtime-instrumentation.md): Frida, `fishhook`, and security mechanisms.
- [Packaging](../../docs/packaging.md): filter `.plist` files and `.deb` packaging.

---

← Previous: [Tutorial 12: Advanced Project Organization](../12-advanced-project-organization/README.md) · [Tutorials Index](../README.md) · Next: [Lesson 01: Gate Recon & Triage](01-recon-and-gate-taxonomy.md) →
