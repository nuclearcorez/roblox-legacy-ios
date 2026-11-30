TARGET := iphone:clang:6.1:6.0
ARCHS := armv7
DEBUG := 0
FINALPACKAGE := 1
THEOS_PACKAGE_SCHEME :=
THEOS_PLATFORM_DEB_COMPRESSION_TYPE := gzip

THEOS_LEGACY_PREFIX ?= $(THEOS)/toolchain/legacy
TARGET_STRIP := $(THEOS_LEGACY_PREFIX)/bin/arm-apple-darwin11-strip
TARGET_CODESIGN_ALLOCATE := $(THEOS_LEGACY_PREFIX)/bin/arm-apple-darwin11-codesign_allocate
TARGET_CODESIGN_FLAGS := -S -Hsha1

include $(THEOS)/makefiles/common.mk

APPLICATION_NAME := RobloxLegacy
RobloxLegacy_FILES := ../RobloxLegacy/main.m ../RobloxLegacy/RLAppDelegate.m ../RobloxLegacy/RLRobloxAPI.m ../RobloxLegacy/RLExperience.m ../RobloxLegacy/RLDiscoveryAdapter.m
RobloxLegacy_FRAMEWORKS := UIKit Foundation CoreGraphics
RobloxLegacy_CFLAGS := -fno-objc-arc
RobloxLegacy_LDFLAGS := -fuse-ld=$(THEOS_LEGACY_PREFIX)/bin/arm-apple-darwin11-ld -mlinker-version=450 -Wl,-no_data_const -Wl,-no_fixup_chains -Wl,-sdk_version,6.1
RobloxLegacy_USE_MODULES := 0
RobloxLegacy_INSTALL_PATH := /Applications

include $(THEOS_MAKE_PATH)/application.mk
