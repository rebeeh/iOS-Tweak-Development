#import <Foundation/Foundation.h>
#import <os/log.h>

os_log_t AcademyLogHandle(void);

#define ACADEMY_LOG_INFO(fmt, ...) \
    os_log_info(AcademyLogHandle(), fmt, ##__VA_ARGS__)

#define ACADEMY_LOG_ERROR(fmt, ...) \
    os_log_error(AcademyLogHandle(), fmt, ##__VA_ARGS__)
