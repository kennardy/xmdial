#pragma once

namespace xm6 {
inline constexpr int vendor = 0x054c;
inline constexpr int product = 0x0f8a;
constexpr bool matches(int vid, int pid) {
    return vid==vendor && pid==product;
}
}
