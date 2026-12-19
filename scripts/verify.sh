#!/bin/zsh
set -euo pipefail
base="$1/Contents"
plutil -lint "$base/Info.plist"
codesign --verify --strict --verbose=2 "$1"
[[ "$(plutil -extract CFBundleIdentifier raw "$base/Info.plist")" == app.xm6relay.Relay ]]
[[ "$(plutil -extract CFBundleName raw "$base/Info.plist")" == XMDial ]]
[[ "$(plutil -extract CFBundleExecutable raw "$base/Info.plist")" == XMDial ]]
[[ "$(plutil -extract LSMinimumSystemVersion raw "$base/Info.plist")" == 14.0 ]]
[[ -n "$(plutil -extract NSAudioCaptureUsageDescription raw "$base/Info.plist")" ]]
[[ -n "$(plutil -extract NSMicrophoneUsageDescription raw "$base/Info.plist")" ]]
bin="$base/MacOS/$(plutil -extract CFBundleExecutable raw "$base/Info.plist")"
[[ -x "$bin" && "$(lipo -archs "$bin")" == arm64 ]]
for item in XMDial.icns MenuTemplate.png LICENSE.txt CLA.txt THIRD_PARTY_NOTICES.md; do
    [[ -s "$base/Resources/$item" ]]
done
cmp "${0:A:h:h}/LICENSE" "$base/Resources/LICENSE.txt"
cmp "${0:A:h:h}/CLA.md" "$base/Resources/CLA.txt"
cmp "${0:A:h:h}/THIRD_PARTY_NOTICES.md" "$base/Resources/THIRD_PARTY_NOTICES.md"
for directory in "${0:A:h:h}"/Sources/Resources/*.lproj; do
    for table in InfoPlist Localizable; do
        cmp "$directory/$table.strings" "$base/Resources/${directory:t}/$table.strings"
    done
done
