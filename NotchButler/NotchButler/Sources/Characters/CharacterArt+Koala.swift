//
//  CharacterArt+Koala.swift
//  NotchButler
//
//  Created by 제옹(euijjang97) on 12/11/26.
//

import SwiftUI

extension CharacterArt {

    /// 코알라 — 옆으로 퍼진 커다란 흰 털귀, 얼굴 한가운데 큰 까만 코
    static let koala = CharacterArt(
        head: [
            ".KKKK......KKKK.",
            "KWWWWK....KWWWWK",
            "KWWWWFKKKKFWWWWK",
            "KWWWFFFFFFFFWWWK",
            "KWWFFFFFFFFFFWWK",
            "KKFFFFFFFFFFFFKK",
            "KFFFFFFFFFFFFFFK",
            "KFFFFFFMMFFFFFFK",
            "KFPFFFMMMMFFFPFK",
            "KFFFFFMMMMFFFFFK",
            ".KFFFFFFFFFFFFK.",
            "..KKKKKKKKKKKK..",
        ],
        bodyFrames: [
            [
                "..KFRRWWWWRRFK..",
                "..KFRRRrrRRRFK..",
                "..KFRRWWWWRRFK..",
                "....KFK..KFK....",
                "....KFK..KFK....",
                "....KKK..KKK....",
            ],
            [
                "..KFRRWWWWRRFK..",
                "..KFRRRrrRRRFK..",
                "..KFRRWWWWRRFK..",
                "...KFK....KFK...",
                "...KFK....KFK...",
                "...KKK....KKK...",
            ],
        ],
        openMouth: ["KPPK"],
        mouthColumn: 6,
        mouthRow: 10,
        colors: [
            FurColor(
                id: "gray",
                title: String(localized: "회색"),
                outline: Color(hex: 0x3A3C48),
                fur: Color(hex: 0xA4AAB6),
                furShade: Color(hex: 0x868C9A),
                marking: Color(hex: 0x2C2C34)
            ),
            FurColor(
                id: "brown",
                title: String(localized: "갈색"),
                outline: Color(hex: 0x3E2C24),
                fur: Color(hex: 0xB4987E),
                furShade: Color(hex: 0x977B62),
                marking: Color(hex: 0x34261E)
            ),
        ]
    )
}
