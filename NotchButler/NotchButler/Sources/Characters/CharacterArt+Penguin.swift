//
//  CharacterArt+Penguin.swift
//  NotchButler
//
//  Created by 제옹(euijjang97) on 12/10/26.
//

import SwiftUI

extension CharacterArt {

    /// 펭귄 — 귀 없는 둥근 머리, 하트 모양 흰 얼굴, 주황 부리와 발
    static let penguin = CharacterArt(
        head: [
            "................",
            "....KKKKKKKK....",
            "..KKFFFFFFFFKK..",
            ".KFFFFFFFFFFFFK.",
            ".KFFFFFFFFFFFFK.",
            "KFFWWWWFFWWWWFFK",
            "KFWWWWWWWWWWWWFK",
            "KFWWWWWWWWWWWWFK",
            "KFWPWWOOOOWWPWFK",
            "KFWWWWWOOWWWWWFK",
            ".KFWWWWWWWWWWFK.",
            "..KKKKKKKKKKKK..",
        ],
        bodyFrames: [
            [
                "..KFRRWWWWRRFK..",
                "..KFRRRrrRRRFK..",
                "..KFRRWWWWRRFK..",
                "...KFWWWWWWFK...",
                "....KOOK.KOOK...",
                "....KKK...KKK...",
            ],
            [
                "..KFRRWWWWRRFK..",
                "..KFRRRrrRRRFK..",
                "..KFRRWWWWRRFK..",
                "...KFWWWWWWFK...",
                "...KOOK...KOOK..",
                "...KKK.....KKK..",
            ],
        ],
        openMouth: ["OOOO", "OPPO", ".OO."],
        mouthColumn: 6,
        mouthRow: 8,
        paw: ["KFFK", "KFFK", "KFFK", ".KK."],
        colors: [
            FurColor(
                id: "navy",
                title: String(localized: "남색"),
                // 어두운 메뉴바에서 보이도록 윤곽을 깃털보다 밝게 둔다.
                outline: Color(hex: 0x6B7290),
                fur: Color(hex: 0x2C3550),
                furShade: Color(hex: 0x1E2540)
            ),
            FurColor(
                id: "babyGray",
                title: String(localized: "아기 회색"),
                outline: Color(hex: 0x4A4E5C),
                fur: Color(hex: 0x9EA4B2),
                furShade: Color(hex: 0x858B99)
            ),
        ]
    )
}
