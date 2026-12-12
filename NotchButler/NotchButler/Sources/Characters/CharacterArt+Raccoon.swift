//
//  CharacterArt+Raccoon.swift
//  NotchButler
//
//  Created by 제옹(euijjang97) on 12/11/26.
//

import SwiftUI

extension CharacterArt {

    /// 너구리 — 눈가를 가로지르는 까만 가면, 흰 눈썹·주둥이, 고리 무늬 꼬리
    static let raccoon = CharacterArt(
        head: [
            ".KK..........KK.",
            "KFWK........KWFK",
            "KFWFKKKKKKKKFWFK",
            "KFFFFFFFFFFFFFFK",
            "KFWWWFFFFFFWWWFK",
            "KMMMMMFFFFMMMMMK",
            "KMMMMMMFFMMMMMMK",
            "KFMMMMMFFMMMMMFK",
            "KFWWWWWKKWWWWWFK",
            "KWWWWWWKKWWWWWWK",
            ".KWWWWKWWKWWWWK.",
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
                "KMMMK",
                "KFFFK",
                "KMMMK",
                "KFFFK",
                ".KMK.",
                "..K..",
            ],
            [
                "..KK..",
                ".KFFK.",
                ".KMMMK",
                ".KFFFK",
                "..KMMM",
                "..KFFK",
                "..KMK.",
                "...K..",
            ],
        ],
        tailColumn: 0,
        tailRow: 12,
        closedEye: ["..", "HH"],
        openMouth: ["KPPK"],
        mouthColumn: 6,
        mouthRow: 10,
        paw: ["KFFK", "KMMK", "KMMK", ".KK."],
        colors: [
            FurColor(
                id: "gray",
                title: String(localized: "회색"),
                outline: Color(hex: 0x34343E),
                fur: Color(hex: 0xA8A6AE),
                furShade: Color(hex: 0x8A8890),
                marking: Color(hex: 0x34323A)
            ),
            FurColor(
                id: "brown",
                title: String(localized: "갈색"),
                outline: Color(hex: 0x3E2C22),
                fur: Color(hex: 0xB89A7C),
                furShade: Color(hex: 0x9A7C60),
                marking: Color(hex: 0x3A2A22)
            ),
        ]
    )
}
