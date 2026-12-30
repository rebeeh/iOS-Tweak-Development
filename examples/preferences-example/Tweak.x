#import <UIKit/UIKit.h>
#import <HBLog.h>

static BOOL gEnabled = YES;

static void LoadPreferences(void) {
    NSUserDefaults *prefs = [[NSUserDefaults alloc] initWithSuiteName:@"com.academy.prefsexample"];
    id enabledObj = [prefs objectForKey:@"isEnabled"];
    gEnabled = enabledObj ? [enabledObj boolValue] : YES;
    HBLogDebug(@"[PrefsExample] Preferences loaded: isEnabled=%d", gEnabled);
}

static void PreferencesChanged(CFNotificationCenterRef center, void *observer,
                               CFStringRef name, const void *object, CFDictionaryRef userInfo) {
    LoadPreferences();
}

%hook SpringBoard

- (void)applicationDidFinishLaunching:(id)application {
    %orig;
    if (gEnabled) {
        HBLogDebug(@"[PrefsExample] Feature is active on launch.");
    }
}

%end

%ctor {
    LoadPreferences();
    CFNotificationCenterAddObserver(
        CFNotificationCenterGetDarwinNotifyCenter(),
        NULL,
        PreferencesChanged,
        CFSTR("com.academy.prefsexample/ReloadPrefs"),
        NULL,
        CFNotificationSuspensionBehaviorDeliverImmediately
    );
    %init;
}
