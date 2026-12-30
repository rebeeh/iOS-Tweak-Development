# Troubleshooting Guide

Common build, installation, and runtime problems in iOS tweak development—and how to fix them.

## Build & Theos Errors

| Symptom | Cause | Fix |
| :--- | :--- | :--- |
| `THEOS is not set` | Environment variable missing | `export THEOS=~/theos` in `~/.bashrc` or `~/.zshrc` |
| `No SDK found for iphone` | Missing iOS SDKs in `$THEOS/sdks` | `git clone https://github.com/theos/sdks.git $THEOS/sdks` |
| `logos.pl: error: ...` | Missing `%end` or invalid Logos syntax | Check every `%hook`, `%group`, and `%subclass` has a matching `%end` |
| `ld: library not found for -lsubstrate` on rootless | Missing rootless scheme or outdated Theos | Update Theos (`$THEOS/bin/update-theos`) and set `THEOS_PACKAGE_SCHEME = rootless` |
| `ARC forbids explicit message send of 'retain'` | Mixing MRC code with `-fobjc-arc` | Remove `retain`/`release`/`autorelease` or remove `-fobjc-arc` |

## Packaging & Installation Errors

| Symptom | Cause | Fix |
| :--- | :--- | :--- |
| `package architecture (iphoneos-arm) does not match system (iphoneos-arm64)` | Rootful `.deb` installed on a rootless jailbreak | Rebuild with `THEOS_PACKAGE_SCHEME=rootless` |
| `dpkg: dependency problems` | Missing dependency (e.g., `preferenceloader`) | Run `apt-get install -f` or install the dependency in Sileo/Zebra |
| `ssh: connect to host ... Connection refused` | OpenSSH not installed or wrong port | Install `openssh` via Sileo/Zebra or tunnel via `iproxy 2222 22` |

## Runtime & Injection Issues

| Symptom | Cause | Fix |
| :--- | :--- | :--- |
| Tweak loads in 0 processes / does nothing | Wrong bundle ID in `.plist` filter, or `%ctor` missing `%init` | Verify `CFBundleIdentifier` in target app's `Info.plist`; ensure `%ctor` calls `%init;` |
| `HBLogDebug` prints nothing | `FINALPACKAGE=1` stripped debug logs, or Console.app filter | Build without `FINALPACKAGE=1` and enable **Include Debug Messages** in Console.app |
| Crash immediately on launch (`SIGKILL`) | Missing/bad code signature or `arm64e` PAC mismatch | Ensure `ldid` ran during `make package` and `ARCHS = arm64 arm64e` |
| Hardcoded `/Library/...` file not found | Running on rootless (`/var/jb`) without `<rootless.h>` | Wrap paths with `ROOT_PATH()` / `ROOT_PATH_NS()` from `<rootless.h>` |
| Device boots into Safe Mode | Unhandled exception or bad hook in `SpringBoard` | Inspect latest `.ips` crash log in `/var/mobile/Library/Logs/CrashReporter/` |
