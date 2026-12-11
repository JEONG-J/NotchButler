//
//  CharacterArt+Shiba.swift
//  NotchButler
//
//  Created by 제옹(euijjang97) on 12/10/26.
//

import SwiftUI

extension CharacterArt {

    /// 시바 — 두툼한 세모 귀, 흰 볼·주둥이, 까만 코, 눈썹 점, 등 위로 말린 꼬리
    static let shiba = CharacterArt(
        head: [
            ".KK..........KK.",
            "KFFK........KFFK",
            "KFWFK......KFWFK",
            "KFWWFKKKKKKFWWFK",
            "KFFFFFFFFFFFFFFK",
            "KFFFWFFFFFFWFFFK",
            "KFFFFFFFFFFFFFFK",
            "KFFFFFFWWFFFFFFK",
            "KWWFFFWKKWFFFWWK",
            "KWWWWWWKKWWWWWWK",
            "KWWWWWKWWKWWWWWK",
            ".KKWWWWWWWWWWKK.",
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
            [".KKK.", "KFWFK", "KWKFK", "KFFK.", ".KFK.", "..K.."],
            ["..KKK", ".KFWF", ".KWKF", ".KFFK", "..KFK", "...K."],
        ],
        tailColumn: 0,
        tailRow: 9,
        closedEye: ["..", "KK"],
        openMouth: ["KPPK"],
        mouthColumn: 6,
        mouthRow: 10,
        colors: [
            FurColor(
                id: "red",
                title: String(localized: "적갈색"),
                outline: Color(hex: 0x4A2A1C),
                fur: Color(hex: 0xE8914A),
                furShade: Color(hex: 0xC9702F)
            ),
            FurColor(
                id: "blackTan",
                title: String(localized: "블랙탄"),
                // 어두운 메뉴바에서 보이도록 윤곽을 털보다 밝게 둔다.
                outline: Color(hex: 0x6E6A78),
                fur: Color(hex: 0x3A3440),
                furShade: Color(hex: 0x2A2530)
            ),
            FurColor(
                id: "white",
                title: String(localized: "하양"),
                outline: Color(hex: 0x6A5A50),
                fur: Color(hex: 0xF4EBDD),
                furShade: Color(hex: 0xDCCDB8)
            ),
        ]
    )
}
