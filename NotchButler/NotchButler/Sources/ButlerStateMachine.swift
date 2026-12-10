//
//  ButlerStateMachine.swift
//  NotchButler
//
//  Created by 제옹(euijjang97) on 12/10/26.
//

import Foundation

/// 고양이 집사의 상태
enum ButlerState: Equatable, Sendable {
    /// 노치 가장자리에 걸터앉아 있다.
    case idle
    /// 알림이 와서 노치 아래로 고개를 내밀고 두리번거린다.
    case peek
    /// 앱을 켜거나 다시 부르면 노치 안에서 나와 손을 흔들어 인사한다.
    case greet
    /// 클릭당해 놀란 뒤 하트를 띄운다. `fromPeek` 이면 내민 머리 자세 그대로 반응한다.
    case poke(fromPeek: Bool)
    /// 입력이 오래 없어서 존다.
    case sleep

    /// 고양이 몸이 노치 안에 들어가 머리만 내민 자세인지
    var isInNotch: Bool {
        self == .peek || self == .greet || self == .poke(fromPeek: true)
    }
}

/// 상태 전이 규칙. 시각을 인자로 받는 순수 로직이라 테스트에서 시간을 조작할 수 있다.
struct ButlerStateMachine: Equatable, Sendable {

    // MARK: - Property

    static let peekDuration: TimeInterval = 3
    static let pokeDuration: TimeInterval = 1.5
    /// 이 시간 동안 키보드·마우스 입력이 없으면 존다.
    static let sleepDelay: TimeInterval = 180

    enum Event: Equatable, Sendable {
        case notificationArrived
        /// 설정 패널에서 알림 반응 예시를 눌렀다. 진행 중이어도 처음부터 다시 보여 준다.
        case previewed
        /// 실행·다시 부르기 직후 한 번
        case started
        case clicked
        /// 주기 점검. `idleSeconds` 는 마지막 사용자 입력 뒤 지난 시간이다.
        case tick(idleSeconds: TimeInterval)
    }

    private(set) var state: ButlerState = .idle
    /// 직전 상태 — 화면에서 들어오는 동작(노치에서 미끄러져 나오기 등)을 고를 때 쓴다.
    private(set) var previousState: ButlerState = .idle
    private(set) var enteredAt: Date
    /// peek·poke 가 끝나는 시각. idle·sleep 은 끝이 없다.
    private(set) var endsAt: Date?

    init(now: Date = .now) {
        enteredAt = now
    }

    // MARK: - Function

    mutating func handle(_ event: Event, at now: Date) {
        switch event {
        case .notificationArrived:
            if state == .peek {
                // 이미 내다보는 중이면 쌓지 않고 시간만 연장한다.
                endsAt = now.addingTimeInterval(Self.peekDuration)
            } else {
                enter(.peek, at: now, duration: Self.peekDuration)
            }
        case .previewed:
            enter(.peek, at: now, duration: Self.peekDuration)
        case .started:
            enter(.greet, at: now, duration: Self.peekDuration)
        case .clicked:
            enter(.poke(fromPeek: state.isInNotch), at: now, duration: Self.pokeDuration)
        case .tick(let idleSeconds):
            if let endsAt, now >= endsAt {
                enter(.idle, at: now, duration: nil)
            }
            if state == .idle, idleSeconds >= Self.sleepDelay {
                enter(.sleep, at: now, duration: nil)
            } else if state == .sleep, idleSeconds < Self.sleepDelay {
                enter(.idle, at: now, duration: nil)
            }
        }
    }

    private mutating func enter(_ next: ButlerState, at now: Date, duration: TimeInterval?) {
        previousState = state
        state = next
        enteredAt = now
        endsAt = duration.map { now.addingTimeInterval($0) }
    }
}
