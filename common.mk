#
# SPDX-FileCopyrightText: The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

XIAOMIAPPS_PATH := vendor/xiaomi/redwood-xiaomiapps

# Inherit from the proprietary version
$(call inherit-product, $(XIAOMIAPPS_PATH)/common/common-vendor.mk)

# The flag defaults to true, set it to false in the device tree before
# inheriting this makefile (or in the environment) to keep the Lineage
# Recorder instead of the MIUI Sound Recorder.
TARGET_USES_MIUI_SOUNDRECORDER ?= true

# The MIUI Gallery is off by default, set the flag to true in the device tree
# before inheriting this makefile (or in the environment) to install it.
# It replaces Glimpse, which stays with the flag false.
TARGET_USES_MIUI_GALLERY ?= false

# MIUI Notes, File Explorer and Compass are off by default, set the flag to true
# in the device tree before inheriting this makefile (or in the environment) to
# install one. None of them replaces another app.
TARGET_USES_MIUI_NOTES ?= false
TARGET_USES_MIUI_FILEEXPLORER ?= false
TARGET_USES_MIUI_COMPASS ?= false

# The scanner opens the QR results of the Nezha and Hongkong cameras of
# redwood-miuicamera. Aperture and the Redwood camera have their own, so it is
# only installed with those two. MIUICAM_CAMERA is the camera that makefile
# picked, so inherit redwood-miuicamera before this one.
ifneq ($(filter nezha hongkong,$(MIUICAM_CAMERA)),)
PRODUCT_PACKAGES += \
    MiuiScanner
endif

# MIUI Gallery, MediaEditor and ExtraPhoto instead of Glimpse.
# MIUIGalleryGlobal overrides Glimpse, so it is only replaced when the flag is
# true.
ifeq ($(TARGET_USES_MIUI_GALLERY),true)
PRODUCT_PACKAGES += \
    ExtraPhotoGlobal \
    MIUIGalleryGlobal \
    MiuiMediaEditor

# Permissions
PRODUCT_COPY_FILES += \
    $(XIAOMIAPPS_PATH)/configs/permissions/privapp-permissions-miuigallery.xml:$(TARGET_COPY_OUT_SYSTEM)/etc/permissions/privapp-permissions-miuigallery.xml

# Default runtime permissions
PRODUCT_COPY_FILES += \
    $(XIAOMIAPPS_PATH)/configs/default-permissions/default-permissions-miuigallery.xml:$(TARGET_COPY_OUT_SYSTEM)/etc/default-permissions/default-permissions-miuigallery.xml

# Hidden API allowlist
PRODUCT_COPY_FILES += \
    $(XIAOMIAPPS_PATH)/configs/sysconfig/miuigallery-hiddenapi-package-allowlist.xml:$(TARGET_COPY_OUT_SYSTEM)/etc/sysconfig/miuigallery-hiddenapi-package-allowlist.xml
endif

# MIUI Sound Recorder instead of the Lineage Recorder.
# MIUISoundRecorder overrides Recorder, so it only replaces it when the flag is
# true.
ifeq ($(TARGET_USES_MIUI_SOUNDRECORDER),true)
PRODUCT_PACKAGES += \
    MIUISoundRecorder

# Permissions
PRODUCT_COPY_FILES += \
    $(XIAOMIAPPS_PATH)/configs/permissions/privapp-permissions-miuisoundrecorder.xml:$(TARGET_COPY_OUT_SYSTEM)/etc/permissions/privapp-permissions-miuisoundrecorder.xml
endif

# MIUI Notes
ifeq ($(TARGET_USES_MIUI_NOTES),true)
PRODUCT_PACKAGES += \
    MIUINotes

# Permissions
PRODUCT_COPY_FILES += \
    $(XIAOMIAPPS_PATH)/configs/permissions/privapp-permissions-miuinotes.xml:$(TARGET_COPY_OUT_SYSTEM)/etc/permissions/privapp-permissions-miuinotes.xml
endif

# MIUI File Explorer
ifeq ($(TARGET_USES_MIUI_FILEEXPLORER),true)
PRODUCT_PACKAGES += \
    MIUIFileExplorer

# Permissions
PRODUCT_COPY_FILES += \
    $(XIAOMIAPPS_PATH)/configs/permissions/privapp-permissions-miuifileexplorer.xml:$(TARGET_COPY_OUT_SYSTEM)/etc/permissions/privapp-permissions-miuifileexplorer.xml
endif

# MIUI Compass, a normal (non privileged) app so it needs no privapp allowlist
ifeq ($(TARGET_USES_MIUI_COMPASS),true)
PRODUCT_PACKAGES += \
    MIUICompassGlobal
endif
