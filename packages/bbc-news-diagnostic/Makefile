TARGET := iphone:clang:9.3:6.0
ARCHS := armv7

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = BBCNewsDiagnostic
BBCNewsDiagnostic_FILES = Tweak.xm
BBCNewsDiagnostic_FRAMEWORKS = Foundation
BBCNewsDiagnostic_CFLAGS = -fobjc-arc -Wno-deprecated-declarations
BBCNewsDiagnostic_INSTALL_PATH = /Library/MobileSubstrate/DynamicLibraries

include $(THEOS_MAKE_PATH)/tweak.mk
