THEOS_PACKAGE_SCHEME = rootless

include $(THEOS)/makefiles/common.mk

ARCHS = arm64 arm64e

BUNDLE_NAME = Little16

Little16_FILES = L16RootListController.m
Little16_FRAMEWORKS = UIKit
Little16_INSTALL_PATH = /Library/PreferenceBundles
Little16_PRIVATE_FRAMEWORKS = Preferences

include $(THEOS_MAKE_PATH)/bundle.mk
