#include "sony_head_tracker/hid_usages.hpp"
#include <CoreFoundation/CoreFoundation.h>
#include <IOKit/hid/IOHIDManager.h>
#include <IOKit/hid/IOHIDKeys.h>
#include <IOKit/hidsystem/IOHIDLib.h>
#include <cstdio>
#include <vector>
#include "Identity.hpp"

static int number(IOHIDDeviceRef device, CFStringRef key) {
    auto value=IOHIDDeviceGetProperty(device,key);
    int result=0;
    if(value && CFGetTypeID(value)==CFNumberGetTypeID())
        CFNumberGetValue((CFNumberRef)value,kCFNumberIntType,&result);
    return result;
}
static bool sonyDevice(IOHIDDeviceRef d) {
    const int vid=number(d,CFSTR(kIOHIDVendorIDKey));
    const int pid=number(d,CFSTR(kIOHIDProductIDKey));
    return xm6::matches(vid,pid);
}

// Only query services describing custom sensors. No manager open, callbacks or access requests.
extern "C" int sensorCount() {
    auto m = IOHIDManagerCreate(kCFAllocatorDefault,kIOHIDOptionsTypeNone);
    if (!m) return -1;
    int page=sony::kSensorPage, usage=sony::kOtherCustom;
    auto p=CFNumberCreate(nullptr,kCFNumberIntType,&page);
    auto u=CFNumberCreate(nullptr,kCFNumberIntType,&usage);
    const void* keys[]={CFSTR(kIOHIDDeviceUsagePageKey),CFSTR(kIOHIDDeviceUsageKey)};
    const void* values[]={p,u};
    auto match=CFDictionaryCreate(nullptr,keys,values,2,&kCFTypeDictionaryKeyCallBacks,&kCFTypeDictionaryValueCallBacks);
    IOHIDManagerSetDeviceMatching(m,match);
    auto set=IOHIDManagerCopyDevices(m);
    int count=0;
    if (set && CFSetGetCount(set)>0) {
        std::vector<const void*> candidates(CFSetGetCount(set));
        CFSetGetValues(set,candidates.data());
        for (auto value:candidates) {
            auto d=static_cast<IOHIDDeviceRef>(const_cast<void*>(value));
            if (IOHIDDeviceConformsTo(d,page,usage) && sonyDevice(d)) ++count;
        }
    }
    if (set) CFRelease(set);
    CFRelease(match); CFRelease(u); CFRelease(p); CFRelease(m);
    return count;
}
