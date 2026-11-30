TARGET := iphone:clang:6.1:6.1
ARCHS := armv7

include $(THEOS)/makefiles/common.mk

APPLICATION_NAME := RobloxLegacy
RobloxLegacy_FILES := ../RobloxLegacy/main.m ../RobloxLegacy/RLAppDelegate.m ../RobloxLegacy/RLRobloxAPI.m ../RobloxLegacy/RLExperience.m ../RobloxLegacy/RLDiscoveryAdapter.m
RobloxLegacy_FRAMEWORKS := UIKit Foundation
RobloxLegacy_CFLAGS := -fno-objc-arc
RobloxLegacy_INSTALL_PATH := /Applications

include $(THEOS_MAKE_PATH)/application.mk
