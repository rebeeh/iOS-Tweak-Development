# Development & Inspection Tools

## Build & Packaging
- **Theos (`nic.pl`, `logos.pl`)**: Project scaffolding and Logos preprocessing.
- **`ldid`**: Ad-hoc code signing and entitlements injection.
- **`dpkg-deb`**: Packaging `.deb` archives for Procursus / Sileo / Zebra.

## Static & Mach-O Analysis
- **`otool` / `objdump` / `nm`**: Inspect Mach-O load commands, linked libraries, and symbols.
- **`dsdump`**: Fast Objective-C and Swift class/protocol dumper.
- **`swift demangle`**: Demangles Swift 5+ symbol names (`_$s...`).
- **Ghidra / IDA / Hopper**: Disassemblers and decompilers for deep static analysis.

## Dynamic Analysis & Debugging
- **Frida (`frida-ps`, `frida-trace`, `frida`)**: Live JavaScript instrumentation over USB.
- **LLDB + `debugserver`**: Source/assembly-level interactive debugging over `iproxy`.
- **`iproxy` (`libusbmuxd`)**: USB port forwarding for SSH and `debugserver`.
- **Console.app / `idevicesyslog`**: Real-time `os_log` / `HBLogDebug` log streaming.
