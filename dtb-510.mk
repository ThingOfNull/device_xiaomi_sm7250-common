# SPDX-License-Identifier: Apache-2.0
#
# [5.10 B-plan] Prebuilt DTB/DTBO images for the ported 5.10 vendor kernel.
#
# These blobs are the hardware-validated pair from the 5.10 bring-up work
# (kernel-5.10-vangogh/artifacts, v35):
#   dtb  = our self-contained vangogh-sm7250.dtb (entry 0) followed by the
#          production lito/lito-v2/orchid fallbacks (entries 1..4);
#   dtbo = live 17-entry table with entry 16 replaced by our rebuilt
#          vangogh-sm7250-overlay.dtbo.
#
# Building these from the kernel's own dtbs target would produce a different
# entry set/order and would lose the production fallbacks, so the verified
# images are used verbatim. Included by vendor/lineage/build/tasks/kernel.mk
# via BOARD_CUSTOM_DTBIMG_MK / BOARD_CUSTOM_DTBOIMG_MK.

DTB_510_PREBUILT := $(BUILD_TOP)/device/xiaomi/sm7250-common/prebuilt-510/dtb-5.10-v35.img
DTBO_510_PREBUILT := $(BUILD_TOP)/device/xiaomi/sm7250-common/prebuilt-510/dtbo-5.10-v35-padded.img

$(INSTALLED_DTBIMAGE_TARGET): $(DTB_510_PREBUILT)
	@echo "Using prebuilt 5.10 dtb.img: $(DTB_510_PREBUILT)"
	cp -f $(DTB_510_PREBUILT) $@

$(BOARD_PREBUILT_DTBOIMAGE): $(DTBO_510_PREBUILT)
	@echo "Using prebuilt 5.10 dtbo.img: $(DTBO_510_PREBUILT)"
	cp -f $(DTBO_510_PREBUILT) $@
