[Home](../../README.md) › [Tutorials](../README.md) › [Module 13](README.md) › **Lesson 03**

# Lesson 03: StoreKit 1 & Receipt Synthesis

## Objective

- Instrument StoreKit 1 classes (`SKPaymentQueue`, `SKProduct`, `SKPaymentTransaction`) to simulate a completed purchase state.
- Parse and construct ASN.1/DER receipt attribute payloads (`Bundle.main.appStoreReceiptURL`) and hook local `SecKeyVerifySignature` checks.
- Identify why StoreKit 1 receipt synthesis degrades on iOS 14+ and fails against server-side `/verifyReceipt` validation.

## Prerequisites

- [Lesson 02: Local State Entitlement Overrides](02-local-state-entitlement-overrides.md)
- [Tutorial 06: Method Hooking](../06-method-hooking/README.md)

## Concept Explanation

### 1. StoreKit 1 Purchase Surface

In StoreKit 1, an application checks `[SKPaymentQueue canMakePayments]`, fetches `SKProduct` metadata, adds a payment to `[SKPaymentQueue defaultQueue]`, and observes `SKPaymentTransaction` state transitions via `SKPaymentTransactionObserver`.

To simulate a completed local purchase:

- `+[SKPaymentQueue canMakePayments]` returns `YES`.
- `-[SKProduct price]` / `priceLocale` can be overridden if desired.
- `-[SKPaymentTransaction transactionState]` returns `SKPaymentTransactionStatePurchased`.
- `-[SKPaymentTransaction transactionIdentifier]` returns a valid UUID string, `error` returns `nil`, and `transactionDate` returns `[NSDate date]`.
- `-[SKPaymentQueue restoreCompletedTransactions]` must be accounted for so restoring does not overwrite simulated state with an empty real history.

> [!NOTE]
> *Observer pitfall:* When the app calls `finishTransaction:` on a simulated transaction that `SKPaymentQueue` did not originate, the real queue can throw `NSInvalidArgumentException`. Lesson 04 covers the observer-indirection pattern used to prevent this.

### 2. StoreKit 1 Receipt Anatomy

When an app checks `Bundle.main.appStoreReceiptURL` (`<Data>/StoreKit/receipt`), it reads a PKCS#7 / DER-encoded container. Apple's documented ASN.1 attribute types are:

| Attribute Type | Meaning |
| :-: | :--- |
| `2` | Bundle identifier (`CFBundleIdentifier`) |
| `3` | Bundle version (`CFBundleVersion`) |
| `4` | Opaque value |
| `5` | SHA-1 hash (GUID + opaque + bundle ID) |
| `12` | Receipt creation date |
| `17` | In-app purchase array |
| `19` | Original application version |
| `21` | Receipt expiration date |

Inside each attribute `17` element: `1701` (quantity), `1702` (product identifier), `1703` (transaction identifier), `1704` (original transaction identifier), `1705` (purchase date), `1706` (original purchase date), `1709` (cancellation date), `1712` (expires date).

### 3. Local Signature Verification vs. iOS 14+ Drift

If the app parses only the DER payload (`in_app` / `1702` product IDs), a DER body without a valid Apple PKCS#7 signature suffices. If the app calls `SecKeyVerifySignature` locally, hooking `SecKeyVerifySignature` to return `YES` neutralises the local signature check.

**Version note:** On iOS 14+, Apple changed the on-device receipt layout so legacy generated receipts often lack expected `creation_date` / `original_application_version` fields. Any app that posts the receipt to a backend calling Apple's `/verifyReceipt` will reject a locally constructed receipt.

## Worked Example

### Logos Hooks for StoreKit 1 + `SecKeyVerifySignature`

```logos
#import <StoreKit/StoreKit.h>
#import <Security/Security.h>
#import <substrate.h>

%hook SKPaymentQueue
+ (BOOL)canMakePayments {
    return YES;
}

- (void)restoreCompletedTransactions {
    %orig;
    [[NSNotificationCenter defaultCenter] postNotificationName:@"SKRestoreDone" object:nil];
}
%end

%hook SKPaymentTransaction
- (SKPaymentTransactionState)transactionState {
    return SKPaymentTransactionStatePurchased;
}

- (NSString *)transactionIdentifier {
    return [[NSUUID UUID] UUIDString];
}

- (NSError *)error {
    return nil;
}

- (NSDate *)transactionDate {
    return [NSDate date];
}
%end

static BOOL (*orig_verify)(SecKeyRef, SecKeyAlgorithm, CFDataRef, CFDataRef, CFErrorRef *);
static BOOL my_verify(SecKeyRef key, SecKeyAlgorithm alg, CFDataRef data, CFDataRef sig, CFErrorRef *err) {
    return YES;
}

%ctor {
    MSHookFunction((void *)SecKeyVerifySignature, (void *)my_verify, (void **)&orig_verify);
}
```

### DER Receipt Payload Shape (Python `asn1crypto`)

Always read `CFBundleIdentifier` and `CFBundleVersion` from the target's `Info.plist` rather than hardcoding them, because bundle ID mismatches cause immediate local validation failure:

```python
from asn1crypto import cms, core

def build_in_app_set(product_ids):
    return cms.SetOf([
        cms.CMSAttribute({'type': 1702, 'values': [core.Any(pid)]})
        for pid in product_ids
    ]).dump()
```

## Verify It Yourself

Inspect a real StoreKit receipt's ASN.1 structure before writing or debugging any parser:

```bash
openssl asn1parse -inform DER -in receipt -i | head -40
```

Confirm that the output decodes nested `SEQUENCE` and `SET` structures with integer attribute tags (`2`, `3`, `17`, etc.).

## Exercise

A 2019-era app checks `Bundle.main.appStoreReceiptURL`, verifies `bundle_id` against `Info.plist`, and checks for product ID `"com.example.pro.unlock"` inside attribute `17` (`1702`). It does not contact a backend server. After installing your receipt hook, the app unlocks on launch, but re-locks as soon as you bump `CFBundleVersion` in `Info.plist` for a test build. Explain why and how to fix it.

<details>
<summary>Solution</summary>

1. **Cause:** Local StoreKit 1 receipt validators compare attribute `2` (`bundle_id`) and attribute `3` (`bundle_version`) inside the DER receipt against `Info.plist`'s `CFBundleIdentifier` and `CFBundleVersion`. Hardcoding the old version causes a mismatch when `Info.plist` changes.
2. **Fix:** Read `[[NSBundle mainBundle] bundleIdentifier]` and `[[NSBundle mainBundle] objectForInfoDictionaryKey:@"CFBundleVersion"]` dynamically at receipt-generation time inside the tweak, rather than hardcoding static values.

</details>

## Troubleshooting

- **App crashes on `finishTransaction:`:** Your tweak is delivering a simulated `SKPaymentTransaction` without intercepting `addTransactionObserver:`. Implement observer indirection (Lesson 04).
- **Receipt hook is completely ignored:** Check `otool -L` and `strings` for `Transaction.currentEntitlements`; the app has migrated to StoreKit 2 (Lesson 05).

## Further Reading

- [Lesson 04: Entitlement Tool Anatomy: Satella](04-satella-anatomy-and-observer-indirection.md): Swift Jinx hooks and mandatory `SatellaObserver` indirection.
- [Lesson 05: StoreKit 2, SDKs, and Network Interception](05-storekit2-sdk-and-mitm-routes.md): `VerificationResult` JWS handling and TLS pinning neutralisation.

---

← Previous: [Lesson 02: Local State Overrides](02-local-state-entitlement-overrides.md) · [Module 13 Overview](README.md) · Next: [Lesson 04: Satella Anatomy](04-satella-anatomy-and-observer-indirection.md) →
