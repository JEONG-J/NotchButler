//
//  NotificationSnapshotTests.swift
//  NotchButlerTests
//
//  Created by 제옹(euijjang97) on 12/10/26.
//

import CoreGraphics
import Testing
@testable import NotchButler

@Suite("NotificationSnapshot — 알림 배너 도착 판정 (창 목록 diff)")
struct NotificationSnapshotTests {

    private let notificationCenterPID: pid_t = 812

    /// `CGWindowListCopyWindowInfo` 가 돌려주는 사전 모양(실측 값 기준)
    private func window(id: Int, pid: pid_t, layer: Int) -> [String: Any] {
        [
            kCGWindowNumber as String: id,
            kCGWindowOwnerPID as String: pid,
            kCGWindowLayer as String: layer,
            kCGWindowOwnerName as String: "알림 센터",
        ]
    }

    @Test("알림 센터의 양수 레이어 창만 배너로 센다")
    func filtersBannerWindows() {
        let windows = [
            window(id: 64, pid: notificationCenterPID, layer: 23),
            // 같은 프로세스의 데스크톱 위젯 창
            window(id: 70, pid: notificationCenterPID, layer: -2_147_483_601),
            // 다른 프로세스(메뉴바)
            window(id: 20, pid: 99, layer: 24),
            window(id: 900, pid: 99, layer: 0),
        ]

        let ids = NotificationSnapshot.bannerWindowIDs(in: windows, ownerPID: notificationCenterPID)

        #expect(ids == [64])
    }

    @Test("필수 값이 빠진 창은 건너뛴다")
    func skipsMalformedWindows() {
        let windows: [[String: Any]] = [
            [kCGWindowNumber as String: 1, kCGWindowLayer as String: 23],
            [kCGWindowOwnerPID as String: notificationCenterPID, kCGWindowLayer as String: 23],
        ]

        #expect(NotificationSnapshot.bannerWindowIDs(in: windows, ownerPID: notificationCenterPID).isEmpty)
    }

    @Test("새 창이 온스크린 목록에 들어오면 도착이다")
    func detectsArrival() {
        #expect(NotificationSnapshot.hasArrival(previous: [], current: [64]))
        // 사라졌던 같은 ID 의 창이 다시 나타나도 도착이다(실측: 창 ID 재사용).
        #expect(NotificationSnapshot.hasArrival(previous: [12], current: [12, 64]))
    }

    @Test("창이 그대로이거나 사라지기만 하면 도착이 아니다")
    func ignoresUnchangedOrRemoved() {
        #expect(!NotificationSnapshot.hasArrival(previous: [64], current: [64]))
        #expect(!NotificationSnapshot.hasArrival(previous: [64], current: []))
        #expect(!NotificationSnapshot.hasArrival(previous: [], current: []))
    }
}
