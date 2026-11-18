#include <aidl/vendor/lineage/livedisplay/BnSunlightEnhancement.h>
#include <android/binder_manager.h>
#include <android/binder_process.h>

using aidl::vendor::lineage::livedisplay::BnSunlightEnhancement;

class NullSunlight : public BnSunlightEnhancement {
public:
    ndk::ScopedAStatus getEnabled(bool* enabled) override {
        *enabled = false;
        return ndk::ScopedAStatus::ok();
    }
    ndk::ScopedAStatus setEnabled(bool enabled) override {
        return enabled ? ndk::ScopedAStatus::fromExceptionCode(EX_UNSUPPORTED_OPERATION)
                       : ndk::ScopedAStatus::ok();
    }
};

int main() {
    ABinderProcess_setThreadPoolMaxThreadCount(0);
    auto service = ndk::SharedRefBase::make<NullSunlight>();
    const std::string name = std::string(NullSunlight::descriptor) + "/default";
    if (AServiceManager_addService(service->asBinder().get(), name.c_str()) != STATUS_OK) return 1;
    ABinderProcess_joinThreadPool();
    return 1;
}
