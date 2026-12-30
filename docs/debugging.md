[Home](../README.md) › [Docs](README.md) › **Debugging**

# Debugging Tweaks: Logs, LLDB, and Crash Analysis

Debugging tweaks effectively requires combining **unified logging (`os_log` / `HBLogDebug`)**, **interactive debugging (LLDB)**, and **crash report analysis**.

## 1. Logging with `HBLogDebug` and `os_log`

Modern [Theos](theos-architecture.md) maps `HBLogDebug(...)` to Apple's unified logging system (`os_log`) when targeting iOS 10+. For a reusable release-safe wrapper, see [examples/structured-logger](../examples/structured-logger/README.md).

```objc
#import <HBLog.h>

%hook SomeClass
- (void)someMethod {
    HBLogDebug(@"Entering someMethod on %@", self);
    %orig;
}
%end
```

### Viewing Logs
- **macOS Console.app**: Connect your device via USB, select it in the sidebar, enable **Action → Include Debug Messages**, and filter by your target process name (or `subsystem == "com.your.tweak"`).
- **Linux / CLI (`libimobiledevice`)**:
  ```bash
  idevicesyslog | grep -i "MyTweak"
  ```
- **On-device / SSH**:
  ```bash
  oslog --predicate 'eventMessage contains "MyTweak"' --debug
  ```

> [!IMPORTANT]
> `HBLogDebug` is stripped when building with `FINALPACKAGE=1` (release mode). For persistent diagnostic logs in release builds, use `os_log` with a dedicated `os_log_t` handle.

## 2. Interactive Debugging with LLDB

On [rootless](rootful-vs-rootless.md) iOS (Dopamine / `palera1n`), extract `debugserver` from Xcode's DeviceSupport image, sign it with `task_for_pid-allow` and `get-task-allow` entitlements, and copy it to `/var/jb/usr/bin/debugserver`.

1. Forward ports over USB with `iproxy`:
   ```bash
   iproxy 2222 22 &
   iproxy 1234 5678 &
   ```
2. Start `debugserver` on the device:
   ```bash
   debugserver *:5678 --waitfor TargetApp
   ```
3. Launch the app on the device, then attach from your host:
   ```bash
   lldb
   (lldb) process connect connect://localhost:1234
   ```
4. Useful LLDB commands:
   ```lldb
   image list                              # Verify your Tweak.dylib is loaded
   breakpoint set -n "-[MyClass myMethod]" # Set Objective-C breakpoint
   bt                                      # Print stack backtrace
   register read                           # Inspect ARM64 registers (x0..x30, sp, lr, pc)
   po $x0                                  # Print 'self' in Objective-C method
   ```

> [!TIP]
> Using `--waitfor TargetApp` suspends the process at `dyld` entry before `%ctor` runs, letting you inspect early constructors or verify whether anti-debugging (`PT_DENY_ATTACH`) triggers at launch.

## 3. Crash Analysis & Safe Mode

- **Crash Logs Location**: `/var/mobile/Library/Logs/CrashReporter/` (`.ips` JSON format on iOS 15+).
- **Common Exception Types**:
  - `EXC_BAD_ACCESS (SIGSEGV)`: Dereferencing a deallocated or `nil` pointer, or mismatched method signature in `%hook`.
  - `EXC_CRASH (SIGABRT)`: Uncaught Objective-C exception (`NSInvalidArgumentException` — e.g., unrecognized selector or missing observer indirection).
  - `EXC_BAD_ACCESS / PAC failure` on `arm64e`: Corrupt or unsigned function pointer; ensure you are using [ElleKit](jailbreak-architecture.md)/Theos `arm64e` builds.

> [!CAUTION]
> If a hook inside `SpringBoard` crashes repeatedly, ElleKit / SafeMode intercepts the crash and boots into **Safe Mode** (temporarily disabling tweaks) so you can open Sileo or Zebra and uninstall or fix the broken `.deb`. Always narrow your [filter `.plist`](packaging.md#2-target-filter-plist) to the exact bundle you intend to target.

## Further Reading

- [Tutorial 10: Debugging Tweaks with Logs, LLDB, and Frida](../tutorials/10-debugging/README.md)
- [Runtime Instrumentation](runtime-instrumentation.md)
- [Troubleshooting Guide](troubleshooting.md)
- [Structured Logger Example](../examples/structured-logger/README.md)
