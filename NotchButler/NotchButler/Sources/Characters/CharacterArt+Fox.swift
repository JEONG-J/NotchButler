//
//  CharacterArt+Fox.swift
//  NotchButler
//
//  Created by 제옹(euijjang97) on 12/10/26.
//

import SwiftUI

extension CharacterArt {

    /// 여우 — 끝이 까만(`M`) 커다란 뾰족 귀, 양옆으로 퍼진 흰 볼, 까만 코·다리, 끝이 흰 풍성한 꼬리
    static let fox = CharacterArt(
        head: [
            "..K..........K..",
            ".KMK........KMK.",
            ".KMMK......KMMK.",
            "KFWWFK....KFWWFK",
            "KFWWWFKKKKFWWWFK",
            ".KFFFFFFFFFFFFK.",
            ".KFFFFFFFFFFFFK.",
            "KWFFFFFFFFFFFFWK",
            "KWWWWWFEEFWWWWWK",
            "KWWWWWKWWKWWWWWK",
            ".KWWWWWKKWWWWWK.",
            "..KKKWWWWWWKKK..",
        ],
        bodyFrames: [[
            "..KFRRWWWWRRFK..",
            "..KFRRRrrRRRFK..",
            "..KFRRWWWWRRFK..",
            "....KMK..KMK....",
            "....KMK..KMK....",
            "....KKK..KKK....",
        ]],
        tailFrames: [
            [
                "..KK.",
                ".KFFK",
                "KFFFK",
                "KFFFK",
                "KFFDK",
                "KFFDK",
                "KWWWK",
                ".KWK.",
                "..K..",
            ],
            [
                "..KK..",
                ".KFFK.",
                "KFFFK.",
                "KFFFK.",
                ".KFFDK",
                ".KFFDK",
                ".KWWWK",
                "..KWK.",
                "...K..",
            ],
        ],
        tailColumn: 0,
        tailRow: 12,
        paw: ["KFFK", "KMMK", "KMMK", ".KK."],
        colors: [
            FurColor(
                id: "red",
                title: String(localized: "붉은여우"),
                outline: Color(hex: 0x3E1E12),
                fur: Color(hex: 0xEE6E2A),
                furShade: Color(hex: 0xCC5520),
                marking: Color(hex: 0x3A2620)
            ),
            FurColor(
                id: "arctic",
                title: String(localized: "북극여우"),
                outline: Color(hex: 0x4E5668),
                fur: Color(hex: 0xEEF2F8),
                furShade: Color(hex: 0xD0D8E4),
                marking: Color(hex: 0x9AA4B6)
            ),
            FurColor(
                id: "silver",
                title: String(localized: "은여우"),
                // 어두운 메뉴바에서 보이도록 윤곽을 털보다 밝게 둔다.
                outline: Color(hex: 0x7A7E92),
                fur: Color(hex: 0x4C505E),
                furShade: Color(hex: 0x3A3E4A),
                marking: Color(hex: 0x24262E)
            ),
        ]
    )
}
