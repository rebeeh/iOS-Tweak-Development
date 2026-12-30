THEOS_PACKAGE_SCHEME ?= rootless
ARCHS = arm64 arm64e
TARGET := iphone:clang:latest:15.0
INSTALL_TARGET_PROCESSES = SpringBoard

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = ModularTemplate

ModularTemplate_FILES = src/Tweak.x
ModularTemplate_CFLAGS = -fobjc-arc -I./src -Wall -Wextra
ModularTemplate_FRAMEWORKS = UIKit Foundation

include $(THEOS_MAKE_PATH)/tweak.mk
