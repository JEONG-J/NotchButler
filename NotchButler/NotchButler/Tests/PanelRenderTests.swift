//
//  PanelRenderTests.swift
//  NotchButlerTests
//
//  Created by 제옹(euijjang97) on 12/11/26.
//

import ServiceManagement
import SwiftUI
import Testing
@testable import NotchButler

/// 화면 기록 권한 없이 패널을 PNG 로 뽑는다(잘림 확인·스크린샷용). `make render-panel` 로만 돈다.
@MainActor
@Suite("패널 — 렌더는 PANEL_RENDER_DIR 이 있을 때만")
struct PanelRenderTests {

    @Test(
        "캐릭터·털색·숨김 상태의 패널을 PNG 로 저장한다",
        .enabled(if: ProcessInfo.processInfo.environment["PANEL_RENDER_DIR"] != nil)
    )
    func renderPanels() throws {
        let directory = URL(filePath: try #require(
            ProcessInfo.processInfo.environment["PANEL_RENDER_DIR"]
        ))
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        let language = Bundle.main.preferredLocalizations.first ?? "ko"
        let suite = "com.app.notchbutler.tests.render"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }

        let styles = ReactionStyle.allCases
        for (index, character) in ButlerCharacter.allCases.enumerated() {
            for color in character.art.colors {
                defaults.set(character.rawValue, forKey: "character")
                defaults.set(color.id, forKey: ButlerModel.colorKey(for: character))
                defaults.set(styles[index % styles.count].rawValue,
                             forKey: ButlerModel.reactionStyleKey)
                let model = ButlerModel(
                    defaults: defaults, store: Store(ownedProductIDs: [Store.passProductID])
                )
                let name = "\(language)-\(character.rawValue)-\(color.id)"
                try render(model, to: directory.appending(path: "\(name).png"))
            }
        }
        // 직접 배포판은 두 줄 안에 모두 보이고, 두 탭 모두 결제·후원 안내가 없어야 한다.
        defaults.removePersistentDomain(forName: suite)
        let direct = ButlerModel(defaults: defaults, store: Store(distribution: .direct))
        direct.select(.fox)
        direct.select(ButlerCharacter.fox.art.colors[1])
        direct.preview(.hang)
        for dark in [false, true] {
            let suffix = dark ? "-dark" : ""
            let login = LoginItemState(status: dark ? .requiresApproval : .notRegistered)
            let characters = try render(
                direct, dark: dark, loginItem: login,
                to: directory.appending(path: "\(language)-direct-characters\(suffix).png")
            )
            let reactions = try render(
                direct, tab: .reactions, dark: dark, loginItem: login,
                to: directory.appending(path: "\(language)-direct-reactions\(suffix).png")
            )
            #expect(characters == reactions)
        }
        // 잠김 상태와 "잠긴 칸 미리보기 + 결제 줄" 상태
        let prices = Self.samplePrices(language: language)
        func snapshot(
            _ name: String, owned: Set<String> = [], prices: [String: String],
            showsTips: Bool = false, tab: PanelTab = .characters,
            dark: Bool = false,
            loginItem: LoginItemState = LoginItemState(status: .notRegistered),
            setUp: (ButlerModel) -> Void = { _ in }
        ) throws {
            defaults.removePersistentDomain(forName: suite)
            let store = Store(ownedProductIDs: owned, prices: prices)
            let model = ButlerModel(defaults: defaults, store: store)
            setUp(model)
            try render(model, showsTips: showsTips, tab: tab, dark: dark, loginItem: loginItem,
                       to: directory.appending(path: "\(language)-\(name).png"))
        }
        try snapshot("locked", prices: prices)
        try snapshot("locked-character", prices: prices) { $0.select(.rabbit) }
        for dark in [false, true] {
            let name = dark ? "preview-color-dark" : "preview-color"
            try snapshot(name, prices: prices, dark: dark) {
                $0.select(.rabbit)
                $0.select(ButlerCharacter.rabbit.art.colors[1])
            }
        }
        try snapshot("preview-character-reactions", prices: prices, tab: .reactions) {
            $0.select(.rabbit)
        }
        try snapshot("login-approval", prices: prices,
                     loginItem: LoginItemState(status: .requiresApproval))
        try snapshot("login-failed", prices: prices, dark: true,
                     loginItem: LoginItemState(status: .enabled, requestedEnabled: false))
        try snapshot("approval-adoption", prices: prices, showsTips: true) {
            $0.select(.hamster)
            $0.store.awaitApproval(for: Store.productID(for: .hamster))
        }
        try snapshot("approval-tip", prices: prices, showsTips: true, dark: true) {
            $0.store.awaitApproval(for: Store.Tip.churubox.productID)
        }
        try snapshot("approval-pass", prices: prices, tab: .reactions, dark: true) {
            $0.preview(.wave)
            $0.store.awaitApproval(for: Store.passProductID)
        }
        try snapshot("adoption-price-only", prices: prices.filter {
            $0.key != Store.passProductID
        }) { $0.select(.rabbit) }
        try snapshot("tips-partial", prices: prices.filter {
            $0.key != Store.Tip.churu.productID
        }, showsTips: true, dark: true)
        // 이름이 가장 긴 낱개 버튼
        try snapshot("locked-character-longest", prices: prices) { $0.select(.hamster) }
        try snapshot(
            "long-prices", prices: prices.mapValues { _ in "IDR 1.234.567,89" },
            showsTips: true, dark: true
        ) {
            $0.select(.hamster)
            $0.store.awaitApproval(for: Store.passProductID)
        }
        try snapshot("locked-reaction", prices: prices) { $0.preview(.hang) }
        try snapshot("locked-noprice", prices: [:]) { $0.select(.fox) }
        // 낱개 상품만 아직 없는 경우
        try snapshot("locked-passprice-only",
                     prices: prices.filter { $0.key == Store.passProductID }) { $0.select(.fox) }
        try snapshot("adopted-one", owned: [Store.productID(for: .rabbit)], prices: prices) {
            $0.select(.rabbit)
        }
        try snapshot("tips", prices: prices, showsTips: true)
        try snapshot("tips-pass", owned: [Store.passProductID], prices: prices, showsTips: true)
        try snapshot("tips-noprice", prices: [:], showsTips: true)
        // 패널이 가장 높아지는 상태: 잠긴 캐릭터 + 후원 펼침 + 감사 문구(맨 아래 줄)
        try snapshot("tallest", prices: prices, showsTips: true) {
            $0.select(.hamster)
            $0.store.receiveTip(productID: Store.Tip.churu.productID, revocationDate: nil)
        }
        try snapshot("thanked", prices: prices) {
            $0.store.receiveTip(productID: Store.Tip.churu.productID, revocationDate: nil)
        }
        try snapshot("paused", owned: [Store.passProductID], prices: prices) { $0.togglePause() }
        defaults.removePersistentDomain(forName: suite)
        try snapshot("reactions", prices: prices, tab: .reactions)
        try snapshot("reactions-pass", owned: [Store.passProductID], prices: prices,
                     tab: .reactions)
        try snapshot("reactions-locked", prices: prices, tab: .reactions) { $0.preview(.hang) }
        try snapshot("selected-last-dark", owned: [Store.passProductID], prices: prices,
                     dark: true) { $0.select(.dragon) }
        try snapshot("selected-last", owned: [Store.passProductID], prices: prices) {
            $0.select(.dragon)
        }
        defaults.removePersistentDomain(forName: suite)
        try snapshot("tallest-reactions", prices: prices, showsTips: true, tab: .reactions) {
            $0.select(.hamster)
            $0.store.receiveTip(productID: Store.Tip.churu.productID, revocationDate: nil)
        }
    }

    static func samplePrices(language: String) -> [String: String] {
        let isKorean = language == "ko"
        var prices = [
            Store.passProductID: isKorean ? "₩5,500" : "$3.99",
            Store.Tip.churu.productID: isKorean ? "₩1,500" : "$0.99",
            Store.Tip.churubox.productID: isKorean ? "₩7,700" : "$4.99",
        ]
        for character in ButlerCharacter.allCases where !character.isFree {
            prices[Store.productID(for: character)] = isKorean ? "₩1,500" : "$0.99"
        }
        return prices
    }

    @discardableResult
    private func render(
        _ model: ButlerModel, showsTips: Bool = false, tab: PanelTab = .characters,
        dark: Bool = false, loginItem: LoginItemState = LoginItemState(status: .notRegistered),
        to url: URL
    ) throws -> CGSize {
        let view = ButlerPanelView(
            model: model, actions: .render, loginItem: loginItem,
            showsTips: showsTips, tab: tab, showsStillPreview: true
        )
            .background(Color(nsColor: .windowBackgroundColor))
        // `ImageRenderer` 는 Canvas 를 칸 밖까지 그려 실제와 달라서, 화면에 붙이지 않은 창에서 그린다.
        let host = NSHostingView(rootView: view)
        host.appearance = NSAppearance(named: dark ? .darkAqua : .aqua)
        host.frame = CGRect(origin: .zero, size: host.fittingSize)
        let window = NSWindow(
            contentRect: host.frame, styleMask: .borderless, backing: .buffered, defer: false
        )
        window.contentView = host
        host.layoutSubtreeIfNeeded()
        // 스크롤 위치와 끝 표시가 반영된 뒤 캡처한다.
        RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.1))
        host.layoutSubtreeIfNeeded()
        // 작은 노트북 화면에서도 팝오버가 다 보이는 높이
        #expect(host.bounds.height <= 800, "\(url.lastPathComponent)")
        // Retina 가 아닌 화면에서도 2배 PNG 가 나오게 비트맵 크기를 직접 정한다.
        let bitmap = try #require(NSBitmapImageRep(
            bitmapDataPlanes: nil,
            pixelsWide: Int(host.bounds.width) * 2, pixelsHigh: Int(host.bounds.height) * 2,
            bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
            colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0
        ))
        bitmap.size = host.bounds.size
        host.cacheDisplay(in: host.bounds, to: bitmap)
        let data = try #require(bitmap.representation(using: .png, properties: [:]))
        try data.write(to: url)
        return host.bounds.size
    }
}

extension PanelActions {
    @MainActor static let render = PanelActions(
        peekSoon: {}, previewReaction: { _ in }, togglePause: {}, selectCharacter: { _ in },
        toggleLoginItem: { LoginItemState(status: .notRegistered) }, openLoginItems: {},
        restorePurchases: {}, showAbout: {}, quit: {}
    )
}
