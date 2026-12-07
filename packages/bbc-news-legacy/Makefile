TARGET := iphone:clang:9.3:6.0
ARCHS := armv7

include $(THEOS)/makefiles/common.mk

APPLICATION_NAME = BBCNewsLegacy
BBCNewsLegacy_FILES = main.m AppDelegate.m Article.m FeedParser.m NewsViewController.m ArticleViewController.m
BBCNewsLegacy_FRAMEWORKS = UIKit Foundation CoreGraphics
BBCNewsLegacy_RESOURCE_DIRS = Resources
BBCNewsLegacy_CFLAGS = -fobjc-arc -Wno-deprecated-declarations
BBCNewsLegacy_INSTALL_PATH = /Applications

include $(THEOS_MAKE_PATH)/application.mk
