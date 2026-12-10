//
//  ButlerStateMachineTests.swift
//  NotchButlerTests
//
//  Created by 제옹(euijjang97) on 12/10/26.
//

import Foundation
import Testing
@testable import NotchButler

@Suite("ButlerStateMachine — 상태 전이 (알림·클릭·유휴·입력 복귀)")
struct ButlerStateMachineTests {

    private let start = Date(timeIntervalSinceReferenceDate: 0)

    private func at(_ seconds: TimeInterval) -> Date {
        start.addingTimeInterval(seconds)
    }

    @Test("알림이 오면 peek 으로 들어가고 3초 뒤 idle 로 돌아온다")
    func notificationPeeksThenReturns() {
        var machine = ButlerStateMachine(now: start)

        machine.handle(.notificationArrived, at: at(1))
        #expect(machine.state == .peek)

        machine.handle(.tick(idleSeconds: 0), at: at(3.9))
        #expect(machine.state == .peek)

        machine.handle(.tick(idleSeconds: 0), at: at(4))
        #expect(machine.state == .idle)
        #expect(machine.previousState == .peek)
    }

    @Test("peek 중 알림이 또 오면 쌓지 않고 끝나는 시각만 늦춘다")
    func notificationExtendsPeek() {
        var machine = ButlerStateMachine(now: start)
        machine.handle(.notificationArrived, at: at(1))
        let enteredAt = machine.enteredAt

        machine.handle(.notificationArrived, at: at(3))

        #expect(machine.state == .peek)
        #expect(machine.enteredAt == enteredAt)
        #expect(machine.endsAt == at(6))
        machine.handle(.tick(idleSeconds: 0), at: at(5))
        #expect(machine.state == .peek)
        machine.handle(.tick(idleSeconds: 0), at: at(6))
        #expect(machine.state == .idle)
    }

    @Test("클릭하면 poke 가 되고 1.5초 뒤 idle 로 돌아온다", arguments: [false, true])
    func clickPokes(duringPeek: Bool) {
        var machine = ButlerStateMachine(now: start)
        if duringPeek {
            machine.handle(.notificationArrived, at: at(1))
        }

        machine.handle(.clicked, at: at(2))
        #expect(machine.state == .poke(fromPeek: duringPeek))

        machine.handle(.tick(idleSeconds: 0), at: at(3.4))
        #expect(machine.state == .poke(fromPeek: duringPeek))
        machine.handle(.tick(idleSeconds: 0), at: at(3.5))
        #expect(machine.state == .idle)
    }

    @Test("입력 없이 3분이 지나면 잠들고, 입력이 돌아오면 깬다")
    func sleepsAndWakes() {
        var machine = ButlerStateMachine(now: start)

        machine.handle(.tick(idleSeconds: 179.9), at: at(180))
        #expect(machine.state == .idle)

        machine.handle(.tick(idleSeconds: 180), at: at(181))
        #expect(machine.state == .sleep)
        #expect(machine.endsAt == nil)

        machine.handle(.tick(idleSeconds: 0.2), at: at(400))
        #expect(machine.state == .idle)
        #expect(machine.previousState == .sleep)
    }

    @Test("자는 중 알림이 오면 깨어 peek 한다")
    func notificationWakesFromSleep() {
        var machine = ButlerStateMachine(now: start)
        machine.handle(.tick(idleSeconds: 200), at: at(200))

        machine.handle(.notificationArrived, at: at(210))

        #expect(machine.state == .peek)
        // peek 이 끝나도 여전히 입력이 없으면 다시 잠든다.
        machine.handle(.tick(idleSeconds: 214), at: at(213))
        #expect(machine.state == .sleep)
    }

    @Test("peek 중에는 입력이 없어도 잠들지 않는다")
    func peekDoesNotSleep() {
        var machine = ButlerStateMachine(now: start)
        machine.handle(.notificationArrived, at: at(1))

        machine.handle(.tick(idleSeconds: 500), at: at(2))

        #expect(machine.state == .peek)
    }

    @Test("시작하면 노치 안에서 인사하고 peek 과 같은 3초 뒤 idle 로 돌아온다")
    func startGreets() {
        var machine = ButlerStateMachine(now: start)

        machine.handle(.started, at: at(0))
        #expect(machine.state == .greet)
        machine.handle(.tick(idleSeconds: 500), at: at(2.9))
        #expect(machine.state == .greet)

        machine.handle(.tick(idleSeconds: 0), at: at(3))
        #expect(machine.state == .idle)
        #expect(machine.previousState == .greet)
    }

    @Test("인사 중 알림이 오면 peek, 클릭하면 노치 자세 그대로 poke 한다")
    func greetingInterrupted() {
        var notified = ButlerStateMachine(now: start)
        notified.handle(.started, at: at(0))
        notified.handle(.notificationArrived, at: at(1))
        #expect(notified.state == .peek)
        #expect(notified.previousState == .greet)
        #expect(notified.endsAt == at(4))

        var clicked = ButlerStateMachine(now: start)
        clicked.handle(.started, at: at(0))
        clicked.handle(.clicked, at: at(1))
        #expect(clicked.state == .poke(fromPeek: true))
    }

    @Test("노치 안에 있는 상태는 peek·인사와 거기서 시작한 poke 뿐이다")
    func inNotchStates() {
        #expect(ButlerState.peek.isInNotch)
        #expect(ButlerState.greet.isInNotch)
        #expect(ButlerState.poke(fromPeek: true).isInNotch)
        #expect(!ButlerState.poke(fromPeek: false).isInNotch)
        #expect(!ButlerState.idle.isInNotch)
        #expect(!ButlerState.sleep.isInNotch)
    }
}
