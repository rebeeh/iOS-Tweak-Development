# Example 01: Hello World Tweak

A minimal, educational tweak demonstrating Theos project layout, Logos `%hook` / `%orig` / `%ctor`, `HBLogDebug` logging, and dual rootless/rootful Makefile configuration.

> [!NOTE]
> This example was authored as a complete reference and has **not** been compiled or executed in this repository's Linux authoring environment (no iOS SDK/Theos installed locally).

## Files

- `Makefile` — Supports `THEOS_PACKAGE_SCHEME=rootless` (default) and rootful builds.
- `control` — Debian package metadata.
- `HelloWorld.plist` — Targets `com.apple.springboard`.
- `Tweak.x` — Hooks `-[SpringBoard applicationDidFinishLaunching:]`.

## Build & Install

```bash
# Rootless (Dopamine / palera1n)
make clean package THEOS_PACKAGE_SCHEME=rootless

# Rootful (legacy)
make clean package THEOS_PACKAGE_SCHEME=
```

Install via `make install` (with `THEOS_DEVICE_IP` set) or transfer the `.deb` from `packages/` to Sileo/Zebra and respring.

## Expected Output

In Console.app (with **Include Debug Messages** enabled) or `idevicesyslog`:
```text
[HelloWorld] Constructor invoked.
[HelloWorld] SpringBoard finished launching!
```
