[Home](../README.md) › [Docs](README.md) › **Glossary**

# Glossary of iOS Tweak Development Terms

> [!TIP]
> Terms below link directly to the guides and tutorials where they are explained in depth.

Jump to: [A–E](#terms-a-to-e) · [F–L](#terms-f-to-l) · [M–P](#terms-m-to-p) · [R–Z](#terms-r-to-z)

## Terms A to E

- **AMFI (Apple Mobile File Integrity)**: Kernel/userspace subsystem that enforces code signing and entitlements on iOS ([iOS Architecture](ios-architecture.md)).
- **App Attest (`DCAppAttestService`)**: Apple framework that produces hardware-backed, Apple-signed integrity assertions bound to a server challenge ([Tutorial 13 Lesson 07](../tutorials/13-entitlement-gates-and-storekit/07-limits-and-server-authoritative-design.md)).
- **`arm64` / `arm64e`**: 64-bit ARM architectures. `arm64e` (A12 and newer) adds [Pointer Authentication Codes (PAC)](#terms-m-to-p) ([iOS Architecture](ios-architecture.md)).
- **Bootstrap**: Base Unix userland (`dpkg`, `apt`, `bash`, `coreutils`) installed by a jailbreak. **Procursus** is the modern standard ([Jailbreak Architecture](jailbreak-architecture.md)).
- **Bundle Identifier (`CFBundleIdentifier`)**: Unique reverse-DNS string identifying an app or bundle (e.g., `com.apple.mobilesafari`) ([Targeting Applications](../tutorials/05-targeting-applications/README.md)).
- **`.deb`**: Debian package archive used by `dpkg`, Sileo, and Zebra to install tweaks ([Packaging](packaging.md)).
- **`.dylib`**: Dynamic library ([Mach-O](#terms-m-to-p) `MH_DYLIB`) loaded into a process at runtime ([iOS Architecture](ios-architecture.md)).
- **`dyld`**: Apple's dynamic linker responsible for loading executables and shared libraries ([iOS Architecture](ios-architecture.md)).
- **ElleKit**: Modern open-source tweak injector and hooking library for [rootless](#terms-r-to-z) iOS, used by Dopamine and `palera1n` ([Jailbreak Architecture](jailbreak-architecture.md)).
- **Entitlements**: XML key-value permissions embedded in a binary's code signature ([iOS Architecture](ios-architecture.md)).

## Terms F to L

- **FairPlay**: Apple's App Store binary encryption (`LC_ENCRYPTION_INFO_64` `cryptid = 1`); pages are decrypted on demand by the kernel ([Tutorial 13 Lesson 01](../tutorials/13-entitlement-gates-and-storekit/01-recon-and-gate-taxonomy.md)).
- **`fishhook`**: Library for dynamically rebinding imported C symbols in Mach-O binaries ([Runtime Instrumentation](runtime-instrumentation.md)).
- **Frida**: Dynamic instrumentation toolkit for injecting JavaScript into live processes ([Runtime Instrumentation](runtime-instrumentation.md)).
- **Jinx**: Swift hooking framework targeting Objective-C and `dyld` symbols via `@convention(c)` function pointers ([Tutorial 13 Lesson 04](../tutorials/13-entitlement-gates-and-storekit/04-satella-anatomy-and-observer-indirection.md)).
- **JWS (JSON Web Signature)**: Signed JSON token used by StoreKit 2 (`Transaction.currentEntitlements`) and server entitlement APIs ([Tutorial 13 Lesson 05](../tutorials/13-entitlement-gates-and-storekit/05-storekit2-sdk-and-mitm-routes.md)).
- **`ldid`**: Link Identity Editor; applies ad-hoc code signatures and entitlements on jailbroken iOS/Linux/macOS ([Development Environment](development-environment.md)).
- **Logos**: Theos preprocessor (`logos.pl`) that converts `.x`/`.xm` hooking directives into Objective-C/C++ code ([Logos Fundamentals](logos-fundamentals.md)).

## Terms M to P

- **Mach-O**: Native executable/library binary format on macOS and iOS ([iOS Architecture](ios-architecture.md)).
- **Orion**: Swift DSL for writing jailbreak tweaks in pure Swift within Theos ([Swift Runtime](swift-runtime.md)).
- **PAC (Pointer Authentication Code)**: Cryptographic signature on pointers in `arm64e` to prevent control-flow hijacking ([iOS Architecture](ios-architecture.md)).
- **Preference Bundle**: Settings UI plugin loaded into the iOS Settings app via PreferenceLoader ([Tutorial 09](../tutorials/09-preferences-and-settings/README.md)).

## Terms R to Z

- **RASP (Runtime Application Self-Protection)**: Runtime checks (anti-debug, anti-Frida, jailbreak detection) embedded inside an application ([Runtime Instrumentation](runtime-instrumentation.md)).
- **Rootless**: Jailbreak architecture (iOS 15+) that keeps `/` sealed and places jailbreak files under `/var/jb` ([Rootful vs. Rootless](rootful-vs-rootless.md)).
- **Rootful**: Legacy jailbreak architecture that mounts `/` as read-write ([Rootful vs. Rootless](rootful-vs-rootless.md)).
- **Safe Mode**: Fallback state entered when `SpringBoard` crashes, temporarily disabling tweaks so the user can recover ([Debugging](debugging.md)).
- **Selector (`SEL`)**: Interned C-string identifier for an Objective-C method name ([Objective-C Runtime](objective-c-runtime.md)).
- **SpringBoard**: The iOS system process managing the home screen, lock screen, and app launching ([Jailbreak Architecture](jailbreak-architecture.md#process-injection-targets)).
- **StoreKit 1 / StoreKit 2**: Apple's in-app purchase frameworks; StoreKit 1 uses `SKPaymentQueue` and ASN.1/DER receipts, while StoreKit 2 uses `async`/`await` and Apple-signed JWS `VerificationResult` values ([Tutorial 13](../tutorials/13-entitlement-gates-and-storekit/README.md)).
- **Theos**: Cross-platform Makefile-based build suite for iOS tweaks and tools ([Theos Architecture](theos-architecture.md)).
- **TXM (Trusted Execution Monitor)**: Hardware code-signing monitor on A17+ / iOS 17+ that enforces `__TEXT` page integrity ([iOS Architecture](ios-architecture.md)).

---

← Previous: [Troubleshooting Guide](troubleshooting.md) · [Docs Hub](README.md) · Next: [Tutorials Index](../tutorials/README.md) →
