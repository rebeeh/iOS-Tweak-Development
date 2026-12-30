[Home](../README.md) › [Resources](README.md) › **Development Tools**

# Development & Inspection Tools

## Build & Packaging
- **[Theos](../docs/theos-architecture.md) (`nic.pl`, `logos.pl`)**: Project scaffolding and [Logos](../docs/logos-fundamentals.md) preprocessing.
- **[Jinx](../tutorials/13-entitlement-gates-and-storekit/04-satella-anatomy-and-observer-indirection.md)**: Swift hooking framework for Objective-C and `dyld` symbols on [ElleKit](../docs/jailbreak-architecture.md).
- **`ldid`**: Ad-hoc code signing and entitlements injection ([Development Environment](../docs/development-environment.md#3-packaging--signing-tools)).
- **`dpkg-deb`**: Packaging `.deb` archives for Procursus / Sileo / Zebra ([Packaging](../docs/packaging.md)).
- **`insert_dylib` / `optool`**: Inject `LC_LOAD_DYLIB` commands into Mach-O binaries for non-jailbroken packaging.
- **TrollStore / TrollFools / LiveContainer**: CoreTrust-based permanent app installation, in-place dylib injection, and containerised execution without a jailbreak.

## Static & Mach-O Analysis
- **`otool` / `objdump` / `nm`**: Inspect Mach-O load commands, linked libraries, and symbols ([iOS Architecture](../docs/ios-architecture.md#mach-o-binary-format)).
- **`class-dump` / `dsdump`**: Objective-C and Swift class, protocol, and metadata dumpers.
- **`swift demangle`**: Demangles Swift 5+ symbol names (`_$s...`, see [Swift Runtime](../docs/swift-runtime.md#swift-symbol-mangling)).
- **`ipatool` / `frida-ios-dump` / `bagbak`**: App Store IPA retrieval and runtime [FairPlay](../docs/glossary.md) decryption for authorized analysis.
- **Ghidra / IDA / Hopper**: Disassemblers and decompilers for deep static analysis.

## Dynamic Analysis & Debugging
- **[Frida](../docs/runtime-instrumentation.md#3-frida-on-rootless-ios) (`frida-ps`, `frida-trace`, `frida`) & `objection`**: Live JavaScript instrumentation and mobile runtime exploration over USB.
- **[LLDB + `debugserver`](../docs/debugging.md#2-interactive-debugging-with-lldb)**: Source/assembly-level interactive debugging over `iproxy`.
- **`iproxy` (`libusbmuxd`)**: USB port forwarding for SSH and `debugserver`.
- **Console.app / `idevicesyslog`**: Real-time `os_log` / `HBLogDebug` log streaming.
- **`mitmproxy` / Egern / SSL Kill Switch 3**: HTTPS traffic inspection proxies and TLS pinning neutralisation for authorized testing ([Tutorial 13 Lesson 05](../tutorials/13-entitlement-gates-and-storekit/05-storekit2-sdk-and-mitm-routes.md)).
