#import <UIKit/UIKit.h>
#import <HBLog.h>

static BOOL gEnabled = YES;

static void LoadPreferences(void) {
    NSUserDefaults *prefs = [[NSUserDefaults alloc] initWithSuiteName:@"com.yourname.prefstweak"];
    id val = [prefs objectForKey:@"isEnabled"];
    gEnabled = val ? [val boolValue] : YES;
}

%ctor {
    LoadPreferences();
    HBLogDebug(@"[PrefsTweak] Loaded (isEnabled=%d).", gEnabled);
    %init;
}
