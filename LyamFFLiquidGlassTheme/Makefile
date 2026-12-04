TARGET := iphone:clang:latest:16.1
ARCHS := arm64

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = LyamFFLiquidGlassTheme

LyamFFLiquidGlassTheme_FILES = Tweak.xm
LyamFFLiquidGlassTheme_FRAMEWORKS = UIKit QuartzCore CoreGraphics
LyamFFLiquidGlassTheme_CFLAGS = -fobjc-arc

include $(THEOS_MAKE_PATH)/tweak.mk
