#!/bin/zsh
set -euo pipefail
cd "${0:A:h:h}"
mkdir -p .build
python3 scripts/check-locales.py
files=(Sources/**/*.swift)
swiftc -swift-version 5 -target arm64-apple-macos14.0 -warnings-as-errors ${files:#Sources/App/App.swift} Tests/*.swift -o .build/tests
.build/tests
