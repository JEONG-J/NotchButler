//
//  ReactionStyleTests.swift
//  NotchButlerTests
//
//  Created by 제옹(euijjang97) on 12/10/26.
//

import Foundation
import Testing
@testable import NotchButler

@Suite("알림 반응 스타일 — 스타일별 키프레임·예시 재생·편지 그리드·저장")
struct ReactionStyleTests {

    /// 알림 반응 `style` 의 `elapsed` 초 시점 자세(걸터앉은 자리에서 시작, 3초)
    private func pose(
        _ style: ReactionStyle,
        at elapsed: TimeInterval,
        reduceMotion: Bool = false
    ) -> PeekPose {
        PeekPose.make(
            elapsed: elapsed,
            remaining: ButlerStateMachine.peekDuration - elapsed,
            isGreeting: false,
            style: style,
            startsInNotch: false,
            reduceMotion: reduceMotion
        )
    }

    /// 핵심 컷(0.83초)부터 거두기 전(2.5초)까지 12fps 로 뽑은 시각
    private let actionMoments = stride(from: 0.84, to: 2.5, by: 1.0 / 12).map { $0 }

    @Test("깜짝 점프는 놀란 얼굴로 노치 쪽으로 뛰었다 내려앉기를 되풀이한다")
    func jumpHops() {
        let rows = actionMoments.map { pose(.jump, at: $0).hiddenHeadRows }
        #expect(rows.contains(3))
        #expect(rows.contains(-1))
        #expect(rows.allSatisfy { (-1...3).contains($0) })
        #expect(actionMoments.allSatisfy { pose(.jump, at: $0).face == .surprised })
    }

    @Test("손 흔들기는 머리 옆으로 든 앞발을 0·1칸 번갈아 벌린다")
    func waveRaisesPaw() {
        let paws = Set(actionMoments.compactMap { pose(.wave, at: $0).raisedPaw })
        #expect(paws == [0, 1])
        #expect(pose(.wave, at: 0.5).raisedPaw == nil)
    }

    @Test("거꾸로 대롱은 뒤집힌 머리가 한 칸 더 내려와 자리 잡고 좌우로 흔들린다")
    func hangRestsLower() {
        let resting = pose(.hang, at: 1.0)
        #expect(resting.isUpsideDown)
        #expect(resting.hiddenHeadRows == -1)
        let shifts = Set(actionMoments.map { pose(.hang, at: $0).headShift })
        #expect(shifts == [-1, 0, 1])
    }

    @Test("편지 배달은 편지를 문 채로 오른쪽을 본 뒤 반짝 눈이 된다")
    func letterHeld() {
        #expect(pose(.letter, at: 1.0).holdsLetter)
        #expect(pose(.letter, at: 1.0).face == .look(1))
        #expect(pose(.letter, at: 2.0).face == .sparkle)
        #expect(!pose(.peek, at: 1.0).holdsLetter)
    }

    @Test("동작 줄이기면 점프·흔들림·앞발 벌리기 없이 한 자세로 보여 준다")
    func reduceMotionHolds() {
        let moments = actionMoments
        #expect(moments.allSatisfy { pose(.jump, at: $0, reduceMotion: true).hiddenHeadRows == 0 })
        #expect(moments.allSatisfy { pose(.wave, at: $0, reduceMotion: true).raisedPaw == 0 })
        #expect(moments.allSatisfy { pose(.hang, at: $0, reduceMotion: true).headShift == 0 })
    }

    @Test("모든 스타일이 끝날 때는 앞발을 거두고 머리를 노치 안으로 넣는다", arguments: ReactionStyle.allCases)
    func retracts(style: ReactionStyle) {
        let last = pose(style, at: ButlerStateMachine.peekDuration - 0.05)
        #expect(last.hiddenHeadRows == PixelSprite.peekHeight)
        #expect(last.raisedPaw == nil)
    }

    @Test("예시는 peek 중이어도 처음부터 다시 3초를 재생한다")
    func previewRestarts() {
        let start = Date(timeIntervalSinceReferenceDate: 0)
        var machine = ButlerStateMachine(now: start)
        machine.handle(.previewed, at: start.addingTimeInterval(1))
        #expect(machine.state == .peek)
        machine.handle(.previewed, at: start.addingTimeInterval(3))
        machine.handle(.tick(idleSeconds: 0), at: start.addingTimeInterval(5.9))
        #expect(machine.state == .peek)
        machine.handle(.tick(idleSeconds: 0), at: start.addingTimeInterval(6))
        #expect(machine.state == .idle)
    }

    @Test("편지를 문 머리는 한 줄 길어지고 팔레트 글자만 쓴다", arguments: ButlerCharacter.allCases)
    func letterGrid(character: ButlerCharacter) {
        let head = PixelSprite.peek(character.art, eyes: .open(look: 0), mouthOpen: false)
        let holding = PixelSprite.holdingLetter(head)
        #expect(holding.count == PixelSprite.peekHeight + 1)
        #expect(holding.allSatisfy { $0.count == PixelSprite.peekWidth })
        #expect(holding.allSatisfy { $0.allSatisfy(PixelSprite.symbols.contains) })
        #expect(PixelSprite.raisedPaw(character.art).count == character.art.paw.count + 2)
    }

    @Test("고른 반응은 저장돼 다음 실행에도 남고, 처음에는 고개 내밀기다")
    @MainActor
    func persists() throws {
        let suiteName = "notchbutler.tests.reaction"
        let defaults = try #require(UserDefaults(suiteName: suiteName))
        defaults.removePersistentDomain(forName: suiteName)
        defer { defaults.removePersistentDomain(forName: suiteName) }

        #expect(ButlerModel(defaults: defaults).reactionStyle == .peek)
        defaults.set(ReactionStyle.hang.rawValue, forKey: ButlerModel.reactionStyleKey)
        #expect(ButlerModel(
            defaults: defaults, store: Store(ownedProductIDs: [Store.passProductID])
        ).reactionStyle == .hang)
    }
}
