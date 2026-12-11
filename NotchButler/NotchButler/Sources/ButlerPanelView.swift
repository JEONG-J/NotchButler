//
//  ButlerPanelView.swift
//  NotchButler
//
//  Created by 제옹(euijjang97) on 12/10/26.
//

import ServiceManagement
import SwiftUI

/// 패널 버튼이 AppKit 쪽(팝오버 닫기·메뉴바 아이콘·로그인 항목)에 넘기는 동작
struct PanelActions {
    let peekSoon: () -> Void
    /// 알림 반응을 고르고 패널을 연 채 바로 예시를 보여 준다.
    let previewReaction: (ReactionStyle) -> Void
    let togglePause: () -> Void
    let selectCharacter: (ButlerCharacter) -> Void
    /// 로그인 항목을 켜거나 끄고 바뀐 상태(켜짐 `true`)를 돌려준다.
    let toggleLoginItem: () -> Bool
    let restorePurchases: () -> Void
    let showAbout: () -> Void
    let quit: () -> Void
}

/// 메뉴바 아이콘·캐릭터 우클릭으로 여는 카드형 패널.
/// 왼쪽 카드에 미리보기·캐릭터·털색을, 오른쪽 세로 줄에 자주 쓰는 동작 타일을 둔다.
struct ButlerPanelView: View {

    // MARK: - Property

    let model: ButlerModel
    let actions: PanelActions

    @State private var isLoginItemEnabled = SMAppService.mainApp.status == .enabled

    // MARK: - Body

    var body: some View {
        HStack(alignment: .top, spacing: Constants.spacing) {
            card
            tiles
        }
        .padding(Constants.spacing)
        .fixedSize()
    }

    private var card: some View {
        VStack(alignment: .leading, spacing: Constants.sectionSpacing) {
            StageView(
                character: stageCharacter,
                furColor: model.savedColor(for: stageCharacter),
                reaction: previewedReaction
            )
            // 미리보기가 바뀌면 반응을 처음부터 재생한다.
            .id(model.lockedPreview)
            if model.lockedPreview != nil {
                purchaseRow
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(stageCharacter.name)
                    .font(.title3.bold())
                Text(stageCharacter.introduction)
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            section("캐릭터") { characterGrid }
            section("털색 · \(model.furColor.title)") { colorChips }
            // 잠긴 반응은 노치가 아니라 위 무대에서만 재생된다.
            section(model.store.hasPass ? "알림 반응 · 눌러서 노치에서 보기" : "알림 반응 · 눌러서 미리보기") {
                reactionGrid
            }
            if !model.store.hasPass {
                restoreRow
            }
        }
        .padding(Constants.cardPadding)
        .frame(width: Constants.cardWidth)
        .background(.quaternary.opacity(0.6), in: .rect(cornerRadius: Constants.cardRadius))
    }

    private var stageCharacter: ButlerCharacter {
        if case .character(let character) = model.lockedPreview { character } else { model.character }
    }

    private var previewedReaction: ReactionStyle? {
        if case .reaction(let style) = model.lockedPreview { style } else { nil }
    }

    private var purchaseRow: some View {
        VStack(spacing: 6) {
            // 한 줄에 다 안 들어가면 세로로 쌓는다.
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 6) { purchaseButtons }
                VStack(spacing: 6) { purchaseButtons }
            }
            if model.store.displayPrice == nil {
                noticeText(
                    model.store.didFailLoadingProduct
                        ? "가격을 불러오지 못했어요. 패널을 다시 열면 다시 시도해요"
                        : "가격을 불러오는 중이에요"
                )
            }
            storeNotice
        }
        .frame(maxWidth: .infinity)
    }

    @ViewBuilder
    private var purchaseButtons: some View {
        Button {
            Task { await model.store.purchase() }
        } label: {
            Group {
                if let price = model.store.displayPrice {
                    Text("집사 패스로 모두 데려오기 · \(price)")
                } else {
                    Text("집사 패스로 모두 데려오기")
                }
            }
            .modifier(PurchaseLabel(fill: AnyShapeStyle(Color.accentColor), ink: .white))
        }
        .buttonStyle(.plain)
        .disabled(model.store.displayPrice == nil || model.store.isBusy)
        .opacity(model.store.displayPrice == nil || model.store.isBusy ? 0.5 : 1)
        Button {
            model.dismissPreview()
        } label: {
            Text("나중에")
                .modifier(PurchaseLabel(fill: AnyShapeStyle(.quaternary), ink: .primary))
        }
        .buttonStyle(.plain)
    }

    private var restoreRow: some View {
        VStack(spacing: 4) {
            if model.lockedPreview == nil {
                storeNotice
            }
            Button("구매 복원") {
                actions.restorePurchases()
            }
            .buttonStyle(.link)
            .font(.caption)
            .disabled(model.store.isBusy)
        }
        .frame(maxWidth: .infinity)
    }

    @ViewBuilder
    private var storeNotice: some View {
        switch model.store.notice {
        case .pending: noticeText("구매 승인을 기다리고 있어요. 승인되면 바로 데려올게요")
        case .purchaseFailed: noticeText("구매하지 못했어요. 다시 시도해 주세요")
        case .restoreFailed: noticeText("복원하지 못했어요. 다시 시도해 주세요")
        case .nothingToRestore: noticeText("복원할 구매 내역이 없어요")
        case nil: EmptyView()
        }
    }

    private func noticeText(_ text: LocalizedStringKey) -> some View {
        Text(text)
            .font(.caption)
            .foregroundStyle(.secondary)
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
    }

    private var characterGrid: some View {
        LazyVGrid(
            columns: Array(repeating: GridItem(.flexible(), spacing: 6), count: 4),
            spacing: 6
        ) {
            ForEach(ButlerCharacter.allCases) { character in
                CharacterCell(
                    character: character,
                    furColor: model.savedColor(for: character),
                    isSelected: character == model.character,
                    isLocked: model.isLocked(character)
                ) {
                    actions.selectCharacter(character)
                }
            }
        }
    }

    private var reactionGrid: some View {
        LazyVGrid(
            columns: Array(repeating: GridItem(.flexible(), spacing: 6), count: 3),
            spacing: 6
        ) {
            ForEach(ReactionStyle.allCases) { style in
                ReactionCell(
                    style: style,
                    character: model.character,
                    furColor: model.furColor,
                    isSelected: style == model.reactionStyle,
                    isLocked: model.isLocked(style)
                ) {
                    actions.previewReaction(style)
                }
            }
        }
    }

    private var colorChips: some View {
        HStack(spacing: 10) {
            ForEach(model.character.art.colors) { color in
                ColorChip(color: color, isSelected: color == model.furColor) {
                    model.select(color)
                }
            }
        }
    }

    private var tiles: some View {
        VStack(spacing: 6) {
            PanelTile(
                title: "불러보기",
                symbol: "bell.badge",
                help: "3초 뒤 알림이 온 것처럼 고른 알림 반응을 보여 줘요"
            ) {
                actions.peekSoon()
            }
            .disabled(model.isPaused)
            PanelTile(
                title: model.isPaused ? "다시 부르기" : "숨기기",
                symbol: model.isPaused ? "eye" : "eye.slash",
                help: model.isPaused ? "숨겨 둔 집사를 노치로 다시 불러요" : "집사를 잠시 숨겨요"
            ) {
                actions.togglePause()
            }
            PanelTile(
                title: "자동 실행",
                symbol: isLoginItemEnabled ? "checkmark.circle.fill" : "circle",
                help: "맥에 로그인하면 노치 집사를 자동으로 실행해요",
                value: isLoginItemEnabled ? "켜짐" : "꺼짐",
                isOn: isLoginItemEnabled
            ) {
                isLoginItemEnabled = actions.toggleLoginItem()
            }
            PanelTile(title: "정보", symbol: "info.circle", help: "노치 집사 정보 보기") {
                actions.showAbout()
            }
            PanelTile(title: "종료", symbol: "power", help: "노치 집사 종료") {
                actions.quit()
            }
        }
        .frame(width: Constants.tileWidth)
    }

    // MARK: - Function

    private func section(
        _ title: LocalizedStringKey,
        @ViewBuilder content: () -> some View
    ) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            content()
        }
    }
}

// MARK: - Stage

/// 작은 메뉴바와 노치 옆에 걸터앉은 캐릭터 미리보기. 실제 노치처럼 깜빡이고 꼬리를 흔든다.
private struct StageView: View {

    // MARK: - Property

    let character: ButlerCharacter
    let furColor: FurColor
    /// 있으면 걸터앉은 모습 대신 이 알림 반응을 되풀이해 보여 준다.
    var reaction: ReactionStyle?

    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var startedAt = Date()

    // MARK: - Body

    var body: some View {
        TimelineView(.animation(minimumInterval: 0.12, paused: reduceMotion)) { timeline in
            let time = timeline.date.timeIntervalSinceReferenceDate
            let elapsed = timeline.date.timeIntervalSince(startedAt)
            Canvas { context, size in
                if let reaction {
                    draw(reaction, in: &context, size: size, elapsed: elapsed)
                } else {
                    draw(in: &context, size: size, time: reduceMotion ? 0 : time)
                }
            }
        }
        .frame(height: Constants.stageHeight)
        .background(backdrop, in: .rect(cornerRadius: Constants.stageRadius))
        .clipShape(.rect(cornerRadius: Constants.stageRadius))
        .accessibilityElement()
        .accessibilityLabel(Text("\(reaction?.title ?? character.name) 미리보기"))
        .accessibilityAddTraits(.isImage)
    }

    private var backdrop: LinearGradient {
        LinearGradient(
            colors: colorScheme == .dark
                ? [Color(hex: 0x2B3550), Color(hex: 0x4A3A5C)]
                : [Color(hex: 0xBFD9FF), Color(hex: 0xF6D6E8)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    // MARK: - Function

    /// 실제 노치와 같은 `ButlerScene` 으로 무대 높이에 들어가는 2pt 칸 반응을 그린다.
    private func draw(
        _ reaction: ReactionStyle,
        in context: inout GraphicsContext,
        size: CGSize,
        elapsed: TimeInterval
    ) {
        let layout = NotchLayout(
            notchRect: CGRect(
                x: 0, y: 0,
                width: Constants.notchWidth, height: Constants.previewPixel * 16
            ),
            isFakeNotch: false,
            pixel: Constants.previewPixel
        )
        let notch = layout.notchInPanel
        context.fill(
            Path(CGRect(x: 0, y: 0, width: size.width, height: notch.height)),
            with: .color(colorScheme == .dark ? .black.opacity(0.35) : .white.opacity(0.45))
        )
        context.translateBy(x: (size.width / 2 - notch.midX).rounded(), y: 0)
        context.fill(
            Path(roundedRect: notch, cornerRadius: Constants.previewPixel * 3, style: .continuous),
            with: .color(.black)
        )
        context.fill(
            Path(CGRect(x: notch.minX, y: 0, width: notch.width,
                        height: Constants.previewPixel * 3)),
            with: .color(.black)
        )
        let start = Date(timeIntervalSinceReferenceDate: 0)
        var machine = ButlerStateMachine(now: start)
        machine.handle(.previewed, at: start)
        let scene = ButlerScene(
            machine: machine,
            isPaused: false,
            isBlinking: false,
            tailFrame: 0,
            art: character.art,
            furColor: furColor,
            reactionStyle: reaction,
            reduceMotion: reduceMotion,
            layout: layout
        )
        // 동작 줄이기면 대표 순간 한 장면만 보여 준다.
        let moment = reduceMotion
            ? reaction.previewMoment
            : elapsed.truncatingRemainder(dividingBy: ButlerStateMachine.peekDuration)
        scene.draw(
            in: &context,
            size: layout.panelFrame.size,
            now: start.addingTimeInterval(moment)
        )
    }

    private func draw(in context: inout GraphicsContext, size: CGSize, time: TimeInterval) {
        let pixel = Constants.stagePixel
        let notchHeight = pixel * 16
        let menuBar = CGRect(x: 0, y: 0, width: size.width, height: notchHeight)
        context.fill(
            Path(menuBar),
            with: .color(colorScheme == .dark ? .black.opacity(0.35) : .white.opacity(0.45))
        )
        // 걸터앉은 캐릭터와 노치를 한 덩어리로 보고 가운데에 둔다.
        let sittingWidth = CGFloat(PixelSprite.sittingWidth) * pixel
        let notch = CGRect(
            x: ((size.width - sittingWidth - Constants.notchWidth) / 2).rounded() + sittingWidth,
            y: 0,
            width: Constants.notchWidth,
            height: notchHeight
        )
        context.fill(
            Path(roundedRect: notch, cornerRadius: pixel * 3, style: .continuous),
            with: .color(.black)
        )
        context.fill(Path(CGRect(x: notch.minX, y: 0, width: notch.width, height: pixel * 3)),
                     with: .color(.black))

        // 4초마다 한 번 깜빡이고, 그 사이 1.5초 동안 꼬리를 흔든다.
        let phase = time.truncatingRemainder(dividingBy: 4)
        let isBlinking = phase > 3.8
        let tailFrame = phase < 1.5 ? Int(time * 5) : 0
        let sprite = PixelSprite.sitting(
            character.art,
            eyes: isBlinking ? .closed : .open(look: 0),
            tailFrame: tailFrame,
            mouthOpen: false
        )
        let origin = CGPoint(
            x: notch.minX - sittingWidth,
            y: notch.maxY - CGFloat(PixelSprite.sittingLedgeRow) * pixel
        )
        PixelSprite.draw(sprite, at: origin, pixel: pixel, fur: furColor, in: &context)
    }
}

// MARK: - Character Cell

/// 캐릭터 고르기 칸. 얼굴과 이름을 보여 주고 고른 칸은 강조색으로 감싼다.
private struct CharacterCell: View {

    // MARK: - Property

    let character: ButlerCharacter
    let furColor: FurColor
    let isSelected: Bool
    let isLocked: Bool
    let action: () -> Void

    @State private var isHovering = false

    // MARK: - Body

    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Canvas { context, _ in
                    let face = PixelSprite.face(
                        character.art, eyes: .open(look: 0), mouthOpen: false
                    )
                    PixelSprite.draw(
                        face, at: .zero, pixel: Constants.facePixel, fur: furColor, in: &context
                    )
                }
                .frame(
                    width: CGFloat(PixelSprite.headWidth) * Constants.facePixel,
                    height: CGFloat(PixelSprite.headHeight) * Constants.facePixel
                )
                Text(character.name)
                    .font(.caption)
                    .fixedSize()
            }
            .padding(.vertical, 6)
            .frame(maxWidth: .infinity)
            .background(background, in: .rect(cornerRadius: 10))
            .overlay {
                RoundedRectangle(cornerRadius: 10)
                    .strokeBorder(isSelected ? Color.accentColor : .clear, lineWidth: 2)
            }
            .overlay(alignment: .topTrailing) {
                if isLocked {
                    LockBadge()
                }
            }
            .contentShape(.rect(cornerRadius: 10))
        }
        .buttonStyle(.plain)
        .onHover { isHovering = $0 }
        .help(Text(verbatim: "\(character.name) — \(character.introduction)"))
        .accessibilityLabel(isLocked ? Text("\(character.name), 잠김") : Text(character.name))
        .accessibilityHint(
            isLocked
                ? Text("\(character.introduction). 누르면 미리보기를 보여 줘요")
                : Text(character.introduction)
        )
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private var background: AnyShapeStyle {
        if isSelected {
            AnyShapeStyle(Color.accentColor.opacity(0.18))
        } else if isHovering {
            AnyShapeStyle(.quaternary)
        } else {
            AnyShapeStyle(.clear)
        }
    }
}

// MARK: - Reaction Cell

/// 알림 반응 고르기 칸. 작은 노치 아래에 그 반응의 대표 순간을 실제 노치와 같은 그리기로 보여 준다.
private struct ReactionCell: View {

    // MARK: - Property

    let style: ReactionStyle
    let character: ButlerCharacter
    let furColor: FurColor
    let isSelected: Bool
    let isLocked: Bool
    let action: () -> Void

    @State private var isHovering = false

    // MARK: - Body

    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Canvas { context, _ in
                    draw(in: &context)
                }
                .frame(width: Constants.reactionWidth, height: Constants.reactionHeight)
                Text(style.title)
                    .font(.caption)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.vertical, 6)
            .padding(.horizontal, 2)
            .frame(maxWidth: .infinity)
            .background(background, in: .rect(cornerRadius: 10))
            .overlay {
                RoundedRectangle(cornerRadius: 10)
                    .strokeBorder(isSelected ? Color.accentColor : .clear, lineWidth: 2)
            }
            .overlay(alignment: .topTrailing) {
                if isLocked {
                    LockBadge()
                }
            }
            .contentShape(.rect(cornerRadius: 10))
        }
        .buttonStyle(.plain)
        .onHover { isHovering = $0 }
        .help(style.summary)
        .accessibilityLabel(isLocked ? Text("\(style.title), 잠김") : Text(style.title))
        .accessibilityHint(
            isLocked
                ? Text("\(style.summary). 누르면 미리보기를 보여 줘요")
                : Text("\(style.summary). 누르면 노치에서 예시를 보여 줘요")
        )
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private var background: AnyShapeStyle {
        if isSelected {
            AnyShapeStyle(Color.accentColor.opacity(0.18))
        } else if isHovering {
            AnyShapeStyle(.quaternary)
        } else {
            AnyShapeStyle(.clear)
        }
    }

    // MARK: - Function

    /// 한 칸 1pt 노치(높이 16)를 위쪽 일부만 보이게 두고, 그 아래 대표 순간을 그린다.
    private func draw(in context: inout GraphicsContext) {
        let layout = NotchLayout(
            notchRect: CGRect(x: 0, y: 0, width: Constants.reactionNotchWidth, height: 16),
            isFakeNotch: false,
            pixel: 1
        )
        let notch = layout.notchInPanel
        context.translateBy(
            x: Constants.reactionWidth / 2 - notch.midX,
            y: Constants.reactionNotchVisible - notch.height
        )
        context.fill(
            Path(roundedRect: notch, cornerRadius: 4, style: .continuous),
            with: .color(.black)
        )
        context.fill(Path(CGRect(x: notch.minX, y: 0, width: notch.width, height: 4)),
                     with: .color(.black))
        let start = Date(timeIntervalSinceReferenceDate: 0)
        var machine = ButlerStateMachine(now: start)
        machine.handle(.previewed, at: start)
        let scene = ButlerScene(
            machine: machine,
            isPaused: false,
            isBlinking: false,
            tailFrame: 0,
            art: character.art,
            furColor: furColor,
            reactionStyle: style,
            reduceMotion: false,
            layout: layout
        )
        scene.draw(
            in: &context,
            size: layout.panelFrame.size,
            now: start.addingTimeInterval(style.previewMoment)
        )
    }
}

// MARK: - Lock

/// 잠긴 칸 모서리의 작은 자물쇠. 상태는 칸의 VoiceOver 라벨이 읽는다.
private struct LockBadge: View {

    var body: some View {
        Image(systemName: "lock.fill")
            .font(.system(size: 8, weight: .bold))
            .foregroundStyle(.secondary)
            .padding(3)
            .background(.regularMaterial, in: .circle)
            .padding(2)
            .accessibilityHidden(true)
    }
}

/// 결제 줄 버튼 모양. macOS 기본 버튼은 줄바꿈하면 잘릴 수 있어 직접 그린다.
private struct PurchaseLabel: ViewModifier {

    let fill: AnyShapeStyle
    let ink: Color

    func body(content: Content) -> some View {
        content
            .font(.callout.weight(.semibold))
            .foregroundStyle(ink)
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.vertical, 6)
            .padding(.horizontal, 10)
            .background(fill, in: .rect(cornerRadius: 8))
            .contentShape(.rect(cornerRadius: 8))
    }
}

// MARK: - Color Chip

/// 털색 동그라미. 몸 색과 무늬(또는 크림) 색을 반씩 칠하고, 고른 색은 바깥 고리로 표시한다.
private struct ColorChip: View {

    // MARK: - Property

    let color: FurColor
    let isSelected: Bool
    let action: () -> Void

    // MARK: - Body

    var body: some View {
        Button(action: action) {
            ZStack {
                Circle().fill(color.fur)
                Circle()
                    .trim(from: 0, to: 0.5)
                    .fill(color.accent)
                    .rotationEffect(.degrees(-45))
                Circle().strokeBorder(color.outline, lineWidth: 1.5)
            }
            .frame(width: Constants.chipSize, height: Constants.chipSize)
            .padding(3)
            .overlay {
                Circle().strokeBorder(isSelected ? Color.accentColor : .clear, lineWidth: 2)
            }
            .contentShape(.circle)
        }
        .buttonStyle(.plain)
        .help(color.title)
        .accessibilityLabel(Text(color.title))
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

// MARK: - Tile

/// 오른쪽 세로 줄의 정사각형 동작 타일. 켜고 끄는 타일은 켜졌을 때 강조색으로 채운다.
private struct PanelTile: View {

    // MARK: - Property

    let title: LocalizedStringKey
    let symbol: String
    let help: LocalizedStringKey
    var value: LocalizedStringKey?
    var isOn = false
    let action: () -> Void

    @Environment(\.isEnabled) private var isEnabled
    @State private var isHovering = false

    // MARK: - Body

    var body: some View {
        Button(action: action) {
            VStack(spacing: 3) {
                Image(systemName: symbol)
                    .font(.title3)
                    .frame(height: 22)
                Text(title)
                    .font(.caption.weight(.medium))
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                if let value {
                    Text(value)
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(isOn ? AnyShapeStyle(.white) : AnyShapeStyle(.secondary))
                        .fixedSize()
                }
            }
            .foregroundStyle(isOn ? AnyShapeStyle(.white) : AnyShapeStyle(.primary))
            .padding(.vertical, 8)
            .padding(.horizontal, 4)
            .frame(maxWidth: .infinity, minHeight: Constants.tileMinHeight)
            .background(background, in: .rect(cornerRadius: Constants.tileRadius))
            .contentShape(.rect(cornerRadius: Constants.tileRadius))
            .opacity(isEnabled ? 1 : 0.4)
        }
        .buttonStyle(.plain)
        .onHover { isHovering = $0 }
        .help(help)
        .accessibilityLabel(Text(title))
        .accessibilityHint(Text(help))
        .accessibilityValue(value.map { Text($0) } ?? Text(""))
    }

    private var background: AnyShapeStyle {
        if isOn {
            AnyShapeStyle(Color.accentColor)
        } else if isHovering && isEnabled {
            AnyShapeStyle(.tertiary)
        } else {
            AnyShapeStyle(.quaternary)
        }
    }
}

// MARK: - Constants

fileprivate enum Constants {
    static let spacing: CGFloat = 10
    static let sectionSpacing: CGFloat = 12
    static let cardPadding: CGFloat = 12
    static let cardWidth: CGFloat = 264
    static let cardRadius: CGFloat = 14
    static let stageHeight: CGFloat = 78
    static let stageRadius: CGFloat = 10
    static let stagePixel: CGFloat = 3
    static let notchWidth: CGFloat = 96
    /// 반응 미리보기 한 칸. 내민 머리까지 무대 높이에 들어가야 해서 걸터앉은 모습(3pt)보다 작다.
    static let previewPixel: CGFloat = 2
    static let facePixel: CGFloat = 3
    static let chipSize: CGFloat = 22
    static let reactionWidth: CGFloat = 72
    static let reactionHeight: CGFloat = 40
    static let reactionNotchWidth: CGFloat = 56
    /// 미리보기 칸 위쪽에 보이는 노치 높이
    static let reactionNotchVisible: CGFloat = 6
    static let tileWidth: CGFloat = 76
    static let tileMinHeight: CGFloat = 60
    static let tileRadius: CGFloat = 12
}
