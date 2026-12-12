//
//  CharacterArt+Unicorn.swift
//  NotchButler
//
//  Created by 제옹(euijjang97) on 12/11/26.
//

import SwiftUI

extension CharacterArt {

    /// 유니콘 — 이마에서 솟은 줄무늬 뿔, 한쪽으로 흘러내린 갈기, 작은 세모 귀
    static let unicorn = CharacterArt(
        head: [
            ".......K........",
            "..K...KWK....K..",
            ".KFK..KOWK..KFK.",
            ".KMMKKWOWKKKFFK.",
            "KMMMMFFFFFFFFFFK",
            "KMMMFFFFFFFFFFFK",
            "KMMFFFFFFFFFFFFK",
            "KMFFFFFFFFFFFFFK",
            "KMPFFFFFFFFFFPFK",
            "KMFFFFFKKFFFFFFK",
            ".KFFFFKFFKFFFFK.",
            "..KKKKKKKKKKKK..",
        ],
        bodyFrames: [[
            "..KFRRWWWWRRFK..",
            "..KFRRRrrRRRFK..",
            "..KFRRWWWWRRFK..",
            "....KFK..KFK....",
            "....KMK..KMK....",
            "....KKK..KKK....",
        ]],
        tailFrames: [
            [
                ".KK.",
                "KMMK",
                "KMMK",
                "KMK.",
                ".KMK",
                "..K.",
            ],
            [
                "..KK",
                ".KMM",
                ".KMM",
                "..KM",
                ".KMK",
                "..K.",
            ],
        ],
        tailColumn: 1,
        tailRow: 13,
        colors: [
            FurColor(
                id: "lavender",
                title: String(localized: "라벤더"),
                outline: Color(hex: 0x4E3E68),
                fur: Color(hex: 0xFBF6FF),
                furShade: Color(hex: 0xE6DCF0),
                marking: Color(hex: 0xB48CF0)
            ),
            FurColor(
                id: "mint",
                title: String(localized: "민트"),
                outline: Color(hex: 0x2E5250),
                fur: Color(hex: 0xF6FCF8),
                furShade: Color(hex: 0xD8ECE4),
                marking: Color(hex: 0x5ED6BE)
            ),
        ]
    )
}
