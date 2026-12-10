//
//  PixelSprite.swift
//  NotchButler
//
//  Created by 제옹(euijjang97) on 12/10/26.
//

import SwiftUI

/// 문자열 그리드로 정의한 픽셀 아트. 한 글자가 한 칸이고 `.` 은 투명이다.
/// 캐릭터별 그리드는 `CharacterArt` 에 있고, 여기서는 자세 조립과 그리기를 공유한다.
///
/// K 윤곽 · F 털 · D 털 그늘 · M 무늬 · W 흰 털 · P 분홍(귀·코·볼) · O 주황(부리·발)
/// E 눈 · H 눈 반짝임 · R 나비넥타이 · r 나비넥타이 매듭 · Z 졸음 글자
enum PixelSprite {

    // MARK: - Property

    typealias Grid = [[Character]]

    enum Eyes: Equatable {
        /// 뜬 눈. `look` 은 시선 방향(-1 왼쪽, 0 가운데, 1 오른쪽)
        case open(look: Int)
        /// 감은 눈(웃는 얼굴·졸음)
        case closed
        /// 놀라서 동그랗게 뜬 큰 눈
        case surprised
        /// 반짝이는 눈(인사)
        case sparkle

        static let all: [Eyes] = [
            .open(look: -1), .open(look: 0), .open(look: 1), .closed, .surprised, .sparkle,
        ]
    }

    /// 그리드에 쓸 수 있는 글자(`.` 포함)
    static let symbols: Set<Character> = Set(".KFDMWPOEHRrZ")

    /// 걸터앉은 그리드 너비(왼쪽 꼬리 3칸 포함)
    static let sittingWidth = 19
    static let tailColumns = 3
    /// 엉덩이가 걸치는 선. 이 행부터 아래는 다리·꼬리가 노치 아래로 늘어진다.
    static let sittingLedgeRow = 15
    /// 꼬리를 뺀 몸 전체 높이
    static let sittingBodyHeight = 18
    static let headWidth = 16
    static let headHeight = 12
    static let bodyHeight = 6
    static let peekWidth = 16
    static let peekHeight = 13
    static let pawWidth = 4

    static let cream = Color(hex: 0xFFF8EE)

    private static let peekBowTie = "....KRRrrRRK...."

    static let heart = grid([
        ".RR.RR.",
        "RHRRRRR",
        "RRRRRRR",
        ".RRRRR.",
        "..RRR..",
        "...R...",
    ])

    static let exclamation = grid(["KRK", "KRK", "KRK", ".K.", "KRK"])
    static let bigZ = grid(["ZZZZ", "..Z.", ".Z..", "ZZZZ"])
    static let smallZ = grid(["ZZZ", ".Z.", "ZZZ"])
    /// 입에 문 편지 — 봉투 접힌 선과 빨간 하트 봉인
    static let letter = grid([
        "KKKKKKKKKK",
        "KWKWWWWKWK",
        "KWWKRRKWWK",
        "KWWWRRWWWK",
        "KWWWWWWWWK",
        "KKKKKKKKKK",
    ])
    /// 편지를 무는 자리(내민 머리 그리드 기준). 눈(6·7행) 아래부터 나비넥타이 한 줄 아래까지 덮는다.
    static let letterColumn = 3
    static let letterRow = 8

    // MARK: - Function

    /// 노치 가장자리에 걸터앉은 모습
    static func sitting(_ art: CharacterArt, eyes: Eyes, tailFrame: Int, mouthOpen: Bool) -> Grid {
        let face = face(art, eyes: eyes, mouthOpen: mouthOpen)
        let body = grid(art.bodyFrames[tailFrame % art.bodyFrames.count])
        let tailSpace = Array(repeating: Character("."), count: tailColumns)
        var result = (face + body).map { tailSpace + $0 }
        guard !art.tailFrames.isEmpty else { return result }
        let tail = grid(art.tailFrames[tailFrame % art.tailFrames.count])
        while result.count < art.tailRow + tail.count {
            result.append(Array(repeating: ".", count: sittingWidth))
        }
        // 꼬리는 몸 뒤로 지나가므로 비어 있는 칸에만 그린다.
        for (row, line) in tail.enumerated() {
            for (column, pixel) in line.enumerated() where pixel != "." {
                let x = column + art.tailColumn
                let y = row + art.tailRow
                guard x < sittingWidth, result[y][x] == "." else { continue }
                result[y][x] = pixel
            }
        }
        return result
    }

    /// 노치 아래로 내민 머리
    static func peek(_ art: CharacterArt, eyes: Eyes, mouthOpen: Bool) -> Grid {
        face(art, eyes: eyes, mouthOpen: mouthOpen) + [Array(peekBowTie)]
    }

    /// 노치 가장자리에 걸친 앞발. 0행은 노치 안이라 보이지 않는다.
    static func paw(_ art: CharacterArt) -> Grid {
        grid(art.paw)
    }

    /// 손을 흔들며 앞으로 뻗은 앞발 — 평소 앞발의 첫 행을 두 번 더 늘인다.
    static func reachingPaw(_ art: CharacterArt) -> Grid {
        grid([art.paw[0], art.paw[0]] + art.paw)
    }

    /// 머리 옆으로 들어 올린 앞발 — 평소 앞발을 뒤집고 팔 두 행을 이어 붙인다.
    static func raisedPaw(_ art: CharacterArt) -> Grid {
        grid(art.paw.reversed() + [art.paw[0], art.paw[0]])
    }

    /// 편지를 입에 문 머리. 편지가 나비넥타이 아래로 한 행 더 내려온다.
    static func holdingLetter(_ head: Grid) -> Grid {
        let extraRows = max(0, letterRow + letter.count - head.count)
        let blank = Array(repeating: Character("."), count: peekWidth)
        var result = head + Array(repeating: blank, count: extraRows)
        overlay(letter, onto: &result, column: letterColumn, row: letterRow)
        return result
    }

    /// 칸마다 사각형을 색별 Path 로 모아 한 번씩 채운다.
    static func draw(
        _ grid: Grid,
        at origin: CGPoint,
        pixel: CGFloat,
        fur: FurColor,
        opacity: Double = 1,
        in context: inout GraphicsContext
    ) {
        var paths: [Character: Path] = [:]
        for (row, line) in grid.enumerated() {
            for (column, symbol) in line.enumerated() where symbol != "." {
                let rect = CGRect(
                    x: origin.x + CGFloat(column) * pixel,
                    y: origin.y + CGFloat(row) * pixel,
                    width: pixel,
                    height: pixel
                )
                paths[symbol, default: Path()].addRect(rect)
            }
        }
        for (symbol, path) in paths {
            guard let color = color(for: symbol, fur: fur) else { continue }
            context.fill(path, with: .color(color.opacity(opacity)))
        }
    }

    /// 눈·입을 덧그린 머리. 놀란 눈은 평소 2×2 눈보다 한 칸씩 크게(4×4) 왼쪽 위로 넓혀 그린다.
    static func face(_ art: CharacterArt, eyes: Eyes, mouthOpen: Bool) -> Grid {
        var face = grid(art.head)
        let (eyePixels, column, row): ([String], Int, Int) = switch eyes {
        case .open(let look): (["HE", "EE"], look, art.eyeRow)
        case .closed: (art.closedEye, 0, art.eyeRow)
        case .surprised: ([".EE.", "EHHE", "EHHE", ".EE."], -1, art.eyeRow - 1)
        case .sparkle: (["HE", "EH"], 0, art.eyeRow)
        }
        for eyeColumn in art.eyeColumns {
            overlay(grid(eyePixels), onto: &face, column: eyeColumn + column, row: row)
        }
        if mouthOpen {
            overlay(grid(art.openMouth), onto: &face, column: art.mouthColumn, row: art.mouthRow)
        }
        return face
    }

    private static func overlay(_ sprite: Grid, onto target: inout Grid, column: Int, row: Int) {
        for (dy, line) in sprite.enumerated() {
            for (dx, pixel) in line.enumerated() where pixel != "." {
                target[row + dy][column + dx] = pixel
            }
        }
    }

    private static func grid(_ rows: [String]) -> Grid {
        rows.map(Array.init)
    }

    static func color(for symbol: Character, fur: FurColor) -> Color? {
        switch symbol {
        case "K": fur.outline
        case "F": fur.fur
        case "D": fur.furShade
        case "M": fur.marking ?? fur.furShade
        case "W": cream
        case "P": Color(hex: 0xFF96AA)
        case "O": Color(hex: 0xFFA62B)
        case "E": Color(hex: 0x22181C)
        case "H": .white
        case "R": Color(hex: 0xDE283E)
        case "r": Color(hex: 0x961428)
        case "Z": Color(hex: 0x3F6AD8)
        default: nil
        }
    }
}
