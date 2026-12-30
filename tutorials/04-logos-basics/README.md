# Tutorial 04: Logos Basics & Intermediate Directives

## What You Will Learn

- How to hook both instance (`-`) and class (`+`) methods.
- How to modify arguments and return values with `%orig`.
- How to organize hooks into `%group` blocks and initialize them conditionally in `%ctor`.
- How to add new methods (`%new`) and properties (`%property`) to existing classes.

## Prerequisites

- Completed [Tutorial 03: Understanding Makefiles](../03-understanding-makefiles/README.md).
- Read [Logos Fundamentals](../../docs/logos-fundamentals.md).

## Concept Explanation

Logos transforms `.x` files into Objective-C runtime calls. Instead of manually calling `MSHookMessageEx` and managing `IMP` function pointers, you write natural Objective-C method signatures inside `%hook ClassName ... %end`. Using `%group` and `%init`, you can safely enable different hooks depending on iOS version or loaded classes.

## Project Structure

```text
LogosDemo/
├── Makefile
├── control
├── LogosDemo.plist
└── Tweak.x
```

## Implementation

```objc
#import <UIKit/UIKit.h>
#import <HBLog.h>

@interface UIViewController (LogosDemo)
@property (nonatomic, copy) NSString *academyTimestamp;
- (void)academy_printDebugSummary;
@end

%group ViewControllerHooks

%hook UIViewController

%property (nonatomic, copy) NSString *academyTimestamp;

- (void)viewDidAppear:(BOOL)animated {
    %orig(animated);
    if (!self.academyTimestamp) {
        self.academyTimestamp = [NSString stringWithFormat:@"%.0f", [[NSDate date] timeIntervalSince1970]];
    }
    [self academy_printDebugSummary];
}

%new
- (void)academy_printDebugSummary {
    HBLogDebug(@"[LogosDemo] %@ appeared at %@", NSStringFromClass([self class]), self.academyTimestamp);
}

%end

%end // ViewControllerHooks

%ctor {
    if (%c(UIViewController) != nil) {
        %init(ViewControllerHooks);
    }
}
```

## Code Explanation

- `@interface UIViewController (LogosDemo)`: Declares the new property and method to the compiler so `self.academyTimestamp` and `[self academy_printDebugSummary]` compile without warnings.
- `%property (nonatomic, copy) NSString *academyTimestamp;`: Synthesizes an associated-object property at runtime.
- `%orig(animated);`: Invokes the original `viewDidAppear:` implementation with the `animated` argument.
- `%new`: Registers `academy_printDebugSummary` on `UIViewController` using `class_addMethod`.
- `%group ViewControllerHooks` + `%init(ViewControllerHooks)`: Ensures hooks only initialize if `UIViewController` is present.

## Building

```bash
make clean package THEOS_PACKAGE_SCHEME=rootless
```

## Installation

Target a single test app (e.g., `com.apple.Preferences`) in `LogosDemo.plist` rather than all apps, then install the `.deb` via `make install` or Sileo/Zebra.

## Expected Output

Opening the target app logs each `UIViewController` subclass as it appears:
```text
[LogosDemo] PSUIPrefsListController appeared at 1767130000
```

## Troubleshooting

- **Warning: `instance method '-academy_printDebugSummary' not found`**: Add a category `@interface` declaration above `%hook`.
- **Hooks never fire**: Remember that defining `%ctor` disables automatic `%init`; verify `%init(GroupName);` is called inside `%ctor`.

## Further Reading

- [Logos Fundamentals](../../docs/logos-fundamentals.md)
- [Tutorial 05: Targeting Applications](../05-targeting-applications/README.md)
