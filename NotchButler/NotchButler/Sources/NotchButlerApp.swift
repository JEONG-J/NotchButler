//
//  NotchButlerApp.swift
//  NotchButler
//
//  Created by 제옹(euijjang97) on 12/10/26.
//

import AppKit
import SwiftUI

@main
struct NotchButlerApp: App {

    // MARK: - Property

    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    // MARK: - Body

    var body: some Scene {
        // 메뉴바 아이콘은 AppDelegate 의 AppMenu(NSStatusItem)가 만든다. 고양이 우클릭 메뉴와 항목을 공유하기 위해서다.
        Settings {
            EmptyView()
        }
    }
}

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {

    // MARK: - Property

    #if DIRECT_DISTRIBUTION
    private let model = ButlerModel(store: Store(distribution: .direct))
    #else
    private let model = ButlerModel()
    #endif
    private var appMenu: AppMenu?
    private var windowController: ButlerWindowController?

    // MARK: - Function

    func applicationDidFinishLaunching(_ notification: Notification) {
        model.store.start()
        let menu = AppMenu(model: model)
        appMenu = menu
        windowController = ButlerWindowController(model: model, menu: menu)
        model.start()
    }
}
