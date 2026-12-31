[Home](../../README.md) › [Tutorials](../README.md) › [Module 13](README.md) › **Lesson 05**

# Lesson 05: StoreKit 2, SDKs, and Network Interception

## Objective

- Analyse StoreKit 2's `VerificationResult<Transaction>` and explain why targeting the app's async wrapper is more reliable than hooking `currentEntitlements` directly.
- Neutralise common TLS pinning stacks (`SecTrustEvaluateWithError`, `Alamofire`, `TrustKit`, `NSPinnedDomains`) to inspect entitlement traffic.
- Apply MITM response rewriting (including `ETag` stripping) and identify hook points across major subscription SDKs (`RevenueCat`, `Superwall`, `Adapty`, `Purchasely`, `Qonversion`, `Glassfy`, and remote config).

## Prerequisites

- [Lesson 04: Entitlement Tool Anatomy — Satella](04-satella-anatomy-and-observer-indirection.md)
- [Tutorial 10: Debugging](../10-debugging/README.md)

## Concept Explanation

### 1. StoreKit 2 Surface

StoreKit 2 delivers a `VerificationResult<Transaction>`:

```swift
public enum VerificationResult<SignedType> {
    case unverified(SignedType, VerificationResult<SignedType>.VerificationError?)
    case verified(SignedType, SignedData)
}
```

Each `Transaction` carries `expirationDate`, `productID`, `originalID`, `purchaseDate`, `isUpgraded`, and `signedData: Data` (an Apple-signed JWS).

- `Transaction.currentEntitlements` is a `static` `AsyncSequence` whose Swift async entry point uses an `AsyncFunctionPointer` struct, which is brittle to hook directly with Jinx or `MSHookFunction`.
- `Transaction.expirationDate` (`_$s8StoreKit11TransactionV14expirationDate10Foundation0E0VSgvg`) uses an indirect return for `Optional<Date>` (16-byte payload).
- **Practical target:** Hook the app's own wrapper (e.g., `isSubscribed() async -> Bool`) rather than StoreKit 2 internals.

### 2. TLS Pinning Neutralisation

Before inspecting entitlement API calls with `mitmproxy` or `Egern`, identify pinning via `otool -L | grep -iE 'trustkit|alamofire'`, `strings | grep -E 'sha256/|pin'`, and `Info.plist` (`NSAppTransportSecurity > NSPinnedDomains`).

Layered neutralisation:
1. `objection -g com.target.app explore` → `ios sslpinning disable` (handles common Objective-C paths).
2. `SSL Kill Switch 3` (platform-level `SecureTransport` and `NSURLSession` hooks).
3. Frida hooks for `SecTrustEvaluate` / `SecTrustEvaluateWithError`, `Alamofire` (`ServerTrustEvaluating` `- evaluate(_:forHost:)`), and `TrustKit` (`+ [TrustKit isTrustKitInitialized]` → `NO`, or `- [TSKPinningValidator evaluateTrust:forHostname:]` → `{0, nil}`).
4. Remove `NSPinnedDomains` from `Info.plist` when re-signing declarative pins.

### 3. MITM Route & Cache Poisoning

Install and trust the proxy CA (`Settings > General > About > Certificate Trust Settings`). In `AutoRC`-style MITM rewrites (used in on-device proxies like `Egern`, `Quantumult X`, `Surge`, or `Loon`, as well as `mitmproxy`), intercepting `RevenueCat`'s `/v1/subscribers/{app_user_id}` and rewriting `subscriber.entitlements.premium` and `subscriber.subscriptions` grants local active status while the proxy is active. The same endpoints apply to `macOS` and Catalyst builds, though Universal Purchase apps reconcile against the Mac App Store receipt independently.

To prevent `304 Not Modified` responses from reverting to a cached body, strip `ETag` and `If-None-Match` headers. Blocking `buy.itunes.apple.com` and `sandbox.itunes.apple.com` prevents StoreKit from reconciling simulated transactions. Note that apps can detect proxies via `CFNetworkCopySystemProxySettings` or `NWPathMonitor`.

### 4. Third-Party SDK Summary

| SDK | Detection | Local Truth Source | Primary Hook / Route | Offline Viable |
| :--- | :--- | :--- | :--- | :--- |
| **RevenueCat** | `RCPurchases`, `api.revenuecat.com` | `CustomerInfo` cache | `-[RCEntitlementInfo isActive]` + `-[RCEntitlementInfos active]` | Partial (until foreground refetch) |
| **Superwall** | `SuperwallKit`, `PaywallViewController` | `Superwall.shared.subscriptionStatus` | `-[Superwall registerPlacement:params:handler:]` | UI yes; server no |
| **Adapty** | `Adapty`, `adapty.io` | `AdaptyProfile.accessLevels` | `-[AdaptyProfileAccessLevel isActive]` + `accessLevels` | Partial (cache) |
| **Purchasely** | `PLYProduct`, `purchasely.io` | Webview plan JSON | Block `purchasely.io` / rewrite plan JSON | Low |
| **Qonversion** | `Qonversion`, `QNEntitlement` | `Qonversion.Entitlements` | `-[QNEntitlement isActive]` + entitlements dict | Partial |
| **Glassfy** | `Glassfy`, `GYPermissions` | `GYPermissions` | Permission getter (SDK largely wound down) | Low |
| **Remote Config** | `FIRRemoteConfig`, `LDClient`, `StatsigClient` | Cached flag dictionary | `configValueForKey:` / `boolVariationForKey:defaultValue:` / `checkGate:` | Yes (until refresh) |

## Worked Example

### RevenueCat Dual Hook (Logos)

Hooking `isActive` alone breaks callers that iterate `RCEntitlementInfos.active`. Hook both:

```logos
%hook RCEntitlementInfo
- (BOOL)isActive {
    return YES;
}
%end

%hook RCEntitlementInfos
- (NSDictionary *)active {
    NSDictionary *origDict = %orig;
    if (origDict.count > 0) {
        return origDict;
    }
    return @{ @"premium": [[%c(RCEntitlementInfo) alloc] init] };
}
%end
```

### Frida `SecTrustEvaluateWithError` Neutralisation

```javascript
['SecTrustEvaluate', 'SecTrustEvaluateWithError'].forEach(function (name) {
  var fn = Module.findExportByName('Security', name);
  if (!fn) return;
  Interceptor.replace(fn, new NativeCallback(function (trust, err) {
    return 1; // kSecTrustResultProceed / true
  }, name.endsWith('Error') ? 'bool' : 'int', ['pointer', 'pointer']));
});
```

### MITM Rewrite Script (`RevenueCat` + `ETag` Strip)

```javascript
let body = JSON.parse($response.body);
if (body.subscriber) {
  body.subscriber.entitlements = body.subscriber.entitlements || {};
  body.subscriber.entitlements.premium = {
    expires_date: "2100-01-01T00:00:00Z",
    purchase_date: "2020-01-01T00:00:00Z",
    product_identifier: "premium_lifetime",
    is_sandbox: false
  };
}
delete $response.headers["etag"];
delete $response.headers["ETag"];
$done({ body: JSON.stringify(body) });
```

## Verify It Yourself

Check whether a target app uses StoreKit 2 and declarative TLS pinning in one command:

```bash
otool -L Foo.app/Foo | grep -E 'StoreKit|Alamofire|TrustKit'
plutil -p Foo.app/Info.plist | grep -A5 'NSPinnedDomains'
```

## Exercise

An app uses `RevenueCat` (`Purchases.framework`). You hook `-[RCEntitlementInfo isActive]` to return `YES`, yet the app's paywall remains locked because the view model checks `customerInfo.entitlements.active.isEmpty`. Why does this happen, and what second hook resolves it?

<details>
<summary>Solution</summary>

1. **Cause:** `RCEntitlementInfos.active` filters the underlying entitlement dictionary to entries whose `isActive` is true, or returns an empty dictionary when no entitlement object exists in `CustomerInfo` yet.
2. **Fix:** Also hook `-[RCEntitlementInfos active]` so that when `%orig` returns an empty dictionary, it returns a dictionary containing your target entitlement key (e.g., `@{ @"premium": [[%c(RCEntitlementInfo) alloc] init] }`).

</details>

## Troubleshooting

- **Proxy shows no HTTPS traffic despite CA trust:** The app uses TLS pinning (`Alamofire`, `TrustKit`, `NSPinnedDomains`, or a custom BoringSSL `SSL_CTX`).
- **Entitlement reverts after foregrounding:** `RevenueCat` / `Adapty` re-fetches on `applicationDidBecomeActive` or `logIn`; combine hooks with endpoint blocking if offline mode is tolerated.

## Further Reading

- [Lesson 06: Capstone Lab — StoreKit 2 + Server Validation + Pinning](06-capstone-lab-storekit2-server-pinning.md): walk through a hybrid StoreKit 2 + server + `AppAttest` case.
- [Lesson 07: Limits & Server-Authoritative Design](07-limits-and-server-authoritative-design.md): see why signed responses and hardware nonces hold off client overrides.
- [Debugging Guide](../../docs/debugging.md): inspect live traffic, logs, and `.ips` crash reports.
- [Runtime Instrumentation](../../docs/runtime-instrumentation.md): hook SSL/TLS validation routines with Frida and ElleKit.
- [Development Tools](../../resources/development-tools.md): `mitmproxy`, `Egern`, `objection`, and `SSL Kill Switch 3`.

---

← Previous: [Lesson 04: Satella Anatomy](04-satella-anatomy-and-observer-indirection.md) · [Module 13 Overview](README.md) · Next: [Lesson 06: Capstone Lab](06-capstone-lab-storekit2-server-pinning.md) →
