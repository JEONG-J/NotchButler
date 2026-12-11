#!/bin/bash
# layout.sh — DMG 설치 창 배치(`scripts/dmg/DS_Store`)를 다시 만든다.
# 아이콘 위치·창 크기를 바꿨을 때만 이 맥에서 실행하고 결과를 커밋한다.
# Finder 자동화 권한이 필요해 CI 에서는 실행하지 않는다. `make-dmg.sh` 는 결과 파일을 복사만 한다.
#
# 창 배치에는 볼륨 이름과 배경 파일 경로가 들어 있어, 둘 중 하나를 바꾸면 다시 만들어야 한다.
# 디스크 이미지 경로도 기록될 수 있어 사용자 이름이 없는 /private/tmp 에서 작업한다.
#
# 작성자 제옹(euijjang97)

set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
VOLNAME="노치 집사"
MOUNT="/Volumes/$VOLNAME"

[ ! -e "$MOUNT" ] || { echo "실패: 먼저 '$VOLNAME' 볼륨을 추출하세요." >&2; exit 1; }
WORK="$(mktemp -d /private/tmp/notchbutler-layout.XXXXXX)"
trap '[ ! -d "$MOUNT" ] || diskutil eject "$MOUNT" >/dev/null; rm -rf "$WORK"' EXIT

# 위치만 잡으면 되므로 앱은 빈 번들로 대신한다.
mkdir -p "$WORK/stage/NotchButler.app" "$WORK/stage/.background"
cp "$HERE/background.tiff" "$WORK/stage/.background/"
ln -s /Applications "$WORK/stage/Applications"
diskutil image create from --format RAW --volumeName "$VOLNAME" "$WORK/stage" "$WORK/layout.dmg"
diskutil image attach "$WORK/layout.dmg"

# 창 안쪽 640×400 (+ 제목 막대 32). 아이콘 중심은 배경(main.swift)의 좌표와 같다.
osascript <<APPLESCRIPT
tell application "Finder"
    tell disk "$VOLNAME"
        open
        set current view of container window to icon view
        set toolbar visible of container window to false
        set statusbar visible of container window to false
        set pathbar visible of container window to false
        set bounds of container window to {200, 120, 840, 552}
        set viewOptions to icon view options of container window
        set arrangement of viewOptions to not arranged
        set icon size of viewOptions to 112
        set text size of viewOptions to 13
        set shows item info of viewOptions to false
        set shows icon preview of viewOptions to true
        set background picture of viewOptions to file ".background:background.tiff"
        set position of item "NotchButler.app" of container window to {170, 232}
        set position of item "Applications" of container window to {470, 232}
        close
        open
        delay 2
        close
    end tell
end tell
APPLESCRIPT

# Finder 는 창 설정을 늦게(대개 볼륨을 추출할 때) 쓴다. 한 번 추출한 뒤 다시 붙여서 읽는다.
sleep 5
diskutil eject "$MOUNT"
diskutil image attach "$WORK/layout.dmg"
grep -aq icvp "$MOUNT/.DS_Store" && grep -aq Iloc "$MOUNT/.DS_Store" \
    || { echo "실패: Finder 가 창 배치를 저장하지 않았습니다." >&2; exit 1; }
cp "$MOUNT/.DS_Store" "$HERE/DS_Store"
echo "저장: $HERE/DS_Store"
