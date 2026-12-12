//
//  AppStoreRenderTests.swift
//  NotchButlerTests
//
//  Created by 제옹(euijjang97) on 12/11/26.
//

import ImageIO
import ServiceManagement
import SwiftUI
import Testing
import UniformTypeIdentifiers
@testable import NotchButler

/// App Store 스크린샷·홍보 이미지를 실제 앱 뷰(`ButlerScene`·`ButlerPanelView`)로 그려
/// 알파 없는 PNG 로 저장한다. 화면 기록 권한이 필요 없다. `make render-appstore` 로만 돈다.
@MainActor
@Suite("App Store 이미지 렌더 — APPSTORE_RENDER_DIR 이 있을 때만")
struct AppStoreRenderTests {

    // MARK: - Property

    /// 스크린샷 1440×900pt 를 2배로 그려 2880×1800 픽셀을 만든다.
    private static let screen = CGSize(width: 1440, height: 900)
    /// 헤더 3840×1646, 검색 결과 1920×1280 픽셀(2배)
    private static let header = CGSize(width: 1920, height: 823)
    private static let search = CGSize(width: 960, height: 640)

    // MARK: - Function

    @Test(
        "스크린샷 5장과 헤더·검색 결과 이미지를 PNG 로 저장한다",
        .enabled(if: ProcessInfo.processInfo.environment["APPSTORE_RENDER_DIR"] != nil)
    )
    func renderAppStoreImages() throws {
        let root = URL(filePath: try #require(
            ProcessInfo.processInfo.environment["APPSTORE_RENDER_DIR"]
        ))
        let language = Bundle.main.preferredLocalizations.first ?? "ko"
        let copy = MarketingCopy(language: language)
        let shots = root.appending(path: "screenshots/\(language)")
        let promo = root.appending(path: "promo/\(language)")
        for directory in [shots, promo] {
            try FileManager.default.createDirectory(
                at: directory, withIntermediateDirectories: true
            )
        }

        try save(PeekShot(copy: copy), size: Self.screen, to: shots.appending(path: "01-peek.png"))
        try save(MomentsShot(copy: copy), size: Self.screen,
                 to: shots.appending(path: "02-moments.png"))
        try save(ReactionsShot(copy: copy), size: Self.screen,
                 to: shots.appending(path: "03-reactions.png"))
        try save(CharactersShot(copy: copy), size: Self.screen,
                 to: shots.appending(path: "04-characters.png"))
        let panel = try panelImage()
        try save(PanelShot(copy: copy, panel: panel), size: Self.screen,
                 to: shots.appending(path: "05-panel.png"))

        if language == "en" {
            let prices = PanelRenderTests.samplePrices(language: language)
            let review = root.appending(path: "iap-review")
            try FileManager.default.createDirectory(at: review, withIntermediateDirectories: true)
            for character in ButlerCharacter.allCases where !character.isFree {
                let panel = try panelImage(prices: prices, adopting: character)
                // 토끼 입양과 집사 패스는 기존 심사 이미지 한 장을 함께 쓴다.
                let file = character == .rabbit
                    ? root.appending(path: "iap-review-screenshot.png")
                    : review.appending(path: "\(character.rawValue).png")
                try save(Color.white.overlay { Image(nsImage: panel) },
                         size: Self.screen, to: file)
            }
            let tips = try panelImage(prices: prices, showsTips: true)
            try save(Color.white.overlay { Image(nsImage: tips) }, size: Self.screen,
                     to: root.appending(path: "iap-review-screenshot-tips.png"))
        }

        // 안전 영역은 Apple 규격(픽셀)을 2배 그리기에 맞춰 pt 로 반으로 줄인 값이다.
        let headerPromo = PromoView(
            copy: copy,
            safeArea: CGRect(x: 548.5, y: 246.5, width: 823, height: 330.5),
            notch: CGSize(width: 320, height: 288),
            pixel: 12,
            titleSize: 76,
            subtitleSize: 36
        )
        try save(headerPromo, size: Self.header, to: promo.appending(path: "header.png"))
        // 검색 결과 안전 영역: 3840×2560 기준 2168×1030(x836, y765)을 1920×1280 으로 줄인 뒤 다시 반
        let searchPromo = PromoView(
            copy: copy,
            safeArea: CGRect(x: 209, y: 191.25, width: 542, height: 257.5),
            notch: CGSize(width: 200, height: 210),
            pixel: 8,
            titleSize: 46,
            subtitleSize: 23
        )
        try save(searchPromo, size: Self.search, to: promo.appending(path: "search.png"))
    }

    /// 소개 화면은 1.4배, 심사 화면은 1배로 실제 메뉴바 패널을 놓는다.
    private func panelImage(
        prices: [String: String]? = nil, adopting character: ButlerCharacter? = nil,
        showsTips: Bool = false
    ) throws -> NSImage {
        let suite = "com.app.notchbutler.tests.appstore"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        defaults.set(ButlerCharacter.cat.rawValue, forKey: "character")
        let store = prices.map { Store(prices: $0) }
            ?? Store(ownedProductIDs: [Store.passProductID])
        defaults.set(ReactionStyle.wave.rawValue, forKey: ButlerModel.reactionStyleKey)
        let model = ButlerModel(defaults: defaults, store: store)
        if let character {
            model.select(character)
            #expect(model.lockedPreview == .character(character))
            #expect(store.displayPrice(for: Store.productID(for: character)) != nil)
        }
        let view = ButlerPanelView(
            model: model, actions: .render, loginItem: LoginItemState(status: .notRegistered),
            showsTips: showsTips, showsStillPreview: true
        )
        .background(Color(nsColor: .windowBackgroundColor))
        let scale = prices == nil ? PanelShot.scale : 1
        let image = try bitmap(view, size: nil, scale: scale * 2)
        return NSImage(cgImage: image, size: NSSize(
            width: CGFloat(image.width) / 2, height: CGFloat(image.height) / 2
        ))
    }

    /// 화면에 붙이지 않은 창에서 그린 뒤 알파 없는 sRGB PNG 로 쓴다.
    private func save(_ view: some View, size: CGSize, to url: URL) throws {
        let image = try bitmap(view.frame(width: size.width, height: size.height),
                               size: size, scale: 2)
        let sRGB = try #require(CGColorSpace(name: CGColorSpace.sRGB))
        let context = try #require(CGContext(
            data: nil, width: image.width, height: image.height, bitsPerComponent: 8,
            bytesPerRow: 0, space: sRGB,
            bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue
        ))
        context.setFillColor(.white)
        context.fill(CGRect(x: 0, y: 0, width: image.width, height: image.height))
        context.draw(image, in: CGRect(x: 0, y: 0, width: image.width, height: image.height))
        let opaque = try #require(context.makeImage())
        let destination = try #require(CGImageDestinationCreateWithURL(
            url as CFURL, UTType.png.identifier as CFString, 1, nil
        ))
        CGImageDestinationAddImage(destination, opaque, nil)
        #expect(CGImageDestinationFinalize(destination))
    }

    /// `ImageRenderer` 는 Canvas 를 칸 밖까지 그려 실제와 달라서 `NSHostingView` 로 그린다.
    /// `size` 가 없으면 뷰가 원하는 크기로 그린다.
    private func bitmap(_ view: some View, size: CGSize?, scale: CGFloat) throws -> CGImage {
        let host = NSHostingView(rootView: view)
        host.appearance = NSAppearance(named: .aqua)
        host.frame = CGRect(origin: .zero, size: size ?? host.fittingSize)
        let window = NSWindow(
            contentRect: host.frame, styleMask: .borderless, backing: .buffered, defer: false
        )
        window.contentView = host
        host.layoutSubtreeIfNeeded()
        if size == nil {
            RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.1))
            host.layoutSubtreeIfNeeded()
        }
        let bitmap = try #require(NSBitmapImageRep(
            bitmapDataPlanes: nil,
            pixelsWide: Int((host.bounds.width * scale).rounded()),
            pixelsHigh: Int((host.bounds.height * scale).rounded()),
            bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
            colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0
        ))
        bitmap.size = host.bounds.size
        host.cacheDisplay(in: host.bounds, to: bitmap)
        return try #require(bitmap.cgImage)
    }
}

// MARK: - Copy

/// 이미지에 넣는 홍보 문구. 앱 문자열 카탈로그에 섞지 않으려고 여기 둔다.
/// 줄바꿈은 어색한 한 글자 줄이 생기지 않도록 직접 정한다.
private struct MarketingCopy {
    let peekTitle: String
    let peekSubtitle: String
    let momentsTitle: String
    let moments: [String]
    let reactionsTitle: String
    let reactionsSubtitle: String
    let charactersTitle: String
    let charactersSubtitle: String
    let panelTitle: String
    let panelSubtitle: String
    let appName: String
    let tagline: String

    init(language: String) {
        if language == "ko" {
            peekTitle = "알림이 오면\n노치 아래로 쏙!"
            peekSubtitle = "알림 배너가 뜰 때마다 집사가 고개를 내밀어 알려 줘요"
            momentsTitle = "노치 옆에 사는 작은 집사"
            moments = ["평소엔 노치 옆에\n얌전히 앉아 있어요", "클릭하면\n하트를 띄워요",
                       "3분 동안 쉬면\n꾸벅꾸벅 졸아요"]
            reactionsTitle = "알림 반응 5가지"
            reactionsSubtitle = "고개 내밀기와 편지 배달은 무료예요. 나머지 3가지는 집사 패스로 열어요"
            charactersTitle = "캐릭터 18종, 털색도 골라요"
            charactersSubtitle = "고양이는 무료예요. 다른 집사는 한 마리씩 입양하거나 집사 패스로 모두 데려올 수 있어요"
            panelTitle = "메뉴바에서\n간단하게 설정"
            panelSubtitle = "캐릭터·털색·알림 반응과\n자동 실행을 한곳에서 골라요\n\n집사 패스를 적용한 화면이에요"
            appName = "노치 집사"
            tagline = "노치에 사는\n작은 픽셀 집사"
        } else {
            peekTitle = "A notification?\nPeek-a-boo!"
            peekSubtitle = "Your butler pops out under the notch whenever a banner appears"
            momentsTitle = "A tiny butler living by your notch"
            moments = ["Sits quietly\nbeside the notch", "Click it for\na little heart",
                       "Dozes off after\n3 idle minutes"]
            reactionsTitle = "Five ways to react"
            reactionsSubtitle = "Peek Out and Mail Delivery are free. "
                + "Butler Pass unlocks the other three."
            charactersTitle = "18 characters, 2–3 colors each"
            charactersSubtitle = "The cat is free. Adopt others individually "
                + "or get them all with Butler Pass."
            panelTitle = "Set it up from\nthe menu bar"
            panelSubtitle = "Character, color, reaction\nand launch at login in one place"
                + "\n\nShown with Butler Pass"
            appName = "Notch Butler"
            tagline = "A tiny pixel butler\nliving in your notch"
        }
    }
}

// MARK: - Shared Pieces

fileprivate enum Constants {
    static let ink = Color(hex: 0x1E2748)
    static let softInk = Color(hex: 0x4A5578)
    /// 패널 미리보기 무대와 같은 라이트 그라데이션
    static let backdrop = LinearGradient(
        colors: [Color(hex: 0xBFD9FF), Color(hex: 0xF6D6E8)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    /// 패널 미리보기 무대의 메뉴바 띠와 같은 반투명 흰색
    static let menuBar = Color.white.opacity(0.45)
    static let cardFill = Color.white.opacity(0.4)
}

private extension Font {
    static func rounded(_ size: CGFloat, _ weight: Font.Weight) -> Font {
        .system(size: size, weight: weight, design: .rounded)
    }
}

/// 장면의 한 순간. 실제 상태 머신에 이벤트를 넣고 그 뒤 경과 시간의 프레임을 그린다.
private enum Moment {
    case idle
    case peek(ReactionStyle, at: TimeInterval)
    case poke(at: TimeInterval)
    case sleep(at: TimeInterval)
}

/// 검은 노치와 그 둘레의 실제 노치 화면(`ButlerScene`) 한 프레임.
/// 뷰 크기는 `NotchLayout.panelFrame`, 노치는 `notchInPanel` 자리다.
private struct NotchStage: View {

    // MARK: - Property

    let layout: NotchLayout
    let character: ButlerCharacter
    var colorIndex = 0
    let moment: Moment

    // MARK: - Body

    var body: some View {
        Canvas { context, size in
            let notch = layout.notchInPanel
            let radius = layout.pixel * 3
            context.fill(
                Path(roundedRect: notch, cornerRadius: radius, style: .continuous),
                with: .color(.black)
            )
            context.fill(
                Path(CGRect(x: notch.minX, y: 0, width: notch.width, height: radius)),
                with: .color(.black)
            )
            let (scene, now) = makeScene()
            scene.draw(in: &context, size: size, now: now)
        }
        .frame(width: layout.panelFrame.width, height: layout.panelFrame.height)
    }

    // MARK: - Function

    static func layout(notch: CGSize, pixel: CGFloat) -> NotchLayout {
        NotchLayout(
            notchRect: CGRect(origin: .zero, size: notch), isFakeNotch: false, pixel: pixel
        )
    }

    private func makeScene() -> (ButlerScene, Date) {
        let start = Date(timeIntervalSinceReferenceDate: 0)
        var machine = ButlerStateMachine(now: start)
        var style = ReactionStyle.peek
        var elapsed: TimeInterval = 0
        switch moment {
        case .idle:
            break
        case .peek(let reaction, let time):
            machine.handle(.previewed, at: start)
            (style, elapsed) = (reaction, time)
        case .poke(let time):
            machine.handle(.clicked, at: start)
            elapsed = time
        case .sleep(let time):
            machine.handle(.tick(idleSeconds: ButlerStateMachine.sleepDelay), at: start)
            elapsed = time
        }
        let colors = character.art.colors
        let scene = ButlerScene(
            machine: machine,
            isPaused: false,
            isBlinking: false,
            tailFrame: 0,
            art: character.art,
            furColor: colors[colorIndex % colors.count],
            reactionStyle: style,
            reduceMotion: false,
            layout: layout
        )
        return (scene, start.addingTimeInterval(elapsed))
    }
}

/// 화면 위쪽(메뉴바 띠 + 노치)을 확대해 보여 주는 카드. 노치 왼쪽 변을 `notchX` 에 둔다.
private struct StageCard: View {

    let size: CGSize
    let layout: NotchLayout
    let notchX: CGFloat
    let character: ButlerCharacter
    var colorIndex = 0
    let moment: Moment

    var body: some View {
        ZStack(alignment: .topLeading) {
            Constants.cardFill
            Constants.menuBar.frame(height: layout.notchRect.height)
            NotchStage(layout: layout, character: character,
                       colorIndex: colorIndex, moment: moment)
                .offset(x: notchX - layout.notchInPanel.minX)
        }
        .frame(width: size.width, height: size.height, alignment: .topLeading)
        .clipShape(.rect(cornerRadius: 28, style: .continuous))
    }
}

private struct Headline: View {

    let title: String
    let subtitle: String
    var titleSize: CGFloat = 60
    var subtitleSize: CGFloat = 26
    var alignment = HorizontalAlignment.center

    var body: some View {
        VStack(alignment: alignment, spacing: titleSize * 0.3) {
            Text(verbatim: title)
                .font(.rounded(titleSize, .heavy))
                .foregroundStyle(Constants.ink)
                .lineSpacing(titleSize * 0.05)
            Text(verbatim: subtitle)
                .font(.rounded(subtitleSize, .semibold))
                .foregroundStyle(Constants.softInk)
                .lineSpacing(subtitleSize * 0.2)
        }
        .multilineTextAlignment(alignment == .center ? .center : .leading)
        .fixedSize()
    }
}

// MARK: - Screenshots

/// 01 — 노치 아래로 고개를 내밀어 놀란 순간(확대)
private struct PeekShot: View {

    let copy: MarketingCopy
    private let layout = NotchStage.layout(notch: CGSize(width: 720, height: 208), pixel: 16)

    var body: some View {
        ZStack(alignment: .top) {
            Constants.backdrop
            Constants.menuBar.frame(height: layout.notchRect.height)
            NotchStage(layout: layout, character: .cat, moment: .peek(.peek, at: 1.1))
            Headline(title: copy.peekTitle, subtitle: copy.peekSubtitle,
                     titleSize: 84, subtitleSize: 30)
                .padding(.top, 500)
        }
    }
}

/// 02 — 평소·클릭·졸기
private struct MomentsShot: View {

    let copy: MarketingCopy
    private let layout = NotchStage.layout(notch: CGSize(width: 300, height: 176), pixel: 11)
    private let card = CGSize(width: 400, height: 300)

    var body: some View {
        ZStack {
            Constants.backdrop
            VStack(spacing: 56) {
                Text(verbatim: copy.momentsTitle)
                    .font(.rounded(60, .heavy))
                    .foregroundStyle(Constants.ink)
                    .fixedSize()
                HStack(alignment: .top, spacing: 36) {
                    column(.idle, label: copy.moments[0], character: .cat)
                    column(.poke(at: 1.0), label: copy.moments[1], character: .shiba)
                    column(.sleep(at: 1.0), label: copy.moments[2], character: .panda)
                }
            }
        }
    }

    private func column(_ moment: Moment, label: String, character: ButlerCharacter) -> some View {
        VStack(spacing: 26) {
            StageCard(size: card, layout: layout, notchX: 300, character: character,
                      moment: moment)
            Text(verbatim: label)
                .font(.rounded(30, .bold))
                .foregroundStyle(Constants.ink)
                .multilineTextAlignment(.center)
                .lineSpacing(4)
                .fixedSize()
        }
    }
}

/// 03 — 알림 반응 5종(패널 반응 칸과 같은 대표 순간)
private struct ReactionsShot: View {

    let copy: MarketingCopy
    private let layout = NotchStage.layout(notch: CGSize(width: 200, height: 128), pixel: 8)
    private let card = CGSize(width: 250, height: 290)

    var body: some View {
        ZStack {
            Constants.backdrop
            VStack(spacing: 60) {
                Headline(title: copy.reactionsTitle, subtitle: copy.reactionsSubtitle)
                HStack(alignment: .top, spacing: 18) {
                    ForEach(ReactionStyle.allCases) { style in
                        VStack(spacing: 22) {
                            StageCard(
                                size: card, layout: layout,
                                notchX: (card.width - layout.notchRect.width) / 2,
                                character: .cat, moment: .peek(style, at: style.previewMoment)
                            )
                            Text(verbatim: style.title)
                                .font(.rounded(30, .bold))
                                .foregroundStyle(Constants.ink)
                                .fixedSize()
                        }
                    }
                }
            }
        }
    }
}

/// 04 — 캐릭터 18종(털색을 섞어서)
private struct CharactersShot: View {

    let copy: MarketingCopy
    private let layout = NotchStage.layout(notch: CGSize(width: 140, height: 80), pixel: 5)
    private let card = CGSize(width: 200, height: 150)
    private let columns = 6
    /// 털색을 고를 수 있다는 걸 보이려고 캐릭터마다 다른 색 번호를 쓴다.
    private let colorIndexes: [ButlerCharacter: Int] = [
        .cat: 1, .rabbit: 2, .hamster: 1, .tiger: 1, .koala: 1, .chick: 1, .sheep: 1,
        .dragon: 1
    ]

    var body: some View {
        ZStack {
            Constants.backdrop
            VStack(spacing: 40) {
                Headline(title: copy.charactersTitle, subtitle: copy.charactersSubtitle)
                Grid(horizontalSpacing: 20, verticalSpacing: 18) {
                    let all = ButlerCharacter.allCases
                    ForEach(Array(stride(from: 0, to: all.count, by: columns)), id: \.self) {
                        start in
                        GridRow {
                            ForEach(all[start..<min(start + columns, all.count)], content: cell)
                        }
                    }
                }
            }
        }
    }

    private func cell(_ character: ButlerCharacter) -> some View {
        VStack(spacing: 8) {
            StageCard(size: card, layout: layout, notchX: 135, character: character,
                      colorIndex: colorIndexes[character] ?? 0, moment: .idle)
            Text(verbatim: character.name)
                .font(.rounded(24, .bold))
                .foregroundStyle(Constants.ink)
                .fixedSize()
        }
    }
}

/// 05 — 실제 메뉴바 패널(1.4배). 패널 위쪽 미리보기 무대에서 집사가 노치 옆에 앉아 있다.
private struct PanelShot: View {

    static let scale: CGFloat = 1.4

    let copy: MarketingCopy
    let panel: NSImage

    var body: some View {
        HStack(spacing: 110) {
            Headline(title: copy.panelTitle, subtitle: copy.panelSubtitle,
                     titleSize: 64, subtitleSize: 28, alignment: .leading)
            Image(nsImage: panel)
                .resizable()
                .interpolation(.high)
                // 이미지 크기가 이미 1.4배(pt)라 2배 출력에서 픽셀이 1:1 로 맞는다.
                .frame(width: panel.size.width, height: panel.size.height)
                .clipShape(.rect(cornerRadius: 16, style: .continuous))
                .shadow(color: .black.opacity(0.18), radius: 24, y: 10)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Constants.backdrop)
    }
}

// MARK: - Promo

/// 헤더·검색 결과 홍보 이미지. 노치는 위 끝에서 내려오고, 머리와 문구는 안전 영역 안에 둔다.
private struct PromoView: View {

    let copy: MarketingCopy
    let safeArea: CGRect
    let notch: CGSize
    let pixel: CGFloat
    let titleSize: CGFloat
    let subtitleSize: CGFloat

    var body: some View {
        let layout = NotchStage.layout(notch: notch, pixel: pixel)
        // 노치는 안전 영역 왼쪽에, 문구는 노치 오른쪽부터 안전 영역 오른쪽 끝까지 둔다.
        let notchCenter = safeArea.minX + notch.width / 2 + 20
        let textX = notchCenter + notch.width / 2 + 50
        ZStack(alignment: .topLeading) {
            Constants.backdrop
            NotchStage(layout: layout, character: .cat, moment: .peek(.peek, at: 1.1))
                .offset(x: notchCenter - layout.notchInPanel.midX)
            VStack(alignment: .leading, spacing: titleSize * 0.25) {
                // 앱 이름은 한 줄이어야 해서 좁으면 글자를 줄인다(잘리지 않는다).
                Text(verbatim: copy.appName)
                    .font(.rounded(titleSize, .heavy))
                    .foregroundStyle(Constants.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                Text(verbatim: copy.tagline)
                    .font(.rounded(subtitleSize, .semibold))
                    .foregroundStyle(Constants.softInk)
                    .lineSpacing(subtitleSize * 0.2)
                    .fixedSize()
            }
            .frame(width: safeArea.maxX - textX, height: safeArea.height, alignment: .leading)
            .offset(x: textX, y: safeArea.minY)
        }
    }
}
