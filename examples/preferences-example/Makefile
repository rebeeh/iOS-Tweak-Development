export THEOS_PACKAGE_SCHEME ?= rootless

ifeq ($(THEOS_PACKAGE_SCHEME),rootless)
    export ARCHS = arm64 arm64e
    export TARGET := iphone:clang:latest:15.0
else
    export ARCHS = arm64 arm64e
    export TARGET := iphone:clang:latest:14.0
endif

INSTALL_TARGET_PROCESSES = SpringBoard

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = PrefsExample

PrefsExample_FILES = Tweak.x
PrefsExample_CFLAGS = -fobjc-arc -Wall -Wextra
PrefsExample_FRAMEWORKS = UIKit Foundation

include $(THEOS_MAKE_PATH)/tweak.mk

SUBPROJECTS += prefs
include $(THEOS_MAKE_PATH)/aggregate.mk
