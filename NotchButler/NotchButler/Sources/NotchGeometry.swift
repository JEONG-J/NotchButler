//
//  NotchGeometry.swift
//  NotchButler
//
//  Created by 제옹(euijjang97) on 12/10/26.
//

import AppKit

/// 노치 위치와 오버레이 창 배치를 계산한다. 화면 값만 받아 계산하는 순수 로직이라 테스트 대상이다.
///
/// 좌표 규칙
/// - `notchRect`·`panelFrame`: AppKit 화면 좌표(좌하단 원점, y 위로 증가).
/// - `notchInPanel`·`Placement`: 창 안 SwiftUI 좌표(좌상단 원점, y 아래로 증가).
struct NotchLayout: Equatable {

    // MARK: - Property

    /// 노치가 없는 맥에서 그리는 가짜 노치(알약)의 너비
    static let fakeNotchWidth: CGFloat = 200
    /// 메뉴바 높이를 알 수 없을 때(자동 숨김 등) 쓰는 가짜 노치 높이
    static let fallbackMenuBarHeight: CGFloat = 24
    /// 가짜 노치의 최소 칸 크기 — 1pt 면 고양이가 점처럼 작아진다.
    static let fakeNotchMinimumPixel: CGFloat = 2

    let notchRect: CGRect
    let isFakeNotch: Bool
    /// 픽셀 아트 한 칸의 크기(pt). 정수 pt 라 레티나·비레티나 모두 선명하다.
    let pixel: CGFloat
    /// 노치 아래로 내민 머리의 한 칸. 메뉴바 높이 제약이 없어 걸터앉은 모습보다 한 단계 크게 그린다.
    var peekPixel: CGFloat { pixel + 1 }

    /// 노치 좌우로 창을 넓히는 폭 — 걸터앉은 고양이와 zZ·하트가 들어갈 자리
    var sideMargin: CGFloat { pixel * 40 }
    /// 노치 아래로 창을 늘리는 높이 — 내민 머리, 늘어뜨린 다리·꼬리, 떠오르는 하트 자리
    var belowHeight: CGFloat { pixel * 32 }

    var panelFrame: CGRect {
        CGRect(
            x: notchRect.minX - sideMargin,
            y: notchRect.minY - belowHeight,
            width: notchRect.width + sideMargin * 2,
            height: notchRect.height + belowHeight
        )
    }

    var notchInPanel: CGRect {
        CGRect(x: sideMargin, y: 0, width: notchRect.width, height: notchRect.height)
    }

    /// 걸터앉은 고양이 그리드의 좌상단(창 좌표). 다리가 걸치는 선(그리드 15행)이 노치 아래 변과 맞는다.
    var sittingOrigin: CGPoint {
        CGPoint(
            x: notchInPanel.minX - CGFloat(PixelSprite.sittingWidth) * pixel,
            y: notchInPanel.maxY - CGFloat(PixelSprite.sittingLedgeRow) * pixel
        )
    }

    /// 노치 아래로 내민 머리 그리드의 좌상단(창 좌표, `peekPixel` 칸). 귀 끝 한 칸이 노치 안에 걸친다.
    var peekOrigin: CGPoint {
        CGPoint(
            x: notchInPanel.midX - CGFloat(PixelSprite.peekWidth) * peekPixel / 2,
            y: notchInPanel.maxY - peekPixel
        )
    }

    // MARK: - Function

    /// 화면 값으로 노치 배치를 계산한다.
    ///
    /// 노치가 있으면 `safeAreaInsets.top > 0` 이고 좌우 보조 영역이 있다. 노치 너비는
    /// 화면 너비에서 좌우 보조 영역 너비를 뺀 값이다. 없으면 가짜 노치를 가운데 둔다.
    /// 가짜 노치는 칸을 최소 2pt 로 두고, 걸터앉은 고양이(16칸)가 들어가도록 메뉴바보다 높일 수 있다.
    static func make(
        screenFrame: CGRect,
        visibleFrame: CGRect,
        safeAreaTop: CGFloat,
        auxiliaryTopLeft: CGRect?,
        auxiliaryTopRight: CGRect?
    ) -> NotchLayout {
        if safeAreaTop > 0, let left = auxiliaryTopLeft, let right = auxiliaryTopRight,
           !left.isEmpty, !right.isEmpty {
            let notch = CGRect(
                x: screenFrame.minX + left.width,
                y: screenFrame.maxY - safeAreaTop,
                width: screenFrame.width - left.width - right.width,
                height: safeAreaTop
            )
            return NotchLayout(notchRect: notch, isFakeNotch: false, pixel: pixelSize(for: safeAreaTop))
        }
        let menuBarHeight = screenFrame.maxY - visibleFrame.maxY
        let barHeight = menuBarHeight > 0 ? menuBarHeight : fallbackMenuBarHeight
        let pixel = max(fakeNotchMinimumPixel, pixelSize(for: barHeight))
        let height = max(barHeight, pixel * 16)
        let notch = CGRect(
            x: screenFrame.midX - fakeNotchWidth / 2,
            y: screenFrame.maxY - height,
            width: fakeNotchWidth,
            height: height
        )
        return NotchLayout(notchRect: notch, isFakeNotch: true, pixel: pixel)
    }

    /// 걸터앉은 고양이(15행)가 메뉴바 높이 안에 들어가는 가장 큰 정수 픽셀 크기
    static func pixelSize(for notchHeight: CGFloat) -> CGFloat {
        max(1, (notchHeight / 16).rounded(.down))
    }

    /// 그림의 시작점과 잘린 뒤 클릭할 수 있는 몸 또는 머리 영역.
    struct Placement {
        let origin: CGPoint
        let hitRect: CGRect
    }

    var doorway: CGRect {
        CGRect(x: 0, y: 0, width: notchInPanel.minX, height: panelFrame.height)
    }

    func sitting(slide: CGFloat = 0, lift: CGFloat = 0, shift: Int = 0) -> Placement {
        let columns = (CGFloat(PixelSprite.sittingWidth) * slide).rounded() + CGFloat(shift)
        let origin = CGPoint(x: sittingOrigin.x + columns * pixel, y: sittingOrigin.y + lift)
        // 꼬리와 노치 왼쪽 경계 너머로 사라진 부분은 뺀다.
        let body = CGRect(
            x: origin.x + CGFloat(PixelSprite.tailColumns) * pixel,
            y: origin.y,
            width: CGFloat(PixelSprite.sittingWidth - PixelSprite.tailColumns) * pixel,
            height: CGFloat(PixelSprite.sittingBodyHeight) * pixel
        )
        return Placement(origin: origin, hitRect: body.intersection(doorway))
    }

    func peeking(hiddenRows: Int = 0, shift: Int = 0, holdsLetter: Bool = false) -> Placement {
        let origin = CGPoint(
            x: peekOrigin.x + CGFloat(shift) * peekPixel,
            y: peekOrigin.y - CGFloat(hiddenRows) * peekPixel
        )
        let rows = holdsLetter ? PixelSprite.letterRow + PixelSprite.letter.count
            : PixelSprite.peekHeight
        let head = CGRect(
            origin: origin,
            size: CGSize(
                width: CGFloat(PixelSprite.peekWidth) * peekPixel,
                height: CGFloat(rows) * peekPixel
            )
        )
        let below = CGRect(
            x: 0, y: notchInPanel.maxY, width: panelFrame.width, height: belowHeight
        )
        return Placement(origin: origin, hitRect: head.intersection(below))
    }

    /// 창 좌표 사각형을 화면 좌표로 바꾼다.
    func screenRect(fromPanel rect: CGRect) -> CGRect {
        CGRect(
            x: panelFrame.minX + rect.minX,
            y: panelFrame.maxY - rect.maxY,
            width: rect.width,
            height: rect.height
        )
    }
}

extension NotchLayout {

    /// 노치가 있는 첫 화면(내장 디스플레이), 없으면 주 화면 기준으로 계산한다.
    @MainActor
    static func current() -> NotchLayout? {
        let screen = NSScreen.screens.first { $0.safeAreaInsets.top > 0 } ?? NSScreen.main
        guard let screen else { return nil }
        return make(
            screenFrame: screen.frame,
            visibleFrame: screen.visibleFrame,
            safeAreaTop: screen.safeAreaInsets.top,
            auxiliaryTopLeft: screen.auxiliaryTopLeftArea,
            auxiliaryTopRight: screen.auxiliaryTopRightArea
        )
    }
}
