//
//  ButlerWindowController.swift
//  NotchButler
//
//  Created by 제옹(euijjang97) on 12/10/26.
//

import AppKit
import SwiftUI

/// 노치 위에 떠 있는 투명 패널. 고양이가 보이는 영역에서만 클릭을 받고 나머지는 아래 앱으로 통과시킨다.
@MainActor
final class ButlerWindowController {

    // MARK: - Property

    private let model: ButlerModel
    private let menu: AppMenu
    private let panel: NSPanel
    private lazy var hostingView = NSHostingView(rootView: overlay)
    private var hitRect = CGRect.null
    private var overlay: ButlerView {
        ButlerView(model: model, layout: layout) { [weak self] rect in
            self?.hitRect = rect
            self?.updateMouseHandling()
        }
    }
    private var layout: NotchLayout
    /// 이벤트 모니터 토큰. 앱이 끝날 때까지 유지한다.
    private var eventMonitors: [Any] = []
    private var screenObserver: NSObjectProtocol?

    init?(model: ButlerModel, menu: AppMenu) {
        guard let layout = NotchLayout.current() else { return nil }
        self.model = model
        self.menu = menu
        self.layout = layout

        panel = NSPanel(
            contentRect: layout.panelFrame,
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = false
        // 실측: 메뉴바 창은 레이어 24, 알림 배너는 23. .statusBar(25)면 노치 옆 메뉴바 위에 보인다.
        panel.level = .statusBar
        panel.collectionBehavior = [.canJoinAllSpaces, .stationary, .fullScreenAuxiliary, .ignoresCycle]
        panel.hidesOnDeactivate = false
        panel.ignoresMouseEvents = true
        panel.acceptsMouseMovedEvents = true

        hostingView.sizingOptions = []
        panel.contentView = hostingView
        panel.setFrame(layout.panelFrame, display: false)
        panel.orderFrontRegardless()

        installObservers()
        model.onStateChange = { [weak self] in self?.updateMouseHandling() }
        menu.onPanelWindowChange = { [weak self] window in self?.raise(above: window) }
    }

    // MARK: - Function

    private func installObservers() {
        screenObserver = NotificationCenter.default.addObserver(
            forName: NSApplication.didChangeScreenParametersNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated { self?.relayout() }
        }
        // 다른 앱 위에서 움직이는 마우스(전역)와 이 패널 위에서 움직이는 마우스(로컬)를 모두 본다.
        // 마우스 이벤트 전역 모니터는 손쉬운 사용 권한이 필요 없다.
        if let global = NSEvent.addGlobalMonitorForEvents(
            matching: [.mouseMoved, .leftMouseDragged],
            handler: { [weak self] _ in
                MainActor.assumeIsolated { self?.updateMouseHandling() }
            }
        ) {
            eventMonitors.append(global)
        }
        if let local = NSEvent.addLocalMonitorForEvents(
            matching: [.mouseMoved, .leftMouseDown, .rightMouseDown],
            handler: { [weak self] event in
                // NSEvent 는 Sendable 이 아니라 격리 경계를 넘기지 않고 종류·창·위치만 넘긴다.
                let wantsMenu = event.type == .rightMouseDown
                    || (event.type == .leftMouseDown && event.modifierFlags.contains(.control))
                let isClick = event.type == .leftMouseDown && !wantsMenu
                let window = event.window
                let location = event.locationInWindow
                let consumed = MainActor.assumeIsolated {
                    self?.handleLocal(
                        isClick: isClick, wantsMenu: wantsMenu, in: window, at: location
                    ) ?? false
                }
                return consumed ? nil : event
            }
        ) {
            eventMonitors.append(local)
        }
    }

    /// 패널 클릭이면 캐릭터를 찌르거나(왼쪽) 설정 패널을 띄우고(오른쪽·Control) 이벤트를 소비한다(`true`).
    private func handleLocal(
        isClick: Bool, wantsMenu: Bool, in window: NSWindow?, at location: CGPoint
    ) -> Bool {
        guard isClick || wantsMenu, window === panel,
              isOverCat(at: panel.convertPoint(toScreen: location)) else {
            updateMouseHandling()
            return false
        }
        if wantsMenu {
            // 다음 런루프에 창을 띄우되, 위치는 클릭한 프레임을 따른다.
            let anchor = hitRect
            Task { [weak self] in self?.showPanelAtCat(anchor) }
        } else {
            model.poke()
        }
        return true
    }

    /// 클릭한 프레임은 SwiftUI(위가 0) 좌표라 뷰에 맞게 뒤집어 넘긴다.
    private func showPanelAtCat(_ anchor: CGRect) {
        var rect = anchor
        if !hostingView.isFlipped {
            rect.origin.y = hostingView.bounds.height - rect.maxY
        }
        menu.showPanel(relativeTo: rect, of: hostingView)
    }

    /// 설정 패널이 열려 있으면 그보다 한 단계 위로 올려, 패널이 노치 아래 반응 자리를 덮어도
    /// 예시가 보이게 한다. 패널이 닫히면 원래 레벨로 돌아간다.
    private func raise(above window: NSWindow?) {
        let base = NSWindow.Level.statusBar
        guard let window, window.level >= base else {
            panel.level = base
            return
        }
        panel.level = NSWindow.Level(rawValue: window.level.rawValue + 1)
    }

    private func isOverCat(at point: CGPoint) -> Bool {
        guard !model.isPaused, !hitRect.isEmpty else { return false }
        return layout.screenRect(fromPanel: hitRect).contains(point)
    }

    /// 마우스가 고양이 위에 있을 때만 패널이 클릭을 받는다.
    private func updateMouseHandling() {
        let shouldIgnore = !isOverCat(at: NSEvent.mouseLocation)
        if panel.ignoresMouseEvents != shouldIgnore {
            panel.ignoresMouseEvents = shouldIgnore
        }
    }

    /// 해상도 변경·외부 모니터 연결/해제 시 노치 위치를 다시 계산한다.
    private func relayout() {
        guard let next = NotchLayout.current(), next != layout else { return }
        layout = next
        hostingView.rootView = overlay
        panel.setFrame(next.panelFrame, display: true)
        updateMouseHandling()
    }
}
