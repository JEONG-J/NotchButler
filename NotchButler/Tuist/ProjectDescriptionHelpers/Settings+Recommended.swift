import ProjectDescription

/// 빌드 번호. 기본값 `1`, 바꿀 때는 `TUIST_BUILD_NUMBER=2 make generate`.
private let buildNumber = Environment.buildNumber.getString(default: "1")

/// 프로젝트 전역 빌드 설정
///
/// Tuist 는 매 generate 시 `.xcodeproj` 을 다시 만들므로 빌드 설정은 반드시 매니페스트에서 관리한다.
///
/// - `SWIFT_VERSION` 6: Swift 6 언어 모드(엄격 동시성 포함).
/// - `ENABLE_APP_SANDBOX`: Mac App Store 필수 조건. 엔타이틀먼트는 `NotchButler.entitlements`.
/// - `ENABLE_HARDENED_RUNTIME`: DMG 공증 필수 조건.
/// - 서명: 이 맥 키체인의 `Developer ID Application` 인증서(팀 8B8B4462NV)로 수동 서명한다.
///   App Store 아카이브만 `make appstore` 가 명령줄에서 자동 서명으로 바꾼다.
///   프로비저닝 프로필이 필요한 권한(entitlement)을 쓰지 않으므로 Debug 도 같은 인증서로 서명한다.
/// - Release 서명: 공증이 거절하는 `get-task-allow` 주입을 끄고(`CODE_SIGN_INJECT_BASE_ENTITLEMENTS`)
///   보안 타임스탬프를 붙인다(`--timestamp`). `xcodebuild build` 는 둘 다 자동으로 해 주지 않는다.
/// - `OTHER_SWIFT_FLAGS`(Debug): deprecated API 사용을 에러로 막는다. Release 는 제외.
public let recommendedSettings: SettingsDictionary = [
    "SWIFT_VERSION": "6.0",
    "ENABLE_USER_SCRIPT_SANDBOXING": "YES",
    "STRING_CATALOG_GENERATE_SYMBOLS": "YES",
    "MARKETING_VERSION": "1.0.0",
    "CURRENT_PROJECT_VERSION": .string(buildNumber),
    "ENABLE_HARDENED_RUNTIME": "YES",
    "ENABLE_APP_SANDBOX": "YES",
    "DEVELOPMENT_TEAM": "8B8B4462NV",
    "CODE_SIGN_STYLE": "Manual",
    "CODE_SIGN_IDENTITY": "Developer ID Application",
]

/// 프로젝트 전역에 권장 빌드 설정을 적용한 Settings
public let recommendedProjectSettings: Settings = .settings(
    base: recommendedSettings,
    debug: ["OTHER_SWIFT_FLAGS": "$(inherited) -Werror DeprecatedDeclaration"],
    release: [
        "CODE_SIGN_INJECT_BASE_ENTITLEMENTS": "NO",
        "OTHER_CODE_SIGN_FLAGS": "$(inherited) --timestamp",
    ]
)

/// 타깃 서명 설정
///
/// Tuist 는 macOS 타깃에 `CODE_SIGN_IDENTITY = "-"`(애드혹)를 타깃 수준으로 넣어 프로젝트 설정을 덮어쓴다.
/// 앱과 테스트 번들을 같은 인증서로 서명해야 Hardened Runtime 의 라이브러리 검증을 통과한다.
public let targetSigningSettings: Settings = .settings(
    base: ["CODE_SIGN_IDENTITY": "Developer ID Application"]
)

/// 앱 타깃 설정 — 서명에 더해 아이콘(`Resources/AppIcon.icon`)을 컴파일한다.
///
/// - `ASSETCATALOG_COMPILER_APPICON_NAME`: 확장자를 뺀 `.icon` 파일 이름. actool 이 Info.plist 의 아이콘 키를 넣는다.
/// - `ASSETCATALOG_COMPILER_STANDALONE_ICON_BEHAVIOR`: 기본값은 대체 `AppIcon.icns` 에 일부 크기만 담는다.
///   macOS 26 미만과 App Store 검증에 필요한 512pt@2x 까지 넣으려면 `all` 이어야 한다.
/// - `ASSETCATALOG_COMPILER_GLOBAL_ACCENT_COLOR_NAME`: 강조색 에셋이 없으므로 비워 actool 경고를 막는다.
public let appTargetSettings: Settings = .settings(
    base: [
        "CODE_SIGN_IDENTITY": "Developer ID Application",
        "ASSETCATALOG_COMPILER_APPICON_NAME": "AppIcon",
        "ASSETCATALOG_COMPILER_STANDALONE_ICON_BEHAVIOR": "all",
        "ASSETCATALOG_COMPILER_GLOBAL_ACCENT_COLOR_NAME": "",
    ]
)

/// 프로젝트 전역 옵션 — 개발 지역을 한국어로 고정한다.
///
/// Tuist 기본값은 `en`이라 시스템 제공 UI(정보 패널 등)가 영어로 표시된다.
public let recommendedProjectOptions: Project.Options = .options(
    defaultKnownRegions: ["ko", "en", "Base"],
    developmentRegion: "ko"
)
