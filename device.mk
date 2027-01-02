LOCAL_PATH := device/alps/C4

# A/B & Dynamic Partitions & Virtual A/B
AB_OTA_UPDATER := true
PRODUCT_VIRTUAL_AB_OTA := true
AB_OTA_PARTITIONS += \
    boot \
    system \
    system_ext \
    vendor \
    product

PRODUCT_USE_DYNAMIC_PARTITIONS := true

# Update Engine, Boot Control, Fastbootd
PRODUCT_PACKAGES += \
    update_engine \
    update_engine_sideload \
    update_verifier \
    android.hardware.boot@1.2-service \
    fastbootd

# Pure-software Keymaster 4.1 & Gatekeeper 1.0 (matches C4 stock vendor HALs)
PRODUCT_PACKAGES += \
    android.hardware.keymaster@4.1-service \
    android.hardware.gatekeeper@1.0-service.software

# Soong namespaces
PRODUCT_SOONG_NAMESPACES += \
    $(LOCAL_PATH)
