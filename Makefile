ARCHS = armv7
TARGET = iphone:clang:5.1:5.0
THEOS_DEVICE_IP = 192.168.1.162

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = MonoFilter
MonoFilter_FILES = Tweak.x
MonoFilter_FRAMEWORKS = UIKit QuartzCore
MonoFilter_CFLAGS = -fobjc-arc -O3

include $(THEOS_MAKE_PATH)/tweak.mk

SUBPROJECTS += monofilterprefs
include $(THEOS_MAKE_PATH)/aggregate.mk

after-install::
	install.exec "killall -9 SpringBoard"
