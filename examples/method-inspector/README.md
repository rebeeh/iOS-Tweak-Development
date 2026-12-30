# Example 04: Method Signature & Metadata Inspector

Demonstrates inspecting method return types, argument counts, argument type encodings, and `NSMethodSignature` metadata at runtime using `<objc/runtime.h>`.

> [!NOTE]
> Untested locally in this Linux authoring environment; verify compilation with Theos and an iOS SDK.

## Files

- `Makefile`
- `control`
- `MethodInspector.plist`
- `Tweak.x`

## Build & Install

```bash
make clean package THEOS_PACKAGE_SCHEME=rootless
```

## Expected Output

```text
[MethodInspector] -[NSString stringByAppendingString:] encoding="@24@0:8@16" return="@" args=3
[MethodInspector]   arg[0]: @ (self)
[MethodInspector]   arg[1]: : (_cmd)
[MethodInspector]   arg[2]: @
```
