#import <UIKit/UIKit.h>
#import <HBLog.h>

%ctor {
    HBLogDebug(@"[MyTweak] Loaded.");
    %init;
}
