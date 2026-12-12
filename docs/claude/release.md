# 릴리스 — Mac App Store · 서명·공증 DMG

> GitHub Actions(`.github/workflows/release.yml`)로 서명·공증한 DMG 를 만드는 방법.
> 핵심 요약은 `CLAUDE.md` 참고.

- 작성자: 제옹(euijjang97)

## Mac App Store

```bash
cd NotchButler
TUIST_BUILD_NUMBER=2 make generate   # 업로드마다 빌드 번호를 올린다
make appstore                        # 아카이브 + 내보내기(업로드하지 않음)
```

- 아카이브: `build/appstore/NotchButler.xcarchive`, 내보낸 pkg: `build/appstore/export/`. 설정은 `ExportOptions.plist`.
- 내보내기에는 `Apple Distribution`·`Mac Installer Distribution` 인증서와 `com.app.notchbutler` 의 App Store 프로비저닝 프로파일이 필요하다.
  인증서·App ID·프로파일은 사용자가 Xcode Organizer 나 개발자 사이트에서 만든다. 스크립트는 `-allowProvisioningUpdates` 를 쓰지 않는다.
- 업로드는 Organizer 또는 Transporter 로 사용자가 한다.
- Mac App Store용 아카이브는 기본 Release 설정으로 만든다. `DIRECT_DISTRIBUTION`을 적용하지 않는다. 캐릭터 18종과 반응 5종, 구매·복원·후원은 이 구성을 기준으로 검증한다.
- `scripts/make-dmg.sh`의 빌드 명령에만 `DIRECT_DISTRIBUTION` 조건을 전달한다. 직접 배포판 사용자가 기존에 쓰던 캐릭터 8종과 알림 반응 5종은 계속 무료다. 가격 조회와 구매·복원·후원은 제공하지 않는다.
- 배포 전 두 결과물을 구분한다. DMG에서는 여우까지 8종이 모두 열리고 구매 영역이 보이지 않아야 한다. 스토어판의 미구매 계정에서는 고양이와 무료 반응 2개가 열리고, 토끼를 누르면 입양과 패스가 보여야 한다. [배포판별 검증 기준](../superpowers/specs/2026-12-12-distribution-and-purchase-review.md)
- 기존 `v1.0.0`은 샌드박스가 꺼져 있었다. 새 직접 배포판은 샌드박스가 켜져 있다. 업데이트 검수 시 별도의 테스트 환경에서 이전 버전의 캐릭터·털색·반응이 유지되는지 확인한다. 단위 테스트에서는 기존 키를 읽는 동작만 확인한다.

## 워크플로가 하는 일 (DMG)

| 실행 | 하는 일 |
|------|---------|
| `develop` 대상 PR | 빌드·테스트, DMG 도구 확인. 서명하지 않고 secrets 를 쓰지 않는다 |
| 수동 실행(workflow_dispatch) | 테스트 → 서명 → 공증 → DMG 와 SHA-256 을 artifact 로 올림 |
| `v*` 태그 push | 위와 같고, **초안(draft)** 릴리스에 DMG 와 SHA-256 을 첨부 |

- 러너는 `xcode-27`(Xcode 27.2), Tuist 는 `NotchButler/mise.toml` 의 버전을 쓴다.
- 수동 실행 버튼은 워크플로 파일이 기본 브랜치(`develop`)에 있어야 보인다.

## secrets 등록 (처음 한 번)

값은 사용자만 넣는다. 저장소·문서·스크립트에 두지 않는다.

| 이름 | 값 | 얻는 곳 |
|------|----|---------|
| `DEVELOPER_ID_P12_BASE64` | Developer ID Application 인증서와 개인 키(`.p12`)를 base64 로 바꾼 것 | 이 맥의 키체인 접근 앱 |
| `DEVELOPER_ID_P12_PASSWORD` | `.p12` 로 내보낼 때 정한 암호 | 직접 정함 |
| `NOTARY_API_KEY_P8` | App Store Connect API 키 파일(`.p8`) 내용 | App Store Connect |
| `NOTARY_API_KEY_ID` | 그 키의 Key ID | App Store Connect |
| `NOTARY_API_ISSUER_ID` | Issuer ID | App Store Connect |

### 1. 인증서 내보내기

1. **키체인 접근** → `로그인` → `내 인증서` 에서 `Developer ID Application: …(8B8B4462NV)` 를 고른다.
2. 오른쪽 클릭 → **내보내기** → 형식 `.p12`, 저장 위치는 저장소 **밖**(예: `~/Downloads/developer-id.p12`), 암호를 정한다.

### 2. API 키 만들기

1. [App Store Connect](https://appstoreconnect.apple.com) → **사용자 및 액세스** → **통합** → **App Store Connect API** → **팀 키**.
2. 새 키를 만든다(접근 권한은 `Developer` 면 된다). `.p8` 파일은 **한 번만** 내려받을 수 있다.
3. 표의 `Key ID` 와 화면 위의 `Issuer ID` 를 확인한다.

### 3. 등록

값을 명령줄에 직접 적지 않으므로 셸 기록에 남지 않는다. 저장소 폴더에서 실행한다(`gh auth login` 필요).

```bash
base64 -i ~/Downloads/developer-id.p12 | gh secret set DEVELOPER_ID_P12_BASE64
gh secret set NOTARY_API_KEY_P8 < ~/Downloads/AuthKey_XXXXXXXXXX.p8

# 아래 셋은 실행하면 입력을 묻는다. 그때 붙여 넣는다(화면에 보이지 않는다).
gh secret set DEVELOPER_ID_P12_PASSWORD
gh secret set NOTARY_API_KEY_ID
gh secret set NOTARY_API_ISSUER_ID

gh secret list   # 이름 5개가 보이면 끝
```

등록이 끝나면 `.p12` 는 지우고, `.p8` 은 다시 받을 수 없으므로 저장소 밖 안전한 곳에 보관한다.

## 릴리스 방법

1. `Settings+Recommended.swift` 의 `MARKETING_VERSION` 을 올리고 `develop` → `main` 에 반영한다.
2. 같은 버전의 태그를 올린다. 태그와 앱 버전이 다르면 워크플로가 실패한다.

   ```bash
   git tag v1.0.0
   git push origin v1.0.0
   ```

3. Actions 가 끝나면 **Releases** 의 초안을 열어 DMG 를 받아 설치해 보고, 문제없으면 **Publish** 한다.

## 이 맥에서 직접 만들기

```bash
scripts/make-dmg.sh                                  # 서명만
NOTARY_PROFILE=<키체인 프로필> scripts/make-dmg.sh      # 공증까지
```

프로필은 `xcrun notarytool store-credentials <이름>` 을 실행해 안내에 따라 만든다.

DMG 이미지 생성은 간헐적으로 실패해 `scripts/dmg/create-image.sh` 가 3번까지 시도한다(PR CI 도 같은 스크립트를 쓴다).

## 설치 창·아이콘 바꾸기

| 파일 | 역할 |
|------|------|
| `scripts/dmg/main.swift` · `render.sh` | 배경(`background.tiff`) 생성. 고양이는 앱의 `PixelSprite` 소스를 같이 컴파일해 그린다 |
| `scripts/dmg/layout.sh` | 창 크기·아이콘 위치를 Finder 로 잡아 `scripts/dmg/DS_Store` 로 저장 |

- 그림만 바꾸면 `render.sh`, 아이콘 위치·창 크기·볼륨 이름·배경 파일 이름을 바꾸면 `layout.sh` 도 실행한다.
- 앱 아이콘은 `NotchButler/NotchButler/Resources/AppIcon.icon`(Icon Composer)이다. actool 이 `Assets.car` 와 대체 `AppIcon.icns` 를 만든다.
- `layout.sh` 는 Finder 자동화 권한이 필요해 이 맥에서만 실행한다. CI 는 저장된 파일을 복사만 한다.

## 실패했을 때

- `등록되지 않은 secrets: …` — 적힌 이름을 등록한다.
- 공증 결과가 `Invalid` — 이 맥에서 `xcrun notarytool log <제출 ID> --keychain-profile <프로필>` 로 이유를 본다(제출 ID 는 Actions 로그에 있다).
- 서명 인증서를 못 찾음 — `.p12` 에 개인 키가 함께 들어 있는지 확인한다(`내 인증서` 항목에서 내보내야 한다).
