#
# Copyright (C) 2021 The LineageOS Project
#
# SPDX-License-Identifier: Apache-2.0
#

COMMON_PATH := device/xiaomi/sm7250-common

BUILD_BROKEN_ELF_PREBUILT_PRODUCT_COPY_FILES := true

# Architecture
TARGET_ARCH := arm64
TARGET_ARCH_VARIANT := armv8-2a-dotprod
TARGET_CPU_ABI := arm64-v8a
TARGET_CPU_ABI2 :=
TARGET_CPU_VARIANT := generic
TARGET_CPU_VARIANT_RUNTIME := cortex-a76

TARGET_2ND_ARCH := arm
TARGET_2ND_ARCH_VARIANT := armv8-2a
TARGET_2ND_CPU_ABI := armeabi-v7a
TARGET_2ND_CPU_ABI2 := armeabi
TARGET_2ND_CPU_VARIANT := generic
TARGET_CPU_VARIANT_RUNTIME := cortex-a76

# Audio
AUDIO_FEATURE_ENABLED_AHAL_EXT := false
AUDIO_FEATURE_ENABLED_DLKM := true
AUDIO_FEATURE_ENABLED_DS2_DOLBY_DAP := true
AUDIO_FEATURE_ENABLED_DTS_EAGLE := false
AUDIO_FEATURE_ENABLED_DYNAMIC_LOG := false
AUDIO_FEATURE_ENABLED_EXTENDED_COMPRESS_FORMAT := true
AUDIO_FEATURE_ENABLED_GEF_SUPPORT := true
AUDIO_FEATURE_ENABLED_GKI := false
AUDIO_FEATURE_ENABLED_HW_ACCELERATED_EFFECTS := false
AUDIO_FEATURE_ENABLED_INSTANCE_ID := true
AUDIO_FEATURE_ENABLED_PROXY_DEVICE := true
AUDIO_FEATURE_ENABLED_SSR := false
BOARD_SUPPORTS_SOUND_TRIGGER := true
BOARD_USES_ALSA_AUDIO := true
USE_CUSTOM_AUDIO_POLICY := 1

# Bootloader
TARGET_BOOTLOADER_BOARD_NAME := lito
TARGET_NO_BOOTLOADER := true

# Camera
# [lineage-23.2 migration] TARGET_CAMERA_OVERRIDE_FORMAT_FROM_RESERVED is now a
# hard error in vendor/lineage/config/BoardConfigSoong.mk; the camera HAL select
# branch uses true/default, so the _bool variant must be used.
$(call soong_config_set_bool,camera,override_format_from_reserved,true)
TARGET_USES_YCRCB_CAMERA_ENCODE := true

# Display
BOARD_USES_ADRENO := true
TARGET_ADDITIONAL_GRALLOC_10_USAGE_BITS := 0x546C00000000
TARGET_GRALLOC_HANDLE_HAS_RESERVED_SIZE := true
TARGET_NO_RAW10_CUSTOM_FORMAT := true
TARGET_USES_COLOR_METADATA := true
ifeq ($(TARGET_HAS_UDFPS),true)
TARGET_USES_FOD_ZPOS := false
endif

# Display HDR
TARGET_HAS_HDR_DISPLAY := true

# LiveDisplay
# sysfs: expose ISunlightEnhancement/default on the dsi-display hbm node.
# sdm: AIDL successor of the removed vendor.lineage.livedisplay@2.0-service-sdm
#      HIDL module; provides IPictureAdjustment/IDisplayModes through
#      libsdm-disp-vndapis.so.
SOONG_CONFIG_NAMESPACES += livedisplay_sysfs livedisplay_sdm
SOONG_CONFIG_livedisplay_sysfs := enable_se
SOONG_CONFIG_livedisplay_sdm := enable_dm enable_pa
$(call soong_config_set_bool,livedisplay_sysfs,enable_se,true)
# LiveDisplay DM (IDisplayModes) exposes raw QDCM mode names (enhanced,
# video1, GM_1, ...) and replaces the AOSP Settings -> Display -> Colors page
# via settings:replacesKey="color_mode". Those QDCM modes are applied through
# the legacy disp API side channel, which does not update SurfaceFlinger's
# color state, so selections are not reliably visible. Keep DM off: the AOSP
# four color modes (Natural/Boosted/Saturated/Adaptive) remain visible and go
# through SF/HWC -> SDM. Picture adjustment (PA) is unaffected.
$(call soong_config_set_bool,livedisplay_sdm,enable_dm,false)
$(call soong_config_set_bool,livedisplay_sdm,enable_pa,true)

# Filesystem
TARGET_FS_CONFIG_GEN := $(COMMON_PATH)/config.fs

# Fingerprint
SOONG_CONFIG_NAMESPACES += XIAOMI_LITO_FINGERPRINT
SOONG_CONFIG_XIAOMI_LITO_FINGERPRINT := FOD
SOONG_CONFIG_XIAOMI_LITO_FINGERPRINT_FOD ?= false
ifeq ($(TARGET_HAS_UDFPS),true)
SOONG_CONFIG_XIAOMI_LITO_FINGERPRINT_FOD := true
# [lineage-23.2 migration] TARGET_SURFACEFLINGER_UDFPS_LIB is now a hard error;
# the frameworks/native .../Android.bp select branch uses any @ flag_val /
# default, so the string variant of soong_config_set is used (not _bool).
$(call soong_config_set,surfaceflinger,udfps_lib,//hardware/xiaomi:libudfps_extension.xiaomi)
endif

# FM
BOARD_HAVE_QCOM_FM := true

# HIDL
# [lineage-23.2 migration] vendor/lineage/config/device_framework_matrix.xml no
# longer exists in the lineage-23.2 base, so a local lineage_framework_matrix.xml
# (based on the older vendor/lineage copy) is used instead.
DEVICE_FRAMEWORK_COMPATIBILITY_MATRIX_FILE += \
    $(COMMON_PATH)/framework_compatibility_matrix.xml \
    $(COMMON_PATH)/lineage_framework_matrix.xml
DEVICE_MATRIX_FILE += $(COMMON_PATH)/compatibility_matrix.xml
DEVICE_MANIFEST_FILE += $(COMMON_PATH)/manifest.xml

# Init
# [lineage-23.2 migration] TARGET_INIT_VENDOR_LIB is now a hard error. The
# system/core/init/Android.bp select uses any @ flag_val / default, so the
# string variant is used.
# Note: the device-level BoardConfig.mk (vangogh / monet) overrides the same
# namespace with its own init_xiaomi_<device>, so a fallback default here in
# common is unnecessary (a later Soong namespace setting wins). Following monet,
# common no longer provides a default.
# The line below is kept for the recovery module and does not affect Soong.
TARGET_RECOVERY_DEVICE_MODULES ?= init_xiaomi_lito

# Kernel: mainline Linux 7.3 from ThingOfNull/android_kernel_xiaomi_sm7250,
# branch mainline-7.3-debug, built separately with vangogh_defconfig. Put the
# Image and the DTB (with /chosen/bootargs injected, see dtb-bootargs.txt) in
# VANGOGH_73_KERNEL_DIR before building. The dtbo partition must stay erased
# on 7.3 (the bootloader rejects the 4.19 overlay), so no dtbo is generated.
VANGOGH_73_KERNEL_DIR ?= $(COMMON_PATH)/prebuilt-73
BOARD_KERNEL_BASE := 0x00000000
BOARD_KERNEL_IMAGE_NAME := Image
BOARD_KERNEL_PAGESIZE := 4096
BOARD_KERNEL_SEPARATED_DTBO := false
BOARD_INCLUDE_DTB_IN_BOOTIMG := true
TARGET_PREBUILT_KERNEL := $(VANGOGH_73_KERNEL_DIR)/Image
BOARD_PREBUILT_DTBIMAGE_DIR := $(VANGOGH_73_KERNEL_DIR)
# The kernel source only provides the UAPI headers (make headers_install) for
# generated_kernel_includes; the kernel itself comes from TARGET_PREBUILT_KERNEL.
TARGET_KERNEL_SOURCE := kernel/xiaomi/sm7250
TARGET_KERNEL_CONFIG := vangogh_defconfig
TARGET_FORCE_PREBUILT_KERNEL := true
# With a prebuilt kernel TARGET_KERNEL_VERSION would otherwise resolve to "."
# and break the version comparisons in kernel.mk.
TARGET_KERNEL_VERSION := 7.3

BOARD_BOOT_HEADER_VERSION := 2
# Match the working H2 mkbootimg offsets. Lineage mkbootimg defaults to
# ramdisk_offset=0x01000000 and dtb_offset=0x01f00000, which differ from the
# reference image, so they must be overridden explicitly.
BOARD_MKBOOTIMG_ARGS += --header_version $(BOARD_BOOT_HEADER_VERSION)
BOARD_MKBOOTIMG_ARGS += --kernel_offset 0x00008000 --ramdisk_offset 0x03100000
BOARD_MKBOOTIMG_ARGS += --second_offset 0x00000000 --tags_offset 0x00000100
BOARD_MKBOOTIMG_ARGS += --dtb_offset 0x0000000003300000

# ----------------------------------------------------------------------------
# Kernel cmdline carried in the boot header (must stay under 512 bytes: the
# vangogh LK only forwards the first 512 bytes of the boot-header main cmdline).
# Additional parameters (ramoops_memreserve, ttyGS0, vangogh.asidoff, etc.) go
# through the DTB /chosen/bootargs, which is already injected into
# prebuilt-73/sm7250-xiaomi-vangogh-usbserial.dtb; the source text is in
# prebuilt-73/dtb-bootargs.txt. Keep both places in sync or the image will not
# match the prebuilt.
# ----------------------------------------------------------------------------
BOARD_KERNEL_CMDLINE := console=ttyMSM0,115200n8 panic=5 log_buf_len=4M androidboot.selinux=permissive androidboot.fstab_suffix=qcom androidboot.hardware=qcom cma=384M firmware_class.path=/vendor/firmware_mnt/image vangogh.hb=30 vangogh.reboot=300 vangogh.dump=1000,500 vangogh.runs=3000 vangogh.safereset=1 vangogh.nobarkpanic=1 printk.devkmsg=on kpti=off cgroup.memory=nokmem,nosocket msm.a620_ifpc=0 msm.enable_preemption=0 androidboot.init_fatal_reboot_target=recovery androidboot.init_log_severity=debug

# Lineage Health
# [lineage-23.2 migration] TARGET_HEALTH_CHARGING_CONTROL_SUPPORTS_BYPASS is now
# a hard error. The hardware/lineage/interfaces/health/aidl/default/Android.bp
# select branch is true/false/default, so the _bool variant must be used.
$(call soong_config_set_bool,lineage_health,charging_control_supports_bypass,false)
# No verified writable charging control node; report unsupported.
$(call soong_config_set_bool,lineage_health,charging_control_supports_toggle,false)

# Media
TARGET_USES_ION := true

# Partitions
BOARD_BOOTIMAGE_PARTITION_SIZE := 134217728
BOARD_CACHEIMAGE_PARTITION_SIZE := 402653184
BOARD_DTBOIMG_PARTITION_SIZE := 33554432
BOARD_RECOVERYIMAGE_PARTITION_SIZE := 134217728
include vendor/lineage/config/BoardConfigReservedSize.mk

BOARD_ODMIMAGE_PARTITION_RESERVED_SIZE := 30720000
BOARD_VENDORIMAGE_PARTITION_RESERVED_SIZE := 30720000
BOARD_CACHEIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_PRODUCTIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_SYSTEMIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_SYSTEM_EXTIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_VENDORIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_ODMIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_SUPER_PARTITION_GROUPS := qti_dynamic_partitions
BOARD_SUPER_PARTITION_SIZE := 13922271232
BOARD_QTI_DYNAMIC_PARTITIONS_PARTITION_LIST := odm product system system_ext vendor
BOARD_QTI_DYNAMIC_PARTITIONS_SIZE := 13922267136 # (BOARD_SUPER_PARTITION_SIZE - 4MiB)
BOARD_FLASH_BLOCK_SIZE := 262144 # (BOARD_KERNEL_PAGESIZE * 64)
BOARD_USES_METADATA_PARTITION := true
TARGET_COPY_OUT_ODM := odm
TARGET_COPY_OUT_PRODUCT := product
TARGET_COPY_OUT_SYSTEM_EXT := system_ext
TARGET_COPY_OUT_VENDOR := vendor

# Platform
BOARD_VENDOR := xiaomi
BOARD_USES_QCOM_HARDWARE := true
TARGET_BOARD_PLATFORM := lito

# Properties
TARGET_ODM_PROP += $(COMMON_PATH)/odm.prop
TARGET_PRODUCT_PROP += $(COMMON_PATH)/product.prop
TARGET_VENDOR_PROP += $(COMMON_PATH)/vendor.prop

# Recovery
TARGET_RECOVERY_FSTAB := $(COMMON_PATH)/rootdir/etc/fstab.qcom
BOARD_INCLUDE_DTB_IN_BOOTIMG := true
# 7.3 does not generate a dtbo (see the Kernel section), so
# BOARD_INCLUDE_RECOVERY_DTBO is left undefined: build/make tests it with
# `ifdef`, and even a false value would be true, making mkbootimg fail on an
# empty --recovery_dtbo argument.
TARGET_RECOVERY_PIXEL_FORMAT := RGBX_8888
TARGET_USERIMAGES_USE_EXT4 := true
TARGET_USERIMAGES_USE_F2FS := true

# Releasetools
TARGET_RELEASETOOLS_EXTENSIONS := $(COMMON_PATH)

# RIL
ENABLE_VENDOR_RIL_SERVICE := true

# Security patch level
VENDOR_SECURITY_PATCH := $(PLATFORM_SECURITY_PATCH)

# Sepolicy
include device/lineage/sepolicy/libperfmgr/sepolicy.mk
include device/qcom/sepolicy_vndr/SEPolicy.mk
SYSTEM_EXT_PRIVATE_SEPOLICY_DIRS += $(COMMON_PATH)/sepolicy/private
SYSTEM_EXT_PUBLIC_SEPOLICY_DIRS += $(COMMON_PATH)/sepolicy/public
BOARD_VENDOR_SEPOLICY_DIRS += $(COMMON_PATH)/sepolicy/vendor

# Verified Boot
BOARD_AVB_ENABLE := true
BOARD_AVB_MAKE_VBMETA_IMAGE_ARGS += --flags 3
BOARD_AVB_MAKE_VBMETA_SYSTEM_IMAGE_ARGS += --flags 3
BOARD_AVB_VBMETA_SYSTEM := system system_ext product
BOARD_AVB_VBMETA_SYSTEM_KEY_PATH := external/avb/test/data/testkey_rsa4096.pem
BOARD_AVB_VBMETA_SYSTEM_ALGORITHM := SHA256_RSA4096
BOARD_AVB_VBMETA_SYSTEM_ROLLBACK_INDEX := $(PLATFORM_SECURITY_PATCH_TIMESTAMP)
BOARD_AVB_VBMETA_SYSTEM_ROLLBACK_INDEX_LOCATION := 2
BOARD_AVB_RECOVERY_KEY_PATH := external/avb/test/data/testkey_rsa4096.pem
BOARD_AVB_RECOVERY_ALGORITHM := SHA256_RSA4096
BOARD_AVB_RECOVERY_ROLLBACK_INDEX := 1
BOARD_AVB_RECOVERY_ROLLBACK_INDEX_LOCATION := 1

# WiFi
BOARD_WLAN_DEVICE := qcwcn
BOARD_HOSTAPD_DRIVER := NL80211
BOARD_HOSTAPD_PRIVATE_LIB := lib_driver_cmd_$(BOARD_WLAN_DEVICE)
BOARD_WPA_SUPPLICANT_DRIVER := NL80211
BOARD_WPA_SUPPLICANT_PRIVATE_LIB := lib_driver_cmd_$(BOARD_WLAN_DEVICE)
WIFI_DRIVER_DEFAULT := qca_cld3
WIFI_DRIVER_STATE_CTRL_PARAM := "/dev/wlan"
WIFI_DRIVER_STATE_OFF := "OFF"
WIFI_DRIVER_STATE_ON := "ON"
WIFI_HIDL_FEATURE_AWARE := true
WIFI_HIDL_FEATURE_DUAL_INTERFACE := true
WIFI_HIDL_UNIFIED_SUPPLICANT_SERVICE_RC_ENTRY := true
WPA_SUPPLICANT_VERSION := VER_0_8_X

# Soong's kati variable check wants these defined even though this device
# builds its kernel outside the Lineage kernel flow (mainline-73 tree).
KERNEL_BUILD_OUT_PREFIX := $(BUILD_TOP)/
TARGET_KERNEL_PLATFORM_TARGET :=

# Lineage build-system configs: kernel vars (KERNEL_BUILD_OUT_PREFIX,
# TARGET_KERNEL_PLATFORM_TARGET, KERNEL_MAKE_CMD, ...) must be defined and
# then exported to Soong's lineageVarsPlugin namespace, otherwise
# vendor/lineage/build/soong/Android.bp aborts with "unknown variable".
include vendor/lineage/config/BoardConfigKernel.mk
include vendor/lineage/config/BoardConfigSoong.mk

# minigbm: select the MSM backend so DRV_MSM is defined and the Adreno
# backend is compiled into libminigbm_gralloc (otherwise the AIDL
# allocator fails with "Failed to initialize driver.").
$(call soong_config_set,minigbm,platform,msm)

# Inherit the proprietary files
include vendor/xiaomi/sm7250-common/BoardConfigVendor.mk
