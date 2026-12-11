//
//  main.swift
//  NotchButler
//
//  Created by 제옹(euijjang97) on 12/10/26.
//
//  DMG 설치 창 배경과 앱 아이콘을 그린다. `render.sh` 가 앱의 PixelSprite·Characters 소스와 함께 컴파일하므로
//  고양이의 모양·색은 앱과 항상 같다.
//
//  사용법: render <배경 출력 폴더> <iconset 출력 폴더>

import AppKit
import SwiftUI

let cat = CharacterArt.cat
let cheese = cat.colors[0]

func rgb(_ hex: UInt32) -> NSColor { NSColor(Color(hex: hex)) }

/// 좌상단 원점 좌표계의 비트맵에 그려 PNG 로 저장한다.
func render(size: CGSize, scale: CGFloat, to path: String, draw: (CGContext) -> Void) {
    let width = Int(size.width * scale)
    let height = Int(size.height * scale)
    let context = CGContext(
        data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0,
        space: CGColorSpace(name: CGColorSpace.sRGB)!,
        bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
    )!
    context.translateBy(x: 0, y: CGFloat(height))
    context.scaleBy(x: scale, y: -scale)
    NSGraphicsContext.current = NSGraphicsContext(cgContext: context, flipped: true)
    draw(context)
    let bitmap = NSBitmapImageRep(cgImage: context.makeImage()!)
    try! bitmap.representation(using: .png, properties: [:])!
        .write(to: URL(fileURLWithPath: path))
}

func draw(
    _ grid: PixelSprite.Grid, at origin: CGPoint, pixel: CGFloat, in context: CGContext
) {
    for (row, line) in grid.enumerated() {
        for (column, symbol) in line.enumerated() {
            guard let color = PixelSprite.color(for: symbol, fur: cheese) else { continue }
            context.setFillColor(NSColor(color).cgColor)
            context.fill(CGRect(
                x: origin.x + CGFloat(column) * pixel, y: origin.y + CGFloat(row) * pixel,
                width: pixel, height: pixel
            ))
        }
    }
}

/// 위쪽은 화면 끝에 붙고 아래 모서리만 둥근 노치
func fillNotch(_ rect: CGRect, radius: CGFloat, in context: CGContext) {
    context.setFillColor(.black)
    context.addPath(CGPath(
        roundedRect: rect.insetBy(dx: 0, dy: -radius).offsetBy(dx: 0, dy: -radius),
        cornerWidth: radius, cornerHeight: radius, transform: nil
    ))
    context.fillPath()
}

/// 노치 아래로 내민 머리와 가장자리를 잡은 두 앞발
func drawPeekingCat(centerX: CGFloat, ledge: CGFloat, pixel: CGFloat, in context: CGContext) {
    let head = PixelSprite.peek(cat, eyes: .open(look: 0), mouthOpen: false)
    let headLeft = centerX - CGFloat(PixelSprite.peekWidth) * pixel / 2
    draw(head, at: CGPoint(x: headLeft, y: ledge), pixel: pixel, in: context)
    // 앞발 0행은 노치에 가려진다.
    let paw = Array(PixelSprite.paw(cat).dropFirst())
    let pawWidth = CGFloat(PixelSprite.pawWidth) * pixel
    for x in [headLeft - pawWidth, headLeft + CGFloat(PixelSprite.peekWidth) * pixel] {
        draw(paw, at: CGPoint(x: x, y: ledge), pixel: pixel, in: context)
    }
}

func write(_ text: String, size: CGFloat, weight: NSFont.Weight, color: NSColor, centerY: CGFloat) {
    let string = NSAttributedString(string: text, attributes: [
        .font: NSFont.systemFont(ofSize: size, weight: weight), .foregroundColor: color,
    ])
    let bounds = string.size()
    precondition(bounds.width <= 600, "글자가 창 밖으로 나간다: \(text)")
    string.draw(at: CGPoint(x: 320 - bounds.width / 2, y: centerY - bounds.height / 2))
}

// MARK: - 설치 창 배경

/// Finder 창 안쪽은 640×400. 제목 막대 높이가 달라도 빈틈이 없도록 세로를 조금 더 그린다.
/// 아이콘 중심(170, 232)·(470, 232)은 `layout.sh` 의 좌표와 같아야 한다.
func drawBackground(_ context: CGContext) {
    let canvas = CGRect(x: 0, y: 0, width: 640, height: 440)
    context.setFillColor(rgb(0xFFF1DD).cgColor)
    context.fill(canvas)

    fillNotch(CGRect(x: 200, y: 0, width: 240, height: 32), radius: 14, in: context)
    drawPeekingCat(centerX: 320, ledge: 32, pixel: 5, in: context)
    draw(PixelSprite.heart, at: CGPoint(x: 376, y: 48), pixel: 4, in: context)

    let ink = rgb(0x3A241E)
    write("끌어다 놓으면 설치 끝!", size: 22, weight: .bold, color: ink, centerY: 128)

    // 화살표 — 고양이와 같은 픽셀 격자
    let arrow = [
        "........A....",
        "........AA...",
        "AA.AA.AAAAA..",
        "AA.AA.AAAAAA.",
        "AA.AA.AAAAA..",
        "........AA...",
        "........A....",
    ]
    context.setFillColor(rgb(0xDE8034).cgColor)
    for (row, line) in arrow.enumerated() {
        for (column, symbol) in line.enumerated() where symbol == "A" {
            context.fill(CGRect(x: 268 + column * 8, y: 204 + row * 8, width: 8, height: 8))
        }
    }

    // 이름표 — Finder 라벨이 라이트(검정)·다크(흰색) 어느 쪽이어도 읽히는 중간 밝기
    context.setFillColor(rgb(0x8C74A8).cgColor)
    for x in [170.0, 470.0] {
        context.addPath(CGPath(
            roundedRect: CGRect(x: x - 70, y: 291, width: 140, height: 28),
            cornerWidth: 14, cornerHeight: 14, transform: nil
        ))
        context.fillPath()
    }

    write(
        "Applications에 넣고 열면 메뉴바에서 만나요", size: 14, weight: .medium,
        color: ink, centerY: 358
    )
}

// MARK: - 앱 아이콘

/// 1024 기준. macOS 아이콘 격자(824 둥근 사각형, 바깥 100 여백)를 따른다.
func drawIcon(_ context: CGContext) {
    let plate = CGRect(x: 100, y: 100, width: 824, height: 824)
    context.addPath(CGPath(roundedRect: plate, cornerWidth: 185, cornerHeight: 185, transform: nil))
    context.clip()
    context.setFillColor(rgb(0xFFE3BC).cgColor)
    context.fill(plate)
    fillNotch(CGRect(x: 172, y: 100, width: 680, height: 230), radius: 70, in: context)
    drawPeekingCat(centerX: 512, ledge: 330, pixel: 32, in: context)
}

// MARK: - 출력

let arguments = CommandLine.arguments
guard arguments.count == 3 else {
    fatalError("사용법: render <배경 출력 폴더> <iconset 출력 폴더>")
}
for (suffix, scale) in [("", 1.0), ("@2x", 2.0)] {
    render(
        size: CGSize(width: 640, height: 440), scale: scale,
        to: "\(arguments[1])/background\(suffix).png", draw: drawBackground
    )
}
for points in [16, 32, 128, 256, 512] {
    for (suffix, scale) in [("", 1), ("@2x", 2)] {
        render(
            size: CGSize(width: 1024, height: 1024), scale: CGFloat(points * scale) / 1024,
            to: "\(arguments[2])/icon_\(points)x\(points)\(suffix).png", draw: drawIcon
        )
    }
}
