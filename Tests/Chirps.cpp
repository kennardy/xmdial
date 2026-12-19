#include "Chirps.hpp"
#include <cassert>
#include <random>

using xm6::Chirps;
static int simulated(int rate, std::array<int,4> lags, bool cancelled=false) {
    std::vector<float> audio(rate*4);
    std::vector<double> times(audio.size());
    std::array<double,4> sent{};
    std::mt19937 generator(88);
    std::uniform_real_distribution<float> noise(-.01f,.01f);
    for (int i=0;i<int(audio.size());i++) {
        times[i]=1.+double(i)/rate;
        audio[i]=noise(generator);
    }
    for(int k=0;k<4;k++) {
        sent[k]=1.+Chirps::start(k);
        if(lags[k]<0) continue;
        int offset=std::lround(rate*(Chirps::start(k)+lags[k]*.001));
        for(int i=0;i<rate*Chirps::duration;i++)
            audio.at(offset+i)+=.25f*Chirps::sample(double(i)/rate,k,k*1.7);
    }
    return Chirps::measure(audio.data(),times.data(),int(audio.size()),rate,sent,std::atomic<bool>(cancelled));
}
int main() {
    assert(simulated(48000,{308,307,308,420})==308);
    assert(simulated(44100,{160,-1,160,161})==160);
    assert(!simulated(48000,{-1,-1,-1,-1}));
    assert(!simulated(44100,{308,-1,308,-1}));
    assert(!simulated(48000,{210,212,301,302}));
    assert(!simulated(48000,{410,409,411,408}));
    assert(!simulated(48000,{308,308,308,308},true));
}
