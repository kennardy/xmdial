#pragma once
#ifdef __cplusplus
extern "C" {
#endif
typedef struct { double yaw,pitch,roll,age; unsigned long long sequence; } Pose;
int sensorCount(void);
// -1 ambiguous, 0 absent, 1 exactly one verified WH-1000XM6.
int trackerProbe(void);
unsigned long long trackerReset(void);
int trackerStart(unsigned long long ticket);
float trackerLateral(float outputDelay);
int trackerRead(Pose *out);
void trackerCenter(void);
void trackerStop(void);
#ifdef __cplusplus
}
#endif
