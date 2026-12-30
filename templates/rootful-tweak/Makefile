ARCHS = arm64 arm64e
TARGET := iphone:clang:latest:14.0
INSTALL_TARGET_PROCESSES = SpringBoard

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = RootfulTweak

RootfulTweak_FILES = Tweak.x
RootfulTweak_CFLAGS = -fobjc-arc -Wall -Wextra
RootfulTweak_FRAMEWORKS = UIKit Foundation

include $(THEOS_MAKE_PATH)/tweak.mk
