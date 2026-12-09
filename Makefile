FINALPACKAGE = 1

THEOS_PACKAGE_SCHEME = rootless

export TARGET = iphone:clang:14.5
export ADDITIONAL_CFLAGS = -DTHEOS_LEAN_AND_MEAN -fobjc-arc

THEOS_PLATFORM_SDK_ROOT = $(THEOS)/sdks
SDKVERSION = 14.5

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = Little16
Little16_FILES = Tweak.xm

ARCHS = arm64 arm64e

include $(THEOS_MAKE_PATH)/tweak.mk
SUBPROJECTS += little16prefs
include $(THEOS_MAKE_PATH)/aggregate.mk
