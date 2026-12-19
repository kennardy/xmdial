#pragma once
#include "Tracker.h"
#include <CoreAudio/CoreAudio.h>
#ifdef __cplusplus
extern "C" {
#endif
typedef struct AcousticProbe AcousticProbe;
AcousticProbe *probeCreate(void);
void probeCancel(AcousticProbe *);
void probeDestroy(AcousticProbe *);
// Positive delay in ms, 0 for no reliable signal, -1 for unavailable I/O.
int probeMeasure(AcousticProbe *, AudioDeviceID output, double rate);

typedef struct StereoPipe StereoPipe;
StereoPipe *pipeCreate(void);
void pipeDestroy(StereoPipe *);
AudioDeviceIOProc pipeCallback(void);
void pipeWrite(StereoPipe *, const AudioBufferList *);
void pipeTracking(StereoPipe *, double outputDelay);
void pipeScene(StereoPipe *, double sampleRate, double width, double lateral);
void pipeRender(StereoPipe *, unsigned frames, AudioBufferList *);
bool pipeReceivedSignal(const StereoPipe *);
bool pipeFailed(const StereoPipe *);
uint64_t pipeInputFrames(const StereoPipe *);
uint64_t pipeOutputFrames(const StereoPipe *);
#ifdef __cplusplus
}
#endif
