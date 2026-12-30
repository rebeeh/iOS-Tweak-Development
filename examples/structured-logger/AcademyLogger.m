#import "AcademyLogger.h"

os_log_t AcademyLogHandle(void) {
    static os_log_t logHandle = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        logHandle = os_log_create("com.academy.structuredlogger", "Runtime");
    });
    return logHandle;
}
