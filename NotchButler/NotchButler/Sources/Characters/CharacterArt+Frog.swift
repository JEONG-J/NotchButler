//
//  CharacterArt+Frog.swift
//  NotchButler
//
//  Created by 제옹(euijjang97) on 12/11/26.
//

import SwiftUI

extension CharacterArt {

    /// 개구리 — 머리 위로 솟은 두 눈두덩, 양 볼까지 이어진 넓은 입, 크림색 턱
    static let frog = CharacterArt(
        head: [
            ".KKKK......KKKK.",
            "KWWWWK....KWWWWK",
            "KWWWWKKKKKKWWWWK",
            "KWWWWFFFFFFWWWWK",
            "KFWWFFFFFFFFWWFK",
            "KFFFFFFFFFFFFFFK",
            "KFFFFFFFFFFFFFFK",
            "KPPFFFFFFFFFFPPK",
            "KFKFFFFFFFFFFKFK",
            "KFFKKKKKKKKKKFFK",
            ".KFWWWWWWWWWWFK.",
            "..KKKKKKKKKKKK..",
        ],
        bodyFrames: [
            [
                "..KFRRWWWWRRFK..",
                "..KFRRRrrRRRFK..",
                "..KFRRWWWWRRFK..",
                "....KFK..KFK....",
                "...KFFK..KFFK...",
                "..KKKKK..KKKKK..",
            ],
            [
                "..KFRRWWWWRRFK..",
                "..KFRRRrrRRRFK..",
                "..KFRRWWWWRRFK..",
                "...KFK....KFK...",
                "..KFFK....KFFK..",
                ".KKKKK....KKKKK.",
            ],
        ],
        eyeRow: 2,
        eyeColumns: [2,  12],
        openMouth: ["KPPPPPPK", ".KPPPPK."],
        mouthColumn: 4,
        mouthRow: 9,
        colors: [
            FurColor(
                id: "green",
                title: String(localized: "초록"),
                outline: Color(hex: 0x234A1E),
                fur: Color(hex: 0x7CC85A),
                furShade: Color(hex: 0x5EA644)
            ),
            FurColor(
                id: "tree",
                title: String(localized: "청개구리"),
                outline: Color(hex: 0x1E4436),
                fur: Color(hex: 0x8EDC78),
                furShade: Color(hex: 0x6CBE5A)
            ),
        ]
    )
}
