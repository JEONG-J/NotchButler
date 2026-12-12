#!/bin/bash
# make-dmg.sh
#
# 노치 집사 배포용 DMG 를 만든다.
# Release 빌드 → 서명 검증 → DMG 생성 → DMG 서명 → (NOTARY_PROFILE 이 있으면) 공증·스테이플.
#
# 사용법:
#   scripts/make-dmg.sh
#   SIGN_IDENTITY="Developer ID Application: ..." scripts/make-dmg.sh   # 인증서가 여럿일 때
#   NOTARY_PROFILE=<키체인 프로필> scripts/make-dmg.sh                    # 공증까지
#   (프로필이 기본 키체인에 없으면 NOTARY_KEYCHAIN=<키체인 경로> 를 함께 지정)
#
# 자격 증명(Apple ID·앱 암호·API 키)은 요구·저장·출력하지 않는다.
#
# 작성자 제옹(euijjang97)

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DD="$ROOT/build/dd"
STAGE="$ROOT/build/dmg-stage"
RAW="$ROOT/build/dmg-raw.dmg"
MOUNT="$ROOT/build/dmg-mount"
VOLNAME="노치 집사"

# 1~2. 생성 + Release 빌드
cd "$ROOT/NotchButler"
mise exec -- tuist generate --no-open
xcodebuild -workspace NotchButler.xcworkspace -scheme NotchButler -configuration Release \
    -destination 'platform=macOS' -derivedDataPath "$DD" \
    'SWIFT_ACTIVE_COMPILATION_CONDITIONS=$(inherited) DIRECT_DISTRIBUTION' build

# 프로젝트가 빌드 산출 경로를 따로 지정하므로 설정에서 읽는다.
BUILD_DIR="$(xcodebuild -workspace NotchButler.xcworkspace -scheme NotchButler \
    -configuration Release -destination 'platform=macOS' -derivedDataPath "$DD" \
    -showBuildSettings 2>/dev/null | awk -F' = ' '/^ *TARGET_BUILD_DIR =/{print $2; exit}')"
APP="$BUILD_DIR/NotchButler.app"

# 3. 서명 검증
[ -d "$APP" ] || { echo "실패: 앱이 없습니다: $APP" >&2; exit 1; }
INFO="$(codesign -dv --verbose=4 "$APP" 2>&1)"
echo "$INFO"
grep -q "Authority=Developer ID Application" <<<"$INFO" \
    || { echo "실패: Developer ID Application 서명이 아닙니다." >&2; exit 1; }
grep -Eq "flags=0x[0-9a-f]+\(.*runtime" <<<"$INFO" \
    || { echo "실패: Hardened Runtime 이 꺼져 있습니다." >&2; exit 1; }
codesign --verify --deep --strict --verbose=2 "$APP"
# 공증이 거절하는 두 가지: 보안 타임스탬프 없음, 디버거 접속 권한(get-task-allow).
grep -q "^Timestamp=" <<<"$INFO" \
    || { echo "실패: 보안 타임스탬프가 없습니다(--timestamp)." >&2; exit 1; }
ENTITLEMENTS="$(codesign -d --entitlements - --xml "$APP" 2>/dev/null)"
if grep -q "get-task-allow" <<<"$ENTITLEMENTS"; then
    echo "실패: get-task-allow 권한이 들어 있습니다." >&2; exit 1
fi

# 4. DMG 생성
VERSION="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$APP/Contents/Info.plist")"
DMG="$ROOT/dist/NotchButler-$VERSION.dmg"
rm -rf "$STAGE"; mkdir -p "$STAGE" "$ROOT/dist"
cp -R "$APP" "$STAGE/"
ln -s /Applications "$STAGE/Applications"
mkdir "$STAGE/.background"
cp "$ROOT/scripts/dmg/background.tiff" "$STAGE/.background/"
rm -f "$DMG" "$RAW"
"$ROOT/scripts/dmg/create-image.sh" --format RAW --volumeName "$VOLNAME" "$STAGE" "$RAW"
# 설치 창 배치 파일은 `scripts/dmg/layout.sh` 로 한 번 만든 것을 복사만 한다.
# `create from <폴더>` 는 .DS_Store 를 빼고 담으므로 쓰기 가능한 이미지를 붙여 직접 넣는다.
diskutil image attach --nobrowse --mountPoint "$MOUNT" "$RAW"
cp "$ROOT/scripts/dmg/DS_Store" "$MOUNT/.DS_Store"
diskutil eject "$MOUNT"
"$ROOT/scripts/dmg/create-image.sh" --format UDZO "$RAW" "$DMG"
rm -rf "$STAGE" "$RAW"

# 5. DMG 서명
if [ -z "${SIGN_IDENTITY:-}" ]; then
    IDS="$(security find-identity -v -p codesigning | grep "Developer ID Application" \
        | awk '{print $2}' | sort -u || true)"
    COUNT="$(grep -c . <<<"$IDS" || true)"
    [ "$COUNT" -eq 1 ] || { echo "실패: Developer ID Application 인증서가 ${COUNT}개입니다. SIGN_IDENTITY 를 지정하세요." >&2; exit 1; }
    SIGN_IDENTITY="$IDS"
fi
codesign --sign "$SIGN_IDENTITY" --timestamp "$DMG"
codesign --verify --verbose=2 "$DMG"

# 6. 공증 (프로필이 있을 때만)
NOTARIZED="아니오"
if [ -n "${NOTARY_PROFILE:-}" ]; then
    # NOTARY_KEYCHAIN 은 프로필을 기본 키체인이 아닌 곳(CI 임시 키체인)에 만들었을 때만 지정한다.
    xcrun notarytool submit "$DMG" --keychain-profile "$NOTARY_PROFILE" \
        ${NOTARY_KEYCHAIN:+--keychain "$NOTARY_KEYCHAIN"} --wait
    xcrun stapler staple "$DMG"
    NOTARIZED="예"
else
    echo "경고: 서명만 됨, 공증 안 됨: 받는 사람은 처음 열 때 시스템 설정 → 개인정보 보호 및 보안 → 그래도 열기 필요(macOS 15 이상은 우클릭→열기로 안 열림)" >&2
fi

# 7. 결과
echo "DMG: $DMG"
echo "크기: $(du -h "$DMG" | cut -f1)"
echo "SHA-256: $(shasum -a 256 "$DMG" | cut -d' ' -f1)"
echo "공증: $NOTARIZED"
