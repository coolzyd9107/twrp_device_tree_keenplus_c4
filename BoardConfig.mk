DEVICE_PATH := device/alps/C4

# Architecture (MT6762 / MT6765 - Cortex-A53 ARM64)
TARGET_ARCH := arm64
TARGET_ARCH_VARIANT := armv8-a
TARGET_CPU_ABI := arm64-v8a
TARGET_CPU_ABI2 :=
TARGET_CPU_VARIANT := generic
TARGET_CPU_VARIANT_RUNTIME := cortex-a53

TARGET_2ND_ARCH := arm
TARGET_2ND_ARCH_VARIANT := armv7-a-neon
TARGET_2ND_CPU_ABI := armeabi-v7a
TARGET_2ND_CPU_ABI2 := armeabi
TARGET_2ND_CPU_VARIANT := generic
TARGET_2ND_CPU_VARIANT_RUNTIME := cortex-a53

# Platform & Bootloader
TARGET_BOARD_PLATFORM := mt6765
TARGET_BOOTLOADER_BOARD_NAME := k62v1_64_bsp
TARGET_NO_BOOTLOADER := true
TARGET_USES_UEFI := true
ENABLE_CPUSETS := true
ENABLE_SCHEDBOOST := true

# Kernel & Prebuilt DTB (extracted from stock boot_a.img, Header v2)
# C4 stock kernel disables CONFIG_SECURITY_SELINUX_DEVELOP while hardcoding permissive;
# prebuilt/kernel is patched (sel_read_enforce: mov w3, wzr -> mov w3, #1 at 0x35dabc)
# so user/userdebug/TWRP init sees getenforce()==1 and never calls security_setenforce(1) -> -EINVAL,
# while avc_denied remains permissive (0) for legacy Android 12 MTK vendor HALs.
BOARD_KERNEL_CMDLINE := bootopt=64S3,32N2,64N2
BOARD_KERNEL_BASE := 0x00000000
BOARD_KERNEL_PAGESIZE := 2048
BOARD_KERNEL_OFFSET := 0x40080000
BOARD_RAMDISK_OFFSET := 0x51b00000
BOARD_KERNEL_SECOND_OFFSET := 0x00000000
BOARD_KERNEL_TAGS_OFFSET := 0x47880000
BOARD_DTB_OFFSET := 0x47880000

BOARD_BOOTIMG_HEADER_VERSION := 2
BOARD_KERNEL_IMAGE_NAME := kernel
TARGET_PREBUILT_KERNEL := $(DEVICE_PATH)/prebuilt/kernel
BOARD_PREBUILT_DTBIMAGE_DIR := $(DEVICE_PATH)/prebuilt/dtb
BOARD_INCLUDE_DTB_IN_BOOTIMG := true

BOARD_MKBOOTIMG_ARGS += \
    --kernel_offset $(BOARD_KERNEL_OFFSET) \
    --ramdisk_offset $(BOARD_RAMDISK_OFFSET) \
    --second_offset $(BOARD_KERNEL_SECOND_OFFSET) \
    --tags_offset $(BOARD_KERNEL_TAGS_OFFSET) \
    --dtb_offset $(BOARD_DTB_OFFSET) \
    --header_version $(BOARD_BOOTIMG_HEADER_VERSION)

# Kernel only enables CONFIG_RD_GZIP=y (LZMA/XZ/LZ4 are disabled in stock kernel)
BOARD_RAMDISK_USE_LZ4 := false

# A/B Recovery-in-Boot
BOARD_USES_RECOVERY_AS_BOOT := true
TARGET_NO_RECOVERY := true
BOARD_BUILD_SYSTEM_ROOT_IMAGE := false
# Do NOT inject twrpfastboot=1 so flashed boot.img honors androidboot.force_normal_boot=1 and boots Android normally
TW_NO_FASTBOOT_BOOT := true

# Partition Sizes (verified from stock C4-MT6762-Stock images & super.img LP metadata)
BOARD_FLASH_BLOCK_SIZE := 131072
BOARD_BOOTIMAGE_PARTITION_SIZE := 33554432
BOARD_DTBOIMG_PARTITION_SIZE := 8388608

# Dynamic Partitions (super = 4,976,541,696 bytes; group = main)
BOARD_SUPER_PARTITION_SIZE := 4976541696
BOARD_SUPER_PARTITION_GROUPS := main
BOARD_MAIN_SIZE := 4972347392
BOARD_MAIN_PARTITION_LIST := system system_ext product vendor odm vendor_dlkm system_dlkm

# Filesystems
BOARD_HAS_LARGE_FILESYSTEM := true
BOARD_SYSTEMIMAGE_PARTITION_TYPE := ext4
BOARD_USERDATAIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_VENDORIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_USES_METADATA_PARTITION := true
TARGET_USERIMAGES_USE_EXT4 := true
TARGET_COPY_OUT_VENDOR := vendor

# Recovery Fstab
TARGET_RECOVERY_FSTAB := $(DEVICE_PATH)/recovery/root/system/etc/recovery.fstab

# Verified Boot (AVB 1.2)
BOARD_AVB_ENABLE := true
BOARD_AVB_MAKE_VBMETA_IMAGE_ARGS += --flags 3
BOARD_AVB_BOOT_KEY_PATH := external/avb/test/data/testkey_rsa2048.pem
BOARD_AVB_BOOT_ALGORITHM := SHA256_RSA2048
BOARD_AVB_BOOT_ROLLBACK_INDEX := 0
BOARD_AVB_BOOT_ROLLBACK_INDEX_LOCATION := 0

# Universal future-proof OS version & security patch so Keymaster 4.1 upgrades keys in /tmp
# and decrypts /data across ANY Android version (Android 13 / 14 / 15 / 16 / 17+ / GSIs)
PLATFORM_VERSION := 99.87.36
PLATFORM_VERSION_LAST_STABLE := $(PLATFORM_VERSION)
PLATFORM_SECURITY_PATCH := 2099-12-31
VENDOR_SECURITY_PATCH := $(PLATFORM_SECURITY_PATCH)
BOOT_SECURITY_PATCH := $(PLATFORM_SECURITY_PATCH)

# TWRP UI & Hardware (720x1280, 320dpi, BGRA_8888 FBDEV, mtk-tpd touch, lcd-backlight max=255)
TW_THEME := portrait_hdpi
DEVICE_SCREEN_WIDTH := 720
DEVICE_SCREEN_HEIGHT := 1280
TARGET_RECOVERY_PIXEL_FORMAT := BGRA_8888
TW_BRIGHTNESS_PATH := "/sys/class/leds/lcd-backlight/brightness"
TW_MAX_BRIGHTNESS := 255
TW_DEFAULT_BRIGHTNESS := 128
TW_EXTRA_LANGUAGES := false
TW_DEFAULT_LANGUAGE := zh_CN
TW_INPUT_BLACKLIST := "hbtp_vm"

# TWRP Features (optimized to fit 32MB GZIP boot partition with full FBEv2, MTP, Fastbootd, Chinese UI, Logcat)
TW_USE_TOOLBOX := true
TW_INCLUDE_REPACKTOOLS := true
TW_INCLUDE_RESETPROP := true
TW_INCLUDE_LIBRESETPROP := true
TW_INCLUDE_FASTBOOTD := true
TW_EXCLUDE_DEFAULT_USB_INIT := true
TW_HAS_MTP := true
TW_EXCLUDE_TWRPAPP := true
TW_EXCLUDE_APEX := true
TW_EXCLUDE_BASH := true
TW_EXCLUDE_NANO := true
TW_EXCLUDE_ZIP := true
TW_EXCLUDE_LPDUMP := true
TW_EXCLUDE_LPTOOLS := true
TW_EXCLUDE_TZDATA := true
TW_EXCLUDE_LIBXML2 := true
TW_NO_EXFAT := true
TWRP_INCLUDE_LOGCAT := false
TARGET_USES_LOGD := false

# Crypto / FBEv2 (aes-256-xts:aes-256-cts:v2 + /metadata/vold/metadata_encryption)
TW_INCLUDE_CRYPTO := true
TW_INCLUDE_CRYPTO_FBE := true
TW_INCLUDE_FBE_METADATA_DECRYPT := true
TW_USE_FSCRYPT_POLICY := 2
TW_FORCE_KEYMASTER_VER := true

# Include pure-software Keymaster 4.1 & Gatekeeper 1.0 binaries & libs in recovery ramdisk
TARGET_RECOVERY_DEVICE_MODULES += \
    android.hardware.keymaster@4.1-service \
    android.hardware.gatekeeper@1.0-service.software \
    libkeymaster4 \
    libkeymaster41 \
    libsoft_attestation_cert
RECOVERY_BINARY_SOURCE_FILES += \
    $(TARGET_OUT_VENDOR_EXECUTABLES)/hw/android.hardware.keymaster@4.1-service \
    $(TARGET_OUT_VENDOR_EXECUTABLES)/hw/android.hardware.gatekeeper@1.0-service.software
RECOVERY_LIBRARY_SOURCE_FILES += \
    $(TARGET_OUT_SHARED_LIBRARIES)/libkeymaster4.so \
    $(TARGET_OUT_SHARED_LIBRARIES)/libkeymaster41.so \
    $(TARGET_OUT_SHARED_LIBRARIES)/libsoft_attestation_cert.so

# Misc Build Flags
ALLOW_MISSING_DEPENDENCIES := true
BUILD_BROKEN_ELF_PREBUILT_PRODUCT_COPY_FILES := true
BUILD_BROKEN_DUP_RULES := true
