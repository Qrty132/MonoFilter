ARCHS = armv7
TARGET = iphone:clang:5.1:5.0

include $(THEOS)/makefiles/common.mk

BUNDLE_NAME = MonoFilterPrefs
MonoFilterPrefs_FILES = MFPListController.m
MonoFilterPrefs_INSTALL_PATH = /Library/PreferenceBundles
MonoFilterPrefs_FRAMEWORKS = UIKit
MonoFilterPrefs_PRIVATE_FRAMEWORKS = Preferences
MonoFilterPrefs_CFLAGS = -fobjc-arc

include $(THEOS_MAKE_PATH)/bundle.mk

internal-stage::
	$(ECHO_NOTHING)mkdir -p $(THEOS_STAGING_DIR)/Library/PreferenceLoader/Preferences$(ECHO_END)
	$(ECHO_NOTHING)cp entry.plist $(THEOS_STAGING_DIR)/Library/PreferenceLoader/Preferences/MonoFilterPrefs.plist$(ECHO_END)
