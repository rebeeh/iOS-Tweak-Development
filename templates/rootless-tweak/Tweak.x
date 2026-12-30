#import <UIKit/UIKit.h>
#import <rootless.h>
#import <HBLog.h>

%ctor {
    HBLogDebug(@"[RootlessTweak] Support path: %@", ROOT_PATH_NS(@"/Library/Application Support/RootlessTweak"));
    %init;
}
