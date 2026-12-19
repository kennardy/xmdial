#include "FeatureReport.hpp"
#include "HeadMotion.hpp"
#include <cassert>
#include <cstdio>

int main() {
    {
        std::vector<std::uint8_t> padded(40, 0xff);
        padded[0] = 1;
        padded[1] = 0xa4;
        assert(xm6::normalizeFeature(1, padded));
        assert(padded.size() == 2 && padded[0] == 1 && padded[1] == 0xa4);
        assert(xm6::normalizeFeature(1, padded));
        std::vector<std::uint8_t> other(40, 2);
        assert(!xm6::normalizeFeature(1, other));
        assert(xm6::normalizeFeature(2, other) && other.size() == 40);
        for (auto length : {0, 1, 3, 39, 41}) {
            std::vector<std::uint8_t> invalid(length, 1);
            assert(!xm6::normalizeFeature(1, invalid));
        }
    }
    xm6::SensorStartup startup;
    assert(!startup.receive(0));
    assert(!startup.receive(530));
    assert(!startup.receive(1520));
    assert(!startup.receive(1565));
    assert(startup.receive(1602));
    assert(startup.receive(2182));
    startup = {};
    assert(!startup.ready());
    xm6::HeadMotion motion;
    assert(xm6::HeadFrame{}.projected(42,.203f) == 0);
    // Constant lateral velocity, 24 Hz sensor, 203 ms reported output delay.
    // Compare the predicted and unpredicted positions at presentation time.
    double original=0, predicted=0;
    for (int i=0; i<14; ++i) {
        double x=i*.042;
        auto frame=motion.observe(i*42,x);
        if (i<2) continue;
        double ideal=x+.203;
        original+=std::abs(ideal-x);
        predicted+=std::abs(ideal-frame.projected(i*42,.203f));
    }
    std::printf("Steady turn, synthetic mean lateral error: %.3f -> %.3f\n",original/12,predicted/12);
    assert(predicted<original*.4);
    // Bluetooth can deliver two consecutive samples almost together.
    // They span the same physical motion as two regularly spaced samples.
    xm6::HeadMotion burst, regular;
    const uint32_t times[] = {0, 45, 121, 122, 201, 201, 244};
    for (int i=0; i<7; ++i) {
        auto a=burst.observe(times[i],.0405*i);
        auto b=regular.observe(41*i,.0405*i);
        const auto head=a.projected(times[i],.220f);
        assert(std::abs(head-b.projected(41*i,.220f)) < .001);
        if (i==1) assert(head>.20 && head<.27);
        if (i>=2) assert(std::abs(head-(.0405*i+.22)) < .002);
    }
    // An acoustic measurement over 255 ms must reach the predictor.
    // Present the same sample 20 ms after receipt, at a moderate turn rate.
    xm6::HeadMotion measured;
    measured.observe(0,0);
    measured.observe(41,.02025);
    const auto moving=measured.observe(81,.0405);
    assert(std::abs(moving.projected(101,.325f)-(.0405+.5*.345))<.001);
    assert(moving.projected(101,.325f)>moving.projected(101,.220f)+.05);
    assert(std::abs(measured.observe(122,.0405).projected(142,.325f)-.0405)<.001);
    const auto slowing=burst.observe(285,.263);
    assert(slowing.projected(285,.22f) < .30);
    const auto stopped=burst.observe(326,.263);
    assert(std::abs(stopped.projected(326,.22f)-.263)<.001);
    const auto discontinuity=burst.observe(367,-.4);
    assert(std::abs(discontinuity.projected(367,.22f)+.4)<.001);

    auto held=motion.observe(14*42,13*.042);
    assert(std::abs(held.projected(14*42,.203f)-13*.042)<.0001);
    auto back=motion.observe(15*42,.5);
    assert(back.projected(15*42,.203f)<.5);
    auto reverse=motion.observe(16*42,.55);
    assert(std::abs(reverse.projected(16*42,.203f)-.55)<.0001);
    auto fast=motion.observe(17*42,.72);
    assert(fast.projected(17*42,.203f)<=1);
    assert(std::abs(fast.projected(17*42+120,.203f)-.72)<.0001);
    assert(fast.projected(17*42+401,.203f)==0);
    auto afterGap=motion.observe(2000,-.4);
    assert(std::abs(afterGap.projected(2000,.203f)+.4)<.0001);
    assert(motion.observe(2042,NAN).projected(2042,.203f)==0);
    assert(std::abs(motion.observe(2084,.3).projected(2084,.203f)-.3)<.0001);
    for (int i=0;i<16;++i) {
        auto frame=motion.observe(2126+42*i,.3+(i%2)*.0008);
        assert(std::abs(frame.projected(2126+42*i,.203f)-.3)<.001);
    }
}
