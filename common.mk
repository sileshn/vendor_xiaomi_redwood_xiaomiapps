#
# SPDX-FileCopyrightText: The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

XIAOMIAPPS_PATH := vendor/xiaomi/redwood-xiaomiapps

# Inherit from the proprietary version
$(call inherit-product, $(XIAOMIAPPS_PATH)/common/common-vendor.mk)

# Permissions
PRODUCT_COPY_FILES += \
    $(XIAOMIAPPS_PATH)/configs/permissions/privapp-permissions-miuisoundrecorder.xml:$(TARGET_COPY_OUT_SYSTEM)/etc/permissions/privapp-permissions-miuisoundrecorder.xml \
    $(XIAOMIAPPS_PATH)/configs/permissions/privapp-permissions-miuigallery.xml:$(TARGET_COPY_OUT_SYSTEM)/etc/permissions/privapp-permissions-miuigallery.xml

# Default runtime permissions
PRODUCT_COPY_FILES += \
    $(XIAOMIAPPS_PATH)/configs/default-permissions/default-permissions-miuigallery.xml:$(TARGET_COPY_OUT_SYSTEM)/etc/default-permissions/default-permissions-miuigallery.xml

# Hidden API allowlist
PRODUCT_COPY_FILES += \
    $(XIAOMIAPPS_PATH)/configs/sysconfig/miuigallery-hiddenapi-package-allowlist.xml:$(TARGET_COPY_OUT_SYSTEM)/etc/sysconfig/miuigallery-hiddenapi-package-allowlist.xml
