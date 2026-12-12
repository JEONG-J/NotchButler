//
//  CharacterArt+Dragon.swift
//  NotchButler
//
//  Created by 제옹(euijjang97) on 12/11/26.
//

import SwiftUI

extension CharacterArt {

    /// 아기 용 — 크림색 작은 뿔 두 개, 정수리 비늘 돌기, 등의 작은 날개, 끝이 뾰족한 꼬리
    static let dragon = CharacterArt(
        head: [
            "...KK..KK..KK...",
            "..KWWKKMMKKWWK..",
            ".KKWWKMMMMKWWKK.",
            "KFFFFFFFFFFFFFFK",
            "KFFFFFFFFFFFFFFK",
            "KFFFFFFFFFFFFFFK",
            "KFFFFFFFFFFFFFFK",
            "KFFFFFFFFFFFFFFK",
            "KFPFFFKFFKFFFPFK",
            "KFFFKFFFFFFKFFFK",
            ".KFFFKKWKKKFFFK.",
            "..KKKKKKKKKKKK..",
        ],
        bodyFrames: [[
            "KK.KRRWWWWRRK.KK",
            "KMKFRRRrrRRRFKMK",
            ".KKFRRWWWWRRFKK.",
            "....KFK..KFK....",
            "....KWK..KWK....",
            "....KKK..KKK....",
        ]],
        tailFrames: [
            [
                "..KK",
                ".KFK",
                ".KFK",
                "KFK.",
                "KFK.",
                "KMMK",
                ".KK.",
            ],
            [
                "..KK.",
                ".KFK.",
                ".KFK.",
                "..KFK",
                "..KFK",
                ".KMMK",
                "..KK.",
            ],
        ],
        tailColumn: 1,
        tailRow: 13,
        openMouth: ["KPPK"],
        mouthColumn: 6,
        mouthRow: 10,
        paw: ["KFFK", "KFFK", "KWWK", ".KK."],
        colors: [
            FurColor(
                id: "purple",
                title: String(localized: "보라"),
                outline: Color(hex: 0x3A2458),
                fur: Color(hex: 0xA98BEB),
                furShade: Color(hex: 0x8A6CD0),
                marking: Color(hex: 0xFF96AA)
            ),
            FurColor(
                id: "mint",
                title: String(localized: "민트"),
                outline: Color(hex: 0x1E4A44),
                fur: Color(hex: 0x7ED8C0),
                furShade: Color(hex: 0x5CBCA4),
                marking: Color(hex: 0xFFB060)
            ),
        ]
    )
}
