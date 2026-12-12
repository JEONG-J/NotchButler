//
//  CharacterArt+Sheep.swift
//  NotchButler
//
//  Created by 제옹(euijjang97) on 12/11/26.
//

import SwiftUI

extension CharacterArt {

    /// 양 — 몽글몽글한 양털 윤곽, 얼굴을 감싼 양털, 옆으로 뻗은 귀
    static let sheep = CharacterArt(
        head: [
            "...KK.KKKK.KK...",
            "..KFFKFFFFKFFK..",
            ".KFFDFFDDFFDFFK.",
            "KFFDFFFFFFFFDFFK",
            "KFFKMMMMMMMMKFFK",
            "KKKKMMMMMMMMKKKK",
            "KMMKMMMMMMMMKMMK",
            "KKMKMMMMMMMMKMKK",
            "KFKKPMMMMMMPKKFK",
            "KFFKMMMKKMMMKFFK",
            ".KFFKMMMMMMKFFK.",
            "..KKKKKKKKKKKK..",
        ],
        bodyFrames: [
            [
                ".KFFRRWWWWRRFFK.",
                "KFFFRRRrrRRRFFFK",
                ".KFFRRWWWWRRFFK.",
                "....KMK..KMK....",
                "....KMK..KMK....",
                "....KKK..KKK....",
            ],
            [
                ".KFFRRWWWWRRFFK.",
                "KFFFRRRrrRRRFFFK",
                ".KFFRRWWWWRRFFK.",
                "...KMK....KMK...",
                "...KMK....KMK...",
                "...KKK....KKK...",
            ],
        ],
        openMouth: ["MPPM"],
        mouthColumn: 6,
        mouthRow: 10,
        paw: ["KFFK", "KFFK", "KMMK", ".KK."],
        colors: [
            FurColor(
                id: "white",
                title: String(localized: "하양"),
                outline: Color(hex: 0x5A4E4A),
                fur: Color(hex: 0xFBF8F2),
                furShade: Color(hex: 0xE4DCD2),
                marking: Color(hex: 0xF0CDB6)
            ),
            FurColor(
                id: "blackFace",
                title: String(localized: "까만 얼굴"),
                outline: Color(hex: 0x4A4450),
                fur: Color(hex: 0xF4F0E8),
                furShade: Color(hex: 0xDCD6CC),
                marking: Color(hex: 0x4A4250)
            ),
        ]
    )
}
