//
//  ButlerModel.swift
//  NotchButler
//
//  Created by 제옹(euijjang97) on 12/10/26.
//

import AppKit
import Observation
import os

/// 상태 머신을 실제 시간·입력·알림에 연결하고, 화면이 그릴 값을 내놓는다.
@MainActor
@Observable
final class ButlerModel {

    // MARK: - Property

    private(set) var machine = ButlerStateMachine()
    private(set) var isPaused = false
    /// 평소 눈 깜빡임
    private(set) var isBlinking = false
    /// 꼬리 흔들기 프레임
    private(set) var tailFrame = 0
    /// 움직임이 없는 동안 화면 갱신 시계를 멈춰 CPU 를 아낀다.
    private(set) var isClockPaused = true

    let store: Store
    /// 눌러 본 잠긴 항목
    private(set) var lockedPreview: LockedPreview? {
        didSet {
            if oldValue != lockedPreview {
                previewColor = nil
                previewID = UUID()
            }
        }
    }
    private var previewColor: FurColor?
    // 같은 항목을 닫았다가 다시 열어도 이전 결제의 승인과 구분한다.
    @ObservationIgnored private var previewID = UUID()
    @ObservationIgnored private var purchasePreviews: [String: UUID] = [:]
    @ObservationIgnored private var closedDuringPurchase = false

    var panelCharacter: ButlerCharacter {
        if case .character(let preview) = lockedPreview { preview } else { character }
    }
    var panelColor: FurColor { previewColor ?? savedColor(for: panelCharacter) }

    /// 사용자가 고른 값. 패스가 없어도(구매 확인 전 포함) 덮어쓰지 않는다.
    private var chosenCharacter: ButlerCharacter
    private var chosenReaction: ReactionStyle
    /// 캐릭터마다 따로 기억하는 털색
    private var furColors: [ButlerCharacter: FurColor]

    /// 화면에 쓰는 캐릭터. 잠긴 값이 저장돼 있으면 고양이다.
    var character: ButlerCharacter { isLocked(chosenCharacter) ? .cat : chosenCharacter }
    var furColor: FurColor { savedColor(for: character) }
    /// 알림이 왔을 때 보여 줄 반응. 잠긴 값이 저장돼 있으면 기본 반응이다.
    var reactionStyle: ReactionStyle { isLocked(chosenReaction) ? .peek : chosenReaction }

    /// 상태가 바뀔 때 창이 클릭 영역을 다시 잡도록 알린다.
    @ObservationIgnored var onStateChange: (() -> Void)?
    /// 구매·환불로 화면의 캐릭터가 바뀔 수 있을 때 메뉴바 아이콘을 다시 그리게 알린다.
    @ObservationIgnored var onCharacterChange: (() -> Void)?

    @ObservationIgnored private let watcher = NotificationWatcher()
    @ObservationIgnored private var pollingTask: Task<Void, Never>?
    @ObservationIgnored private var idleAnimationTask: Task<Void, Never>?
    @ObservationIgnored private var demoTask: Task<Void, Never>?
    @ObservationIgnored private let logger = Logger(subsystem: "com.app.notchbutler", category: "butler")
    @ObservationIgnored private let defaults: UserDefaults

    private static let characterKey = "character"
    static let reactionStyleKey = "reactionStyle"
    /// 알림·입력 점검 주기. 4Hz 면 배너가 뜬 뒤 0.25초 안에 반응한다.
    private static let pollInterval: Duration = .milliseconds(250)
    /// 노치에서 미끄러져 나오는 동작이 끝날 때까지 시계를 더 돌리는 시간
    private static let entranceDuration: TimeInterval = 0.4
    /// 시연 peek 전에 메뉴가 닫히고 커서를 치울 시간
    private static let demoDelay: Duration = .seconds(3)

    init(defaults: UserDefaults = .standard, store: Store = Store()) {
        self.defaults = defaults
        self.store = store
        chosenCharacter = defaults.string(forKey: Self.characterKey)
            .flatMap(ButlerCharacter.init(rawValue:)) ?? .cat
        chosenReaction = defaults.string(forKey: Self.reactionStyleKey)
            .flatMap(ReactionStyle.init(rawValue:)) ?? .peek
        furColors = Dictionary(uniqueKeysWithValues: ButlerCharacter.allCases.map { character in
            let saved = defaults.string(forKey: Self.colorKey(for: character))
            let colors = character.art.colors
            return (character, colors.first { $0.id == saved } ?? colors[0])
        })
        store.onEntitlementChange = { [weak self] in self?.entitlementDidChange() }
        store.onTip = { [weak self] in self?.poke() }
    }

    // MARK: - Function

    func start() {
        guard pollingTask == nil else { return }
        machine = ButlerStateMachine()
        watcher.reset()
        // 켤 때마다(다시 부를 때도) 노치에서 나와 인사한다.
        apply(.started, at: .now)
        pollingTask = Task { [weak self] in
            while !Task.isCancelled {
                self?.tick(now: .now)
                try? await Task.sleep(for: Self.pollInterval, tolerance: .milliseconds(100))
            }
        }
        idleAnimationTask = Task { [weak self] in
            await self?.runIdleAnimations()
        }
    }

    func togglePause() {
        isPaused.toggle()
        demoTask?.cancel()
        demoTask = nil
        if isPaused {
            pollingTask?.cancel()
            idleAnimationTask?.cancel()
            pollingTask = nil
            idleAnimationTask = nil
            // 숨긴 동안 그리는 것은 예시 peek 뿐이라, 하던 동작은 버리고 걸터앉은 상태로 둔다.
            machine = ButlerStateMachine()
            isClockPaused = true
        } else {
            start()
        }
        onStateChange?()
    }

    /// 3초 뒤 실제 알림과 같은 peek 을 보여 준다. 기다리는 동안 다시 부르면 처음부터 다시 센다.
    func peekSoon() {
        guard !isPaused else { return }
        demoTask?.cancel()
        demoTask = Task { [weak self] in
            try? await Task.sleep(for: Self.demoDelay)
            guard !Task.isCancelled, let self, !self.isPaused else { return }
            self.apply(.notificationArrived, at: .now)
        }
    }

    /// 알림 반응을 고르고 곧바로 노치에서 예시를 보여 준다. 재생 중이어도 처음부터 다시 한다.
    /// 숨긴 동안에는 노치 안에서만 나왔다 들어가고, 끝나면 다시 아무것도 그리지 않는다.
    /// 잠긴 반응은 저장하지도 노치에서 재생하지도 않고 패널 미리보기만 켠다.
    func preview(_ style: ReactionStyle) {
        guard !isLocked(style) else {
            lockedPreview = .reaction(style)
            return
        }
        lockedPreview = nil
        chosenReaction = style
        defaults.set(style.rawValue, forKey: Self.reactionStyleKey)
        demoTask?.cancel()
        demoTask = nil
        apply(.previewed, at: .now)
        guard isPaused else { return }
        // 숨긴 동안은 폴링이 멈춰 있어 끝내기·시계 멈추기를 직접 한다.
        demoTask = Task { [weak self] in
            try? await Task.sleep(for: .seconds(ButlerStateMachine.peekDuration + 0.1))
            guard !Task.isCancelled, let self, self.isPaused else { return }
            self.apply(.tick(idleSeconds: 0), at: .now)
            self.isClockPaused = true
        }
    }

    func isLocked(_ character: ButlerCharacter) -> Bool {
        if store.distribution == .direct { return !store.availableCharacters.contains(character) }
        return !character.isFree && !store.hasPass && !store.owns(character)
    }

    func isLocked(_ style: ReactionStyle) -> Bool {
        store.supportsPurchases && !store.hasPass && !style.isFree
    }

    func dismissPreview() {
        lockedPreview = nil
    }

    /// 결제창이 팝오버를 닫아도 구매한 항목에는 미리 보던 색을 적용한다.
    func purchase(_ productID: String) async {
        await purchase(productID) { await store.purchase(productID) }
    }

    func purchase(_ productID: String, using request: () async -> Bool) async {
        guard !store.isBusy else { return }
        if canUnlockPreview(productID), purchasePreviews[productID] == nil {
            purchasePreviews[productID] = previewID
        }
        closedDuringPurchase = false
        let pending = await request()
        guard !pending, !store.pendingProductIDs.contains(productID) else { return }
        let originalPreview = purchasePreviews.removeValue(forKey: productID)
        if closedDuringPurchase, originalPreview == previewID { panelDidClose() }
    }

    func panelDidClose() {
        if purchasePreviews.values.contains(previewID) {
            closedDuringPurchase = true
            return
        }
        dismissPreview()
    }

    private func canUnlockPreview(_ productID: String) -> Bool {
        if productID == Store.passProductID { return lockedPreview != nil }
        guard case .character(let preview) = lockedPreview else { return false }
        return productID == Store.productID(for: preview)
    }

    /// 눌러 본 항목이 열렸으면 곧바로 적용한다.
    private func entitlementDidChange() {
        let completed = purchasePreviews.filter { store.ownedProductIDs.contains($0.key) }
        for productID in completed.keys { purchasePreviews[productID] = nil }
        if !completed.values.contains(previewID),
           completed.keys.contains(where: { canUnlockPreview($0) }) {
            dismissPreview()
        }
        switch lockedPreview {
        case .character(let character) where !isLocked(character):
            let color = previewColor
            select(character)
            if let color { select(color) }
        case .reaction(let style) where !isLocked(style): preview(style)
        default: break
        }
        onCharacterChange?()
    }

    /// 캐릭터를 바꾸면 노치의 모습이 바로 바뀌고, 숨김 중이 아니면 노치에서 나와 인사한다.
    func select(_ character: ButlerCharacter) {
        guard store.availableCharacters.contains(character) else { return }
        guard !isLocked(character) else {
            lockedPreview = .character(character)
            return
        }
        lockedPreview = nil
        guard character != chosenCharacter else { return }
        chosenCharacter = character
        defaults.set(character.rawValue, forKey: Self.characterKey)
        guard !isPaused else { return }
        apply(.started, at: .now)
    }

    func select(_ color: FurColor) {
        guard panelCharacter.art.colors.contains(color) else { return }
        if case .character = lockedPreview {
            previewColor = color
            return
        }
        furColors[character] = color
        defaults.set(color.id, forKey: Self.colorKey(for: character))
    }

    /// 캐릭터별로 저장된 털색. 캐릭터 고르기 칸의 얼굴 미리보기에도 쓴다.
    func savedColor(for character: ButlerCharacter) -> FurColor {
        furColors[character] ?? character.art.colors[0]
    }

    /// 고양이는 캐릭터가 하나이던 때의 키(`furColor`)를 그대로 써서 예전 선택을 잃지 않는다.
    static func colorKey(for character: ButlerCharacter) -> String {
        character == .cat ? "furColor" : "furColor.\(character.rawValue)"
    }

    func poke() {
        guard !isPaused else { return }
        apply(.clicked, at: .now)
    }

    private func tick(now: Date) {
        if watcher.poll() {
            logger.info("알림 배너 감지 → peek")
            apply(.notificationArrived, at: now)
        }
        // kCGAnyInputEventType: 키보드·마우스·트랙패드 어떤 입력이든 마지막 입력 뒤 경과 시간
        let idleSeconds = CGEventSource.secondsSinceLastEventType(
            .combinedSessionState,
            eventType: CGEventType(rawValue: ~0)!
        )
        apply(.tick(idleSeconds: idleSeconds), at: now)
    }

    /// 상태가 실제로 바뀔 때만 관찰 값을 갱신해 불필요한 다시 그리기를 막는다.
    private func apply(_ event: ButlerStateMachine.Event, at now: Date) {
        var next = machine
        next.handle(event, at: now)
        if next != machine {
            let stateChanged = next.state != machine.state
            machine = next
            if stateChanged {
                logger.info("상태 전환: \(String(describing: next.state), privacy: .public)")
                onStateChange?()
            }
        }
        let settled = machine.state == .idle
            && now.timeIntervalSince(machine.enteredAt) > Self.entranceDuration
        if isClockPaused != settled {
            isClockPaused = settled
        }
    }

    /// 3~6초 간격으로 눈을 깜빡이고, 가끔 꼬리를 흔든다.
    private func runIdleAnimations() async {
        while !Task.isCancelled {
            let wait = Double.random(in: 3...6)
            try? await Task.sleep(for: .seconds(wait), tolerance: .milliseconds(300))
            guard !Task.isCancelled, machine.state == .idle || machine.state == .peek else {
                continue
            }
            isBlinking = true
            try? await Task.sleep(for: .milliseconds(140))
            isBlinking = false
            guard machine.state == .idle, Int.random(in: 0..<3) == 0 else { continue }
            for _ in 0..<6 {
                try? await Task.sleep(for: .milliseconds(220))
                tailFrame += 1
            }
        }
    }
}
