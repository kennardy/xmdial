#include "Bridge.h"
#include <algorithm>
#include <atomic>
#include <cmath>
#include <cstring>
#include <numbers>

// Single producer (the private tap) and a single stereo consumer.
// One cursor keeps left and right together even on underruns. No locks,
// allocations, or calls into the control thread inside either callback.
struct StereoPipe {
    static constexpr unsigned capacity = 16384;
    float samples[2][capacity]{};
    std::atomic<uint64_t> written{0}, released{0};
    std::atomic<unsigned> quantum{0};
    std::atomic<bool> failed{false}, audible{false};
    struct Scene { float width, lateral; };
    std::atomic<Scene> target{Scene{0,0}};
    std::atomic<float> trackingDelay{-1};
    bool primed = false;
    double rate = 48000;
    float width = 0, lateral = 0;
    float sideBass = 0, sideBody = 0;
    float bassAlpha = 0, bodyAlpha = 0;
    unsigned position = 0;
    float history[2][128]{};
};
static_assert(std::atomic<StereoPipe::Scene>::is_always_lock_free);
static_assert(std::atomic<uint64_t>::is_always_lock_free);
StereoPipe *pipeCreate() { return new StereoPipe; }
void pipeDestroy(StereoPipe *p) { delete p; }
bool pipeReceivedSignal(const StereoPipe *p) { return p->audible; }
bool pipeFailed(const StereoPipe *p) { return p->failed; }
uint64_t pipeInputFrames(const StereoPipe *p) { return p->written; }
uint64_t pipeOutputFrames(const StereoPipe *p) { return p->released; }

static OSStatus pipeCapture(AudioDeviceID, const AudioTimeStamp *, const AudioBufferList *input,
                     const AudioTimeStamp *, AudioBufferList *, const AudioTimeStamp *, void *context) {
    pipeWrite(static_cast<StereoPipe *>(context), input);
    return noErr;
}
AudioDeviceIOProc pipeCallback() { return pipeCapture; }
void pipeWrite(StereoPipe *p, const AudioBufferList *input) {
    if (!input || !input->mNumberBuffers) return;
    auto b = input->mBuffers;
    const bool planar = input->mNumberBuffers == 2;
    const unsigned stride = planar ? 1 : 2;
    if (input->mNumberBuffers > 2 || b[0].mNumberChannels != stride ||
        b[0].mDataByteSize % (sizeof(float)*stride) ||
        (planar && (b[1].mNumberChannels != 1 || b[1].mDataByteSize != b[0].mDataByteSize))) {
        p->failed = true;
        return;
    }
    const unsigned count = b[0].mDataByteSize / (sizeof(float)*stride);
    if (!count) return;
    const auto start = p->written.load();
    if (count > p->capacity / 2 || start + count - p->released.load() > p->capacity) {
        p->failed = true;
        return;
    }
    bool audible = false;
    for (unsigned c=0; c<2; ++c) {
        auto src = static_cast<const float *>(b[planar ? c : 0].mData);
        for (unsigned i=0; i<count; ++i) {
            const float v = src ? src[i*stride + (planar ? 0 : c)] : 0;
            audible |= std::isfinite(v) && std::abs(v) > 1.e-6f;
            p->samples[c][(start+i) % p->capacity] = std::isfinite(v) ? std::clamp(v,-1.f,1.f) : 0;
        }
    }
    if (audible) p->audible = true;
    p->quantum = count;
    p->written = start + count;
}
// Rate is immutable once the engine starts. A device/rate change creates
// a new pipe. Pose and width are published together for the next pull.
void pipeScene(StereoPipe *p, double rate, double width, double lateral) {
    if (rate != 0) {
        if (!(rate >= 40000 && rate <= 96000)) { p->failed = true; return; }
        p->rate = rate;
        p->bassAlpha = float(1.-std::exp(-2.*std::numbers::pi*180./rate));
        p->bodyAlpha = float(1.-std::exp(-2.*std::numbers::pi*450./rate));
    }
    p->target.store({std::isfinite(width) ? float(std::clamp(width,0.,1.)) : 0.f,
                     std::isfinite(lateral) ? float(std::clamp(lateral,-1.,1.)) : 0.f});
}

void pipeTracking(StereoPipe *p, double outputDelay) {
    p->trackingDelay = std::isfinite(outputDelay) && outputDelay>=0 ?
        float(std::min(.35,outputDelay)) : -1.f;
}

static float delayed(const float *history, unsigned head, float samples) {
    const unsigned whole = unsigned(samples);
    const float t = samples - whole;
    const unsigned at = head - whole;
    if (t == 0) return history[at & 127];
    if (!whole) return history[at & 127] + t*(history[(at-1)&127]-history[at & 127]);
    // Cubic interpolation keeps the moving fractional ear delay smooth.
    const float a = history[(at+1) & 127], b = history[at & 127];
    const float c = history[(at-1) & 127], d = history[(at-2) & 127];
    return b + .5f*t*((c-a)+t*((2*a-5*b+4*c-d)+t*(3*(b-c)+d-a)));
}

// Reduce only the extra side signal near a peak. Both channels receive
// opposite corrections, preserving (L + R) / 2 even near full scale.
static float fitSide(float extra, float l, float r) {
    const float room = extra > 0 ? std::min(1.f-l,1.f+r) : std::min(1.f+l,1.f-r);
    const float knee = .55f*room;
    const float over = std::abs(extra)-knee;
    if (over<=0) return extra;
    const float span = room-knee;
    return std::copysign(knee+span*over/(span+over),extra);
}

void pipeRender(StereoPipe *p, unsigned frames, AudioBufferList *output) {
    if (!output || output->mNumberBuffers != 2 || frames>p->capacity/2) {
        p->failed = true;
        return;
    }
    auto b = output->mBuffers;
    for (unsigned c=0;c<2;++c) {
        if (b[c].mNumberChannels!=1 || !b[c].mData || b[c].mDataByteSize<frames*sizeof(float)) {
            p->failed=true;
            return;
        }
    }
    if (!frames) return;
    auto left = static_cast<float *>(b[0].mData);
    auto right = static_cast<float *>(b[1].mData);
    const auto first = p->released.load();
    const auto available = unsigned(p->written.load()-first);
    const auto block = std::max(frames,p->quantum.load());
    if (available<frames || (!p->primed && available<frames+block)) {
        std::memset(left,0,frames*sizeof(float));
        std::memset(right,0,frames*sizeof(float));
        if (p->primed) std::memset(p->history,0,sizeof(p->history));
        p->sideBass=p->sideBody=0;
        p->primed=false;
        return;
    }
    const auto advance = available>4*block ? available-block : frames;
    auto target = p->target.load();
    const auto delaySeconds = p->trackingDelay.load();
    // The output callback precedes the next block by one quantum.
    // Aim for its midpoint. The capture ring contains unprocessed audio,
    // so its depth must not be counted as head motion latency.
    if (delaySeconds>=0) target.lateral=trackerLateral(delaySeconds + float(1.5*frames/p->rate));
    if (!p->primed) {
        p->lateral = target.lateral;
        p->width = target.width;
        p->primed = true;
    }
    const float smoothing = 1.f / float(.012*p->rate);
    const float motionSmoothing = 1.f / float(.005*p->rate);
    const float maxDelay = float(.00060*p->rate);
    for (unsigned i=0; i<frames; ++i) {
        const auto index = (first+advance-frames+i) % p->capacity;
        const unsigned at = p->position++;
        const float l = p->samples[0][index], r = p->samples[1][index];
        p->width += (target.width-p->width)*smoothing;
        p->lateral += (target.lateral-p->lateral)*motionSmoothing;
        if (std::abs(p->lateral)<1.e-6f) p->lateral=0;
        if (p->width<1.e-6f) p->width=0;

        // Shelve the side channel instead of mixing in a short delayed
        // copy. Keep bass nearly centered and avoid comb-filter notches.
        const float side = .5f*(l-r);
        p->sideBass += p->bassAlpha*(side-p->sideBass);
        if (std::abs(p->sideBass)<1.e-20f) p->sideBass=0;
        const float spread = p->width*(1.28f-.38f*p->width);
        // Keep the first half of the slider unchanged. Above 50%, add
        // separation mostly to upper mids/highs, without widening deep bass.
        // Keep this filter warm even when the slider is below the threshold.
        p->sideBody += p->bodyAlpha*(side-p->sideBody);
        if (std::abs(p->sideBody)<1.e-20f) p->sideBody=0;
        const float boost = 2.4f*std::max(0.f,p->width-.5f);
        const float extra = fitSide((side-p->sideBass)*spread + (side-p->sideBody)*boost,l,r);
        float outL = l+extra, outR = r-extra;
        p->history[0][at & 127] = outL;
        p->history[1][at & 127] = outR;

        // Relative arrival time and level follow the measured head angle.
        // The nearer ear also hears part of the opposite virtual speaker.
        const float pan=std::abs(p->lateral);
        if (pan>0) {
            const int far = p->lateral>0 ? 1 : 0;
            float &nearEar = far ? outL : outR;
            float &farEar = far ? outR : outL;
            const float delay = maxDelay*pan;
            const float farSample = delayed(p->history[far],at,delay);
            nearEar += .56f*pan*(farEar-nearEar);
            farEar = (1.f-.52f*pan)*farSample;
        }
        left[i] = std::clamp(outL,-1.f,1.f);
        right[i] = std::clamp(outR,-1.f,1.f);
    }
    p->released = first+advance;
}
