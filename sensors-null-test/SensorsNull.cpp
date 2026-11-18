#include <android/hardware/sensors/1.0/ISensors.h>
#include <hidl/HidlTransportSupport.h>
#include <chrono>
#include <thread>

using namespace android;
using namespace android::hardware;
using namespace android::hardware::sensors::V1_0;

struct SensorsNull : ISensors {
    Return<void> getSensorsList(getSensorsList_cb cb) override {
        cb(hidl_vec<SensorInfo>{});
        return Void();
    }
    Return<Result> setOperationMode(OperationMode mode) override {
        return mode == OperationMode::NORMAL ? Result::OK : Result::INVALID_OPERATION;
    }
    Return<Result> activate(int32_t, bool) override { return Result::BAD_VALUE; }
    Return<void> poll(int32_t maxCount, poll_cb cb) override {
        if (maxCount <= 0) { cb(Result::BAD_VALUE, {}, {}); return Void(); }
        for (;;) std::this_thread::sleep_for(std::chrono::hours(1));
    }
    Return<Result> batch(int32_t, int64_t, int64_t) override { return Result::BAD_VALUE; }
    Return<Result> flush(int32_t) override { return Result::BAD_VALUE; }
    Return<Result> injectSensorData(const Event&) override { return Result::INVALID_OPERATION; }
    Return<void> registerDirectChannel(const SharedMemInfo&, registerDirectChannel_cb cb) override {
        cb(Result::INVALID_OPERATION, -1); return Void();
    }
    Return<Result> unregisterDirectChannel(int32_t) override { return Result::INVALID_OPERATION; }
    Return<void> configDirectReport(int32_t, int32_t, RateLevel, configDirectReport_cb cb) override {
        cb(Result::INVALID_OPERATION, -1); return Void();
    }
};

int main() {
    configureRpcThreadpool(2, true);
    sp<ISensors> sensors = new SensorsNull();
    if (sensors->registerAsService("default") != OK) return 1;
    joinRpcThreadpool();
    return 1;
}
