# Example 05: Structured Logger (`os_log`)

Demonstrates a lightweight, subsystem-scoped `os_log` wrapper that works cleanly in both debug and release (`FINALPACKAGE=1`) builds, unlike `HBLogDebug` which is stripped in release mode.

> [!NOTE]
> Untested locally in this Linux authoring environment; verify compilation with Theos and an iOS SDK.

## Files

- `Makefile`
- `control`
- `StructuredLogger.plist`
- `AcademyLogger.h` / `AcademyLogger.m` — Reusable `os_log` helper.
- `Tweak.x`

## Build & Install

```bash
make clean package THEOS_PACKAGE_SCHEME=rootless
```

Stream logs from Console.app (filter subsystem `com.academy.structuredlogger`) or `idevicesyslog`.
