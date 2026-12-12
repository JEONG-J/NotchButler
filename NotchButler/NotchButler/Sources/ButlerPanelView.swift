//
//  ButlerPanelView.swift
//  NotchButler
//
//  Created by 제옹(euijjang97) on 12/10/26.
//

import SwiftUI

/// 패널 버튼이 AppKit 쪽(팝오버 닫기·메뉴바 아이콘·로그인 항목)에 넘기는 동작
struct PanelActions {
    let peekSoon: () -> Void
    /// 알림 반응을 고르고 패널을 연 채 바로 예시를 보여 준다.
    let previewReaction: (ReactionStyle) -> Void
    let togglePause: () -> Void
    let selectCharacter: (ButlerCharacter) -> Void
    let toggleLoginItem: () -> LoginItemState
    let openLoginItems: () -> Void
    let restorePurchases: () -> Void
    let showAbout: () -> Void
    let quit: () -> Void
}

/// 패널 카드의 탭
enum PanelTab: CaseIterable {
    case characters
    case reactions

    var title: LocalizedStringKey {
        switch self {
        case .characters: "캐릭터"
        case .reactions: "알림 반응"
        }
    }
}

/// 메뉴바 아이콘·캐릭터 우클릭으로 여는 카드형 패널.
/// 왼쪽 카드에 미리보기와 캐릭터·알림 반응 탭을, 오른쪽 세로 줄에 자주 쓰는 동작 타일을 둔다.
struct ButlerPanelView: View {

    // MARK: - Property

    let model: ButlerModel
    let actions: PanelActions
    private let showsStillPreview: Bool

    @State private var loginItem: LoginItemState
    @State private var hasMoreCharacters = true
    /// 팝오버를 열 때마다 뷰를 새로 만들어 늘 접힌 채 시작한다.
    @State private var isShowingTips: Bool
    @State private var tab: PanelTab

    /// 렌더 시에만 시작 탭, 후원 펼침 여부와 미리보기 대표 장면을 지정한다.
    init(
        model: ButlerModel,
        actions: PanelActions,
        loginItem: LoginItemState,
        showsTips: Bool = false,
        tab: PanelTab = .characters,
        showsStillPreview: Bool = false
    ) {
        self.model = model
        self.actions = actions
        self.showsStillPreview = showsStillPreview
        _loginItem = State(initialValue: loginItem)
        _isShowingTips = State(initialValue: showsTips)
        _tab = State(initialValue: tab)
    }

    // MARK: - Body

    var body: some View {
        card
            .fixedSize()
            .padding(.trailing, Constants.tileWidth + Constants.spacing)
            .overlay(alignment: .trailing) { tiles }
            .padding(Constants.spacing)
    }

    private var card: some View {
        VStack(alignment: .leading, spacing: Constants.sectionSpacing) {
            StageView(
                character: stageCharacter,
                furColor: model.panelColor,
                reaction: previewedReaction,
                showsStillPreview: showsStillPreview
            )
            // 미리보기가 바뀌면 반응을 처음부터 재생한다.
            .id(model.lockedPreview)
            .overlay(alignment: .topTrailing) {
                if model.lockedPreview != nil {
                    closePreviewButton
                }
            }
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 6) {
                    Text(previewedReaction?.title ?? stageCharacter.name)
                        .font(.title3.bold())
                    Text(model.lockedPreview == nil ? "적용 중" : "미리보기")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)
                }
                Text(previewedReaction?.summary ?? stageCharacter.introduction)
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if model.store.supportsPurchases, model.lockedPreview != nil {
                purchaseRow
            }
            Picker("패널 탭", selection: $tab) {
                ForEach(PanelTab.allCases, id: \.self) { tab in
                    Text(tab.title).tag(tab)
                }
            }
            .pickerStyle(.segmented)
            .labelsHidden()
            .frame(maxWidth: .infinity)
            tabContent
            if model.store.supportsPurchases {
                footer
            }
        }
        .padding(Constants.cardPadding)
        .frame(width: Constants.cardWidth)
        .background(.quaternary.opacity(0.6), in: .rect(cornerRadius: Constants.cardRadius))
    }

    /// 두 탭의 큰 쪽을 기준으로 크기를 잡고 가려진 격자의 스크롤 위치도 보존한다.
    private var tabContent: some View {
        ZStack(alignment: model.store.supportsPurchases ? .top : .center) {
            charactersTab.modifier(TabVisibility(isVisible: tab == .characters))
            reactionsTab.modifier(TabVisibility(isVisible: tab == .reactions))
        }
    }

    private var charactersTab: some View {
        VStack(alignment: .leading, spacing: Constants.sectionSpacing) {
            if model.store.supportsPurchases {
                characterScroll
            } else {
                characterGrid
            }
            section(colorTitle) { colorChips }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var colorTitle: LocalizedStringKey {
        if case .character = model.lockedPreview {
            return "털색 미리보기 · \(model.panelColor.title)"
        }
        return "털색 · \(model.panelColor.title)"
    }

    private var characterScroll: some View {
        VStack(spacing: 0) {
            ScrollViewReader { reader in
                ScrollView(.vertical) {
                    characterGrid
                        .background {
                            GeometryReader { geometry in
                                let bottom = geometry.frame(in: .named("characters")).maxY
                                Color.clear.onChange(
                                    of: bottom > Constants.gridHeight + 0.5, initial: true
                                ) { _, more in
                                    hasMoreCharacters = more
                                }
                            }
                        }
                }
                .scrollIndicators(.hidden)
                .coordinateSpace(name: "characters")
                .frame(height: Constants.gridHeight)
                .onAppear {
                    reader.scrollTo(stageCharacter, anchor: .center)
                }
                .mask {
                    VStack(spacing: 0) {
                        Color.black
                        LinearGradient(
                            colors: [.black, hasMoreCharacters ? .clear : .black],
                            startPoint: .top, endPoint: .bottom
                        )
                        .frame(height: 18)
                    }
                }
            }
            Image(systemName: "chevron.down")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity)
                .opacity(hasMoreCharacters ? 1 : 0)
                .allowsHitTesting(false)
                .accessibilityHidden(true)
        }
    }

    // 잠긴 반응은 노치가 아니라 위 무대에서만 재생된다.
    private var reactionsTab: some View {
        section(reactionTitle) {
            reactionList
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var reactionTitle: LocalizedStringKey {
        if case .character = model.lockedPreview {
            return "적용 중인 집사 · \(model.character.name) · 눌러서 미리보기"
        }
        return ReactionStyle.allCases.contains(where: { model.isLocked($0) })
            ? "알림 반응 · 눌러서 미리보기" : "알림 반응 · 눌러서 노치에서 보기"
    }

    private var stageCharacter: ButlerCharacter {
        model.panelCharacter
    }

    private var previewedReaction: ReactionStyle? {
        if case .reaction(let style) = model.lockedPreview { style } else { nil }
    }

    private var closePreviewButton: some View {
        Button {
            model.dismissPreview()
        } label: {
            Image(systemName: "xmark")
                .font(.system(size: 9, weight: .bold))
                .frame(width: Constants.closeSize, height: Constants.closeSize)
                .background(.regularMaterial, in: .circle)
                .contentShape(.circle)
        }
        .buttonStyle(.plain)
        .padding(4)
        .help("미리보기 닫기")
        .accessibilityLabel(Text("미리보기 닫기"))
    }

    private var purchaseRow: some View {
        VStack(spacing: 6) {
            let passPrice = model.store.displayPrice(for: Store.passProductID)
            if let passPrice {
                purchaseButton(
                    productID: Store.passProductID,
                    fill: AnyShapeStyle(Color.accentColor),
                    ink: .white
                ) {
                    VStack(spacing: 1) {
                        Text("집사 패스 · \(passPrice)")
                        Text("캐릭터·알림 반응 전부 열기")
                            .font(.caption)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            // 낱개는 잠긴 캐릭터를 눌렀을 때만 판다. 가격이 없는 상품은 버튼을 내지 않는다.
            if case .character(let character) = model.lockedPreview,
               let price = model.store.displayPrice(for: Store.productID(for: character)) {
                purchaseButton(
                    productID: Store.productID(for: character),
                    fill: AnyShapeStyle(.quaternary),
                    ink: .primary
                ) {
                    Text("\(character.name)만 입양 · \(price)")
                        .frame(maxWidth: .infinity)
                }
                if passPrice == nil {
                    priceStatus("패스 가격을 불러오지 못했어요")
                }
            } else if passPrice == nil {
                priceStatus("가격을 불러오지 못했어요")
            } else if case .character = model.lockedPreview {
                priceStatus("입양 가격을 불러오지 못했어요")
            }
            if isPurchaseNotice {
                storeNotice
            }
        }
        .frame(maxWidth: .infinity)
    }

    private func purchaseButton(
        productID: String,
        fill: AnyShapeStyle,
        ink: Color,
        @ViewBuilder label: () -> some View
    ) -> some View {
        Button {
            Task { await model.purchase(productID) }
        } label: {
            label()
                .modifier(PurchaseLabel(fill: fill, ink: ink))
        }
        .buttonStyle(.plain)
        .disabled(model.store.isBusy)
        .opacity(model.store.isBusy ? 0.5 : 1)
    }

    /// 구매 영역에 두는 안내(승인 대기·구매 실패). 나머지는 늘 맨 아래 줄에 둔다.
    private var isPurchaseNotice: Bool {
        switch model.store.notice {
        case .pending(let productID), .purchaseFailed(let productID):
            if productID == Store.passProductID { return true }
            guard case .character(let character) = model.lockedPreview else { return false }
            return productID == Store.productID(for: character)
        default:
            return false
        }
    }

    @ViewBuilder
    private func priceStatus(_ failure: LocalizedStringKey) -> some View {
        if model.store.didFailLoadingProduct {
            HStack(spacing: 6) {
                noticeText(failure)
                Button("다시 시도") {
                    Task { await model.store.loadProductsIfNeeded() }
                }
                .buttonStyle(.link)
                .font(.caption)
                .fixedSize()
            }
        } else {
            noticeText("가격을 불러오는 중이에요")
        }
    }

    /// 카드 맨 아래 줄. 구매 복원(패스가 없을 때)과 후원.
    private var footer: some View {
        VStack(spacing: 6) {
            if model.lockedPreview == nil || !isPurchaseNotice {
                storeNotice
            }
            HStack(spacing: 14) {
                if !model.store.hasPass {
                    Button("구매 복원") {
                        actions.restorePurchases()
                    }
                    .disabled(model.store.isBusy)
                }
                Button("츄르 사 주기") {
                    isShowingTips.toggle()
                }
            }
            .buttonStyle(.link)
            .font(.caption)
            if isShowingTips {
                noticeText("츄르는 개발자를 위한 후원이에요. 잠금은 풀리지 않아요.")
                tipButtons
            }
        }
        .frame(maxWidth: .infinity)
    }

    @ViewBuilder
    private var tipButtons: some View {
        let missing = Store.Tip.allCases.filter {
            model.store.displayPrice(for: $0.productID) == nil
        }
        if !missing.isEmpty {
            priceStatus(
                missing.count == Store.Tip.allCases.count
                    ? "가격을 불러오지 못했어요" : "일부 가격을 불러오지 못했어요"
            )
        }
        ForEach(Store.Tip.allCases, id: \.self) { tip in
            if let price = model.store.displayPrice(for: tip.productID) {
                purchaseButton(
                    productID: tip.productID,
                    fill: AnyShapeStyle(.quaternary),
                    ink: .primary
                ) {
                    Text(tipTitle(tip, price: price))
                }
            }
        }
    }

    private func tipTitle(_ tip: Store.Tip, price: String) -> LocalizedStringKey {
        switch tip {
        case .churu: "츄르 한 개 · \(price)"
        case .churubox: "츄르 한 상자 · \(price)"
        }
    }

    @ViewBuilder
    private var storeNotice: some View {
        switch model.store.notice {
        case .pending(let productID):
            if productID == Store.passProductID {
                noticeText("집사 패스 구매 승인 대기 중")
            } else if productID == Store.Tip.churu.productID {
                noticeText("츄르 한 개 후원 승인 대기 중")
            } else if productID == Store.Tip.churubox.productID {
                noticeText("츄르 한 상자 후원 승인 대기 중")
            } else if let character = ButlerCharacter.allCases.first(where: {
                Store.productID(for: $0) == productID
            }) {
                noticeText("\(character.name) 입양 승인 대기 중")
            }
        case .purchaseFailed: noticeText("구매하지 못했어요. 다시 시도해 주세요")
        case .restored: noticeText("구매 내역을 복원했어요")
        case .restoreFailed: noticeText("복원하지 못했어요. 다시 시도해 주세요")
        case .nothingToRestore: noticeText("복원할 구매 내역이 없어요")
        case .thanked: noticeText("츄르 고마워요")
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
            columns: Array(
                repeating: GridItem(.flexible(), spacing: Constants.gridSpacing),
                count: Constants.gridColumns
            ),
            spacing: Constants.gridRowSpacing
        ) {
            ForEach(model.store.availableCharacters) { character in
                CharacterCell(
                    character: character,
                    furColor: character == stageCharacter
                        ? model.panelColor : model.savedColor(for: character),
                    isSelected: character == model.character,
                    isPreviewing: model.lockedPreview == .character(character),
                    isLocked: model.isLocked(character)
                ) {
                    actions.selectCharacter(character)
                }
                .padding(.vertical, model.store.supportsPurchases ? 0 : Constants.sectionSpacing)
                .id(character)
            }
        }
    }

    private var reactionList: some View {
        VStack(spacing: Constants.reactionSpacing) {
            ForEach(ReactionStyle.allCases) { style in
                ReactionCell(
                    style: style,
                    character: model.character,
                    furColor: model.furColor,
                    isSelected: style == model.reactionStyle,
                    isPreviewing: style == previewedReaction,
                    isLocked: model.isLocked(style)
                ) {
                    actions.previewReaction(style)
                }
            }
        }
    }

    private var colorChips: some View {
        HStack(spacing: 10) {
            ForEach(stageCharacter.art.colors) { color in
                ColorChip(color: color, isSelected: color == model.panelColor) {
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
                symbol: loginItem.isEnabled ? "checkmark.circle.fill" : "circle",
                help: "맥에 로그인하면 노치 집사를 자동으로 실행해요",
                value: loginItem.needsApproval ? "승인 필요" : (loginItem.isEnabled ? "켜짐" : "꺼짐"),
                isOn: loginItem.isEnabled
            ) {
                loginItem = actions.toggleLoginItem()
            }
            .disabled(loginItem.needsApproval)
            if loginItem.needsApproval || loginItem.hasFailed {
                VStack(spacing: 4) {
                    if loginItem.needsApproval {
                        Text("로그인 항목에서 허용해 주세요")
                    } else {
                        Text("자동 실행을 변경하지 못했어요. 다시 시도해 주세요")
                    }
                    Button(action: actions.openLoginItems) {
                        Text("로그인 항목 열기")
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .buttonStyle(.link)
                }
                .font(.caption)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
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

/// 안 보이는 탭도 자리는 차지하되 그리기·클릭·초점·VoiceOver 에서 뺀다.
private struct TabVisibility: ViewModifier {

    let isVisible: Bool

    func body(content: Content) -> some View {
        content
            .opacity(isVisible ? 1 : 0)
            .disabled(!isVisible)
            .allowsHitTesting(isVisible)
            .accessibilityHidden(!isVisible)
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
    let showsStillPreview: Bool

    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var startedAt = Date()

    // MARK: - Body

    var body: some View {
        let paused = reduceMotion || showsStillPreview
        TimelineView(.animation(minimumInterval: 0.12, paused: paused)) { timeline in
            let time = timeline.date.timeIntervalSinceReferenceDate
            let elapsed = timeline.date.timeIntervalSince(startedAt)
            Canvas { context, size in
                if let reaction {
                    draw(reaction, in: &context, size: size, elapsed: elapsed)
                } else {
                    draw(in: &context, size: size, time: paused ? 0 : time)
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
        let moment = reduceMotion || showsStillPreview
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
    let isPreviewing: Bool
    let isLocked: Bool
    let action: () -> Void

    @State private var isHovering = false

    // MARK: - Body

    var body: some View {
        Button(action: action) {
            VStack(spacing: 2) {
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
                .offset(x: isLocked ? -2 : 0)
                Text(character.name)
                    .font(.caption)
                    .fixedSize()
            }
            .frame(maxWidth: .infinity)
            .frame(height: Constants.cellHeight)
            .background(background, in: .rect(cornerRadius: 10))
            .overlay {
                SelectionBorder(isSelected: isSelected, isPreviewing: isPreviewing)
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
        .accessibilityValue(isPreviewing ? Text("미리보기") : Text(""))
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

/// 알림 반응 고르기 줄. 작은 노치 아래에 대표 순간을 실제 노치와 같은 그리기로 보여 주고, 옆에 이름과 설명을 둔다.
private struct ReactionCell: View {

    // MARK: - Property

    let style: ReactionStyle
    let character: ButlerCharacter
    let furColor: FurColor
    let isSelected: Bool
    let isPreviewing: Bool
    let isLocked: Bool
    let action: () -> Void

    @State private var isHovering = false

    // MARK: - Body

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Canvas { context, _ in
                    draw(in: &context)
                }
                .frame(width: Constants.reactionWidth, height: Constants.reactionHeight)
                VStack(alignment: .leading, spacing: 1) {
                    Text(style.title)
                        .font(.caption.weight(.semibold))
                    Text(style.summary)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.vertical, 2)
            .padding(.leading, 2)
            // 자물쇠가 글자를 가리지 않는 자리
            .padding(.trailing, 16)
            .frame(minHeight: Constants.reactionHeight + 6)
            .background(background, in: .rect(cornerRadius: 10))
            .overlay {
                SelectionBorder(isSelected: isSelected, isPreviewing: isPreviewing)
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
        .accessibilityValue(isPreviewing ? Text("미리보기") : Text(""))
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

/// 적용 중인 항목은 실선, 미리 보는 항목은 점선이다.
private struct SelectionBorder: View {
    let isSelected: Bool
    let isPreviewing: Bool

    var body: some View {
        RoundedRectangle(cornerRadius: 10)
            .strokeBorder(
                isSelected || isPreviewing ? Color.accentColor : .clear,
                style: StrokeStyle(lineWidth: 2, dash: isPreviewing ? [4, 3] : [])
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
            .padding(.trailing, 4)
            .padding(.top, 5)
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
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .foregroundStyle(isOn ? AnyShapeStyle(.white) : AnyShapeStyle(.primary))
            .padding(.vertical, 8)
            .padding(.horizontal, 4)
            .frame(maxWidth: .infinity, minHeight: Constants.tileMinHeight)
            .background(background, in: .rect(cornerRadius: Constants.tileRadius))
            .contentShape(.rect(cornerRadius: Constants.tileRadius))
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
    static let facePixel: CGFloat = 2
    static let gridColumns = 4
    static let gridSpacing: CGFloat = 6
    static let gridRowSpacing: CGFloat = 4
    static let cellHeight: CGFloat = 56
    static let gridHeight: CGFloat = 3 * (cellHeight + gridRowSpacing) + 22
    static let closeSize: CGFloat = 20
    static let reactionSpacing: CGFloat = 4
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
