//
//  ButlerView.swift
//  NotchButler
//
//  Created by 제옹(euijjang97) on 12/10/26.
//

import SwiftUI

/// 노치 오버레이 창의 내용. 상태와 경과 시간으로 매 프레임을 그린다.
struct ButlerView: View {

    // MARK: - Property

    let model: ButlerModel
    let layout: NotchLayout
    let onHitRectChange: (CGRect) -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    // MARK: - Body

    var body: some View {
        // 관찰 값은 body 에서 읽어야 바뀔 때 다시 그려진다(Canvas 클로저 안에서 읽으면 추적되지 않는다).
        let scene = ButlerScene(
            machine: model.machine,
            isPaused: model.isPaused,
            isBlinking: model.isBlinking,
            tailFrame: reduceMotion ? 0 : model.tailFrame,
            art: model.character.art,
            furColor: model.furColor,
            reactionStyle: model.reactionStyle,
            reduceMotion: reduceMotion,
            layout: layout
        )
        TimelineView(
            .animation(
                minimumInterval: Constants.frameInterval(for: scene.machine.state),
                paused: model.isClockPaused
            )
        ) { timeline in
            let frame = scene.frame(at: timeline.date)
            Canvas { context, size in
                scene.draw(in: &context, size: size, frame: frame)
            }
            .onChange(of: frame.hitRect, initial: true) { _, rect in
                onHitRectChange(rect)
            }
        }
        .frame(width: layout.panelFrame.width, height: layout.panelFrame.height)
        .accessibilityHidden(true)
    }
}

fileprivate enum Constants {
    /// 놀람 표정을 보여 주는 시간. 나머지 poke 시간은 하트다.
    static let surpriseDuration: TimeInterval = 0.5
    /// 놀랄 때 좌우로 떠는 칸(프레임마다). 점프만으로는 잘 안 보여 덧붙인다.
    static let shakeOffsets = [-1, 1, -1, 1, 0, 0]
    /// 하트가 떠오르는 칸 수. 내민 머리 옆 하트가 노치 아래 변에 닿지 않는 높이다.
    static let heartRiseRows: CGFloat = 4
    static let zzzStepDuration: TimeInterval = 0.8

    static func frameInterval(for state: ButlerState) -> Double {
        // zZ 는 0.8초마다 바뀌므로 수면 중 시계도 그 간격이면 충분하다.
        state == .sleep ? zzzStepDuration : PeekPose.frame
    }
}

/// peek·인사 한 프레임의 자세. 경과·남은 시간만으로 정하는 순수 계산이라 테스트한다.
///
/// 시간표(12fps, `t` 는 노치로 미끄러지기 시작한 때부터)
/// ① 0–0.25 걸터앉은 채 노치로 미끄러짐 ② 뜸 ③ 0.33–0.5 앞발이 노치 아래 변에 걸림
/// ④ 0.5–0.83 머리가 튀어나옴(숨은 행 13→9→3→-1→0) ⑤ 0.83– 반응 스타일별 핵심 동작
/// (인사는 웃으며 손 흔들기) ⑦ 남은 0.42초 머리 거두기(-1→7→13) ⑧ 남은 0.17초 앞발 거두기
struct PeekPose: Equatable {

    // MARK: - Property

    enum Face: Equatable {
        /// 뜬 눈. -1 왼쪽, 0 가운데, 1 오른쪽
        case look(Int)
        case surprised
        /// 눈 감고 입 벌려 웃는 얼굴(인사)
        case smiling
        case sparkle
    }

    static let frame: TimeInterval = 1.0 / 12
    /// 앞발 그리드는 4행이고 0행이 노치 안이라, 3행 이상 숨으면 보이지 않는다.
    static let hiddenPaw = 3
    /// 깜짝 점프 한 번(프레임마다 숨은 머리 행) — 살짝 웅크렸다 노치 쪽으로 뛰고 내려앉는다.
    static let jumpRows = [0, -1, 1, 3, 3, 1, 0, -1, 0, 0]
    /// 거꾸로 매달린 머리의 좌우 흔들림(0.17초마다 칸)
    static let swingShifts = [0, 1, 1, 0, -1, -1]

    /// 걸터앉은 채 노치로 미끄러지는 진행률(0...1). `nil` 이면 노치 아래로 머리를 내민 자세다.
    var slide: CGFloat?
    /// 노치 안에 숨은 머리 행 수. 0 이면 다 내밀었고 -1 이면 한 칸 더 내려온 순간이다.
    var hiddenHeadRows = PixelSprite.peekHeight
    var hiddenPawRows = hiddenPaw
    var face = Face.look(0)
    /// 두리번할 때 머리 전체를 옮기는 칸 수
    var headShift = 0
    var showsExclamation = false
    var isReachingPaw = false
    /// 머리 옆으로 든 오른 앞발이 바깥으로 벌어진 칸(0·1). `nil` 이면 평소처럼 노치에 걸친다.
    var raisedPaw: Int?
    /// 거꾸로 매달린 머리(나비넥타이가 위)
    var isUpsideDown = false
    var holdsLetter = false
    /// 핵심 컷(놀람) 전후로는 평소 깜빡임을 막는다.
    var allowsBlink = false

    // MARK: - Function

    static func make(
        elapsed: TimeInterval,
        remaining: TimeInterval,
        isGreeting: Bool,
        style: ReactionStyle = .peek,
        startsInNotch: Bool,
        reduceMotion: Bool
    ) -> PeekPose {
        var pose = PeekPose()
        let reaction: ReactionStyle? = isGreeting ? nil : style
        // 동작 줄이기면 앞발·머리가 한 번에 나와 핵심 컷부터 보여 준다.
        let skipped = reduceMotion ? frames(10) : startsInNotch ? frames(3) : 0
        let time = elapsed + skipped
        if time < frames(3) {
            let linear = time / frames(3)
            pose.slide = CGFloat(1 - (1 - linear) * (1 - linear))
            return pose
        }
        pose.hiddenPawRows = time < frames(4) ? hiddenPaw : time < frames(5) ? 2 : 0
        pose.isUpsideDown = reaction == .hang
        pose.holdsLetter = reaction == .letter
        // 거꾸로 매달리면 맨 윗줄이 나비넥타이라 한 칸 더 내려와 자리 잡는다.
        let rest = reaction == .hang ? -1 : 0
        if time >= frames(6) {
            let popRows = [9, 3, rest - 1, rest]
            let step = Int((time - frames(6)) * 12)
            pose.hiddenHeadRows = step < popRows.count ? popRows[step] : rest
        }

        // 핵심 컷이 시작된 뒤 경과 시간
        let action = time - frames(10)
        switch reaction {
        case nil:
            if action >= frames(16) {
                pose.face = .sparkle
            } else if action >= 0 {
                pose.face = .smiling
                // 0.17초마다 평소 앞발과 뻗은 앞발을 번갈아(손 흔들기 4번)
                pose.isReachingPaw = !reduceMotion && Int(action * 6) % 2 == 1
            }
        case .peek:
            if action >= frames(6) {
                let look = reduceMotion ? 1 : lookDirection(after: action - frames(6))
                pose.face = .look(look)
                pose.headShift = reduceMotion ? 0 : look
                pose.allowsBlink = true
            } else if action >= 0 {
                pose.face = .surprised
                pose.showsExclamation = true
            }
        case .jump:
            if action >= 0 {
                pose.face = .surprised
                pose.showsExclamation = true
                if !reduceMotion {
                    pose.hiddenHeadRows = jumpRows[Int(action * 12) % jumpRows.count]
                }
            }
        case .wave:
            if action >= 0 {
                pose.face = action < frames(16) ? .smiling : .sparkle
                pose.raisedPaw = reduceMotion ? 0 : Int(action * 6) % 2
            }
        case .hang:
            if action >= frames(6) {
                pose.face = .smiling
                if !reduceMotion {
                    pose.headShift = swingShifts[Int((action - frames(6)) * 6) % swingShifts.count]
                }
            } else if action >= 0 {
                pose.face = .look(0)
            }
        case .letter:
            if action >= frames(8) {
                pose.face = .sparkle
            } else if action >= 0 {
                // 배너가 뜨는 오른쪽을 보며 편지를 내민다.
                pose.face = .look(1)
            }
        }

        if !reduceMotion, let retract = retracting(remaining: remaining) {
            pose.hiddenHeadRows = retract.head
            pose.hiddenPawRows = retract.paw
            pose.raisedPaw = nil
        }
        return pose
    }

    /// 끝나기 직전 머리·앞발을 거두는 단계. 아직 거둘 때가 아니면 `nil`.
    static func retracting(remaining: TimeInterval) -> (head: Int, paw: Int)? {
        if remaining < frames(2) {
            return (PixelSprite.peekHeight, remaining < frames(1) ? hiddenPaw : 2)
        }
        if remaining < frames(5) {
            let step = min(Int((frames(5) - remaining) * 12), 2)
            return ([-1, 7, PixelSprite.peekHeight][step], 0)
        }
        return nil
    }

    /// 배너가 뜨는 오른쪽 0.5초 → 가운데 → 왼쪽 → 오른쪽. 연장되면 0.375초씩 계속 둘러본다.
    private static func lookDirection(after time: TimeInterval) -> Int {
        if time < 0.5 { return 1 }
        if time < 0.75 { return 0 }
        if time < 1 { return -1 }
        return [1, 0, -1, 0][Int((time - 1) / 0.375) % 4]
    }

    private static func frames(_ count: Int) -> TimeInterval {
        Double(count) * frame
    }
}

/// 한 프레임을 그리는 데 필요한 값 묶음. 패널의 알림 반응 미리보기도 같은 그리기를 쓴다.
struct ButlerScene {

    // MARK: - Property

    let machine: ButlerStateMachine
    let isPaused: Bool
    let isBlinking: Bool
    let tailFrame: Int
    let art: CharacterArt
    let furColor: FurColor
    let reactionStyle: ReactionStyle
    let reduceMotion: Bool
    let layout: NotchLayout

    // MARK: - Function

    /// 같은 시점의 배치를 그리기와 입력 처리에 함께 쓴다.
    struct Frame {
        let hitRect: CGRect
        let draw: (inout GraphicsContext) -> Void
    }

    func draw(in context: inout GraphicsContext, size: CGSize, now: Date) {
        draw(in: &context, size: size, frame: frame(at: now))
    }

    func draw(in context: inout GraphicsContext, size: CGSize, frame: Frame) {
        // 숨긴 동안에는 패널에서 누른 알림 반응 예시(peek)만 그린다.
        guard !isPaused || machine.state == .peek else { return }
        let notch = layout.notchInPanel
        if layout.isFakeNotch {
            let pill = Path(roundedRect: notch, cornerRadius: notch.height / 2)
            context.fill(pill, with: .color(.black))
        }
        // 노치 안은 실제 화면에 픽셀이 없다. 화면 녹화에서도 똑같이 보이도록 노치 영역을 잘라 낸다.
        var visible = Path(CGRect(origin: .zero, size: size))
        visible.addRect(notch)
        context.clip(to: visible, style: FillStyle(eoFill: true))

        frame.draw(&context)
    }

    func frame(at now: Date) -> Frame {
        let elapsed = max(0, now.timeIntervalSince(machine.enteredAt))
        let remaining = machine.endsAt.map { $0.timeIntervalSince(now) } ?? 0
        switch machine.state {
        case .idle:
            // 노치 안에 있다가 돌아왔으면 노치에서 미끄러져 나온다.
            let linear = min(elapsed / (PeekPose.frame * 3), 1)
            let slide = machine.previousState.isInNotch && !reduceMotion
                ? CGFloat((1 - linear) * (1 - linear)) : 0
            let body = layout.sitting(slide: slide)
            return Frame(hitRect: isPaused ? .null : body.hitRect) { context in
                drawIdle(at: body.origin, sliding: slide > 0, in: &context)
            }
        case .peek, .greet:
            let isGreeting = machine.state == .greet
            let pose = PeekPose.make(
                elapsed: elapsed,
                remaining: remaining,
                isGreeting: isGreeting,
                style: reactionStyle,
                // 숨긴 동안의 예시는 걸터앉은 모습 없이 노치 안에서 바로 나온다.
                startsInNotch: isGreeting || isPaused || machine.previousState.isInNotch,
                reduceMotion: reduceMotion
            )
            let placement = pose.slide.map { layout.sitting(slide: $0) } ?? layout.peeking(
                hiddenRows: pose.hiddenHeadRows,
                shift: pose.headShift,
                holdsLetter: pose.holdsLetter
            )
            return Frame(hitRect: isPaused ? .null : placement.hitRect) { context in
                drawPeek(pose, at: placement.origin, in: &context)
            }
        case .poke(let fromPeek):
            let surprised = elapsed < Constants.surpriseDuration
            let offsets = Constants.shakeOffsets
            let shake = surprised && !reduceMotion
                ? offsets[min(Int(elapsed / PeekPose.frame), offsets.count - 1)] : 0
            let retract = reduceMotion ? nil : PeekPose.retracting(remaining: remaining)
            let hop: CGFloat = !reduceMotion && elapsed < 0.15 ? -layout.pixel : 0
            let placement = fromPeek
                ? layout.peeking(hiddenRows: retract?.head ?? 0, shift: shake)
                : layout.sitting(lift: hop, shift: shake)
            return Frame(hitRect: isPaused ? .null : placement.hitRect) { context in
                drawPoke(
                    at: placement.origin, elapsed: elapsed, hiddenPawRows: retract?.paw ?? 0,
                    fromPeek: fromPeek, in: &context
                )
            }
        case .sleep:
            let body = layout.sitting()
            return Frame(hitRect: isPaused ? .null : body.hitRect) { context in
                drawSleep(at: body.origin, elapsed: elapsed, in: &context)
            }
        }
    }

    private func drawIdle(at origin: CGPoint, sliding: Bool, in context: inout GraphicsContext) {
        let sprite = PixelSprite.sitting(
            art,
            eyes: isBlinking ? .closed : .open(look: 0),
            tailFrame: tailFrame,
            mouthOpen: false
        )
        drawSitting(sprite, at: origin, sliding: sliding, in: &context)
    }

    private func drawPeek(
        _ pose: PeekPose, at origin: CGPoint, in context: inout GraphicsContext
    ) {
        if let slide = pose.slide {
            let sprite = PixelSprite.sitting(
                art, eyes: .open(look: 1), tailFrame: 0, mouthOpen: false
            )
            drawSitting(sprite, at: origin, sliding: slide > 0, in: &context)
            return
        }
        let eyes: PixelSprite.Eyes
        let mouthOpen: Bool
        switch pose.face {
        case .look(let look):
            eyes = isBlinking && pose.allowsBlink ? .closed : .open(look: look)
            mouthOpen = false
        case .surprised:
            (eyes, mouthOpen) = (.surprised, true)
        case .smiling:
            (eyes, mouthOpen) = (.closed, true)
        case .sparkle:
            (eyes, mouthOpen) = (.sparkle, false)
        }
        drawPaws(
            hiddenRows: pose.hiddenPawRows,
            reaching: pose.isReachingPaw,
            raised: pose.raisedPaw,
            in: &context
        )
        var sprite = PixelSprite.peek(art, eyes: eyes, mouthOpen: mouthOpen)
        if pose.holdsLetter {
            sprite = PixelSprite.holdingLetter(sprite)
        }
        if pose.isUpsideDown {
            sprite.reverse()
        }
        PixelSprite.draw(sprite, at: origin, pixel: layout.peekPixel, fur: furColor, in: &context)
        if pose.showsExclamation {
            drawExclamation(rightOf: origin, in: &context)
        }
    }

    private func drawPoke(
        at origin: CGPoint,
        elapsed: TimeInterval,
        hiddenPawRows: Int,
        fromPeek: Bool,
        in context: inout GraphicsContext
    ) {
        let surprised = elapsed < Constants.surpriseDuration
        let eyes: PixelSprite.Eyes = surprised ? .surprised : .closed
        let pixel: CGFloat
        // 하트를 띄우는 기준 — 떨기·거두기와 상관없이 제자리 머리의 좌상단
        let headOrigin: CGPoint
        if fromPeek {
            pixel = layout.peekPixel
            drawPaws(hiddenRows: hiddenPawRows, reaching: false, raised: nil, in: &context)
            let sprite = PixelSprite.peek(art, eyes: eyes, mouthOpen: surprised)
            PixelSprite.draw(sprite, at: origin, pixel: pixel, fur: furColor, in: &context)
            if surprised {
                drawExclamation(rightOf: origin, in: &context)
                return
            }
            headOrigin = layout.peekOrigin
        } else {
            pixel = layout.pixel
            let sprite = PixelSprite.sitting(
                art, eyes: eyes, tailFrame: 0, mouthOpen: surprised
            )
            drawSitting(sprite, at: origin, in: &context)
            headOrigin = CGPoint(
                x: layout.sittingOrigin.x + CGFloat(PixelSprite.tailColumns) * pixel,
                y: layout.sittingOrigin.y
            )
            // 머리 위는 화면 끝이라 걸터앉은 자세의 기호는 머리 왼쪽에 띄운다.
            if surprised {
                let mark = CGPoint(x: headOrigin.x - 5 * pixel, y: headOrigin.y + 3 * pixel)
                PixelSprite.draw(
                    PixelSprite.exclamation, at: mark, pixel: pixel, fur: furColor, in: &context
                )
                return
            }
        }
        let heartTime = elapsed - Constants.surpriseDuration
        let heartLength = ButlerStateMachine.pokeDuration - Constants.surpriseDuration
        let riseRows = reduceMotion ? 0 : CGFloat(heartTime / heartLength) * Constants.heartRiseRows
        let fade = reduceMotion ? 1 : min(1, (heartLength - heartTime) / 0.3)
        // 내민 머리 왼쪽에는 앞발이 있어 두 칸 더 비켜 띄운다.
        let heartColumn: CGFloat = fromPeek ? -11 : -9
        let heartOrigin = CGPoint(
            x: headOrigin.x + heartColumn * pixel,
            y: headOrigin.y + (5 - riseRows.rounded()) * pixel
        )
        PixelSprite.draw(
            PixelSprite.heart,
            at: heartOrigin,
            pixel: pixel,
            fur: furColor,
            opacity: max(0, fade),
            in: &context
        )
    }

    private func drawSleep(
        at origin: CGPoint, elapsed: TimeInterval, in context: inout GraphicsContext
    ) {
        let pixel = layout.pixel
        let sprite = PixelSprite.sitting(art, eyes: .closed, tailFrame: 0, mouthOpen: false)
        drawSitting(sprite, at: origin, in: &context)
        let showsBigZ = reduceMotion || Int(elapsed / Constants.zzzStepDuration) % 2 == 1
        let smallZ = CGPoint(x: origin.x - 1 * pixel, y: origin.y + 6 * pixel)
        PixelSprite.draw(PixelSprite.smallZ, at: smallZ, pixel: pixel, fur: furColor, in: &context)
        if showsBigZ {
            let bigZ = CGPoint(x: origin.x - 6 * pixel, y: origin.y + 1 * pixel)
            PixelSprite.draw(PixelSprite.bigZ, at: bigZ, pixel: pixel, fur: furColor, in: &context)
        }
    }

    private func drawSitting(
        _ sprite: PixelSprite.Grid,
        at origin: CGPoint,
        sliding: Bool = false,
        in context: inout GraphicsContext
    ) {
        let pixel = layout.pixel
        guard sliding else {
            PixelSprite.draw(sprite, at: origin, pixel: pixel, fur: furColor, in: &context)
            return
        }
        // 미끄러지는 동안 노치 왼쪽 변을 아래로 연장한 선의 오른쪽을 잘라
        // 다리·꼬리도 노치 "문" 으로 같이 사라지게 한다.
        var doorway = context
        doorway.clip(to: Path(layout.doorway))
        PixelSprite.draw(sprite, at: origin, pixel: pixel, fur: furColor, in: &doorway)
    }

    /// 노치 아래 변에 걸친 앞발 두 개. `hiddenRows` 만큼 노치 안으로 올라가 있다.
    /// `raised` 가 있으면 오른발은 머리 옆으로 들어 흔든다(칸만큼 바깥·위로).
    private func drawPaws(
        hiddenRows: Int,
        reaching: Bool,
        raised: Int?,
        in context: inout GraphicsContext
    ) {
        guard hiddenRows < PeekPose.hiddenPaw else { return }
        let pixel = layout.peekPixel
        let origin = layout.peekOrigin
        let top = origin.y - CGFloat(hiddenRows) * pixel
        let left = CGPoint(x: origin.x - 4 * pixel, y: top)
        PixelSprite.draw(PixelSprite.paw(art), at: left, pixel: pixel, fur: furColor, in: &context)
        if let raised {
            let lifted = CGPoint(
                x: origin.x + CGFloat(PixelSprite.peekWidth + raised) * pixel,
                y: origin.y + CGFloat(4 - raised) * pixel
            )
            let paw = PixelSprite.raisedPaw(art)
            PixelSprite.draw(paw, at: lifted, pixel: pixel, fur: furColor, in: &context)
            return
        }
        // 손을 흔들 때는 오른발을 한 칸 바깥으로 뻗는다.
        let right = CGPoint(
            x: origin.x + CGFloat(PixelSprite.peekWidth + (reaching ? 1 : 0)) * pixel,
            y: top
        )
        let paw = reaching ? PixelSprite.reachingPaw(art) : PixelSprite.paw(art)
        PixelSprite.draw(paw, at: right, pixel: pixel, fur: furColor, in: &context)
    }

    /// 내민 머리 오른쪽(알림 배너가 뜨는 쪽) 17열·5행에 `!` 를 띄운다.
    private func drawExclamation(rightOf head: CGPoint, in context: inout GraphicsContext) {
        let pixel = layout.peekPixel
        let mark = CGPoint(x: head.x + 17 * pixel, y: head.y + 5 * pixel)
        PixelSprite.draw(
            PixelSprite.exclamation, at: mark, pixel: pixel, fur: furColor, in: &context
        )
    }
}
