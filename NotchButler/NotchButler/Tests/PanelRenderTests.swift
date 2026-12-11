//
//  PanelRenderTests.swift
//  NotchButlerTests
//
//  Created by 제옹(euijjang97) on 12/11/26.
//

import SwiftUI
import Testing
@testable import NotchButler

/// 화면 기록 권한 없이 패널을 PNG 로 뽑는다(잘림 확인·스크린샷용). `make render-panel` 로만 돈다.
@MainActor
@Suite("패널 렌더 — PANEL_RENDER_DIR 이 있을 때만")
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
                let model = ButlerModel(defaults: defaults, store: Store(hasPass: true))
                let name = "\(language)-\(character.rawValue)-\(color.id)"
                try render(model, to: directory.appending(path: "\(name).png"))
            }
        }
        // 잠김 상태와 "잠긴 칸 미리보기 + 결제 줄" 상태
        defaults.removePersistentDomain(forName: suite)
        let store = Store(displayPrice: language == "ko" ? "₩5,500" : "US$3.99")
        let locked = ButlerModel(defaults: defaults, store: store)
        try render(locked, to: directory.appending(path: "\(language)-locked.png"))
        locked.select(.rabbit)
        try render(locked, to: directory.appending(path: "\(language)-locked-character.png"))
        locked.preview(ReactionStyle.hang)
        try render(locked, to: directory.appending(path: "\(language)-locked-reaction.png"))
        let unloaded = ButlerModel(defaults: defaults, store: Store())
        unloaded.select(.fox)
        try render(unloaded, to: directory.appending(path: "\(language)-locked-noprice.png"))
        let paused = ButlerModel(defaults: defaults, store: Store(hasPass: true))
        paused.togglePause()
        try render(paused, to: directory.appending(path: "\(language)-paused.png"))
    }

    private func render(_ model: ButlerModel, to url: URL) throws {
        let actions = PanelActions(
            peekSoon: {}, previewReaction: { _ in }, togglePause: {}, selectCharacter: { _ in },
            toggleLoginItem: { false }, restorePurchases: {}, showAbout: {}, quit: {}
        )
        let view = ButlerPanelView(model: model, actions: actions)
            .background(Color(nsColor: .windowBackgroundColor))
        // `ImageRenderer` 는 Canvas 를 칸 밖까지 그려 실제와 달라서, 화면에 붙이지 않은 창에서 그린다.
        let host = NSHostingView(rootView: view)
        host.appearance = NSAppearance(named: .aqua)
        host.frame = CGRect(origin: .zero, size: host.fittingSize)
        let window = NSWindow(
            contentRect: host.frame, styleMask: .borderless, backing: .buffered, defer: false
        )
        window.contentView = host
        host.layoutSubtreeIfNeeded()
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
    }
}
