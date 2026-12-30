# Tutorial 10: Debugging Tweaks with Logs, LLDB, and Frida

## What You Will Learn

- How to capture `HBLogDebug` and `os_log` output on macOS and Linux.
- How to attach **LLDB** via `debugserver` and `iproxy` over USB.
- How to trace live Objective-C calls with **Frida** on rootless devices.
- How to read `.ips` crash logs and diagnose Safe Mode loops.

## Prerequisites

- Completed [Tutorial 09: Preferences & Settings](../09-preferences-and-settings/README.md).
- Read [Debugging Guide](../../docs/debugging.md) and [Runtime Instrumentation](../../docs/runtime-instrumentation.md).

## Concept Explanation

When a tweak misbehaves or crashes, guessing blindly wastes hours. Combining structured logging (`os_log`), live tracing (`frida-trace`), and source/register inspection (`lldb`) lets you pinpoint the exact failing selector, argument, or memory address.

## Project Structure

See [examples/structured-logger](../../examples/structured-logger/README.md) for a reusable `os_log` wrapper you can drop into any tweak.

## Implementation

### 1. Streaming Unified Logs
- **macOS Console.app**: Select your iPhone → **Action → Include Debug Messages** → filter by process name.
- **Linux (`libimobiledevice`)**:
  ```bash
  idevicesyslog | grep -i "MyTweak"
  ```

### 2. Attaching LLDB via USB (`iproxy` + `debugserver`)
```bash
# Host terminal 1: Forward SSH and debugserver ports
iproxy 2222 22 &
iproxy 1234 5678 &

# Device SSH: Wait for target app launch
ssh root@localhost -p 2222 "debugserver *:5678 --waitfor MobileSafari"

# Host terminal 2: Connect LLDB after tapping Safari on device
lldb
(lldb) process connect connect://localhost:1234
(lldb) image list
(lldb) breakpoint set -n "-[BrowserController viewDidLoad]"
(lldb) continue
```

### 3. Live Tracing with Frida (Rootless 16.1.5+)
```bash
frida-trace -U -n "MobileSafari" -m "-[BrowserController *]"
```

## Code Explanation

- `debugserver *:5678 --waitfor <Name>` suspends the app at `dyld` entry before startup code runs, letting you set breakpoints on `%ctor` or early initializers.
- `image list` in LLDB confirms whether your `.dylib` was actually `dlopen`'d and shows its load slide address.
- `frida-trace` automatically hooks matching selectors and prints arguments in real time without recompiling your tweak.

## Building

Debug builds are enabled by default in Theos (`make package`). Avoid `FINALPACKAGE=1` while actively debugging with `HBLogDebug`.

## Installation

Install `frida` (version 16.1.5+ for rootless) from Frida's repository in Sileo/Zebra, or copy your entitled `debugserver` to `/var/jb/usr/bin/debugserver`.

## Expected Output

- `image list` in LLDB displays `/var/jb/Library/MobileSubstrate/DynamicLibraries/MyTweak.dylib`.
- `frida-trace` prints indented call trees as you interact with the app.

## Troubleshooting

- **`debugserver` exits immediately with `Killed: 9`**: `debugserver` is missing `task_for_pid-allow` or `get-task-allow` entitlements, or was not signed with `codesign` / `ldid`.
- **App crashes when attaching**: The app may implement `PT_DENY_ATTACH` or `sysctl` anti-debugging checks for security/integrity.

## Further Reading

- [Debugging Guide](../../docs/debugging.md)
- [Troubleshooting Guide](../../docs/troubleshooting.md)
- [Tutorial 11: Packaging & Installation](../11-packaging-and-installation/README.md)
