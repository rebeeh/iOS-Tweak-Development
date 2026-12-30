#import <UIKit/UIKit.h>
#import <HBLog.h>

%hook SpringBoard

- (void)applicationDidFinishLaunching:(id)application {
    %orig;
    HBLogDebug(@"[HelloWorld] SpringBoard finished launching!");
}

%end

%ctor {
    HBLogDebug(@"[HelloWorld] Constructor invoked.");
    %init;
}
