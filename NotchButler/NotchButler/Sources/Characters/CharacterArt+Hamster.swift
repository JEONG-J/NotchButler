//
//  CharacterArt+Hamster.swift
//  NotchButler
//
//  Created by 제옹(euijjang97) on 12/10/26.
//

import SwiftUI

extension CharacterArt {

    /// 햄스터 — 작고 동그란 귀, 아래로 갈수록 빵빵한 볼주머니, 흰 주둥이
    static let hamster = CharacterArt(
        head: [
            "..KKK......KKK..",
            ".KPPFK....KFPPK.",
            ".KPFFKKKKKKFFPK.",
            "..KFFFFWWFFFFK..",
            ".KFFFFFWWFFFFFK.",
            "KFFFFFFWWFFFFFFK",
            "KFFFFFFFFFFFFFFK",
            "KFFFFFFFFFFFFFFK",
            "KFWWWWWPPWWWWWFK",
            "KWPWWWKWWKWWWPWK",
            "KWWWWWWKKWWWWWWK",
            ".KKKKKKKKKKKKKK.",
        ],
        bodyFrames: [
            [
                ".KFFRRWWWWRRFFK.",
                ".KFFRRRrrRRRFFK.",
                ".KFFRRWWWWRRFFK.",
                "...KKFK..KFKK...",
                "....KPK..KPK....",
                ".....K....K.....",
            ],
            [
                ".KFFRRWWWWRRFFK.",
                ".KFFRRRrrRRRFFK.",
                ".KFFRRWWWWRRFFK.",
                "...KKFK..KFKK...",
                "...KPK....KPK...",
                "....K......K....",
            ],
        ],
        eyeRow: 6,
        openMouth: ["WKKW", "WPPW"],
        mouthColumn: 6,
        mouthRow: 9,
        paw: ["KFFK", "KFFK", "KPPK", ".KK."],
        colors: [
            FurColor(
                id: "golden",
                title: String(localized: "골든"),
                outline: Color(hex: 0x5A3418),
                fur: Color(hex: 0xF0A85A),
                furShade: Color(hex: 0xD98A3D)
            ),
            FurColor(
                id: "cream",
                title: String(localized: "크림"),
                outline: Color(hex: 0x6A4A30),
                fur: Color(hex: 0xF6DDB0),
                furShade: Color(hex: 0xE2C390)
            ),
            FurColor(
                id: "gray",
                title: String(localized: "회색"),
                outline: Color(hex: 0x3E4050),
                fur: Color(hex: 0xB4B8C4),
                furShade: Color(hex: 0x969AA8)
            ),
        ]
    )
}
