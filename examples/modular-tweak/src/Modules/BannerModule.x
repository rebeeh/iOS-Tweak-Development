#import "BannerModule.h"
#import <UIKit/UIKit.h>
#import <HBLog.h>

%group BannerModuleHooks

%hook SpringBoard

- (void)applicationDidFinishLaunching:(id)application {
    %orig;
    HBLogDebug(@"[ModularTweak:BannerModule] SpringBoard launched.");
}

%end

%end // BannerModuleHooks

void InitBannerModule(void) {
    if (%c(SpringBoard) != nil) {
        %init(BannerModuleHooks);
    }
}
