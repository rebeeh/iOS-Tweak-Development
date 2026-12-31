[Home](../README.md) › [Docs](README.md) › **Objective-C Runtime**

# Objective-C Runtime for Tweak Developers

Objective-C is a dynamic, message-passing language powered by `libobjc.A.dylib`. Every method call `[obj doSomething:arg]` compiles to `objc_msgSend(obj, @selector(doSomething:), arg)`. Because method resolution happens at runtime, tweaks can inspect classes, enumerate methods, and swap implementations (`IMP`) dynamically.

## Core Concepts

- **Class (`Class`)**: Struct describing an object's superclass, ivars, properties, and instance method list.
- **Metaclass (`objc_getMetaClass`)**: Every class has a metaclass storing its **class methods** (`+`).
- **Selector (`SEL`)**: Interned C-string name of a method (e.g., `viewDidLoad` or `initWithFrame:`).
- **Implementation (`IMP`)**: Function pointer `(id (*)(id, SEL, ...))` executed when a selector is dispatched.
- **Method (`Method`)**: Opaque struct pairing a `SEL`, type encoding string, and `IMP`.

## Core Runtime APIs (`<objc/runtime.h>`)

All functions below are part of Apple's standard `<objc/runtime.h>` (see [Apple's Objective-C Runtime Reference](https://developer.apple.com/documentation/objectivec/objective-c_runtime)):

| Function | Signature / Purpose | Memory Rule |
| :--- | :--- | :--- |
| `objc_getClass` | `Class objc_getClass(const char *name)` — Look up a class by C-string name | Returns `Nil` if not loaded |
| `objc_getMetaClass` | `id objc_getMetaClass(const char *name)` — Look up a class's metaclass (for `+` methods) | Returns `nil` if not loaded |
| `class_copyMethodList` | `Method *class_copyMethodList(Class cls, unsigned int *outCount)` — Enumerate instance methods | Caller **must `free()`** the returned array |
| `class_copyPropertyList` | `objc_property_t *class_copyPropertyList(Class cls, unsigned int *outCount)` — Enumerate properties | Caller **must `free()`** the returned array |
| `class_copyIvarList` | `Ivar *class_copyIvarList(Class cls, unsigned int *outCount)` — Enumerate instance variables | Caller **must `free()`** the returned array |
| `method_getName` | `SEL method_getName(Method m)` — Get selector from a `Method` | Do not free |
| `method_getTypeEncoding` | `const char *method_getTypeEncoding(Method m)` — Get Objective-C type encoding string | Do not free |
| `sel_registerName` | `SEL sel_registerName(const char *str)` — Register/lookup a `SEL` by C-string | Do not free |
| `sel_getName` | `const char *sel_getName(SEL sel)` — Convert `SEL` back to C-string | Do not free |

## Safe Enumeration Pattern

See complete projects in [class-inspector](../examples/class-inspector/README.md) and [method-inspector](../examples/method-inspector/README.md).

```objc
#import <objc/runtime.h>

void LogMethodsForClass(const char *className) {
    Class cls = objc_getClass(className);
    if (!cls) {
        NSLog(@"[Inspector] Class %s not found", className);
        return;
    }

    unsigned int count = 0;
    Method *methods = class_copyMethodList(cls, &count);
    if (!methods) {
        return;
    }

    for (unsigned int i = 0; i < count; i++) {
        SEL sel = method_getName(methods[i]);
        const char *types = method_getTypeEncoding(methods[i]);
        NSLog(@"[Inspector] -[%s %s] (%s)", className, sel_getName(sel), types ?: "?");
    }

    free(methods); // Always free arrays returned by class_copy*List
}
```

## Type Encodings Quick Reference

`method_getTypeEncoding()` returns a compact string describing return and argument types:

| Code | Meaning | Code | Meaning |
| :--- | :--- | :--- | :--- |
| `v` | `void` | `@` | Objective-C object (`id`) |
| `B` | `BOOL` / `bool` | `:` | `SEL` (`_cmd`) |
| `c` | `char` (or legacy `BOOL` on 32-bit) | `#` | `Class` |
| `i` / `q` | `int` / `long long` (`NSInteger` on 64-bit) | `*` | `char *` |
| `Q` | `unsigned long long` (`NSUInteger` on 64-bit) | `^` | Pointer (`^v` = `void *`) |
| `d` / `f` | `double` / `float` | `{...}` | Struct (e.g., `{CGRect=...}`) |

Every Objective-C method encoding begins with the return type, followed by `@:` (the implicit `self` and `_cmd` parameters), followed by explicit arguments. For example, `v24@0:8@16` means: returns `void`, takes `self` (`@`), `_cmd` (`:`), and one object argument (`@`).

> [!TIP]
> Before hooking an unfamiliar selector in a target build, confirm `class_getInstanceMethod(cls, sel) != NULL` at runtime so selector drift across app updates fails safely rather than hooking `NULL`.

## Further Reading

- [Tutorial 07: Runtime Inspection](../tutorials/07-runtime-inspection/README.md): inspect loaded classes, protocols, and selectors dynamically.
- [Logos Fundamentals](logos-fundamentals.md): see how `%hook`, `%property`, and `%orig` map to runtime calls.
- [Swift Runtime](swift-runtime.md): compare `objc_msgSend` dispatch against Swift vtable and witness-table dispatch.
- [Runtime Instrumentation](runtime-instrumentation.md): hook C functions and unexported routines alongside Objective-C selectors.

---

← Previous: [Logos Fundamentals](logos-fundamentals.md) · [Docs Hub](README.md) · Next: [Swift Runtime](swift-runtime.md) →
