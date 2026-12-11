import ProjectDescription
import ProjectDescriptionHelpers

let project = Project(
    name: "NotchButler",
    options: recommendedProjectOptions,
    settings: recommendedProjectSettings,
    targets: [
        .target(
            name: "NotchButler",
            destinations: .macOS,
            product: .app,
            bundleId: "com.app.notchbutler",
            deploymentTargets: .macOS("14.0"),
            // Tuist 의 macOS 기본 Info.plist 는 없는 Main 스토리보드를 가리키므로 전체를 직접 적는다.
            infoPlist: .dictionary([
                // 한국어·영어가 아닌 시스템(일본어 등)에서는 영어로 보이게 한다. 개발 언어(ko)와 다르다.
                "CFBundleDevelopmentRegion": "en",
                "CFBundleExecutable": "$(EXECUTABLE_NAME)",
                "CFBundleIdentifier": "$(PRODUCT_BUNDLE_IDENTIFIER)",
                "CFBundleInfoDictionaryVersion": "6.0",
                "CFBundleName": "$(PRODUCT_NAME)",
                "CFBundleDisplayName": "노치 집사",
                // 그림은 `scripts/dmg/render.sh` 가 만든다.
                "CFBundleIconFile": "AppIcon",
                "CFBundlePackageType": "$(PRODUCT_BUNDLE_PACKAGE_TYPE)",
                "CFBundleShortVersionString": "$(MARKETING_VERSION)",
                "CFBundleVersion": "$(CURRENT_PROJECT_VERSION)",
                "LSMinimumSystemVersion": "$(MACOSX_DEPLOYMENT_TARGET)",
                "LSApplicationCategoryType": "public.app-category.entertainment",
                "NSPrincipalClass": "NSApplication",
                // 표준 암호화 외의 암호화를 쓰지 않는다(App Store 수출 규정 질문 생략).
                "ITSAppUsesNonExemptEncryption": false,
                // 메뉴바 에이전트 — Dock 아이콘·앱 메뉴 없이 메뉴바 아이콘으로만 산다.
                "LSUIElement": true,
                "NSHumanReadableCopyright": "© 2026 제옹(euijjang97)",
            ]),
            buildableFolders: [
                "NotchButler/Sources",
                "NotchButler/Resources",
            ],
            entitlements: "NotchButler.entitlements",
            settings: targetSigningSettings
        ),
        .target(
            name: "NotchButlerTests",
            destinations: .macOS,
            product: .unitTests,
            bundleId: "com.app.notchbutler.tests",
            deploymentTargets: .macOS("14.0"),
            infoPlist: .default,
            buildableFolders: [
                "NotchButler/Tests",
            ],
            dependencies: [.target(name: "NotchButler")],
            settings: targetSigningSettings
        ),
    ],
    schemes: [
        .scheme(
            name: "NotchButler",
            buildAction: .buildAction(targets: ["NotchButler"]),
            testAction: .targets(["NotchButlerTests"]),
            // Xcode 에서 실행할 때만 로컬 StoreKit 설정으로 집사 패스를 시험한다.
            runAction: .runAction(
                executable: "NotchButler",
                options: .options(storeKitConfigurationPath: "NotchButler.storekit")
            ),
            archiveAction: .archiveAction(configuration: .release)
        ),
    ],
    // buildableFolders 밖이라 앱 번들에 들어가지 않는다.
    additionalFiles: ["NotchButler.storekit"]
)
