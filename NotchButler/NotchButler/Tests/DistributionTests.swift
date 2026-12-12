//
//  DistributionTests.swift
//  NotchButlerTests
//
//  Created by 제옹(euijjang97) on 12/12/26.
//

import Foundation
import StoreKit
import Testing
@testable import NotchButler

@MainActor
@Suite("배포판별 캐릭터·알림 반응과 구매 지원")
struct DistributionTests {

    @Test("기본 스토어는 전체 캐릭터와 인앱 구매를 제공한다")
    func appStoreIsDefault() {
        let store = Store()
        #expect(store.distribution == .appStore)
        #expect(store.supportsPurchases)
        #expect(store.availableCharacters == ButlerCharacter.allCases)
        #expect(store.availableCharacters.count == 18)
    }

    @Test("직접 배포판은 1.0.0의 캐릭터 8종과 반응 5개를 열고 기존 선택과 털색을 읽는다")
    func directDistributionKeepsOriginalSelections() throws {
        let suite = "com.app.notchbutler.tests.direct.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        defaults.set("fox", forKey: "character")
        defaults.set("arctic", forKey: "furColor.fox")
        defaults.set("hang", forKey: "reactionStyle")
        let store = Store(distribution: .direct)
        let model = ButlerModel(defaults: defaults, store: store)

        #expect(model.character == .fox)
        #expect(model.furColor.id == "arctic")
        #expect(model.reactionStyle == .hang)
        #expect(store.availableCharacters == [
            .cat, .shiba, .rabbit, .hamster, .penguin, .panda, .tiger, .fox
        ])
        for character in store.availableCharacters {
            model.select(character)
            #expect(model.character == character)
            #expect(defaults.string(forKey: "character") == character.rawValue)
        }
        #expect(model.furColor.id == "arctic")
        #expect(ReactionStyle.allCases == [.peek, .jump, .wave, .hang, .letter])
        for style in ReactionStyle.allCases {
            model.preview(style)
            #expect(model.reactionStyle == style)
            #expect(defaults.string(forKey: "reactionStyle") == style.rawValue)
        }
        #expect(model.lockedPreview == nil)
    }

    @Test("직접 배포판은 새 캐릭터를 미리보거나 저장하지 않고 기존 키를 보존한다")
    func directDistributionKeepsHiddenSelection() throws {
        let suite = "com.app.notchbutler.tests.direct.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        defaults.set("dragon", forKey: "character")
        let store = Store(distribution: .direct, ownedProductIDs: [Store.passProductID])
        let model = ButlerModel(defaults: defaults, store: store)

        let hidden = ButlerCharacter.allCases.filter { !store.availableCharacters.contains($0) }
        #expect(hidden.count == 10)
        for character in hidden {
            model.select(character)
            #expect(model.character == .cat)
            #expect(model.panelCharacter == .cat)
            #expect(model.lockedPreview == nil)
            #expect(defaults.string(forKey: "character") == "dragon")
        }
    }

    @Test("직접 배포판은 상품 요청·구매·복원을 실행하지 않는다")
    func directDistributionSkipsStoreKit() async {
        let store = Store(distribution: .direct)
        #expect(!store.supportsPurchases)
        store.start()
        store.panelWillOpen()
        await store.loadProductsIfNeeded { _ in
            Issue.record("상품을 요청함")
            return []
        }
        await store.purchase(Store.passProductID) {
            Issue.record("구매를 요청함")
            return .pending
        }
        await store.restore { Issue.record("복원을 요청함") }
        #expect(!store.didFailLoadingProduct)
        #expect(!store.isBusy)
        #expect(store.notice == nil)
    }
}
