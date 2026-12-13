#
# SPDX-FileCopyrightText: The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

XIAOMIAPPS_PATH := vendor/xiaomi/redwood-xiaomiapps

# Inherit from the proprietary version
$(call inherit-product, $(XIAOMIAPPS_PATH)/common/common-vendor.mk)
