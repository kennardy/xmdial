#pragma once
#include <algorithm>
#include <array>
#include <atomic>
#include <cmath>
#include <numbers>
#include <vector>

namespace xm6 {
// Four short sweeps of different pitch and direction. Capture and playback
// use their own hardware clocks, linked by the host timestamps on the buffers.
struct Chirps {
    static constexpr double duration = .055;
    static constexpr int count = 4;
    static double start(int k) { return .5+.9*k; }

    static float sample(double t, int k, double phase = 0) {
        if (t<0 || t>=duration) return 0;
        double first=830+150*k, last=4250-65*k;
        if (k%2) std::swap(first,last);
        const double a=std::numbers::pi*t;
        return float(.18*std::sin(a/duration)*std::sin(2*a*(first+.5*(last-first)*t/duration)+phase));
    }

    // Analyze only after both devices have stopped. Correlating both phases
    // handles polarity/phase shifts between the earcup and the built-in mic.
    static int measure(const float *audio, const double *times, int frames, double rate,
                       const std::array<double,count>& sent, const std::atomic<bool>& cancelled) {
        const int length=int(std::lround(rate*duration));
        if (frames<length || length<=0) return 0;
        std::vector<float> a(length), b(length);
        std::array<double,count> peaks{};
        int found=0;
        for (int k=0; k<count; k++) {
            if (sent[k]<=0) continue;
            double power=0;
            for (int i=0;i<length;i++) {
                a[i]=sample(i/rate,k);
                b[i]=sample(i/rate,k,std::numbers::pi/2);
                power+=a[i]*a[i];
            }
            double best=0, delay=0, energy=0, sum=0;
            int windows=0;
            for (int j=0; j+length<=frames; j++) {
                if (cancelled.load(std::memory_order_relaxed)) return 0;
                const double lag=times[j]-sent[k];
                if(lag<.010 || lag>.55) continue;
                if(std::abs(times[j+length-1]-times[j]-(length-1)/rate)>.002) continue;
                float x=0, y=0, q=0;
                for(int n=0;n<length;n++) {
                    const auto v=audio[j+n];
                    x+=a[n]*v; y+=b[n]*v; q+=v*v;
                }
                const double score=double(x)*x+double(y)*y;
                sum+=score;
                windows++;
                if(score>best) { best=score; energy=q; delay=lag*1000; }
            }
            // Require a distinct peak (at least 14 dB above mean correlation
            // power), not just a loud noise or an arbitrary peak in silence.
            if (best*windows>25*sum && energy>1.e-12 && best>.04*.04*energy*power)
                peaks[found++]=delay;
        }
        if (found<3) return 0;
        std::sort(peaks.begin(),peaks.begin()+found);
        const double median=(peaks[(found-1)/2]+peaks[found/2])*.5;
        int agreeing=0;
        for (int i=0;i<found;i++) if (std::abs(peaks[i]-median)<=4.) agreeing++;
        // A noisy, out-of-range or inconsistent pass must not overwrite a
        // valid calibration or silently turn a clipped result into a preset.
        return agreeing>=3 && median>=20 && median<=350 ? int(std::lround(median)) : 0;
    }
};
}
