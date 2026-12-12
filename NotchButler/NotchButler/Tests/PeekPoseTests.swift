//
//  PeekPoseTests.swift
//  NotchButlerTests
//
//  Created by 제옹(euijjang97) on 12/10/26.
//

import Foundation
import Testing
@testable import NotchButler

@Suite("PeekPose — peek·인사 키프레임 (미끄러짐·앞발·뿅·놀람·두리번·거두기)")
struct PeekPoseTests {

    /// 알림 peek(걸터앉은 자리에서 시작, 3초) 의 `elapsed` 초 시점 자세
    private func peek(at elapsed: TimeInterval, reduceMotion: Bool = false) -> PeekPose {
        PeekPose.make(
            elapsed: elapsed,
            remaining: ButlerStateMachine.peekDuration - elapsed,
            isGreeting: false,
            startsInNotch: false,
            reduceMotion: reduceMotion
        )
    }

    @Test("처음 0.25초는 걸터앉은 채 노치로 미끄러지고, 그다음 한 박자는 아무것도 안 보인다")
    func slidesThenPauses() {
        #expect(peek(at: 0.1).slide != nil)
        let gap = peek(at: 0.3)
        #expect(gap.slide == nil)
        #expect(gap.hiddenPawRows == PeekPose.hiddenPaw)
        #expect(gap.hiddenHeadRows == PixelSprite.peekHeight)
    }

    @Test("앞발이 먼저 한 줄 걸리고, 다 걸린 뒤 머리가 한 칸 더 내려왔다가 자리 잡는다")
    func pawsThenPop() {
        #expect(peek(at: 0.36).hiddenPawRows == 2)
        #expect(peek(at: 0.45).hiddenPawRows == 0)
        #expect(peek(at: 0.45).hiddenHeadRows == PixelSprite.peekHeight)
        let popRows = [0.52, 0.6, 0.7, 0.78].map { peek(at: $0).hiddenHeadRows }
        #expect(popRows == [9, 3, -1, 0])
    }

    @Test("핵심 컷 0.5초 동안 동그란 눈·! 를 보이고, 그때까지 깜빡이지 않는다")
    func surpriseHoldsWithoutBlink() {
        for elapsed in stride(from: 0.3, to: 1.33, by: 0.05) {
            #expect(!peek(at: elapsed).allowsBlink)
        }
        for elapsed in [0.84, 1.0, 1.3] {
            let pose = peek(at: elapsed)
            #expect(pose.face == .surprised)
            #expect(pose.showsExclamation)
            #expect(pose.hiddenHeadRows == 0)
        }
    }

    @Test("두리번은 배너가 뜨는 오른쪽부터 보고, 머리 전체가 시선 쪽으로 한 칸 옮겨 간다")
    func looksTowardBannerFirst() {
        let sequence = [1.4, 1.9, 2.1, 2.4].map { peek(at: $0) }
        #expect(sequence.map(\.face) == [.look(1), .look(0), .look(-1), .look(1)])
        #expect(sequence.map(\.headShift) == [1, 0, -1, 1])
        #expect(sequence.allSatisfy { $0.allowsBlink && !$0.showsExclamation })
    }

    @Test("끝나기 전 머리를 움찔(-1) 했다가 거두고, 마지막에 앞발을 거둔다")
    func retractsHeadThenPaws() {
        let head = [2.6, 2.7, 2.78].map { peek(at: $0).hiddenHeadRows }
        #expect(head == [-1, 7, PixelSprite.peekHeight])
        #expect(peek(at: 2.78).hiddenPawRows == 0)
        #expect(peek(at: 2.86).hiddenPawRows == 2)
        #expect(peek(at: 2.95).hiddenPawRows == PeekPose.hiddenPaw)
    }

    @Test("이미 노치 안에서 시작하면 미끄러지기를 건너뛴다")
    func skipsSlideWhenInNotch() {
        let pose = PeekPose.make(
            elapsed: 0, remaining: 3, isGreeting: false, startsInNotch: true, reduceMotion: false
        )
        #expect(pose.slide == nil)
    }

    @Test("동작 줄이기면 처음부터 다 내민 놀람 컷이고, 이후 오른쪽을 본 채 움직이지 않는다")
    func reduceMotionShowsStillPoses() {
        let first = peek(at: 0, reduceMotion: true)
        #expect(first.slide == nil)
        #expect(first.hiddenHeadRows == 0)
        #expect(first.hiddenPawRows == 0)
        #expect(first.face == .surprised)

        for elapsed in [0.6, 1.5, 2.95] {
            let pose = peek(at: elapsed, reduceMotion: true)
            #expect(pose.face == .look(1))
            #expect(pose.headShift == 0)
            #expect(pose.hiddenHeadRows == 0)
        }
    }

    @Test("인사는 노치 안에서 나와 웃으며 손을 흔든 뒤 반짝이는 눈으로 본다")
    func greetingWaves() {
        func greet(at elapsed: TimeInterval) -> PeekPose {
            PeekPose.make(
                elapsed: elapsed,
                remaining: ButlerStateMachine.peekDuration - elapsed,
                isGreeting: true,
                startsInNotch: true,
                reduceMotion: false
            )
        }
        #expect(greet(at: 0).slide == nil)
        // 0.58–1.92초: 웃는 얼굴, 0.17초마다 앞발을 뻗었다 내린다(4번).
        let waving = stride(from: 0.6, to: 1.9, by: 1.0 / 6).map { greet(at: $0) }
        #expect(waving.allSatisfy { $0.face == .smiling && !$0.showsExclamation })
        #expect(waving.filter(\.isReachingPaw).count == 4)
        #expect(greet(at: 2.2).face == .sparkle)
        #expect(!greet(at: 2.2).isReachingPaw)
        #expect([0.3, 1.0, 2.2].allSatisfy { !greet(at: $0).allowsBlink })
    }

    @Test("노치에 숨거나 앞발만 보이면 클릭을 통과시키고, 머리가 움직이면 함께 이동한다")
    func movingHitRect() {
        let start = Date(timeIntervalSinceReferenceDate: 0)
        var machine = ButlerStateMachine(now: start)
        let sitting = hitRect(machine, after: 0)
        machine.handle(.previewed, at: start)
        #expect(hitRect(machine, after: 0) == sitting)
        #expect(hitRect(machine, after: 0.1).width < sitting.width)
        for time in [0.3, 0.45, 2.78, 2.95] {
            #expect(hitRect(machine, after: time).isEmpty)
        }
        let head = hitRect(machine, after: 1)
        #expect(hitRect(machine, after: 1.4).minX == head.minX + 3)
        #expect(hitRect(machine, after: 1, style: .letter).height == head.height + 3)
        #expect(hitRect(machine, after: 1, style: .hang).height == head.height + 3)
        #expect(hitRect(machine, after: 1, paused: true).isEmpty)
        #expect(hitRect(machine, after: 0, reduced: true) == head)

        machine.handle(.clicked, at: start.addingTimeInterval(1))
        #expect(hitRect(machine, after: 0).minX == head.minX - 3)
        #expect(hitRect(machine, after: 1.45).isEmpty)
        machine.handle(.tick(idleSeconds: 0), at: start.addingTimeInterval(3))
        #expect(hitRect(machine, after: 0).isEmpty)
        #expect(hitRect(machine, after: 0.25) == sitting)
        #expect(hitRect(machine, after: 0, reduced: true) == sitting)
    }

    @Test("앉은 채 찌르면 클릭 영역도 함께 뛰고 동작 줄이기에서는 제자리에 남는다")
    func sittingPoke() {
        let start = Date(timeIntervalSinceReferenceDate: 0)
        var machine = ButlerStateMachine(now: start)
        let sitting = hitRect(machine, after: 0)
        machine.handle(.clicked, at: start)
        #expect(hitRect(machine, after: 0) == sitting.offsetBy(dx: -2, dy: -2))
        #expect(hitRect(machine, after: 0, reduced: true) == sitting)
        machine.handle(.started, at: start)
        #expect(hitRect(machine, after: 0).isEmpty)
        #expect(!hitRect(machine, after: 1).isEmpty)
    }

    private func hitRect(
        _ machine: ButlerStateMachine,
        after elapsed: TimeInterval,
        style: ReactionStyle = .peek,
        paused: Bool = false,
        reduced: Bool = false
    ) -> CGRect {
        let art = ButlerCharacter.cat.art
        let scene = ButlerScene(
            machine: machine, isPaused: paused, isBlinking: false, tailFrame: 0,
            art: art, furColor: art.colors[0], reactionStyle: style, reduceMotion: reduced,
            layout: NotchLayout(
                notchRect: CGRect(x: 0, y: 0, width: 185, height: 33.5),
                isFakeNotch: false, pixel: 2
            )
        )
        return scene.frame(at: machine.enteredAt.addingTimeInterval(elapsed)).hitRect
    }
}
