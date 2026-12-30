#import "DeviceInfo.h"
#import <UIKit/UIKit.h>

@implementation AcademyDeviceInfo

+ (NSString *)systemSummary {
    UIDevice *device = [UIDevice currentDevice];
    return [NSString stringWithFormat:@"%@ (iOS %@)", device.model, device.systemVersion];
}

+ (BOOL)isRootlessEnvironment {
    return [[NSFileManager defaultManager] fileExistsAtPath:@"/var/jb"];
}

@end
