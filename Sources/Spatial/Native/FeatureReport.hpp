#pragma once
#include <cstdint>
#include <vector>

namespace xm6 {
// XM6 report 1 contains its ID and a single packed control byte.
// After reconnect, IOHID may return the entire 40-byte feature buffer.
// Never echo the unrelated tail back to the sensor.
inline bool normalizeFeature(std::uint8_t id, std::vector<std::uint8_t>& bytes) {
    if (id != 1) return true;
    if ((bytes.size() != 2 && bytes.size() != 40) || bytes.front() != id) return false;
    bytes.resize(2);
    return true;
}
}
