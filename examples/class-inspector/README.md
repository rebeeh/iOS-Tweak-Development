# Example 03: Runtime Class Inspector

Demonstrates safe Objective-C runtime class discovery, property/ivar enumeration, and selector listing using `objc_getClass`, `objc_getMetaClass`, `class_copyMethodList`, `class_copyPropertyList`, and `class_copyIvarList`.

> [!NOTE]
> Untested locally in this Linux authoring environment; verify compilation with Theos and an iOS SDK.

## Files

- `Makefile`
- `control`
- `ClassInspector.plist` — Scoped to `com.apple.Preferences` for safe testing.
- `Tweak.x`

## Build & Install

```bash
make clean package THEOS_PACKAGE_SCHEME=rootless
```

## Expected Output

```text
[ClassInspector] === Inspecting UIViewController ===
[ClassInspector] Instance methods: 142
[ClassInspector]   - viewDidLoad
[ClassInspector] Class methods: 6
[ClassInspector]   + attemptRotationToDeviceOrientation
[ClassInspector] Properties: 28
[ClassInspector] Ivars: 44
```
