#import <Foundation/Foundation.h>
#import <HBLog.h>
#import "Utils/DeviceInfo.h"
#import "Modules/BannerModule.h"

%ctor {
    HBLogDebug(@"[ModularTweak] Starting on %@ (rootless=%d)",
               [AcademyDeviceInfo systemSummary],
               [AcademyDeviceInfo isRootlessEnvironment]);
    InitBannerModule();
}
