#import <Foundation/Foundation.h>
#import <objc/runtime.h>
#import <HBLog.h>

static void InspectMethod(const char *className, const char *selectorName) {
    Class cls = objc_getClass(className);
    SEL sel = sel_registerName(selectorName);
    if (!cls || !sel) {
        return;
    }

    Method m = class_getInstanceMethod(cls, sel);
    if (!m) {
        HBLogDebug(@"[MethodInspector] -[%s %s] not found.", className, selectorName);
        return;
    }

    const char *encoding = method_getTypeEncoding(m);
    char returnType[128] = {0};
    method_getReturnType(m, returnType, sizeof(returnType));
    unsigned int argCount = method_getNumberOfArguments(m);

    HBLogDebug(@"[MethodInspector] -[%s %s] encoding=\"%s\" return=\"%s\" args=%u",
               className, selectorName, encoding ? encoding : "?", returnType, argCount);

    for (unsigned int i = 0; i < argCount; i++) {
        char argType[128] = {0};
        method_getArgumentType(m, i, argType, sizeof(argType));
        const char *label = (i == 0) ? " (self)" : (i == 1) ? " (_cmd)" : "";
        HBLogDebug(@"[MethodInspector]   arg[%u]: %s%s", i, argType, label);
    }
}

%ctor {
    InspectMethod("NSString", "stringByAppendingString:");
    InspectMethod("UIViewController", "viewDidAppear:");
}
