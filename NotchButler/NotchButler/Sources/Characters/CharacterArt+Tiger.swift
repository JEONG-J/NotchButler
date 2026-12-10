//
//  CharacterArt+Tiger.swift
//  NotchButler
//
//  Created by 제옹(euijjang97) on 12/10/26.
//

import SwiftUI

extension CharacterArt {

    /// 호랑이 — 동그란 귀, 이마·볼 줄무늬(`M`), 흰 볼, 줄무늬에 끝이 까만 꼬리
    static let tiger = CharacterArt(
        head: [
            ".KKK........KKK.",
            "KFWFK......KFWFK",
            "KFWFKKKKKKKKFWFK",
            ".KFFFMFMMFMFFFK.",
            "KMFFFFFMMFFFFFMK",
            "KMMFFFFFFFFFFMMK",
            "KFFFFFFFFFFFFFFK",
            "KFFFFFFFFFFFFFFK",
            "KMMWWWWPPWWWWMMK",
            "KFWWWWKWWKWWWWFK",
            ".KWWWWWKKWWWWWK.",
            "..KKKWWWWWWKKK..",
        ],
        bodyFrames: [[
            "..KFRRWWWWRRFK..",
            "..KFRRRrrRRRFK..",
            "..KFRRWWWWRRFK..",
            "....KMK..KMK....",
            "....KWK..KWK....",
            "....KKK..KKK....",
        ]],
        tailFrames: [
            ["..KK.", ".KFFK", ".KMMK", ".KFFK", "KMMK.", "KFFK.", "KMMK.", ".KK.."],
            ["..KK..", ".KFFK.", ".KMMK.", ".KFFK.", "..KMMK", "..KFFK", "..KMMK", "...KK."],
        ],
        tailColumn: 1,
        tailRow: 13,
        paw: ["KFFK", "KMMK", "KWWK", ".KK."],
        colors: [
            FurColor(
                id: "orange",
                title: String(localized: "주황"),
                outline: Color(hex: 0x3A2014),
                fur: Color(hex: 0xF7902E),
                furShade: Color(hex: 0xDB7420),
                marking: Color(hex: 0x3A2014)
            ),
            FurColor(
                id: "white",
                title: String(localized: "백호"),
                outline: Color(hex: 0x4A4C5C),
                fur: Color(hex: 0xF4F3F0),
                furShade: Color(hex: 0xDAD8D2),
                marking: Color(hex: 0x3C3E4C)
            ),
        ]
    )
}
