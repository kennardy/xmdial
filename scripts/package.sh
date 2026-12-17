#!/bin/zsh
set -euo pipefail
cd "${0:A:h:h}"
app=".build/XMDial.app"
scripts/verify.sh "$app"
version=$(plutil -extract CFBundleShortVersionString raw "$app/Contents/Info.plist")
[[ "$version" =~ '^[0-9]+\.[0-9]+\.[0-9]+$' ]]
[[ "${1:-v$version}" == "v$version" ]] || { echo 'Версия не совпадает с тегом'; exit 1; }
file="XMDial-$version-macOS-arm64.zip"
cd .build
ditto -c -k --norsrc --keepParent "XMDial.app" "$file"
shasum -a 256 "$file" > "$file.sha256"
shasum -a 256 -c "$file.sha256"
stage=$(mktemp -d)
trap 'rm -rf "$stage"' EXIT
ditto -x -k "$file" "$stage"
../scripts/verify.sh "$stage/XMDial.app"
