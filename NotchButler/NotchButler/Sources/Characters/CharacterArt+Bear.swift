//
//  CharacterArt+Bear.swift
//  NotchButler
//
//  Created by 제옹(euijjang97) on 12/11/26.
//

import SwiftUI

extension CharacterArt {

    /// 곰 — 작고 둥근 귀, 앞으로 튀어나온 크림색 주둥이와 큰 까만 코, 동그란 꼬리
    static let bear = CharacterArt(
        head: [
            "................",
            ".KKK........KKK.",
            "KFDFKKKKKKKKFDFK",
            "KFFFFFFFFFFFFFFK",
            "KFFFFFFFFFFFFFFK",
            "KFFFFFFFFFFFFFFK",
            "KFFFFFFFFFFFFFFK",
            "KFFFFFWWWWFFFFFK",
            "KFPFFWWKKWWFFPFK",
            "KFFFFWWKKWWFFFFK",
            ".KFFFWKWWKWFFFK.",
            "..KKKKKKKKKKKK..",
        ],
        bodyFrames: [
            [
                ".KFFRRWWWWRRFFK.",
                ".KFFRRRrrRRRFFK.",
                ".KFFRRWWWWRRFFK.",
                "...KFFK..KFFK...",
                "...KDDK..KDDK...",
                "...KKKK..KKKK...",
            ],
            [
                ".KFFRRWWWWRRFFK.",
                ".KFFRRRrrRRRFFK.",
                ".KFFRRWWWWRRFFK.",
                "..KFFK....KFFK..",
                "..KDDK....KDDK..",
                "..KKKK....KKKK..",
            ],
        ],
        openMouth: ["KPPK"],
        mouthColumn: 6,
        mouthRow: 10,
        colors: [
            FurColor(
                id: "brown",
                title: String(localized: "갈색"),
                outline: Color(hex: 0x3E2418),
                fur: Color(hex: 0xB07A4E),
                furShade: Color(hex: 0x8A5A36)
            ),
            FurColor(
                id: "polar",
                title: String(localized: "북극곰"),
                outline: Color(hex: 0x4E5668),
                fur: Color(hex: 0xF6F4EE),
                furShade: Color(hex: 0xD8D4CA)
            ),
            FurColor(
                id: "moon",
                title: String(localized: "반달곰"),
                // 어두운 메뉴바에서 보이도록 윤곽을 털보다 밝게 둔다.
                outline: Color(hex: 0x6E6A78),
                fur: Color(hex: 0x3A3640),
                furShade: Color(hex: 0x2A2630)
            ),
        ]
    )
}
