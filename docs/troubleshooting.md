[Home](../README.md) › [Docs](README.md) › **Troubleshooting**

# Troubleshooting Guide

Common build, installation, and runtime errors in iOS tweak development and how to fix them.

## Build & Theos Errors

| Symptom | Cause | Fix |
| :--- | :--- | :--- |
| `THEOS is not set` | Environment variable missing | `export THEOS=~/theos` in `~/.bashrc` or `~/.zshrc` ([Development Environment](development-environment.md)) |
| `No SDK found for iphone` | Missing iOS SDKs in `$THEOS/sdks` | `git clone https://github.com/theos/sdks.git $THEOS/sdks` |
| `logos.pl: error: ...` | Missing `%end` or invalid [Logos](logos-fundamentals.md) syntax | Check every `%hook`, `%group`, and `%subclass` has a matching `%end` |
| `ld: library not found for -lsubstrate` on rootless | Missing rootless scheme or outdated Theos | Update Theos (`$THEOS/bin/update-theos`) and set `THEOS_PACKAGE_SCHEME = rootless` |
| `ARC forbids explicit message send of 'retain'` | Mixing MRC code with `-fobjc-arc` | Remove `retain`/`release`/`autorelease` or remove `-fobjc-arc` |

## Packaging & Installation Errors

| Symptom | Cause | Fix |
| :--- | :--- | :--- |
| `package architecture (iphoneos-arm) does not match system (iphoneos-arm64)` | Rootful `.deb` installed on a [rootless](rootful-vs-rootless.md) jailbreak | Rebuild with `THEOS_PACKAGE_SCHEME=rootless` |
| `dpkg: dependency problems` | Missing dependency (e.g., `preferenceloader`) | Run `apt-get install -f` or install the dependency in Sileo/Zebra |
| `ssh: connect to host ... Connection refused` | OpenSSH not installed or wrong port | Install `openssh` via Sileo/Zebra or tunnel via `iproxy 2222 22` |
| Re-signed `.ipa` installs then dies on launch | Bundle ID or entitlement mismatch | Verify `codesign -dvvv Foo.app` reports `Identifier=` matching `Info.plist` |

## Runtime, Swift & PAC Issues

| Symptom | Cause | Fix |
| :--- | :--- | :--- |
| Tweak loads in 0 processes / does nothing | Wrong bundle ID in [`.plist` filter](packaging.md#2-target-filter-plist), or `%ctor` missing `%init` | Verify `CFBundleIdentifier` in target app's `Info.plist`; ensure `%ctor` calls `%init;` |
| `HBLogDebug` prints nothing | `FINALPACKAGE=1` stripped debug logs, or Console.app filter | Build without `FINALPACKAGE=1` and enable **Include Debug Messages** in Console.app ([Debugging](debugging.md)) |
| Crash immediately on launch (`SIGKILL`) | Missing/bad code signature or `arm64e` PAC mismatch | Ensure `ldid` ran during `make package` and `ARCHS = arm64 arm64e` |
| `Interceptor.attach` / patch PAC or TXM fault | Unaligned address or missing `VM_PROT_COPY` on A17+ | Re-derive offset (`otool -tV`) and use `VM_PROT_READ \| VM_PROT_WRITE \| VM_PROT_COPY` |
| Swift hook never fires | Getter was inlined by compiler or `_TtC` class not hookable via `%hook` | Inspect callers in `otool -tV`; hook one level up or use `MSHookFunction` ([Swift Runtime](swift-runtime.md)) |
| Hardcoded `/Library/...` file not found | Running on rootless (`/var/jb`) without `<rootless.h>` | Wrap paths with `ROOT_PATH()` / `ROOT_PATH_NS()` from `<rootless.h>` |
| Device boots into Safe Mode | Unhandled exception or bad hook in `SpringBoard` | Inspect latest `.ips` crash log in `/var/mobile/Library/Logs/CrashReporter/` |

> [!TIP]
> Start every debugging pass by verifying the filter `.plist`, confirming `/var/jb` rootless staging paths, and checking crash logs under `/var/mobile/Library/Logs/CrashReporter/`.

<details>
<summary>Diagnostic checklist when a tweak loads cleanly but hooks never fire</summary>

1. Confirm `THEOS_PACKAGE_SCHEME=rootless` matches your jailbreak ([Rootful vs. Rootless](rootful-vs-rootless.md)).
2. Check that your filter `.plist` contains the exact `CFBundleIdentifier` or executable name ([Packaging](packaging.md#2-target-filter-plist)).
3. If you added a custom `%ctor`, verify it calls `%init;` explicitly ([Logos Fundamentals](logos-fundamentals.md#common-pitfalls)).
4. Confirm Swift getters were not inlined by checking caller disassembly ([Swift Runtime](swift-runtime.md#limitations--gotchas)).

</details>

## Further Reading

- [Debugging Guide](debugging.md): read `.ips` crash reports, recover from Safe Mode, and attach LLDB.
- [Development Environment](development-environment.md): verify `$THEOS`, SDKs, `ldid`, and USB `iproxy` setup.
- [Packaging & Distribution](packaging.md): inspect `.deb` layouts, filter plists, and `dpkg` install steps.
- [Tutorial 13: Entitlement Gates & StoreKit Analysis](../tutorials/13-entitlement-gates-and-storekit/README.md): see worked examples for inlined getters and lazy frameworks.

---

← Previous: [Packaging & Distribution](packaging.md) · [Docs Hub](README.md) · Next: [Glossary](glossary.md) →
