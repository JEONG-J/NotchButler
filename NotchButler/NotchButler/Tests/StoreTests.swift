//
//  StoreTests.swift
//  NotchButlerTests
//
//  Created by 제옹(euijjang97) on 12/11/26.
//

import Foundation
import Testing
@testable import NotchButler

@MainActor
@Suite("집사 패스 — 잠금 규칙과 화면에 쓰는 선택값")
struct StoreTests {

    private func makeDefaults() throws -> UserDefaults {
        let suite = "com.app.notchbutler.tests.store.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defaults.removePersistentDomain(forName: suite)
        return defaults
    }

    @Test("무료는 고양이와 고개 내밀기·편지 배달뿐이다")
    func freeItems() {
        #expect(ButlerCharacter.allCases.filter(\.isFree) == [.cat])
        #expect(ReactionStyle.allCases.filter(\.isFree) == [.peek, .letter])
    }

    @Test("집사 패스이고 취소되지 않은 거래만 잠금을 푼다")
    func unlockingTransactions() {
        #expect(Store.unlocks(productID: Store.passProductID, revocationDate: nil))
        #expect(!Store.unlocks(productID: Store.passProductID, revocationDate: .now))
        #expect(!Store.unlocks(productID: "com.app.notchbutler.other", revocationDate: nil))
    }

    @Test("잠긴 값이 저장돼 있으면 화면만 기본값이고, 저장값은 남아 패스가 확인되면 돌아온다")
    func lockedSelectionIsKept() throws {
        let defaults = try makeDefaults()
        defaults.set("fox", forKey: "character")
        defaults.set("hang", forKey: ButlerModel.reactionStyleKey)
        let store = Store()
        let model = ButlerModel(defaults: defaults, store: store)

        #expect(model.character == .cat)
        #expect(model.reactionStyle == .peek)
        #expect(defaults.string(forKey: "character") == "fox")
        #expect(defaults.string(forKey: ButlerModel.reactionStyleKey) == "hang")

        store.apply(hasPass: true)
        #expect(model.character == .fox)
        #expect(model.reactionStyle == .hang)

        // 환불·가족 공유 해제
        store.apply(hasPass: false)
        #expect(model.character == .cat)
        #expect(model.reactionStyle == .peek)
        #expect(defaults.string(forKey: "character") == "fox")
    }

    @Test("잠긴 칸을 누르면 설정은 그대로이고, 패스를 얻으면 눌러 본 것이 적용된다")
    func previewThenPurchase() throws {
        let defaults = try makeDefaults()
        let store = Store()
        let model = ButlerModel(defaults: defaults, store: store)

        model.select(.rabbit)
        #expect(model.lockedPreview == .character(.rabbit))
        #expect(model.character == .cat)
        #expect(defaults.string(forKey: "character") == nil)

        store.apply(hasPass: true)
        #expect(model.character == .rabbit)
        #expect(model.lockedPreview == nil)
    }

    @Test("무료 반응을 고르면 잠긴 미리보기가 닫히고 저장된다")
    func freeReactionClosesPreview() throws {
        let defaults = try makeDefaults()
        let model = ButlerModel(defaults: defaults, store: Store())

        model.preview(.jump)
        #expect(model.lockedPreview == .reaction(.jump))
        #expect(defaults.string(forKey: ButlerModel.reactionStyleKey) == nil)

        model.preview(.letter)
        #expect(model.lockedPreview == nil)
        #expect(model.reactionStyle == .letter)
    }
}
