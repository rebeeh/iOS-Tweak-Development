# Development & Inspection Tools

## Build & Packaging
- **Theos (`nic.pl`, `logos.pl`)**: Project scaffolding and Logos preprocessing.
- **Jinx**: Swift hooking framework for Objective-C and `dyld` symbols on ElleKit.
- **`ldid`**: Ad-hoc code signing and entitlements injection.
- **`dpkg-deb`**: Packaging `.deb` archives for Procursus / Sileo / Zebra.
- **`insert_dylib` / `optool`**: Inject `LC_LOAD_DYLIB` commands into Mach-O binaries for non-jailbroken packaging.
- **TrollStore / TrollFools / LiveContainer**: CoreTrust-based permanent app installation, in-place dylib injection, and containerised execution without a jailbreak.

## Static & Mach-O Analysis
- **`otool` / `objdump` / `nm`**: Inspect Mach-O load commands, linked libraries, and symbols.
- **`class-dump` / `dsdump`**: Objective-C and Swift class, protocol, and metadata dumpers.
- **`swift demangle`**: Demangles Swift 5+ symbol names (`_$s...`).
- **`ipatool` / `frida-ios-dump` / `bagbak`**: App Store IPA retrieval and runtime FairPlay decryption for authorized analysis.
- **Ghidra / IDA / Hopper**: Disassemblers and decompilers for deep static analysis.

## Dynamic Analysis & Debugging
- **Frida (`frida-ps`, `frida-trace`, `frida`) & `objection`**: Live JavaScript instrumentation and mobile runtime exploration over USB.
- **LLDB + `debugserver`**: Source/assembly-level interactive debugging over `iproxy`.
- **`iproxy` (`libusbmuxd`)**: USB port forwarding for SSH and `debugserver`.
- **Console.app / `idevicesyslog`**: Real-time `os_log` / `HBLogDebug` log streaming.
- **`mitmproxy` / Egern / SSL Kill Switch 3**: HTTPS traffic inspection proxies and TLS pinning neutralisation for authorized testing.
