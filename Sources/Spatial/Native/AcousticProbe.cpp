#include "Bridge.h"
#include "Chirps.hpp"
#include <mach/mach_time.h>
#include <chrono>
#include <thread>

namespace {
using namespace std::chrono_literals;
constexpr auto inputScope=kAudioObjectPropertyScopeInput, outputScope=kAudioObjectPropertyScopeOutput;
template<class T>
T readProperty(AudioObjectID id, AudioObjectPropertySelector selector,
               AudioObjectPropertyScope scope=kAudioObjectPropertyScopeGlobal) {
    AudioObjectPropertyAddress address{selector,scope,0};
    T value{};
    UInt32 size=sizeof(T);
    if (AudioObjectGetPropertyData(id,&address,0,nullptr,&size,&value)!=noErr || size!=sizeof(T)) return {};
    return value;
}

bool usable(const AudioStreamBasicDescription& format) {
    const auto channels=format.mChannelsPerFrame;
    const bool planar=format.mFormatFlags & kAudioFormatFlagIsNonInterleaved;
    return format.mFormatID==kAudioFormatLinearPCM && (format.mFormatFlags&kAudioFormatFlagIsFloat)
        && !(format.mFormatFlags&kAudioFormatFlagIsBigEndian) && format.mBitsPerChannel==32
        && channels>=1 && channels<=8 && format.mBytesPerFrame==sizeof(float)*(planar ? 1 : channels)
        && format.mSampleRate>=40000 && format.mSampleRate<=96000;
}

AudioDeviceID builtInInput() {
    AudioObjectPropertyAddress a{kAudioHardwarePropertyDevices,kAudioObjectPropertyScopeGlobal,0};
    UInt32 size=0;
    if (AudioObjectGetPropertyDataSize(kAudioObjectSystemObject,&a,0,nullptr,&size) || !size) return 0;
    std::vector<AudioDeviceID> devices(size/sizeof(AudioDeviceID));
    if (size%sizeof(AudioDeviceID) || AudioObjectGetPropertyData(kAudioObjectSystemObject,&a,0,nullptr,&size,devices.data())) return 0;
    for (auto id: devices) {
        if (readProperty<UInt32>(id,kAudioDevicePropertyTransportType)!=kAudioDeviceTransportTypeBuiltIn) continue;
        if (usable(readProperty<AudioStreamBasicDescription>(id,kAudioDevicePropertyStreamFormat,inputScope))) return id;
    }
    return 0; // Never open the default microphone as a fallback (it may be the XM6).
}

struct DeviceIO {
    AudioDeviceID device;
    AudioDeviceIOProcID proc=nullptr;
    bool started=false;
    bool start(AudioDeviceIOProc callback,void *context) {
        if (AudioDeviceCreateIOProcID(device,callback,context,&proc)!=noErr) return false;
        started=AudioDeviceStart(device,proc)==noErr;
        return started;
    }
    ~DeviceIO() {
        if (started) AudioDeviceStop(device,proc);
        if (proc) AudioDeviceDestroyIOProcID(device,proc);
    }
};
}

struct AcousticProbe {
    std::atomic<bool> cancel{false}, invalid{false};
    AudioDeviceID input=0, output=0;
    double secondsPerTick=0, inputRate=0, outputRate=0;
    std::vector<float> samples, signal;
    std::vector<double> times;
    std::array<double,xm6::Chirps::count> sent{};
    int captured=0, played=0;
    bool routeValid() const {
        return readProperty<AudioDeviceID>(kAudioObjectSystemObject,kAudioHardwarePropertyDefaultOutputDevice)==output
            && readProperty<UInt32>(output,kAudioDevicePropertyTransportType)==kAudioDeviceTransportTypeBluetooth
            && readProperty<double>(output,kAudioDevicePropertyNominalSampleRate)==outputRate
            && readProperty<double>(input,kAudioDevicePropertyNominalSampleRate)==inputRate;
    }

    // The producer and consumer touch disjoint buffers and counters. No
    // allocation, property queries or correlation work on the I/O threads.
    static OSStatus io(AudioDeviceID device, const AudioTimeStamp*, const AudioBufferList *src,
                       const AudioTimeStamp *inTime, AudioBufferList *dst, const AudioTimeStamp *outTime,
                       void *raw) {
        auto& p=*static_cast<AcousticProbe*>(raw);
        if (device==p.input) {
            if (p.cancel || p.invalid) return noErr;
            if (!src || !src->mNumberBuffers || !inTime || !(inTime->mFlags & kAudioTimeStampHostTimeValid)) {
                p.invalid=true; return noErr;
            }
            const auto& b=src->mBuffers[0];
            if (!b.mData || !b.mNumberChannels) return noErr;
            const auto stride=b.mNumberChannels;
            const int frames=int(b.mDataByteSize/sizeof(float)/stride);
            const double start=inTime->mHostTime*p.secondsPerTick;
            auto data=static_cast<const float*>(b.mData);
            for (int i=0;i<frames && p.captured<int(p.samples.size());++i) {
                p.times[p.captured]=start+i/p.inputRate;
                p.samples[p.captured++]=data[i*stride];
            }
        } else if (device==p.output) {
            if (!dst || !dst->mNumberBuffers || !outTime || !(outTime->mFlags & kAudioTimeStampHostTimeValid)) {
                p.invalid=true; return noErr;
            }
            const int start=p.played;
            int frames=0;
            for (unsigned c=0;c<dst->mNumberBuffers;c++) {
                auto& b=dst->mBuffers[c];
                if (!b.mData || !b.mNumberChannels) { p.invalid=true; continue; }
                auto data=static_cast<float*>(b.mData);
                const int n=int(b.mDataByteSize/sizeof(float)/b.mNumberChannels);
                if (c && n!=frames) p.invalid=true;
                frames=n;
                const bool muted=p.cancel || p.invalid;
                for(int i=0;i<n;++i) {
                    float v=!muted && start+i<int(p.signal.size()) ? p.signal[start+i] : 0;
                    std::fill_n(data+i*b.mNumberChannels,b.mNumberChannels,v);
                }
            }
            for(int k=0;k<xm6::Chirps::count;k++){
                const int offset=int(std::lround(xm6::Chirps::start(k)*p.outputRate))-start;
                if(offset>=0 && offset<frames) p.sent[k]=outTime->mHostTime*p.secondsPerTick+offset/p.outputRate;
            }
            p.played+=frames;
        }
        return noErr;
    }
    int run(AudioDeviceID target, double rate) {
        input=builtInInput(); output=target; outputRate=rate;
        if(!input || !output || input==output || cancel) return -1;
        const auto f=readProperty<AudioStreamBasicDescription>(output,kAudioDevicePropertyStreamFormat,outputScope);
        inputRate=readProperty<double>(input,kAudioDevicePropertyNominalSampleRate);
        if (!usable(f) || f.mChannelsPerFrame!=2 || rate!=f.mSampleRate ||
            !(inputRate>=40000 && inputRate<=96000) || !routeValid()) return -1;
        mach_timebase_info_data_t tb;
        mach_timebase_info(&tb);
        secondsPerTick=tb.numer*1.e-9/tb.denom;
        samples.resize(size_t(inputRate*5));
        times.resize(samples.size());
        signal.resize(size_t(outputRate*4));
        for (int k=0;k<xm6::Chirps::count;k++) {
            auto offset=size_t(std::lround(xm6::Chirps::start(k)*rate));
            for (int i=0;i<rate*xm6::Chirps::duration;i++) signal[offset+i]=xm6::Chirps::sample(i/rate,k);
        }
        {
            DeviceIO mic{input}, speaker{output};
            if(cancel || !mic.start(io,this) || cancel || !routeValid() || !speaker.start(io,this)) return -1;
            auto end=std::chrono::steady_clock::now()+4s;
            while (std::chrono::steady_clock::now()<end) {
                if (cancel || invalid || !routeValid()) return -1;
                std::this_thread::sleep_for(25ms);
            }
        }
        if (cancel || invalid || !routeValid()) return -1;
        return xm6::Chirps::measure(samples.data(),times.data(),captured,inputRate,sent,cancel);
    }
    ~AcousticProbe() {
        for (volatile float &v : samples) v=0;
    }
};
AcousticProbe *probeCreate() { return new AcousticProbe; }
void probeCancel(AcousticProbe *p) { p->cancel=true; }
void probeDestroy(AcousticProbe *p) { delete p; }
int probeMeasure(AcousticProbe *p,AudioDeviceID output,double rate) { return p->run(output,rate); }
