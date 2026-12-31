[Home](../README.md) › [Docs](README.md) › **Logos Fundamentals**

# Logos Fundamentals

**Logos** is [Theos](theos-architecture.md)'s preprocessor (`$THEOS/bin/logos.pl`) that translates clean hooking directives in `.x` (Objective-C) and `.xm` (Objective-C++) files into standard Objective-C/C++ code calling `MSHookMessageEx` and `MSHookFunction` (see [Hooking Architecture](../diagrams/hooking-architecture.png)).

## Core Directives Reference

| Directive | Purpose | Scope |
| :--- | :--- | :--- |
| `%hook ClassName` ... `%end` | Hook methods of an [Objective-C class](objective-c-runtime.md) | Top-level or inside `%group` |
| `%orig` / `%orig(args...)` | Call the original method/function implementation | Inside hooked methods or `%hookf` |
| `%group GroupName` ... `%end` | Group hooks for conditional initialization | Top-level |
| `%init` / `%init(GroupName)` | Activate hooks in `%default` or named group | Inside `%ctor` or functions |
| `%ctor { ... }` | Constructor executed when `.dylib` loads | Top-level |
| `%dtor { ... }` | Destructor executed when `.dylib` unloads | Top-level |
| `%new` | Add a new method to an existing class | Inside `%hook` |
| `%property (attrs) type name;` | Add a property backed by associated objects | Inside `%hook` |
| `%hookf(ret, fn, args...)` | Hook a C function via `MSHookFunction` | Top-level or inside `%group` |
| `%c(ClassName)` | Safely look up a class at runtime (`objc_getClass`) | Inside expressions |
| `%log` | Log the current method name and arguments | Inside hooked methods |
| `%subclass Name : Super` ... `%end` | Define a new Objective-C subclass at runtime | Top-level |

## Example: Combining Directives Safely

```objc
#import <Foundation/Foundation.h>
#import <HBLog.h>

@interface TargetViewController : UIViewController
@property (nonatomic, copy) NSString *academyTag;
- (void)academy_logState;
@end

%group ViewHooks

%hook TargetViewController

%property (nonatomic, copy) NSString *academyTag;

- (void)viewDidLoad {
    %orig;
    self.academyTag = @"inspected";
    [self academy_logState];
}

%new
- (void)academy_logState {
    HBLogDebug(@"Loaded %@ with tag=%@", self, self.academyTag);
}

%end

%end // ViewHooks

%ctor {
    if (%c(TargetViewController) != nil) {
        %init(ViewHooks);
    }
}
```

## File Extensions

- **`.x`**: Preprocessed by Logos into `.m` (Objective-C).
- **`.xm`**: Preprocessed by Logos into `.mm` (Objective-C++). Use `.xm` only when you need C++ features.

> [!WARNING]
> **`%hook` cannot target Swift-only classes (`_TtC...`)** directly. When hooking pure Swift types or inlined getters, switch to `MSHookMessageEx` on `@objc` selectors, `MSHookFunction` on the resolved symbol, [Orion / Jinx](swift-runtime.md), or refer to [Tutorial 13 Lesson 02](../tutorials/13-entitlement-gates-and-storekit/02-local-state-entitlement-overrides.md).

## Common Pitfalls

1. **Forgetting `%end`**: Every `%hook`, `%group`, and `%subclass` requires a matching `%end`.
2. **Adding `%ctor` without `%init`**: If you define a custom `%ctor`, Logos disables automatic `%init()` generation. You **must** explicitly call `%init;` (or `%init(GroupName);`) inside `%ctor`, or none of your hooks will activate.
3. **Class not loaded yet**: If a target class lives in a lazily loaded framework, `%c(SomeClass)` returns `nil` at `%ctor` time. Use `NSBundleDidLoadNotification` or [`dlopen`](ios-architecture.md) callbacks before calling `%init`.
4. **Infinite recursion with `%orig`**: Calling `%orig` inside a helper that calls back into the same hooked selector loops infinitely; invoke the captured `IMP` directly if re-entry is required.

## Further Reading

- [Tutorial 04: Logos Basics](../tutorials/04-logos-basics/README.md): write your first `%hook` and `%orig` overrides.
- [Tutorial 06: Method Hooking](../tutorials/06-method-hooking/README.md): inspect arguments, replace return values, and call original implementations safely.
- [Objective-C Runtime](objective-c-runtime.md): understand selectors, IMPs, ivars, and associated objects underneath Logos output.
- [Swift Runtime](swift-runtime.md): switch to Orion or Jinx when targeting pure Swift types.
- [Advanced Project Organization](advanced-project-organization.md): split large `%group` blocks across multiple `.x` files.

---

← Previous: [Advanced Project Organization](advanced-project-organization.md) · [Docs Hub](README.md) · Next: [Objective-C Runtime](objective-c-runtime.md) →
