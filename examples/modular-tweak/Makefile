THEOS_PACKAGE_SCHEME ?= rootless

ifeq ($(THEOS_PACKAGE_SCHEME),rootless)
    ARCHS = arm64 arm64e
    TARGET := iphone:clang:latest:15.0
else
    ARCHS = arm64 arm64e
    TARGET := iphone:clang:latest:14.0
endif

INSTALL_TARGET_PROCESSES = SpringBoard

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = ModularTweak

ModularTweak_FILES = \
    src/Tweak.x \
    src/Modules/BannerModule.x \
    src/Utils/DeviceInfo.m

ModularTweak_CFLAGS = -fobjc-arc -I./src -Wall -Wextra
ModularTweak_FRAMEWORKS = UIKit Foundation

include $(THEOS_MAKE_PATH)/tweak.mk
