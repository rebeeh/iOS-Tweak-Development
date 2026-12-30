# Tutorial 07: Runtime Inspection with the Objective-C Runtime

## What You Will Learn

- How to discover classes at runtime using `objc_getClass` and `objc_getMetaClass`.
- How to enumerate methods, properties, and ivars safely with `class_copyMethodList`, `class_copyPropertyList`, and `class_copyIvarList`.
- How to inspect selectors (`method_getName`, `sel_registerName`) and type encodings (`method_getTypeEncoding`).

## Prerequisites

- Completed [Tutorial 06: Method Hooking](../06-method-hooking/README.md).
- Read [Objective-C Runtime](../../docs/objective-c-runtime.md).

## Concept Explanation

When investigating an unfamiliar app in an authorized research environment, the Objective-C runtime acts as a live reflection API. Every loaded Objective-C class carries metadata about its instance methods, class methods (on its metaclass), properties, and instance variables.

All `class_copy*List` functions allocate a C array with `malloc`—your tweak **must** call `free()` on the returned pointer to prevent memory leaks.

## Project Structure

See the complete working examples in:
- [examples/class-inspector](../../examples/class-inspector/README.md)
- [examples/method-inspector](../../examples/method-inspector/README.md)

## Implementation

```objc
#import <Foundation/Foundation.h>
#import <objc/runtime.h>
#import <HBLog.h>

static void InspectClassMetadata(const char *className) {
    Class cls = objc_getClass(className);
    if (!cls) {
        HBLogDebug(@"[Inspector] Class %s is not loaded.", className);
        return;
    }

    // 1. Enumerate instance methods
    unsigned int methodCount = 0;
    Method *methods = class_copyMethodList(cls, &methodCount);
    HBLogDebug(@"[Inspector] %s has %u instance methods", className, methodCount);
    for (unsigned int i = 0; i < methodCount; i++) {
        SEL sel = method_getName(methods[i]);
        const char *encoding = method_getTypeEncoding(methods[i]);
        HBLogDebug(@"  - %s  [%s]", sel_getName(sel), encoding ? encoding : "?");
    }
    free(methods);

    // 2. Enumerate class methods via metaclass
    Class metaCls = objc_getMetaClass(className);
    unsigned int classMethodCount = 0;
    Method *classMethods = class_copyMethodList(metaCls, &classMethodCount);
    for (unsigned int i = 0; i < classMethodCount; i++) {
        SEL sel = method_getName(classMethods[i]);
        HBLogDebug(@"  + %s", sel_getName(sel));
    }
    free(classMethods);

    // 3. Enumerate properties & ivars
    unsigned int propCount = 0;
    objc_property_t *props = class_copyPropertyList(cls, &propCount);
    for (unsigned int i = 0; i < propCount; i++) {
        HBLogDebug(@"  @property %s", property_getName(props[i]));
    }
    free(props);

    unsigned int ivarCount = 0;
    Ivar *ivars = class_copyIvarList(cls, &ivarCount);
    for (unsigned int i = 0; i < ivarCount; i++) {
        HBLogDebug(@"  ivar %s (%s)", ivar_getName(ivars[i]), ivar_getTypeEncoding(ivars[i]));
    }
    free(ivars);
}

%ctor {
    InspectClassMetadata("UIViewController");
}
```

## Code Explanation

- `objc_getClass("UIViewController")`: Looks up the class object by C-string name.
- `objc_getMetaClass("UIViewController")`: Retrieves the metaclass, which holds `+` class methods.
- `class_copyMethodList` / `class_copyPropertyList` / `class_copyIvarList`: Return heap-allocated arrays; each is freed immediately after iteration.
- `method_getTypeEncoding`: Returns the compact type signature (e.g., `v20@0:8B16` for `- (void)viewDidAppear:(BOOL)animated`).

## Building

```bash
make clean package THEOS_PACKAGE_SCHEME=rootless
```

## Installation

Install into a single test app and view logs via Console.app or `idevicesyslog`.

## Expected Output

```text
[Inspector] UIViewController has 142 instance methods
  - viewDidLoad  [v16@0:8]
  - viewDidAppear:  [v20@0:8B16]
  + attemptRotationToDeviceOrientation
  @property title
  ivar _view (^{UIView})
```

## Troubleshooting

- **`objc_getClass` returns `Nil`**: The framework defining the class hasn't been loaded yet, or the class is a pure Swift type without `@objc` exposure.
- **Memory growth**: Always `free()` arrays returned by `class_copy*List`, even if `count == 0` (calling `free(NULL)` is safe in C).

## Further Reading

- [Objective-C Runtime](../../docs/objective-c-runtime.md)
- [Tutorial 08: Swift Interoperability](../08-swift-interoperability/README.md)
