THEOS ?= $(HOME)/theos
export TARGET = iphone:clang:9.3:6.0
export ARCHS = armv7
DEBUG := 0
FINALPACKAGE := 1

include $(THEOS)/makefiles/common.mk

SUBPROJECTS += packages/bbc-news-legacy
SUBPROJECTS += packages/bbc-news-diagnostic

include $(THEOS_MAKE_PATH)/aggregate.mk
