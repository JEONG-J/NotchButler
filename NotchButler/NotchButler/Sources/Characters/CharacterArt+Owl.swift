//
//  CharacterArt+Owl.swift
//  NotchButler
//
//  Created by 제옹(euijjang97) on 12/11/26.
//

import SwiftUI

extension CharacterArt {

    /// 부엉이 — 바깥으로 솟은 귀깃, 크림색 눈 테 두 개, 그 사이 주황 부리, 가슴 깃 무늬
    static let owl = CharacterArt(
        head: [
            "KK............KK",
            "KFK..........KFK",
            "KDFKKKKKKKKKKFDK",
            "KFFFFFFFFFFFFFFK",
            "KFFKKKKFFKKKKFFK",
            "KFKWWWWKKWWWWKFK",
            "KFKWWWWKKWWWWKFK",
            "KFKWWWWOOWWWWKFK",
            "KFKWWWWOOWWWWKFK",
            "KFFKKKKFFKKKKFFK",
            ".KFFDFFDDFFDFFK.",
            "..KKKKKKKKKKKK..",
        ],
        bodyFrames: [
            [
                "..KFRRWWWWRRFK..",
                "..KFRRRrrRRRFK..",
                "..KFRRDWWDRRFK..",
                "....KOK..KOK....",
                "...KOOK..KOOK...",
                "...KKKK..KKKK...",
            ],
            [
                "..KFRRWWWWRRFK..",
                "..KFRRRrrRRRFK..",
                "..KFRRDWWDRRFK..",
                "....KOK..KOK....",
                "...KOKK..KKOK...",
                "...KKK....KKK...",
            ],
        ],
        eyeColumns: [4,  10],
        openMouth: ["OO", "PP", "OO"],
        mouthColumn: 7,
        mouthRow: 7,
        paw: ["KFFK", "KFFK", "KOOK", ".KK."],
        colors: [
            FurColor(
                id: "brown",
                title: String(localized: "갈색"),
                outline: Color(hex: 0x3A2418),
                fur: Color(hex: 0xA8784C),
                furShade: Color(hex: 0x86593A)
            ),
            FurColor(
                id: "snowy",
                title: String(localized: "눈부엉이"),
                outline: Color(hex: 0x4E5262),
                fur: Color(hex: 0xF2F0EA),
                furShade: Color(hex: 0xC8C8CC)
            ),
        ]
    )
}
