#import <Foundation/Foundation.h>
#import <HBLog.h>

%ctor {
    HBLogDebug(@"[ModularTemplate] Initialized.");
    %init;
}
