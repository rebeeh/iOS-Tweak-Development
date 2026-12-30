THEOS_PACKAGE_SCHEME ?= rootless

ifeq ($(THEOS_PACKAGE_SCHEME),rootless)
    ARCHS = arm64 arm64e
    TARGET := iphone:clang:latest:15.0
else
    ARCHS = arm64 arm64e
    TARGET := iphone:clang:latest:14.0
endif

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = ClassInspector

ClassInspector_FILES = Tweak.x
ClassInspector_CFLAGS = -fobjc-arc -Wall -Wextra
ClassInspector_FRAMEWORKS = UIKit Foundation

include $(THEOS_MAKE_PATH)/tweak.mk
