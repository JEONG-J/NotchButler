//
//  CharacterArt+Chick.swift
//  NotchButler
//
//  Created by 제옹(euijjang97) on 12/11/26.
//

import SwiftUI

extension CharacterArt {

    /// 병아리 — 머리 위 삐죽한 깃 세 가닥, 작은 주황 부리, 양옆으로 파닥이는 작은 날개
    static let chick = CharacterArt(
        head: [
            "......K.K.......",
            "....KKFKFKKK....",
            "..KKFFFFFFFFKK..",
            ".KFFFFFFFFFFFFK.",
            ".KFFFFFFFFFFFFK.",
            "KFFFFFFFFFFFFFFK",
            "KFFFFFFFFFFFFFFK",
            "KFFFFFFFFFFFFFFK",
            "KFPPFFFOOFFFPPFK",
            "KFFFFFFOOFFFFFFK",
            ".KFFFFFFFFFFFFK.",
            "..KKKKKKKKKKKK..",
        ],
        bodyFrames: [
            [
                ".KFKRRWWWWRRKFK.",
                "KFFKRRRrrRRRKFFK",
                ".KDKRRWWWWRRKDK.",
                "....KOK..KOK....",
                "...KOOK..KOOK...",
                "...KKKK..KKKK...",
            ],
            [
                "KK.KRRWWWWRRK.KK",
                "KFFKRRRrrRRRKFFK",
                ".KDKRRWWWWRRKDK.",
                "....KOK..KOK....",
                "...KOOK..KOOK...",
                "...KKKK..KKKK...",
            ],
        ],
        openMouth: ["OOOO", "OPPO", ".OO."],
        mouthColumn: 6,
        mouthRow: 8,
        paw: ["KFFK", "KFFK", "KOOK", ".KK."],
        colors: [
            FurColor(
                id: "yellow",
                title: String(localized: "노랑"),
                outline: Color(hex: 0x6A4A10),
                fur: Color(hex: 0xFFDC4A),
                furShade: Color(hex: 0xF2BE2C)
            ),
            FurColor(
                id: "cream",
                title: String(localized: "크림"),
                outline: Color(hex: 0x6A5232),
                fur: Color(hex: 0xFFF0C0),
                furShade: Color(hex: 0xF0D898)
            ),
        ]
    )
}
