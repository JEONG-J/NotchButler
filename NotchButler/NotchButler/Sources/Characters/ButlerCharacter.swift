//
//  ButlerCharacter.swift
//  NotchButler
//
//  Created by 제옹(euijjang97) on 12/10/26.
//

import SwiftUI

/// 노치에 사는 집사 캐릭터. 그림·색은 캐릭터마다 `CharacterArt` 데이터로 두고 그리기·움직임은 공유한다.
enum ButlerCharacter: String, CaseIterable, Identifiable, Sendable {
    case cat
    case shiba
    case rabbit
    case hamster
    case penguin
    case panda
    case tiger
    case fox
    case bear
    case koala
    case pig
    case frog
    case chick
    case owl
    case raccoon
    case sheep
    case unicorn
    case dragon

    // MARK: - Property

    var id: String { rawValue }

    var name: String {
        switch self {
        case .cat: String(localized: "고양이")
        case .shiba: String(localized: "시바")
        case .rabbit: String(localized: "토끼")
        case .hamster: String(localized: "햄스터")
        case .penguin: String(localized: "펭귄")
        case .panda: String(localized: "판다")
        case .tiger: String(localized: "호랑이")
        case .fox: String(localized: "여우")
        case .bear: String(localized: "곰")
        case .koala: String(localized: "코알라")
        case .pig: String(localized: "돼지")
        case .frog: String(localized: "개구리")
        case .chick: String(localized: "병아리")
        case .owl: String(localized: "부엉이")
        case .raccoon: String(localized: "너구리")
        case .sheep: String(localized: "양")
        case .unicorn: String(localized: "유니콘")
        case .dragon: String(localized: "아기 용")
        }
    }

    /// 한 줄 성격 소개
    var introduction: String {
        switch self {
        case .cat: String(localized: "새침해 보여도 알림은 꼭 챙겨요")
        case .shiba: String(localized: "알림이 오면 꼬리부터 반가워해요")
        case .rabbit: String(localized: "긴 귀로 알림을 제일 먼저 들어요")
        case .hamster: String(localized: "볼 가득 알림을 모아 와요")
        case .penguin: String(localized: "턱시도가 원래 옷인 정통 집사")
        case .panda: String(localized: "느긋하다가도 알림엔 벌떡 일어나요")
        case .tiger: String(localized: "어흥! 알림이 오면 씩씩하게 알려 줘요")
        case .fox: String(localized: "눈치 빠르게 알림을 먼저 알아채요")
        case .bear: String(localized: "듬직하게 앉아 알림을 지켜요")
        case .koala: String(localized: "졸다가도 알림 소리엔 눈을 떠요")
        case .pig: String(localized: "킁킁, 알림 냄새를 제일 잘 맡아요")
        case .frog: String(localized: "개굴! 큰 눈으로 알림을 먼저 봐요")
        case .chick: String(localized: "삐약! 작지만 알림은 크게 알려요")
        case .owl: String(localized: "밤늦은 알림도 놓치지 않아요")
        case .raccoon: String(localized: "눈가 가면을 쓴 야무진 집사")
        case .sheep: String(localized: "폭신한 털 속에 알림을 모아 둬요")
        case .unicorn: String(localized: "반짝이는 뿔로 알림을 가리켜요")
        case .dragon: String(localized: "아직 불은 못 뿜어도 알림은 꼭 챙겨요")
        }
    }

    /// 메뉴바 아이콘 SF Symbol(macOS 14 에 있는 것만). `nil` 이면 머리 픽셀로 그린다.
    var symbolName: String? {
        switch self {
        case .cat: "cat"
        case .shiba: "dog"
        case .rabbit: "hare"
        case .hamster: nil
        case .penguin: "bird"
        case .panda: "teddybear"
        case .tiger, .fox, .bear, .koala, .pig, .frog, .chick, .owl, .raccoon, .sheep,
             .unicorn, .dragon:
            nil
        }
    }

    var art: CharacterArt {
        switch self {
        case .cat: .cat
        case .shiba: .shiba
        case .rabbit: .rabbit
        case .hamster: .hamster
        case .penguin: .penguin
        case .panda: .panda
        case .tiger: .tiger
        case .fox: .fox
        case .bear: .bear
        case .koala: .koala
        case .pig: .pig
        case .frog: .frog
        case .chick: .chick
        case .owl: .owl
        case .raccoon: .raccoon
        case .sheep: .sheep
        case .unicorn: .unicorn
        case .dragon: .dragon
        }
    }
}

/// 털색(깃털색) 팔레트. 그리드의 `K`·`F`·`D`·`M` 만 바꾸고 나비넥타이·눈·분홍은 공통이다.
struct FurColor: Identifiable, Hashable, Sendable {

    // MARK: - Property

    /// 저장 키. 캐릭터 안에서만 겹치지 않으면 된다.
    let id: String
    let title: String
    let outline: Color
    let fur: Color
    let furShade: Color
    /// 판다 눈·귀 같은 무늬. 무늬가 없는 캐릭터는 `nil`
    var marking: Color?

    /// 색 칩의 아래쪽 반 — 무늬가 있으면 무늬, 없으면 크림색
    var accent: Color { marking ?? PixelSprite.cream }
}

extension Color {
    /// `0xRRGGBB` 로 만든 sRGB 색. 팔레트를 짧게 적으려고 쓴다.
    init(hex: UInt32) {
        self.init(
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255
        )
    }
}

/// 캐릭터 한 종의 픽셀 데이터. 모든 캐릭터가 같은 칸 규약을 지켜 `NotchLayout` 계산을 공유한다.
///
/// - `head`: 16×12. 눈은 비워 두고 `eyeRow`·`eyeColumns` 자리에 덧그린다.
/// - `bodyFrames`: 16×6(나비넥타이 3행 + 늘어뜨린 다리 3행). 2프레임이면 흔들기 때 번갈아 쓴다.
/// - `tailFrames`: 몸 뒤(빈 칸)에 그리는 꼬리. 걸터앉은 그리드의 `tailColumn`·`tailRow` 에 놓는다.
/// - `paw`: 4×4 앞발(0행은 노치 안). 손 흔드는 앞발은 첫 행을 두 번 더 늘인 것이다.
struct CharacterArt: Sendable {

    // MARK: - Property

    let head: [String]
    let bodyFrames: [[String]]
    var tailFrames: [[String]] = []
    var tailColumn = 0
    var tailRow = 0
    /// 2×2 눈의 위쪽 행과 왼쪽·오른쪽 눈 왼쪽 열
    var eyeRow = 6
    var eyeColumns = [3, 11]
    /// 감은 눈. `.` 칸은 얼굴을 그대로 둔다.
    var closedEye = ["..", "KK"]
    /// 벌린 입과 그 좌상단
    var openMouth = ["WKKW", "WPPW"]
    var mouthColumn = 6
    var mouthRow = 9
    var paw = ["KFFK", "KFFK", "KWWK", ".KK."]
    let colors: [FurColor]
}
