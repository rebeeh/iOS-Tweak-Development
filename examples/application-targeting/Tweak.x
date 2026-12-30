#import <UIKit/UIKit.h>
#import <HBLog.h>

%group SettingsHooks
%hook PSUIPrefsListController
- (void)viewDidLoad {
    %orig;
    HBLogDebug(@"[AppTargeting] Settings root view controller loaded.");
}
%end
%end

%group SafariHooks
%hook BrowserController
- (void)viewDidLoad {
    %orig;
    HBLogDebug(@"[AppTargeting] Safari BrowserController loaded.");
}
%end
%end

%ctor {
    NSString *bundleID = [[NSBundle mainBundle] bundleIdentifier];
    NSString *processName = [[NSProcessInfo processInfo] processName];
    HBLogDebug(@"[AppTargeting] Loaded in %@ (%@)", processName, bundleID);

    if ([bundleID isEqualToString:@"com.apple.Preferences"]) {
        %init(SettingsHooks);
    } else if ([bundleID isEqualToString:@"com.apple.mobilesafari"]) {
        %init(SafariHooks);
    }
}
