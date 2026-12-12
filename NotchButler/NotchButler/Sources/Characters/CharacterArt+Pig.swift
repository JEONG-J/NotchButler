//
//  CharacterArt+Pig.swift
//  NotchButler
//
//  Created by 제옹(euijjang97) on 12/11/26.
//

import SwiftUI

extension CharacterArt {

    /// 돼지 — 앞으로 접힌 세모 귀, 콧구멍 두 개가 보이는 들창코, 돌돌 말린 꼬리
    static let pig = CharacterArt(
        head: [
            "KKKK........KKKK",
            "KFFFK......KFFFK",
            "KFDDDKKKKKKDDDFK",
            ".KDDDFFFFFFDDDK.",
            "KFKDKFFFFFFKDKFK",
            "KFFKFFFFFFFFKFFK",
            "KFFFFFFFFFFFFFFK",
            "KFFFFPPPPPPFFFFK",
            "KFFFPPKPPKPPFFFK",
            "KFFFFPPPPPPFFFFK",
            ".KFFFFFFFFFFFFK.",
            "..KKKKKKKKKKKK..",
        ],
        bodyFrames: [[
            "..KFRRWWWWRRFK..",
            "..KFRRRrrRRRFK..",
            "..KFRRWWWWRRFK..",
            "....KFK..KFK....",
            "....KDK..KDK....",
            "....KKK..KKK....",
        ]],
        tailFrames: [
            [
                "....",
                ".KK.",
                "KFDK",
                "KDFK",
                ".KK.",
            ],
            [
                "....",
                "....",
                ".KK.",
                "KFDK",
                "KDFK",
                ".KK.",
            ],
        ],
        tailColumn: 1,
        tailRow: 12,
        eyeRow: 5,
        openMouth: ["KPPK"],
        mouthColumn: 6,
        mouthRow: 10,
        paw: ["KFFK", "KFFK", "KDDK", ".KK."],
        colors: [
            FurColor(
                id: "pink",
                title: String(localized: "분홍"),
                outline: Color(hex: 0x6A3040),
                fur: Color(hex: 0xFFC4CE),
                furShade: Color(hex: 0xF29AAE)
            ),
            FurColor(
                id: "black",
                title: String(localized: "흑돼지"),
                // 어두운 메뉴바에서 보이도록 윤곽을 털보다 밝게 둔다.
                outline: Color(hex: 0x76707E),
                fur: Color(hex: 0x3E3A44),
                furShade: Color(hex: 0x2C2830)
            ),
        ]
    )
}
