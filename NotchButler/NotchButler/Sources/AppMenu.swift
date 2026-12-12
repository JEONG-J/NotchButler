//
//  AppMenu.swift
//  NotchButler
//
//  Created by 제옹(euijjang97) on 12/10/26.
//

import AppKit
import ServiceManagement
import SwiftUI
import os

/// 변경에 실패해도 실제로 켜져 있는지와 승인 필요 여부는 따로 표시한다.
struct LoginItemState {
    let status: SMAppService.Status
    let hasFailed: Bool

    var isEnabled: Bool { status == .enabled }
    var needsApproval: Bool { status == .requiresApproval }

    init(status: SMAppService.Status, requestedEnabled: Bool? = nil, didFail: Bool = false) {
        self.status = status
        let unchanged = requestedEnabled.map { $0 != (status == .enabled) } ?? false
        hasFailed = status != .requiresApproval && (didFail || unchanged || status == .notFound)
    }
}

/// 메뉴바 아이콘과 카드형 패널(`NSPopover`). 캐릭터 우클릭도 같은 패널을 캐릭터 옆에 띄운다.
@MainActor
final class AppMenu: NSObject, NSPopoverDelegate {

    // MARK: - Property

    private let model: ButlerModel
    private let statusItem: NSStatusItem
    private let popover = NSPopover()
    /// transient 팝오버는 아이콘을 누르는 순간 먼저 닫힌다. 바로 뒤의 아이콘 클릭은 "닫기"로 본다.
    private var closedAt = Date.distantPast
    private let logger = Logger(subsystem: "com.app.notchbutler", category: "menu")
    /// 패널 창이 뜨고(창) 닫힐 때(`nil`) 알린다. 노치 창이 패널 위로 올라가 예시를 가리지 않게 한다.
    var onPanelWindowChange: ((NSWindow?) -> Void)?

    private static let reopenGuard: TimeInterval = 0.3

    init(model: ButlerModel) {
        self.model = model
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        super.init()
        popover.behavior = .transient
        popover.delegate = self
        statusItem.button?.target = self
        statusItem.button?.action = #selector(togglePanel)
        updateIcon()
        model.onCharacterChange = { [weak self] in self?.updateIcon() }
    }

    // MARK: - Function

    /// 캐릭터를 우클릭(또는 Control-클릭)했을 때 캐릭터 왼쪽에 패널을 띄운다.
    /// 메뉴바 아이콘이 노치 뒤로 숨은 사용자를 위한 출구다.
    func showPanel(relativeTo rect: NSRect, of view: NSView) {
        if popover.isShown {
            popover.performClose(nil)
        }
        show(relativeTo: rect, of: view, preferredEdge: .minX)
    }

    func popoverDidClose(_ notification: Notification) {
        closedAt = .now
        model.panelDidClose()
        model.store.panelDidClose()
        statusItem.button?.highlight(false)
        onPanelWindowChange?(nil)
        // 닫힌 동안 미리보기 애니메이션이 돌지 않도록 내용을 내린다.
        popover.contentViewController = nil
    }

    @objc private func togglePanel() {
        if popover.isShown {
            popover.performClose(nil)
            return
        }
        guard Date.now.timeIntervalSince(closedAt) > Self.reopenGuard,
              let button = statusItem.button else { return }
        show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
        button.highlight(true)
    }

    private func show(relativeTo rect: NSRect, of view: NSView, preferredEdge: NSRectEdge) {
        model.store.panelWillOpen()
        let panel = ButlerPanelView(
            model: model, actions: actions,
            loginItem: LoginItemState(status: SMAppService.mainApp.status)
        )
        let content = NSHostingController(rootView: panel)
        content.sizingOptions = .preferredContentSize
        popover.contentViewController = content
        // 에이전트 앱이라 먼저 활성화해야 패널이 key 가 되어 첫 클릭·Esc 가 바로 먹는다.
        NSApp.activate()
        popover.show(relativeTo: rect, of: view, preferredEdge: preferredEdge)
        content.view.window?.makeKey()
        onPanelWindowChange?(content.view.window)
    }

    private var actions: PanelActions {
        PanelActions(
            peekSoon: { [weak self] in
                // 패널이 닫혀야 노치 아래 연출이 가리지 않는다.
                self?.popover.performClose(nil)
                self?.model.peekSoon()
            },
            previewReaction: { [weak self] style in
                // 패널은 열어 둔 채 노치에서 바로 예시를 보여 준다.
                self?.model.preview(style)
            },
            togglePause: { [weak self] in
                self?.model.togglePause()
                self?.updateIcon()
            },
            selectCharacter: { [weak self] character in
                self?.model.select(character)
                self?.updateIcon()
            },
            toggleLoginItem: { [weak self] in
                self?.toggleLoginItem() ?? LoginItemState(status: SMAppService.mainApp.status)
            },
            openLoginItems: {
                SMAppService.openSystemSettingsLoginItems()
            },
            restorePurchases: { [weak self] in
                // 패널이 닫혀도 복원은 이어지고 결과는 다시 열었을 때 확인할 수 있다.
                Task { await self?.model.store.restore() }
            },
            showAbout: { [weak self] in
                self?.popover.performClose(nil)
                self?.showAbout()
            },
            quit: {
                NSApp.terminate(nil)
            }
        )
    }

    /// 캐릭터에 맞는 아이콘. 숨긴 동안은 속이 빈 모양으로 상태를 보여 준다.
    private func updateIcon() {
        let character = model.character
        let description = String(localized: "노치 집사")
        if let symbol = character.symbolName {
            statusItem.button?.image = NSImage(
                systemSymbolName: model.isPaused ? symbol : "\(symbol).fill",
                accessibilityDescription: description
            )
        } else {
            let image = Self.pixelIcon(character.art, hollow: model.isPaused)
            image.accessibilityDescription = description
            statusItem.button?.image = image
        }
    }

    /// SF Symbol 이 없는 캐릭터는 머리 픽셀을 1pt 한 칸으로 찍은 template 이미지를 쓴다.
    /// 채운 모양은 눈을 비워 얼굴이 보이게 하고, 빈 모양은 윤곽과 눈만 그린다.
    private static func pixelIcon(_ art: CharacterArt, hollow: Bool) -> NSImage {
        let face = PixelSprite.face(art, eyes: .open(look: 0), mouthOpen: false)
        let size = NSSize(width: PixelSprite.headWidth, height: PixelSprite.headHeight)
        let image = NSImage(size: size, flipped: true) { _ in
            NSColor.black.setFill()
            for (row, line) in face.enumerated() {
                for (column, symbol) in line.enumerated() {
                    let isEye = symbol == "E" || symbol == "H"
                    let isDrawn = hollow ? symbol == "K" || isEye : symbol != "." && !isEye
                    guard isDrawn else { continue }
                    NSRect(x: column, y: row, width: 1, height: 1).fill()
                }
            }
            return true
        }
        image.isTemplate = true
        return image
    }

    /// 로그인 항목을 켜거나 끄고 바뀐 상태를 돌려준다.
    private func toggleLoginItem() -> LoginItemState {
        let service = SMAppService.mainApp
        let enable = service.status != .enabled
        var didFail = false
        do {
            if enable {
                try service.register()
            } else {
                try service.unregister()
            }
        } catch {
            didFail = true
            logger.error("로그인 항목 변경 실패: \(error.localizedDescription, privacy: .public)")
        }
        return LoginItemState(status: service.status, requestedEnabled: enable, didFail: didFail)
    }

    private func showAbout() {
        let centered = NSMutableParagraphStyle()
        centered.alignment = .center
        let credits = NSAttributedString(
            string: String(localized: "만든 사람: 제옹(euijjang97)"),
            attributes: [
                .font: NSFont.systemFont(ofSize: NSFont.smallSystemFontSize),
                .foregroundColor: NSColor.labelColor,
                .paragraphStyle: centered,
            ]
        )
        NSApp.activate()
        NSApp.orderFrontStandardAboutPanel(options: [
            .applicationName: String(localized: "노치 집사"),
            .credits: credits,
        ])
    }
}
