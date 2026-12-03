export THEOS_PACKAGE_SCHEME = rootless
TARGET := iphone:clang:latest:14.0
ARCHS = arm64 arm64e
INSTALL_TARGET_PROCESSES = Facebook

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = FBGraphQLLog
FBGraphQLLog_FILES = Tweak.xm
FBGraphQLLog_FRAMEWORKS = Foundation UIKit
FBGraphQLLog_CFLAGS = -fobjc-arc -Os -fvisibility=hidden
FBGraphQLLog_LDFLAGS = -Wl,-x

include $(THEOS)/makefiles/tweak.mk
