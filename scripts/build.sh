#!/bin/zsh
set -euo pipefail
cd "${0:A:h:h}"
app="$PWD/.build/XMDial.app"
stage=$(mktemp -d "$PWD/.build-stage.XXXXXX")
trap 'rm -rf "$stage"' EXIT
base="$stage/XMDial.app/Contents"
mkdir -p "$base/MacOS" "$base/Resources" .build
cp Sources/Resources/Info.plist "$base/"
cp -R Sources/Resources/{*.lproj,*.icns,MenuTemplate.png} "$base/Resources/"
cp LICENSE "$base/Resources/LICENSE.txt"
cp CLA.md "$base/Resources/CLA.txt"
cp THIRD_PARTY_NOTICES.md "$base/Resources/"
source scripts/native.sh
swiftc "${nativeFlags[@]}" -swift-version 5 -target arm64-apple-macos14.0 -O -warnings-as-errors -file-prefix-map "$PWD=." Sources/**/*.swift -o "$base/MacOS/XMDial"
rm -rf "$obj"
codesign --force --sign - "$stage/XMDial.app"
codesign --verify --strict "$stage/XMDial.app"
if [[ -d "$app" ]]; then mv "$app" "$stage/previous.app"; fi
mv "$stage/XMDial.app" "$app"
scripts/verify.sh "$app"
