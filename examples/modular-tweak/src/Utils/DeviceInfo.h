#import <Foundation/Foundation.h>

@interface AcademyDeviceInfo : NSObject
+ (NSString *)systemSummary;
+ (BOOL)isRootlessEnvironment;
@end
