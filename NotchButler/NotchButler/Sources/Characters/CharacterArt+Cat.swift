//
//  CharacterArt+Cat.swift
//  NotchButler
//
//  Created by 제옹(euijjang97) on 12/10/26.
//

import SwiftUI

extension CharacterArt {

    /// 고양이 — 뾰족한 세모 귀, 분홍 코, 길게 늘어뜨린 꼬리
    static let cat = CharacterArt(
        head: [
            "..K..........K..",
            ".KPK........KPK.",
            ".KPFK......KFPK.",
            ".KFFFKKKKKKFFFK.",
            "KFFDFFFDDFFFDFFK",
            "KFFFFFFFFFFFFFFK",
            "KFFFFFFFFFFFFFFK",
            "KFFFFFFFFFFFFFFK",
            "KFPFFWWPPWWFFPFK",
            "KFFFWWKWWKWWFFFK",
            ".KFFWWWKKWWWFFK.",
            "..KKKWWWWWWKKK..",
        ],
        bodyFrames: [[
            "..KFRRWWWWRRFK..",
            "..KFRRRrrRRRFK..",
            "..KFRRWWWWRRFK..",
            "....KFK..KFK....",
            "....KWK..KWK....",
            "....KKK..KKK....",
        ]],
        tailFrames: [
            ["..KK", ".KFK", ".KFK", ".KFK", ".KFK", "KFK.", "KFK.", "KDK.", ".K.."],
            ["..KK.", ".KFK.", ".KFK.", ".KFK.", "..KFK", "..KFK", "..KDK", "...K."],
        ],
        tailColumn: 2,
        tailRow: 13,
        colors: [
            FurColor(
                id: "cheese",
                title: String(localized: "치즈"),
                outline: Color(hex: 0x3A241E),
                fur: Color(hex: 0xF5A64D),
                furShade: Color(hex: 0xDE8034)
            ),
            FurColor(
                id: "tuxedo",
                title: String(localized: "턱시도"),
                // 어두운 메뉴바에서도 실루엣이 보이도록 윤곽을 털보다 밝게 둔다(림 라이트).
                outline: Color(hex: 0x6B6E80),
                fur: Color(hex: 0x404252),
                furShade: Color(hex: 0x2C2E3C)
            ),
            FurColor(
                id: "gray",
                title: String(localized: "회색"),
                outline: Color(hex: 0x2C2E38),
                fur: Color(hex: 0xA0A8B8),
                furShade: Color(hex: 0x80889A)
            ),
        ]
    )
}
