#import <UIKit/UIKit.h>
#import <HBLog.h>

%ctor {
    HBLogDebug(@"[RootfulTweak] Loaded.");
    %init;
}
