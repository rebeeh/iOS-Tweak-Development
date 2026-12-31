[Home](../../README.md) › [Examples](../README.md) › **Hello World**

# Example 01: Hello World Tweak

A minimal educational tweak demonstrating Theos project layout, Logos `%hook` / `%orig` / `%ctor`, `HBLogDebug` logging, and dual [rootless/rootful](../../docs/rootful-vs-rootless.md) Makefile configuration.

> [!NOTE]
> This example was authored as a complete reference and has **not** been compiled or executed in this repository's Linux authoring environment (no iOS SDK/Theos installed locally).

## Files

- `Makefile`: configures `THEOS_PACKAGE_SCHEME=rootless` (default) alongside rootful builds ([Tutorial 03](../../tutorials/03-understanding-makefiles/README.md)).
- `control`: stores Debian package metadata ([Packaging](../../docs/packaging.md)).
- `HelloWorld.plist`: filters injection to `com.apple.springboard` ([Tutorial 05](../../tutorials/05-targeting-applications/README.md)).
- `Tweak.x`: hooks `-[SpringBoard applicationDidFinishLaunching:]` ([Tutorial 02](../../tutorials/02-first-tweak/README.md)).

## Build & Install

```bash
# Rootless (Dopamine / palera1n)
make clean package THEOS_PACKAGE_SCHEME=rootless

# Rootful (legacy)
make clean package THEOS_PACKAGE_SCHEME=
```

Install via `make install` (with `THEOS_DEVICE_IP` set) or transfer the `.deb` from `packages/` to Sileo/Zebra and respring.

## Expected Output

In Console.app (with Include Debug Messages enabled) or `idevicesyslog` ([Debugging Guide](../../docs/debugging.md)):
```text
[HelloWorld] Constructor invoked.
[HelloWorld] SpringBoard finished launching!
```

---

← [Examples Index](../README.md) · Next: [Application Targeting Example](../application-targeting/README.md) →
