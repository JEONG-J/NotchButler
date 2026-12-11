//
//  NotificationWatcher.swift
//  NotchButler
//
//  Created by 제옹(euijjang97) on 12/10/26.
//

import AppKit
import CoreGraphics

/// 창 목록 스냅샷에서 알림 배너 도착을 판단하는 순수 로직
///
/// 실측(macOS 27.2): 배너가 뜨면 알림 센터(`com.apple.notificationcenterui`, 소유자 이름은
/// 시스템 언어에 따라 "알림 센터"처럼 바뀐다)가 화면 전체 크기의 레이어 23 창을 온스크린으로 올리고,
/// 배너가 사라지면 내린다. 같은 창 ID 를 재사용하므로 "온스크린 목록에 새로 들어온 창"을 도착으로 본다.
/// 같은 프로세스의 데스크톱 위젯 창은 음수 레이어라 레이어 > 0 조건으로 거른다.
/// 창 제목·내용은 읽지 않는다(소유자 PID·레이어·창 ID 만 쓴다).
enum NotificationSnapshot {

    static func bannerWindowIDs(in windows: [[String: Any]], ownerPID: pid_t) -> Set<Int> {
        var ids = Set<Int>()
        for window in windows {
            guard let pid = window[kCGWindowOwnerPID as String] as? pid_t, pid == ownerPID,
                  let layer = window[kCGWindowLayer as String] as? Int, layer > 0,
                  let id = window[kCGWindowNumber as String] as? Int
            else { continue }
            ids.insert(id)
        }
        return ids
    }

    static func hasArrival(previous: Set<Int>, current: Set<Int>) -> Bool {
        !current.isSubset(of: previous)
    }
}

/// 창 목록을 폴링해 알림 도착을 알려 준다. 화면 기록 권한 없이 얻을 수 있는 정보만 쓴다.
@MainActor
final class NotificationWatcher {

    // MARK: - Property

    private static let notificationCenterBundleID = "com.apple.notificationcenterui"

    private var notificationCenter: NSRunningApplication?
    /// 직전 스냅샷. 첫 폴링에서는 이미 떠 있는 배너를 새 도착으로 보지 않도록 비워 둔다.
    private var previousIDs: Set<Int>?

    // MARK: - Function

    /// 한 번 폴링한다. 직전 폴링 이후 새 배너 창이 나타났으면 `true`.
    func poll() -> Bool {
        if notificationCenter?.isTerminated ?? true {
            notificationCenter = NSRunningApplication
                .runningApplications(withBundleIdentifier: Self.notificationCenterBundleID).first
        }
        guard let pid = notificationCenter?.processIdentifier else { return false }
        let windows = CGWindowListCopyWindowInfo([.optionOnScreenOnly], kCGNullWindowID)
            as? [[String: Any]] ?? []
        let currentIDs = NotificationSnapshot.bannerWindowIDs(in: windows, ownerPID: pid)
        defer { previousIDs = currentIDs }
        guard let previousIDs else { return false }
        return NotificationSnapshot.hasArrival(previous: previousIDs, current: currentIDs)
    }

    func reset() {
        previousIDs = nil
    }
}
