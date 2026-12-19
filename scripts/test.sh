#!/bin/zsh
set -euo pipefail
cd "${0:A:h:h}"
mkdir -p .build
python3 scripts/check-locales.py
files=(Sources/**/*.swift)
source scripts/native.sh
xcrun clang++ -std=c++20 -O2 -Wall -Wextra -Werror -I"$native" Tests/HeadMotion.cpp -o "$obj/head-motion-tests"
"$obj/head-motion-tests"
xcrun clang++ -std=c++20 -O2 -Wall -Wextra -Werror -I"$native" Tests/Chirps.cpp -o "$obj/chirp-tests"
"$obj/chirp-tests"
swiftc "${nativeFlags[@]}" -swift-version 5 -target arm64-apple-macos14.0 -warnings-as-errors ${files:#Sources/App/App.swift} Tests/*.swift -o .build/tests
rm -rf "$obj"
.build/tests
