//
//  ReactionStyle.swift
//  NotchButler
//
//  Created by 제옹(euijjang97) on 12/10/26.
//

import Foundation

/// 알림이 왔을 때 노치 아래에서 보여 주는 반응. 모두 노치 아래 머리 자리(peek 범위) 안에서 움직인다.
enum ReactionStyle: String, CaseIterable, Identifiable, Sendable {
    /// 고개를 내밀어 배너 쪽부터 두리번거린다(기본).
    case peek
    /// 동그란 눈과 `!` 로 놀라 노치 쪽으로 폴짝 뛴다.
    case jump
    /// 웃으며 한 손을 머리 옆으로 들어 흔든다.
    case wave
    /// 거꾸로 매달려 대롱대롱 흔들린다.
    case hang
    /// 편지를 입에 물고 나온다.
    case letter

    // MARK: - Property

    var id: String { rawValue }

    var title: String {
        switch self {
        case .peek: String(localized: "고개 내밀기")
        case .jump: String(localized: "깜짝 점프")
        case .wave: String(localized: "손 흔들기")
        case .hang: String(localized: "거꾸로 대롱")
        case .letter: String(localized: "편지 배달")
        }
    }

    /// 도움말·VoiceOver 힌트에 쓰는 한 줄 설명
    var summary: String {
        switch self {
        case .peek: String(localized: "노치 아래로 고개를 내밀고 두리번거려요")
        case .jump: String(localized: "느낌표와 함께 깜짝 놀라 폴짝 뛰어요")
        case .wave: String(localized: "웃으며 손을 들어 흔들어요")
        case .hang: String(localized: "노치에 거꾸로 매달려 대롱대롱 흔들려요")
        case .letter: String(localized: "편지를 입에 물고 배달 와요")
        }
    }

    /// 고르기 칸 미리보기에 그릴 대표 순간(알림 도착 뒤 경과 초)
    var previewMoment: TimeInterval {
        switch self {
        case .peek: 1.4
        case .jump: 1.25
        case .wave: 1.0
        case .hang: 1.2
        case .letter: 1.6
        }
    }
}
