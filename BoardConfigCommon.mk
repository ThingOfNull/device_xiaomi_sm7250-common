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
# [lineage-23.2 迁移] TARGET_CAMERA_OVERRIDE_FORMAT_FROM_RESERVED 已被
# vendor/lineage/config/BoardConfigSoong.mk 强制报错；camera HAL 的 select
# 分支用 true/default，必须用 _bool 版本。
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
# [lineage-23.2 迁移] TARGET_SURFACEFLINGER_UDFPS_LIB 已被强制报错；
# frameworks/native .../Android.bp 的 select 分支用 any @ flag_val / default，
# 所以用 string 版本的 soong_config_set（非 _bool）。
$(call soong_config_set,surfaceflinger,udfps_lib,//hardware/xiaomi:libudfps_extension.xiaomi)
endif

# FM
BOARD_HAVE_QCOM_FM := true

# HIDL
# [lineage-23.2 迁移] vendor/lineage/config/device_framework_matrix.xml 在
# lineage-23.2 base 里已不存在，改用本地 lineage_framework_matrix.xml
# （内容由 patch 11 基于 vendor/lineage 老版本提取）。
DEVICE_FRAMEWORK_COMPATIBILITY_MATRIX_FILE += \
    $(COMMON_PATH)/framework_compatibility_matrix.xml \
    $(COMMON_PATH)/lineage_framework_matrix.xml
DEVICE_MATRIX_FILE += $(COMMON_PATH)/compatibility_matrix.xml
DEVICE_MANIFEST_FILE += $(COMMON_PATH)/manifest.xml

# Init
# [lineage-23.2 迁移] TARGET_INIT_VENDOR_LIB 已被强制报错。
# system/core/init/Android.bp 的 select 用 any @ flag_val / default，用 string 版本。
# 注意：device 层（vangogh / monet）自己的 BoardConfig.mk 会用同样的 namespace 覆盖
# 成自己的 init_xiaomi_<device>，所以 common 这里只给个回退用途的默认值是没必要的
# （Soong namespace 后设优先）。照 monet 写法，common 不再提供默认。
# 下面这行保留给 recovery 模块使用，不影响 Soong。
TARGET_RECOVERY_DEVICE_MODULES ?= init_xiaomi_lito

# Kernel
BOARD_KERNEL_BASE := 0x00000000
BOARD_KERNEL_IMAGE_NAME := Image
BOARD_KERNEL_PAGESIZE := 4096
BOARD_KERNEL_SEPARATED_DTBO := true
BOARD_INCLUDE_DTB_IN_BOOTIMG := true

BOARD_BOOT_HEADER_VERSION := 2
BOARD_MKBOOTIMG_ARGS += --header_version $(BOARD_BOOT_HEADER_VERSION)

# ----------------------------------------------------------------------------
# Kernel cmdline. Keep it short: the vangogh LK bootloader passes only the
# first 512 bytes (BOOT_ARGS_SIZE) of the boot-header v2 main cmdline to the
# kernel; extra_cmdline is not forwarded. Extra RCU/WiFi parameters belong in
# lito.dtsi chosen.bootargs, which is not truncated.
# ----------------------------------------------------------------------------

# ramoops: xiaomi/qcom private early_param, 1MB reserved for pstore crash logs
BOARD_KERNEL_CMDLINE += ramoops_memreserve=0x100000
# panic=5: reboot 5 seconds after a kernel panic
BOARD_KERNEL_CMDLINE += panic=5

# Debug build variant (VANGOGH_DEBUG_BUILD=true): permissive SELinux and
# verbose init logging, for bring-up only. The release build stays enforcing.
ifeq ($(VANGOGH_DEBUG_BUILD),true)
BOARD_KERNEL_CMDLINE += androidboot.selinux=permissive androidboot.init_log_severity=debug
endif

# === Board parameters ===
# NOTE: androidboot.hardware=qcom is required by init to load init.qcom.rc.
# NOTE: androidboot.init_fatal_reboot_target=recovery keeps fatal init errors
#       recoverable (reboot to recovery instead of bootloader).
BOARD_KERNEL_CMDLINE += androidboot.console=ttyMSM0
BOARD_KERNEL_CMDLINE += androidboot.fstab_suffix=qcom
BOARD_KERNEL_CMDLINE += androidboot.hardware=qcom
BOARD_KERNEL_CMDLINE += androidboot.init_fatal_reboot_target=recovery
BOARD_KERNEL_CMDLINE += androidboot.memcg=1
BOARD_KERNEL_CMDLINE += androidboot.usbcontroller=a600000.dwc3
BOARD_KERNEL_CMDLINE += cgroup.memory=nokmem,nosocket
BOARD_KERNEL_CMDLINE += kpti=off
BOARD_KERNEL_CMDLINE += lpm_levels.sleep_disabled=1
BOARD_KERNEL_CMDLINE += msm_rtb.filter=0x237
BOARD_KERNEL_CMDLINE += service_locator.enable=1
BOARD_KERNEL_CMDLINE += swiotlb=2048 loop.max_part=7
BOARD_KERNEL_CMDLINE += vangogh.nowbconn=1 vangogh.safereset=1 vangogh.nobarkpanic=1

KERNEL_SUPPORTS_LLVM_TOOLS := true
TARGET_KERNEL_ADDITIONAL_FLAGS = HOSTCFLAGS="-fuse-ld=lld -Wno-unused-command-line-argument -I$(BUILD_TOP)/prebuilts/kernel-build-tools/linux-x86/include" LLVM_IAS=1
TARGET_KERNEL_ADDITIONAL_FLAGS += CROSS_COMPILE=aarch64-linux-gnu-
TARGET_KERNEL_CLANG_COMPILE := true
TARGET_KERNEL_CONFIG := vendor/vangogh_510_defconfig
TARGET_KERNEL_CROSS_COMPILE_PREFIX := aarch64-linux-gnu-
TARGET_KERNEL_LLVM_BINUTILS := true
TARGET_KERNEL_SOURCE := kernel/xiaomi/sm7250-510
BOARD_CUSTOM_DTBIMG_MK := device/xiaomi/sm7250-common/dtb-510.mk
BOARD_CUSTOM_DTBOIMG_MK := device/xiaomi/sm7250-common/dtb-510.mk

# Kernel Clang Flags
KERNEL_CC := CC="/usr/bin/ccache clang"
override KERNEL_TOOLCHAIN_PREFIX_arm := arm-linux-android-

# Lineage Health
# [lineage-23.2 迁移] TARGET_HEALTH_CHARGING_CONTROL_SUPPORTS_BYPASS 已被强制报错。
# hardware/lineage/interfaces/health/aidl/default/Android.bp 的 select 分支为
# true/false/default，必须用 _bool 版本。
$(call soong_config_set_bool,lineage_health,charging_control_supports_bypass,false)
# 5.10 bring-up: no verified writable charging control node; report unsupported.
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
BOARD_INCLUDE_RECOVERY_DTBO := true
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
