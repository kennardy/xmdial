#include "Tracker.h"
#include "HeadMotion.hpp"
#include <atomic>
#include <numbers>
#include "Identity.hpp"
#include "sony_head_tracker/hid_backend.hpp"
#include "sony_head_tracker/orientation.hpp"
#include <cmath>
#include <mutex>
#include <optional>

namespace {
using Clock = std::chrono::steady_clock;
std::mutex guard;
unsigned long long generation = 0;
xm6::HeadMotion predictor;
xm6::SensorStartup startup;
std::atomic<xm6::HeadFrame> frame{};
static_assert(decltype(frame)::is_always_lock_free);
uint32_t millis(Clock::time_point t) {
    return uint32_t(std::chrono::duration_cast<std::chrono::milliseconds>(t.time_since_epoch()).count());
}
// Retain only light sensor smoothing. The renderer interpolates each change.
sony::OrientationFilter makeFilter() {
    sony::FilterConfig config;
    config.smoothing=0.94;
    return sony::OrientationFilter{config};
}
sony::OrientationFilter filter=makeFilter();
Pose latest{};
Clock::time_point last{};
std::optional<uint8_t> reset;
sony::HidBackend hid;

int findSony(std::optional<sony::DeviceInfo>& target) {
    for (const auto& dev: hid.enumerate()) {
        if (!dev.androidHeadTracker || dev.accessDenied) continue;
        if (!xm6::matches(dev.vendorId,dev.productId)) continue;
        if (target) return -1;
        target = dev;
    }
    return target ? 1 : 0;
}
void sampleReceived(unsigned long long ticket, sony::MotionSample m) {
    auto finite=[](sony::Vec3 v){return std::isfinite(v.x)&&std::isfinite(v.y)&&std::isfinite(v.z);};
    if (!finite(m.rotationVector) || (m.angularVelocity && !finite(*m.angularVelocity))) return;
    std::scoped_lock lock(guard);
    if (ticket!=generation) return;
    m.receivedAt=Clock::now();
    if (reset != m.resetCounter) {
        startup={};
        predictor={};
        filter=makeFilter();
        frame.store({});
        reset=m.resetCounter;
    }
    if (!startup.receive(millis(m.receivedAt))) return;
    // A brief radio gap does not change the calibrated forward direction.
    // HeadMotion discards velocity across gaps. Only a reset recenters.
    auto e=filter.process(m).euler;
    if (!std::isfinite(e.yaw)||!std::isfinite(e.pitch)||!std::isfinite(e.roll)) return;
    constexpr double radians=std::numbers::pi/180.;
    const auto yaw=e.yaw*radians, pitch=e.pitch*radians, roll=e.roll*radians;
    const auto lateral=std::sin(yaw)*std::cos(roll)+std::cos(yaw)*std::sin(pitch)*std::sin(roll);
    frame.store(predictor.observe(millis(m.receivedAt),lateral));
    last=m.receivedAt;
    latest={e.yaw,e.pitch,e.roll,0,latest.sequence+1};
}
}
int trackerProbe(){std::optional<sony::DeviceInfo> d;return findSony(d);}
unsigned long long trackerReset(){
    std::scoped_lock lock(guard);
    reset.reset(); startup={}; latest={}; last={}; predictor={}; frame.store({});
    return ++generation;
}
float trackerLateral(float delay) {
    auto value=frame.load();
    return value.projected(millis(Clock::now()),delay);
}
int trackerStart(unsigned long long ticket){
    { std::scoped_lock lock(guard); if (ticket!=generation) return 0; }
    hid.disconnect();
    std::optional<sony::DeviceInfo> d;
    auto result=findSony(d);
    if(result!=1) return result;
    { std::scoped_lock lock(guard); if (ticket!=generation) return 0; }
    return hid.connect(*d,{},[ticket](sony::MotionSample m){sampleReceived(ticket,m);}) ? 1 : -3;
}
int trackerRead(Pose* out){
    std::scoped_lock lock(guard);
    if (!out || !startup.ready() || !latest.sequence) return 0;
    *out=latest;
    out->age=std::chrono::duration<double>(Clock::now()-last).count();
    return out->age<0.4;
}
void trackerCenter(){
    std::scoped_lock lock(guard);
    filter=makeFilter();
    predictor={}; frame.store({});
    latest.yaw=latest.pitch=latest.roll=0;
}
// The caller invalidates the ticket synchronously before queueing disconnect.
void trackerStop(){ hid.disconnect(); }
