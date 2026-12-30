#import <UIKit/UIKit.h>
#import "AcademyLogger.h"

%hook UIViewController

- (void)viewDidAppear:(BOOL)animated {
    %orig(animated);
    ACADEMY_LOG_INFO("ViewController appeared: %{public}@", NSStringFromClass([self class]));
}

%end

%ctor {
    ACADEMY_LOG_INFO("StructuredLogger initialized in %{public}@",
                     [[NSProcessInfo processInfo] processName]);
    %init;
}
