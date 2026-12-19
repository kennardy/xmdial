#pragma once

#include <algorithm>
#include <cmath>
#include <cstdint>

namespace xm6 {
// A lone cached HID report can precede the actual stream by seconds.
// Do not publish it as a connected, moving head or start the dropout timer.
struct SensorStartup {
    uint32_t previous = 0;
    unsigned count = 0;
    bool ready() const { return count >= 3; }
    bool receive(uint32_t time) {
        if (ready()) return true;
        if (time-previous > 120) count = 0;
        previous = time;
        ++count;
        return ready();
    }
};

// One lock-free publication per HID sample. Time is monotonic, in milliseconds.
// A missing pose is distinct from a valid, centered head.
struct HeadFrame {
    uint32_t time = 0;
    int16_t position = -32768;
    int16_t velocity = 0;

    float projected(uint32_t now, float outputDelay) const {
        const uint32_t age = now-time;
        if (position == -32768 || age >= 400) return 0;
        const float base = position/32767.f;
        // At 24 Hz, stop extrapolating after a missed report. Fade a lost
        // sensor to neutral rather than keeping the scene turned indefinitely.
        const float fresh = std::clamp((100.f-age)/40.f,0.f,1.f);
        const float valid = std::clamp((400.f-age)/180.f,0.f,1.f);
        // Predict to the presentation of this block, including sensor age.
        const float horizon = std::clamp(outputDelay+age*.001f,0.f,.38f);
        const float delta = std::clamp(velocity/4096.f*horizon,-.34f,.34f);
        return std::clamp(base+fresh*delta,-1.f,1.f)*valid;
    }
};

struct HeadMotion {
    uint32_t last = 0;
    double position = 0;
    double velocity = 0;
    bool valid = false;

    HeadFrame observe(uint32_t time, double x) {
        if (!std::isfinite(x)) { *this = {}; return {}; }
        x = std::clamp(x,-1.,1.);
        const auto dt = time-last;
        double lead = 0;
        if (valid && dt<=100) {
            // The XM6 report interval is 40–41 ms. macOS can deliver two
            // consecutive measurements in the same millisecond. Arrival
            // jitter is not head acceleration. Use the device cadence.
            const double speed = (x-position)/.0405;
            const double magnitude = std::abs(speed);
            if (magnitude > .06 && magnitude < 6.) {
                if (speed*velocity>0) {
                    const double previous = std::abs(velocity);
                    // Ignore small quantization errors. On acceleration look
                    // one report ahead, and taper the lead as the head slows.
                    const double change = magnitude-previous;
                    const double slack = .015;
                    const double brake = std::max(0.,-change-slack)/previous;
                    const double acceleration = std::clamp(change-slack,0.,.4);
                    lead = std::copysign((magnitude+acceleration)/(1.+24.*brake),speed);
                } else if (velocity==0) {
                    lead = std::clamp(.9*speed,-1.35,1.35);
                }
                velocity = speed;
            } else velocity = 0;
        } else velocity = 0;
        last = time;
        position = x;
        valid = true;
        return {time,int16_t(std::lround(x*32767)),int16_t(std::lround(lead*4096))};
    }
};
}
