# Inherit from those products. Most specific first.
$(call inherit-product, $(SRC_TARGET_DIR)/product/core_64_bit.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/aosp_base.mk)

# Install GSI keys into ramdisk
$(call inherit-product, $(SRC_TARGET_DIR)/product/gsi_keys.mk)

# Inherit common TWRP configuration
$(call inherit-product, vendor/twrp/config/common.mk)

# Inherit device configuration
$(call inherit-product, device/alps/C4/device.mk)

PRODUCT_DEVICE := C4
PRODUCT_NAME := twrp_C4
PRODUCT_BRAND := C4
PRODUCT_MODEL := C4
PRODUCT_MANUFACTURER := alps
PRODUCT_RELEASE_NAME := C4

PRODUCT_GMS_CLIENTID_BASE := android-alps
