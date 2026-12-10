//
//  CharacterArt+Rabbit.swift
//  NotchButler
//
//  Created by 제옹(euijjang97) on 12/10/26.
//

import SwiftUI

extension CharacterArt {

    /// 토끼 — 머리 위로 길게 선 두 귀, 동그란 얼굴, 앞니, 솜뭉치 꼬리
    static let rabbit = CharacterArt(
        head: [
            "...KK......KK...",
            "..KFPK....KPFK..",
            "..KFPK....KPFK..",
            "..KFPK....KPFK..",
            "..KFPFKKKKFPFK..",
            ".KFFFFFFFFFFFFK.",
            "KFFFFFFFFFFFFFFK",
            "KFFFFFFFFFFFFFFK",
            "KFPFFFFPPFFFFPFK",
            "KFFFFFFKKFFFFFFK",
            ".KFFFFKFFKFFFFK.",
            "..KKKKKKKKKKKK..",
        ],
        bodyFrames: [
            [
                "..KFRRWWWWRRFK..",
                "..KFRRRrrRRRFK..",
                "..KFRRWWWWRRFK..",
                "....KFK..KFK....",
                "...KWWK..KWWK...",
                "...KKKK..KKKK...",
            ],
            [
                "..KFRRWWWWRRFK..",
                "..KFRRRrrRRRFK..",
                "..KFRRWWWWRRFK..",
                "...KFK....KFK...",
                "..KWWK....KWWK..",
                "..KKKK....KKKK..",
            ],
        ],
        tailFrames: [
            [".KK.", "KWWK", "KWWK", ".KK."],
            ["....", ".KK.", "KWWK", "KWWK", ".KK."],
        ],
        tailColumn: 2,
        tailRow: 12,
        openMouth: ["KWWK", "KPPK"],
        mouthColumn: 6,
        mouthRow: 9,
        colors: [
            FurColor(
                id: "white",
                title: String(localized: "하양"),
                outline: Color(hex: 0x5A4A55),
                fur: Color(hex: 0xFBF7F2),
                furShade: Color(hex: 0xE6DCD6)
            ),
            FurColor(
                id: "brown",
                title: String(localized: "갈색"),
                outline: Color(hex: 0x4A3226),
                fur: Color(hex: 0xB98A63),
                furShade: Color(hex: 0x9A6E4B)
            ),
            FurColor(
                id: "gray",
                title: String(localized: "회색"),
                outline: Color(hex: 0x3A3C48),
                fur: Color(hex: 0xA9ADB8),
                furShade: Color(hex: 0x8C909C)
            ),
        ]
    )
}
