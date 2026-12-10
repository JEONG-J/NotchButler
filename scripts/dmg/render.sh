#!/bin/bash
# render.sh — DMG 배경(1x·2x·HiDPI TIFF)과 앱 아이콘(AppIcon.icns)을 다시 만든다.
# 그림을 바꿨을 때만 실행하고 결과물을 커밋한다. 기본 도구(swiftc·tiffutil·iconutil)만 쓴다.
#
# 작성자 제옹(euijjang97)

set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
SOURCES="$ROOT/NotchButler/NotchButler/Sources"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
mkdir "$WORK/AppIcon.iconset"

xcrun swiftc -swift-version 6 -o "$WORK/render" \
    "$SOURCES/PixelSprite.swift" "$SOURCES"/Characters/*.swift "$HERE/main.swift"
"$WORK/render" "$HERE" "$WORK/AppIcon.iconset"
tiffutil -cathidpicheck "$HERE/background.png" "$HERE/background@2x.png" -out "$HERE/background.tiff"
iconutil -c icns "$WORK/AppIcon.iconset" -o "$ROOT/NotchButler/NotchButler/Resources/AppIcon.icns"
