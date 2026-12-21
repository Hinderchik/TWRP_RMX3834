$(call inherit-product, $(SRC_TARGET_DIR)/product/core_64_bit.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/full_base_telephony.mk)
$(call inherit-product, vendor/twrp/config/common.mk)
$(call inherit-product, device/realme/RE5C9F/device.mk)

PRODUCT_DEVICE := RE5C9F
PRODUCT_NAME := twrp_RE5C9F
PRODUCT_BRAND := realme
PRODUCT_MODEL := RMX3834
PRODUCT_MANUFACTURER := realme

PRODUCT_GMS_CLIENTID_BASE := android-oppo
PRODUCT_BUILD_VENDOR_BOOT_IMAGE := true

# Ensure the vendor_ramdisk staging directory is created and packed into
# vendor_boot.img together with the recovery root.
PRODUCT_COPY_FILES += \
    device/realme/RE5C9F/prebuilt/vendor_ramdisk_marker.txt:vendor_ramdisk/etc/twrp_vendor_boot.txt
