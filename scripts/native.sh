#!/bin/zsh
# Подключается из build.sh и test.sh. Не открывает устройства при сборке.
v=Vendor/SonyHeadTracker
native=Sources/Spatial/Native
obj=$(mktemp -d "$PWD/.build/native.XXXXXX")
(cd "$v" && shasum -a 256 -c SHA256SUMS > /dev/null)
patch -s -o "$obj/hid_backend_macos.cpp" "$v/src/macos/hid_backend_macos.cpp" < "$native/SensorOnly.patch"
for source in "$v"/src/{math,orientation,hid_descriptor}.cpp "$obj/hid_backend_macos.cpp" "$native"/*.cpp; do
    xcrun clang++ -std=c++20 -O2 -Wall -Wextra -target arm64-apple-macos14.0 -ffile-prefix-map="$PWD"=. \
        -I"$v/include" -I"$native" -c "$source" -o "$obj/${source:t:r}.o"
done
nativeFlags=(-import-objc-header "$native/Bridge.h" "$obj"/*.o -framework IOKit -framework CoreFoundation -lc++)
