//
//  CharacterArt+Panda.swift
//  NotchButler
//
//  Created by 제옹(euijjang97) on 12/10/26.
//

import SwiftUI

extension CharacterArt {

    /// 판다 — 동그란 검은 귀, 처진 눈 무늬, 까만 코. 무늬 위라 감은 눈은 밝은 선으로 그린다.
    static let panda = CharacterArt(
        head: [
            ".KKK........KKK.",
            "KMMMK......KMMMK",
            "KMMMKKKKKKKKMMMK",
            ".KMFFFFFFFFFFMK.",
            "KFFFFFFFFFFFFFFK",
            "KFFMMMFFFFMMMFFK",
            "KFMMMMFFFFMMMMFK",
            "KMMMMMFFFFMMMMMK",
            "KMMMMFFMMFFMMMMK",
            "KFFFFFFMMFFFFFFK",
            ".KFFFFMFFMFFFFK.",
            "..KKKKKKKKKKKK..",
        ],
        bodyFrames: [
            [
                "..KMRRWWWWRRMK..",
                "..KMRRRrrRRRMK..",
                "..KMRRFFFFRRMK..",
                "....KMK..KMK....",
                "....KMK..KMK....",
                "....KKK..KKK....",
            ],
            [
                "..KMRRWWWWRRMK..",
                "..KMRRRrrRRRMK..",
                "..KMRRFFFFRRMK..",
                "...KMK....KMK...",
                "...KMK....KMK...",
                "...KKK....KKK...",
            ],
        ],
        closedEye: ["..", "HH"],
        openMouth: ["MPPM", "MPPM"],
        mouthColumn: 6,
        mouthRow: 9,
        paw: ["KMMK", "KMMK", "KMMK", ".KK."],
        colors: [
            FurColor(
                id: "classic",
                title: String(localized: "흑백"),
                // 검은 귀·팔이 어두운 메뉴바에 묻히지 않도록 윤곽을 무늬보다 밝게 둔다.
                outline: Color(hex: 0x6B6E80),
                fur: Color(hex: 0xF7F5F0),
                furShade: Color(hex: 0xDEDAD2),
                marking: Color(hex: 0x2B2B33)
            ),
            FurColor(
                id: "brown",
                title: String(localized: "갈색"),
                outline: Color(hex: 0x4A3A30),
                fur: Color(hex: 0xF0E6D8),
                furShade: Color(hex: 0xDACBB6),
                marking: Color(hex: 0x7A5A48)
            ),
        ]
    )
}
