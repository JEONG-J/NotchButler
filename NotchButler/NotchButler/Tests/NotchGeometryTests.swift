//
//  NotchGeometryTests.swift
//  NotchButlerTests
//
//  Created by 제옹(euijjang97) on 12/10/26.
//

import CoreGraphics
import Testing
@testable import NotchButler

@Suite("NotchLayout — 노치·창 배치 계산 (노치 있음·없음)")
struct NotchGeometryTests {

    /// 실측한 14인치 MacBook Pro 내장 디스플레이 값(macOS 27.2)
    private func measuredNotchLayout() -> NotchLayout {
        NotchLayout.make(
            screenFrame: CGRect(x: 0, y: 0, width: 1710, height: 1107),
            visibleFrame: CGRect(x: 0, y: 0, width: 1710, height: 1073),
            safeAreaTop: 33.5,
            auxiliaryTopLeft: CGRect(x: 0, y: 1073.5, width: 762.5, height: 33.5),
            auxiliaryTopRight: CGRect(x: 947.5, y: 1073.5, width: 762.5, height: 33.5)
        )
    }

    @Test("노치가 있으면 좌우 보조 영역 사이를 노치로 본다")
    func realNotch() {
        let layout = measuredNotchLayout()

        #expect(!layout.isFakeNotch)
        #expect(layout.notchRect == CGRect(x: 762.5, y: 1073.5, width: 185, height: 33.5))
        #expect(layout.pixel == 2)
        // 창은 노치 좌우로 80pt, 아래로 64pt 넓고 화면 위 끝에 붙는다.
        #expect(layout.panelFrame == CGRect(x: 682.5, y: 1009.5, width: 345, height: 97.5))
        #expect(layout.panelFrame.maxY == 1107)
    }

    @Test("노치가 없으면 가짜 노치를 가운데 두고, 칸을 2pt 로 지키도록 메뉴바보다 높인다")
    func noNotch() {
        let layout = NotchLayout.make(
            screenFrame: CGRect(x: 0, y: 0, width: 1440, height: 900),
            visibleFrame: CGRect(x: 0, y: 0, width: 1440, height: 875),
            safeAreaTop: 0,
            auxiliaryTopLeft: nil,
            auxiliaryTopRight: nil
        )

        #expect(layout.isFakeNotch)
        // 메뉴바 25pt 면 floor(25/16) = 1pt 라 점처럼 작아진다. 2pt × 16칸 = 32pt 로 늘린다.
        #expect(layout.notchRect == CGRect(x: 620, y: 868, width: 200, height: 32))
        #expect(layout.pixel == 2)
        #expect(layout.peekPixel == 3)
    }

    @Test("원점이 옮겨진 화면에서도 화면 좌표 기준으로 계산한다")
    func offsetScreen() {
        let layout = NotchLayout.make(
            screenFrame: CGRect(x: -1920, y: 200, width: 1920, height: 1080),
            visibleFrame: CGRect(x: -1920, y: 200, width: 1920, height: 1056),
            safeAreaTop: 0,
            auxiliaryTopLeft: nil,
            auxiliaryTopRight: nil
        )

        #expect(layout.notchRect == CGRect(x: -1060, y: 1248, width: 200, height: 32))
        #expect(layout.panelFrame.maxY == 1280)
    }

    @Test("메뉴바가 숨겨져 높이를 알 수 없으면 기본 높이를 쓴다")
    func hiddenMenuBar() {
        let layout = NotchLayout.make(
            screenFrame: CGRect(x: 0, y: 0, width: 1440, height: 900),
            visibleFrame: CGRect(x: 0, y: 0, width: 1440, height: 900),
            safeAreaTop: 0,
            auxiliaryTopLeft: nil,
            auxiliaryTopRight: nil
        )

        // 기본 높이 24pt 도 2pt 칸에는 모자라 16칸 높이를 쓴다.
        #expect(layout.notchRect.height == max(NotchLayout.fallbackMenuBarHeight, 32))
        #expect(layout.notchRect.maxY == 900)
        #expect(layout.pixel == NotchLayout.fakeNotchMinimumPixel)
    }

    @Test("보조 영역 하나가 비어 있으면 노치가 없는 화면으로 본다")
    func missingAuxiliaryArea() {
        let layout = NotchLayout.make(
            screenFrame: CGRect(x: 0, y: 0, width: 1710, height: 1107),
            visibleFrame: CGRect(x: 0, y: 0, width: 1710, height: 1073),
            safeAreaTop: 33.5,
            auxiliaryTopLeft: CGRect(x: 0, y: 1073.5, width: 762.5, height: 33.5),
            auxiliaryTopRight: nil
        )

        #expect(layout.isFakeNotch)
    }

    @Test("가짜 노치는 메뉴바가 충분히 높으면 메뉴바 높이를 그대로 쓴다")
    func tallMenuBarFakeNotch() {
        let layout = NotchLayout.make(
            screenFrame: CGRect(x: 0, y: 0, width: 1440, height: 900),
            visibleFrame: CGRect(x: 0, y: 0, width: 1440, height: 860),
            safeAreaTop: 0,
            auxiliaryTopLeft: nil,
            auxiliaryTopRight: nil
        )

        #expect(layout.pixel == 2)
        #expect(layout.notchRect.height == 40)
    }

    @Test("내민 머리는 걸터앉은 모습보다 한 칸 크게(3pt) 그리고 노치 가운데 아래에 둔다")
    func peekUsesLargerPixel() {
        let layout = measuredNotchLayout()
        let head = layout.peeking().hitRect

        #expect(layout.pixel == 2)
        #expect(layout.peekPixel == 3)
        #expect(head.size == CGSize(width: 48, height: 36))
        #expect(head.midX == layout.notchInPanel.midX)
    }

    /// 앞발(-4열)·두리번 이동(±1열)·`!`(17~19열)·뻗은 앞발(17~20열)과
    /// 튀어나온 머리(-1행)·뻗은 앞발(6행)까지 포함한 peek 연출 전체 영역(창 좌표)
    private func peekExtent(_ layout: NotchLayout) -> CGRect {
        let cell = layout.peekPixel
        let origin = layout.peekOrigin
        return CGRect(
            x: origin.x - 5 * cell,
            y: layout.notchInPanel.maxY,
            width: 26 * cell,
            height: CGFloat(PixelSprite.peekHeight + 1) * cell
        )
    }

    @Test(
        "peek 연출 전체가 창 안에 들어가고 오른쪽 위 알림 배너 자리와 겹치지 않는다",
        arguments: [
            // 14인치 실측(넓게 보기)
            CGRect(x: 0, y: 0, width: 1710, height: 1107),
            // 13인치 기본(1280pt 폭)
            CGRect(x: 0, y: 0, width: 1280, height: 832),
        ]
    )
    func peekFitsPanelAndAvoidsBanner(screen: CGRect) {
        let notchWidth: CGFloat = 185
        let side = (screen.width - notchWidth) / 2
        let layout = NotchLayout.make(
            screenFrame: screen,
            visibleFrame: CGRect(x: 0, y: 0, width: screen.width, height: screen.height - 33.5),
            safeAreaTop: 33.5,
            auxiliaryTopLeft: CGRect(x: 0, y: screen.maxY - 33.5, width: side, height: 33.5),
            auxiliaryTopRight: CGRect(
                x: screen.maxX - side, y: screen.maxY - 33.5, width: side, height: 33.5
            )
        )
        let extent = peekExtent(layout)
        // 알림 배너: 폭 약 344pt, 화면 오른쪽에서 약 16pt 안쪽(실측 추정값)
        let bannerMinX = screen.maxX - 16 - 344

        #expect(CGRect(origin: .zero, size: layout.panelFrame.size).contains(extent))
        #expect(layout.screenRect(fromPanel: extent).maxX < bannerMinX)
    }

    @Test("고양이 클릭 영역은 창 안에 있고, 상태에 따라 자리가 바뀐다")
    func catRectsStayInsidePanel() {
        let layout = measuredNotchLayout()
        let bounds = CGRect(origin: .zero, size: layout.panelFrame.size)
        let sitting = layout.sitting().hitRect
        let peeking = layout.peeking().hitRect

        #expect(bounds.contains(sitting))
        #expect(bounds.contains(peeking))
        // 걸터앉으면 노치 왼쪽, 내다보면 노치 아래
        #expect(sitting.maxX <= layout.notchInPanel.minX)
        #expect(peeking.minY >= layout.notchInPanel.maxY)
    }

    @Test("미끄러지는 몸은 노치 왼쪽 경계에서 잘리고 꼬리만 남으면 클릭을 통과시킨다")
    func sittingClipping() {
        let layout = measuredNotchLayout()
        let sitting = layout.sitting().hitRect
        let sliding = layout.sitting(slide: 0.5).hitRect

        #expect(sliding.minX == sitting.minX + 10 * layout.pixel)
        #expect(sliding.maxX == layout.notchInPanel.minX)
        #expect(layout.sitting(slide: 0.9).hitRect.isEmpty)
        #expect(layout.sitting(slide: 1).hitRect.isEmpty)
    }

    @Test("내민 머리는 숨은 행을 빼고 아래로 튀어나온 행과 편지의 마지막 한 줄을 포함한다")
    func peekingClipping() {
        let layout = measuredNotchLayout()
        let head = layout.peeking().hitRect
        let shifted = layout.peeking(hiddenRows: 9, shift: -1).hitRect

        #expect(shifted.minY == layout.notchInPanel.maxY)
        #expect(shifted.height == 3 * layout.peekPixel)
        #expect(shifted.minX == head.minX - layout.peekPixel)
        #expect(layout.peeking(hiddenRows: -1).hitRect.height == head.height + layout.peekPixel)
        #expect(layout.peeking(holdsLetter: true).hitRect.height == head.height + layout.peekPixel)
        #expect(layout.peeking(hiddenRows: 13, holdsLetter: true).hitRect.isEmpty)
    }

    @Test("창 좌표를 화면 좌표로 바꾸면 y 축이 뒤집힌다")
    func panelToScreen() {
        let layout = measuredNotchLayout()
        let rect = layout.screenRect(fromPanel: CGRect(x: 0, y: 0, width: 10, height: 5))

        #expect(rect == CGRect(x: 682.5, y: 1102, width: 10, height: 5))
    }
}
