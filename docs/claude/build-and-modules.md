# Build & Run + Tuist 설정

> 빌드 명령, Tuist 매니페스트 구조, 서명·빌드 설정에 대한 상세 레퍼런스.
> 핵심 요약은 `CLAUDE.md` 참고.

- 작성자: 제옹(euijjang97)

## Build & Run

Tuist 버전은 `NotchButler/mise.toml`(`4.208.0`)로 고정한다. Makefile 이 `mise exec --` 로 감싸 실행한다.

```bash
cd NotchButler

# 최초 1회
brew install mise      # mise 가 없다면
mise trust mise.toml   # 처음 클론한 폴더라면
make bootstrap         # tuist 설치

# 일상 작업
make generate          # NotchButler.xcworkspace 생성
make open              # Xcode 열기 (없으면 자동 generate)
make build             # Debug 빌드 (platform=macOS)
make test              # Swift Testing 실행
make doctor            # 환경 진단 (mise/tuist/xcode 버전)
make clean / reset     # 생성물 제거 / 전체 초기화
make help              # 전체 타겟 목록
```

Makefile 없이 직접 돌릴 때:

```bash
xcodebuild -workspace NotchButler.xcworkspace -scheme NotchButler \
    -configuration Debug -destination 'platform=macOS' build test
```

빌드 산출물은 `NotchButler/Build/Products/{Debug,Release}/NotchButler.app` 에 생긴다(`.gitignore` 대상).

일반 Debug 빌드와 Mac App Store 아카이브는 스토어 구성을 쓴다. DMG 패키징 명령만 `SWIFT_ACTIVE_COMPILATION_CONDITIONS`에 `DIRECT_DISTRIBUTION`을 추가한다. [배포판별 확인 사항](release.md)을 따른다.

## 매니페스트 구조

```
NotchButler/
├── Project.swift                      # 앱 + 테스트 타깃
├── Workspace.swift
├── Tuist.swift
├── mise.toml
├── Tuist/ProjectDescriptionHelpers/
│   └── Settings+Recommended.swift     # 프로젝트 공통 빌드 설정·서명·옵션
└── NotchButler/
    ├── Sources/                       # 앱 소스 (buildableFolders)
    ├── Resources/                     # 앱 아이콘 `AppIcon.icon`·문자열 (buildableFolders)
    └── Tests/                         # Swift Testing (buildableFolders)
```

- 단일 앱 타깃 `NotchButler`(`com.app.notchbutler`) + 유닛 테스트 `NotchButlerTests`(`com.app.notchbutler.tests`, 앱 호스트).
- 소스는 `buildableFolders` 로 폴더째 들어간다. 파일을 추가하면 `make generate` 만 다시 하면 된다.
- 외부 의존성(SPM)은 없다. `Tuist/Package.swift` 도 두지 않는다.

## 주요 설정

| 설정 | 값 | 이유 |
|------|----|------|
| 플랫폼 · 최소 버전 | macOS 14.0 | `@Observable`, `NSApp.activate()` |
| `SWIFT_VERSION` | 6.0 | Swift 6 언어 모드(엄격 동시성) |
| `ENABLE_HARDENED_RUNTIME` | YES | 공증 필수 조건 |
| `ENABLE_APP_SANDBOX` | YES | Mac App Store 필수. 엔타이틀먼트는 `NotchButler.entitlements`(`app-sandbox` 하나) |
| `CODE_SIGN_STYLE` · `CODE_SIGN_IDENTITY` | Manual · `Developer ID Application` | 프로비저닝 프로필이 필요한 권한을 쓰지 않는다 |
| `DEVELOPMENT_TEAM` | `8B8B4462NV` | |
| `OTHER_SWIFT_FLAGS` (Debug) | `$(inherited) -Werror DeprecatedDeclaration` | deprecated API 사용을 에러로 막는다 |
| `CODE_SIGN_INJECT_BASE_ENTITLEMENTS` (Release) | NO | `get-task-allow` 가 들어가면 공증이 거절된다 |
| `OTHER_CODE_SIGN_FLAGS` (Release) | `$(inherited) --timestamp` | 보안 타임스탬프(공증 필수) |
| Info.plist `LSUIElement` | `true` | Dock 아이콘 없는 메뉴바 에이전트 |
| `developmentRegion` | `ko` | 문자열 원본 언어. 영어는 `Resources/*.xcstrings` 의 en 번역 |
| Info.plist `ITSAppUsesNonExemptEncryption` | `false` | 수출 규정 질문 생략 |

- Tuist 는 macOS 타깃에 `CODE_SIGN_IDENTITY = "-"` 를 타깃 수준으로 넣는다. 그래서 `targetSigningSettings` 로
  두 타깃에 인증서를 다시 지정한다. 테스트 번들도 같은 인증서여야 Hardened Runtime 의 라이브러리 검증을 통과한다.
- Tuist 기본 macOS Info.plist 는 없는 `Main` 스토리보드를 가리키므로 앱 Info.plist 는 전체를 직접 적는다.

## 문자열과 패널 렌더

- 화면 문자열은 한국어 원문이 키다. 새 문자열은 `Resources/Localizable.xcstrings` 에 ko·en 값을 함께 넣는다(`LocalizationTests` 가 검사).
- `make render-panel RENDER_DIR=<절대경로>` — 캐릭터·털색 조합과 숨김 상태의 패널을 `{언어}-{캐릭터}-{털색}.png`(2배)로 저장한다.
  한 언어만 뽑을 때는 `RENDER_LANGUAGES=en`. 테스트는 패널 높이가 800pt 이내인지 확인한다.
- `make render-appstore STORE_ASSET_DIR=<절대경로>`로 스토어 이미지를 별도 폴더에서 검수할 수 있다.
- 두 렌더 명령은 지정한 경로에 파일을 쓰기 위해 테스트 앱의 샌드박스를 일시적으로 끈다.
  마지막에 `make build`를 다시 실행해 샌드박스 앱으로 복귀한다. 일반 `make test`는 환경 변수가 없으면 두 렌더 테스트를 건너뛴다.

## 빌드 번호

`CURRENT_PROJECT_VERSION` 기본값은 `1`. 바꿀 때는 `TUIST_BUILD_NUMBER=2 make generate`.
`MARKETING_VERSION` 은 `Settings+Recommended.swift` 에서 바꾼다.
