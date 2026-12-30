#import <Foundation/Foundation.h>
#import <objc/runtime.h>
#import <HBLog.h>

static void InspectClass(const char *className) {
    Class cls = objc_getClass(className);
    if (!cls) {
        HBLogDebug(@"[ClassInspector] Class %s not found.", className);
        return;
    }

    HBLogDebug(@"[ClassInspector] === Inspecting %s ===", className);

    unsigned int methodCount = 0;
    Method *methods = class_copyMethodList(cls, &methodCount);
    HBLogDebug(@"[ClassInspector] Instance methods: %u", methodCount);
    for (unsigned int i = 0; i < methodCount && i < 15; i++) {
        HBLogDebug(@"[ClassInspector]   - %s", sel_getName(method_getName(methods[i])));
    }
    free(methods);

    Class metaCls = objc_getMetaClass(className);
    unsigned int classMethodCount = 0;
    Method *classMethods = class_copyMethodList(metaCls, &classMethodCount);
    HBLogDebug(@"[ClassInspector] Class methods: %u", classMethodCount);
    for (unsigned int i = 0; i < classMethodCount && i < 10; i++) {
        HBLogDebug(@"[ClassInspector]   + %s", sel_getName(method_getName(classMethods[i])));
    }
    free(classMethods);

    unsigned int propCount = 0;
    objc_property_t *props = class_copyPropertyList(cls, &propCount);
    HBLogDebug(@"[ClassInspector] Properties: %u", propCount);
    free(props);

    unsigned int ivarCount = 0;
    Ivar *ivars = class_copyIvarList(cls, &ivarCount);
    HBLogDebug(@"[ClassInspector] Ivars: %u", ivarCount);
    free(ivars);
}

%ctor {
    InspectClass("UIViewController");
}
