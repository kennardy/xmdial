#!/bin/zsh
set -euo pipefail
cd "${0:A:h:h}"
version=$(plutil -extract CFBundleShortVersionString raw Sources/Resources/Info.plist)
[[ "$version" =~ '^[0-9]+\.[0-9]+\.[0-9]+$' && "$1" == "v$version" ]] || { echo "Проверьте версию и тег"; exit 1; }
mkdir -p .build
awk -v heading="## $version" '/^## / { active = ($0 == heading); next } active {print}' CHANGELOG.md > .build/notes.md
grep -q '[^[:space:]]' .build/notes.md || { echo "Нет записи в CHANGELOG.md"; exit 1; }
