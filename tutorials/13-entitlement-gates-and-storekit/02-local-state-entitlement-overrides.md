[Home](../../README.md) › [Tutorials](../README.md) › [Module 13](README.md) › **Lesson 02**

# Lesson 02: Local State Entitlement Overrides

## Objective

- Override local entitlement checks across Objective-C/Swift boolean getters, `NSUserDefaults`/plist files, Keychain items, App Group containers, `@Published` SwiftUI properties, and wall/monotonic clock comparisons.
- Avoid common failure modes: constructor ordering traps, Keychain ACL mismatches after re-signing, `@Published` silent writes, and `Swift.Date` reading CoreFoundation time instead of calling `NSDate`.

## Prerequisites

- [Lesson 01: Gate Recon, Binary Layout, and Triage](01-recon-and-gate-taxonomy.md)
- [Tutorial 06: Method Hooking](../06-method-hooking/README.md)

## Concept Explanation

When triage confirms that an entitlement gate reads solely from on-device state (Classes 1–5), you have six primary mechanisms to evaluate:

### 1. Boolean Getters (Logos, Frida, and Byte Patches)

- **Logos:** Hook the Objective-C selector (`- (BOOL)isPro { return YES; }`).
- **Frida:** Attach to `ObjC.classes.AppModel['- isPro'].implementation` and replace the return value in `onLeave` with `ptr(1)`.
- **arm64 Byte Patch:** When a non-inlined Swift or C getter is located at a known offset, overwrite the first two instructions with `mov w0, #1; ret` (`20 00 80 52 c0 03 5f d6`).

### 2. `NSUserDefaults` and Plist Files

Setting a key in `%ctor` works only if the app reads `NSUserDefaults` after your dylib loads. If the app reads inside `+load`, `%ctor` runs too late; hook `-[NSUserDefaults boolForKey:]` and `-[NSUserDefaults objectForKey:]` on the read side instead. Apps may also overwrite the plist on exit, so `plutil -replace` can set the on-disk preference directly for testing.

### 3. Keychain (`SecItemCopyMatching`)

Keychain items are queried via `SecItemCopyMatching(CFDictionaryRef query, CFTypeRef *result)`. Hook the app's own wrapper (such as `- (BOOL)keychainFlagForKey:`) whenever one exists, because `Security.framework` is shared across the process and `SecItemCopyMatching` callers expect varying return shapes (`NSData`, `NSDictionary`, etc.).

> [!IMPORTANT]
> Re-signing an app with a different Team ID changes its `application-identifier` and breaks `keychain-access-groups` ACLs; the re-signed app cannot read original Keychain items.

### 4. App Groups

Shared containers (`/var/mobile/Containers/Shared/AppGroup/<UUID>/`) store trial timestamps or entitlement plists shared with widgets (`.appex`). Calling `containerURLForSecurityApplicationGroupIdentifier:` returns `nil` if `com.apple.security.application-groups` is missing from the binary's entitlements. Always log the returned URL.

### 5. `@Published` Properties in SwiftUI

`@Published var isPro` compiles to a `Published<Bool>` wrapper that notifies SwiftUI via `objectWillChange`. Forcing a getter alone does not trigger a view re-render, and `setValue:forKey:` writes the underlying storage without publishing. Call the app's own setter or swizzle the `Published` wrapper's `wrappedValue` setter.

### 6. Expiry and Clock Comparisons

- **Hardcoded epoch in `__TEXT.__const`:** Convert target timestamps to 8-byte little-endian hex and scan with Frida `Memory.scanSync`.
- **`Date()` in Swift:** Does **not** call `+[NSDate date]`; it calls `CFAbsoluteTimeGetCurrent()` (and uptime trials call `mach_absolute_time()` / `clock_gettime_nsec_np()`). Note that setting wall-clock hooks to year 2100 breaks TLS certificate validation.

### 7. arm64 Patch Recipes, `arm64e` PAC, and `_TtC` / UI Gates

- **Common arm64 patch encodings** (verify with `echo 'mov w0, #1; ret' | llvm-mc -arch=arm64 -show-encoding`):
  - Return `true`: `mov w0, #1; ret` (`20 00 80 52 C0 03 5F D6`)
  - Return `false` / `0`: `mov w0, #0; ret` (`00 00 80 52 C0 03 5F D6`)
  - Return `nil` pointer: `mov x0, #0; ret` (`00 00 80 D2 C0 03 5F D6`)
  - `nop`: `1F 20 03 D5`; conditional branch `cbz x0, target` → unconditional `b target` (±128 MB range).
- **`arm64e` PAC rules:** `MSHookFunction` and [ElleKit](../../docs/jailbreak-architecture.md) sign replacement pointers automatically. When patching a `__DATA` function-pointer slot manually, sign with `ptrauth_sign_unauthenticated(ptr, ptrauth_key_function_pointer, 0)`. Never insert `ret` *before* a function prologue if the epilogue restores `sp`.
- **The `_TtC` limit:** Logos `%hook` cannot target Swift-only classes (`_TtC6FooApp9AppModel`). Workarounds in order: (1) hook an inherited Objective-C superclass method, (2) `MSHookMessageEx` on an `@objc` selector, (3) `MSHookFunction` on the Swift symbol address, or (4) byte-patch the address.
- **Paywall UI suppression:** Dismissing `PaywallViewController` in `viewDidLoad` is noisier than hooking the view model's `shouldShowPaywall` getter to `NO`. For SwiftUI `.fullScreenCover(isPresented: $showPaywall)` where `@State` has no getter symbol, patch the decision function that sets the binding.

## Worked Example

Combining a `NSUserDefaults` read/write hook with a `CFAbsoluteTimeGetCurrent` hook for a local trial gate:

```logos
#import <Foundation/Foundation.h>
#import <substrate.h>

static double (*orig_cfnow)(void);
static double my_cfnow(void) {
    // Fixed CFAbsoluteTime (2025-01-01T00:00:00Z relative to 2001-01-01)
    return 757382400.0;
}

%hook NSUserDefaults
- (BOOL)boolForKey:(NSString *)key {
    if ([key isEqualToString:@"isPremium"]) {
        return YES;
    }
    return %orig;
}

- (id)objectForKey:(NSString *)key {
    if ([key isEqualToString:@"premiumExpiry"]) {
        return [NSDate distantFuture];
    }
    return %orig;
}
%end

%ctor {
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    [defaults setBool:YES forKey:@"isPremium"];
    [defaults setObject:[NSDate distantFuture] forKey:@"premiumExpiry"];
    [defaults synchronize];

    MSHookFunction((void *)CFAbsoluteTimeGetCurrent, (void *)my_cfnow, (void **)&orig_cfnow);
}
```

For an arm64 non-inlined getter at offset `0x10001a3f0` (TXM-safe COW remap):

```c
#include <mach/mach.h>
#include <mach-o/dyld.h>
#include <libkern/OSCacheControl.h>
#include <string.h>

static void patch_bytes(void *addr, const uint8_t *bytes, size_t len) {
    vm_address_t page = (vm_address_t)addr & ~(PAGE_SIZE - 1);
    vm_size_t size = ((vm_address_t)addr + len) - page;
    vm_protect(mach_task_self(), page, size, FALSE, VM_PROT_READ | VM_PROT_WRITE | VM_PROT_COPY);
    memcpy(addr, bytes, len);
    sys_icache_invalidate(addr, len);
    vm_protect(mach_task_self(), page, size, FALSE, VM_PROT_READ | VM_PROT_EXECUTE);
}
```

## Verify It Yourself

Generate the 8-byte little-endian representation of three candidate trial timestamps to prepare a `__TEXT.__const` scan:

```bash
python3 - <<'EOF'
import struct
for t in (1735689600, 1767225600, 1798761600):
    print(t, struct.pack('<Q', t).hex(' '))
EOF
```

Verify that the output prints three 8-byte hex sequences in little-endian order (`00 10 75 67 00 00 00 00`, etc.).

## Exercise

An app stores its entitlement flag in `SecItemCopyMatching` under service `"com.example.notes.entitlement"` and also checks `-[AppModel isPro]`. After re-signing the app for sideload testing, `SecItemCopyMatching` returns `errSecItemNotFound`. Write a `MSHookFunction` wrapper for `SecItemCopyMatching` that synthesises an `errSecSuccess` result only when `errSecItemNotFound` occurs, and explain one reason why hooking the app's own wrapper is safer.

<details>
<summary>Solution</summary>

```objc
#import <Security/Security.h>
#import <substrate.h>

static OSStatus (*orig_copy)(CFDictionaryRef, CFTypeRef *);

static OSStatus my_copy(CFDictionaryRef query, CFTypeRef *out) {
    OSStatus status = orig_copy(query, out);
    if (status == errSecItemNotFound) {
        NSDictionary *result = @{
            (__bridge id)kSecValueData: [@"1" dataUsingEncoding:NSUTF8StringEncoding],
            (__bridge id)kSecAttrAccount: @"premium"
        };
        if (out) {
            *out = CFBridgingRetain(result);
        }
        return errSecSuccess;
    }
    return status;
}

%ctor {
    MSHookFunction((void *)SecItemCopyMatching, (void *)my_copy, (void **)&orig_copy);
}
```

**Why the app's wrapper is safer:** `SecItemCopyMatching` is a system-wide `Security.framework` C function called by TLS, system libraries, and unrelated app features with different `kSecReturnData` / `kSecReturnAttributes` expectations. Returning a fixed `NSDictionary` for every missing Keychain lookup can break unrelated callers.

</details>

## Troubleshooting

- **`containerURLForSecurityApplicationGroupIdentifier:` returns `nil`:** Ensure `com.apple.security.application-groups` is present in the re-signed entitlements.
- **`+[NSDate date]` hook has no effect in Swift:** Hook `CFAbsoluteTimeGetCurrent` instead, as `Swift.Date` reads CoreFoundation/Mach time directly.

## Further Reading

- [Lesson 03: StoreKit 1 & Receipt Synthesis](03-storekit1-and-receipt-synthesis.md): instrument `SKPaymentQueue`, transactions, and local ASN.1/DER receipts.
- [Objective-C Runtime](../../docs/objective-c-runtime.md): `class_getInstanceMethod`, `objc_msgSend`, and selector lookup rules.
- [Swift Runtime](../../docs/swift-runtime.md): handling inlined Swift getters and `@Published` wrappers.

---

← Previous: [Lesson 01: Gate Recon](01-recon-and-gate-taxonomy.md) · [Module 13 Overview](README.md) · Next: [Lesson 03: StoreKit 1](03-storekit1-and-receipt-synthesis.md) →
