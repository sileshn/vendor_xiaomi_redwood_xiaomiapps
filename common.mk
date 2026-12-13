#
# SPDX-FileCopyrightText: The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

XIAOMIAPPS_PATH := vendor/xiaomi/redwood-xiaomiapps

# Inherit from the proprietary version
$(call inherit-product, $(XIAOMIAPPS_PATH)/common/common-vendor.mk)

# Permissions
PRODUCT_COPY_FILES += \
    $(XIAOMIAPPS_PATH)/configs/permissions/privapp-permissions-miuisoundrecorder.xml:$(TARGET_COPY_OUT_SYSTEM)/etc/permissions/privapp-permissions-miuisoundrecorder.xml
