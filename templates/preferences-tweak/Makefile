export THEOS_PACKAGE_SCHEME ?= rootless
export ARCHS = arm64 arm64e
export TARGET := iphone:clang:latest:15.0
INSTALL_TARGET_PROCESSES = SpringBoard

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = PrefsTweak

PrefsTweak_FILES = Tweak.x
PrefsTweak_CFLAGS = -fobjc-arc -Wall -Wextra
PrefsTweak_FRAMEWORKS = UIKit Foundation

include $(THEOS_MAKE_PATH)/tweak.mk

SUBPROJECTS += prefs
include $(THEOS_MAKE_PATH)/aggregate.mk
