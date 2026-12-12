//
//  StoreTests.swift
//  NotchButlerTests
//
//  Created by 제옹(euijjang97) on 12/11/26.
//

import Foundation
import StoreKit
import Testing
@testable import NotchButler

@MainActor
@Suite("인앱 구매 — 잠금 규칙과 화면에 쓰는 선택값")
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

    @Test("패스·낱개이고 취소되지 않은 거래만 잠금을 푼다")
    func unlockingTransactions() {
        #expect(Store.unlocks(productID: Store.passProductID, revocationDate: nil))
        #expect(!Store.unlocks(productID: Store.passProductID, revocationDate: .now))
        #expect(Store.unlocks(productID: Store.productID(for: .fox), revocationDate: nil))
        #expect(!Store.unlocks(productID: "com.app.notchbutler.character.cat",
                               revocationDate: nil))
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

        store.apply(ownedProductIDs: [Store.passProductID])
        #expect(model.character == .fox)
        #expect(model.reactionStyle == .hang)

        // 환불·가족 공유 해제
        store.apply(ownedProductIDs: [])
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

        store.apply(ownedProductIDs: [Store.passProductID])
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

    @Test("낱개 입양은 그 캐릭터만 연다")
    func singleAdoptionUnlocksOnlyThatCharacter() throws {
        let store = Store()
        let model = ButlerModel(defaults: try makeDefaults(), store: store)

        store.apply(ownedProductIDs: [Store.productID(for: .rabbit)])

        #expect(!model.isLocked(.rabbit))
        #expect(model.isLocked(.shiba))
        #expect(model.isLocked(ReactionStyle.jump))
        #expect(!store.hasPass)
    }

    @Test("미리보던 캐릭터는 그것이 열렸을 때만 적용된다")
    func adoptionAppliesPreviewOnlyWhenUnlocked() throws {
        let store = Store()
        let model = ButlerModel(defaults: try makeDefaults(), store: store)
        model.select(.rabbit)

        store.apply(ownedProductIDs: [Store.productID(for: .shiba)])
        #expect(model.lockedPreview == .character(.rabbit))
        #expect(model.character == .cat)

        store.apply(ownedProductIDs: [
            Store.productID(for: .shiba), Store.productID(for: .rabbit)
        ])
        #expect(model.character == .rabbit)
        #expect(model.lockedPreview == nil)
    }

    @Test("입양한 캐릭터가 환불되면 고양이로 돌아가고 선택값은 남는다")
    func refundedAdoptionFallsBackToCat() throws {
        let defaults = try makeDefaults()
        let store = Store(ownedProductIDs: [Store.productID(for: .rabbit)])
        let model = ButlerModel(defaults: defaults, store: store)
        model.select(.rabbit)

        store.apply(ownedProductIDs: [])

        #expect(model.character == .cat)
        #expect(defaults.string(forKey: "character") == "rabbit")
    }

    @Test("상품은 패스·낱개 17개·츄르 2개이고, 츄르는 아무것도 열지 않는다")
    func tipsUnlockNothing() {
        #expect(Store.productIDs.count == 20)
        #expect(Set(Store.productIDs).count == 20)
        for tip in Store.Tip.allCases {
            #expect(!Store.unlocks(productID: tip.productID, revocationDate: nil))
            let store = Store()
            var thanks = 0
            store.onTip = { thanks += 1 }
            store.receiveTip(productID: tip.productID, revocationDate: nil)
            #expect(store.ownedProductIDs.isEmpty)
            #expect(store.notice == .thanked)
            #expect(thanks == 1)
        }
    }

    /// 로컬 StoreKit 설정에 상품이 빠지면 Xcode 실행에서 구매 버튼에 가격이 뜨지 않는다.
    @Test("StoreKit 상품 20개의 ID·유형·가격·가족 공유와 한영 문구를 확인한다")
    func storeKitConfigurationMatches() throws {
        let url = URL(filePath: #filePath)
            .deletingLastPathComponent()
            .appending(path: "../../NotchButler.storekit")
        let data = try Data(contentsOf: url)
        let root = try #require(try JSONSerialization.jsonObject(with: data) as? [String: Any])
        let products = try #require(root["products"] as? [[String: Any]])
        let characters = [
            "shiba", "rabbit", "hamster", "penguin", "panda", "tiger", "fox", "bear", "koala",
            "pig", "frog", "chick", "owl", "raccoon", "sheep", "unicorn", "dragon",
        ]
        let suffixes = ["pass", "tip.churu", "tip.churubox"]
            + characters.map { "character.\($0)" }
        let expectedIDs = Set(suffixes.map { "com.app.notchbutler.\($0)" })
        #expect(Set(Store.productIDs) == expectedIDs)
        #expect(products.count == expectedIDs.count)
        #expect(Set(products.compactMap { $0["productID"] as? String }) == expectedIDs)
        for product in products {
            let id = try #require(product["productID"] as? String)
            let isTip = id.hasPrefix("com.app.notchbutler.tip.")
            let price = switch id {
            case "com.app.notchbutler.pass": "3.99"
            case "com.app.notchbutler.tip.churubox": "4.99"
            default: "0.99"
            }
            let type = isTip ? "Consumable" : "NonConsumable"
            #expect(product["type"] as? String == type, "\(id)")
            #expect(product["familyShareable"] as? Bool == !isTip, "\(id)")
            #expect(product["displayPrice"] as? String == price, "\(id)")
            let labels = try #require(product["localizations"] as? [[String: String]])
            #expect(labels.compactMap { $0["locale"] }.sorted() == ["en_US", "ko"], "\(id)")
            for label in labels {
                #expect((2...30).contains(label["displayName"]?.count ?? 0), "\(id)")
                #expect((1...45).contains(label["description"]?.count ?? 0), "\(id)")
            }
        }
        let internalIDs = products.compactMap { $0["internalID"] as? String }
        #expect(Set(internalIDs).count == products.count)
    }

    @Test("늦게 끝난 이전 조회가 새 구매나 환불을 되돌리지 않는다", arguments: [false, true])
    func overlappingRefresh(hasPass: Bool) async {
        let store = Store()
        let latest: Set<String> = hasPass ? [Store.passProductID] : []
        let previous: Set<String> = hasPass ? [] : [Store.passProductID]
        store.apply(ownedProductIDs: previous)
        await store.refresh {
            await store.refresh { latest }
            return previous
        }
        #expect(store.ownedProductIDs == latest)
    }

    @Test("구매 요청이 대기로 돌아오기 전에 승인된 상품은 대기에 남지 않는다")
    func approvalArrivesBeforePending() async {
        let store = Store()
        let pending = await store.purchase(Store.passProductID) {
            store.apply(ownedProductIDs: [Store.passProductID])
            return .pending
        }
        #expect(!pending)
        #expect(store.notice == nil)
        #expect(store.hasPass)
    }

    @Test("환불된 츄르와 츄르가 아닌 상품에는 고마워하지 않는다")
    func refundedTipIsNotThanked() {
        let store = Store()
        store.receiveTip(productID: Store.Tip.churu.productID, revocationDate: .now)
        store.receiveTip(productID: Store.passProductID, revocationDate: nil)
        #expect(store.notice == nil)
    }

    @Test("후원 승인이 먼저 오면 감사 안내를 닫아도 대기가 다시 뜨지 않는다")
    func tipApprovalArrivesBeforePending() async {
        for tip in Store.Tip.allCases {
            let store = Store()
            let pending = await store.purchase(tip.productID) {
                store.receiveTip(productID: tip.productID, revocationDate: nil)
                return .pending
            }
            #expect(!pending)
            #expect(store.notice == .thanked)
            store.panelDidClose()
            #expect(store.notice == nil)
            #expect(store.ownedProductIDs.isEmpty)

            let nextPending = await store.purchase(tip.productID) { .pending }
            #expect(nextPending)
            #expect(store.notice == .pending(productID: tip.productID))
        }
    }

    @Test("다른 후원의 승인과 같은 후원의 환불은 현재 결제를 완료하지 않는다")
    func unrelatedTipDoesNotCompletePurchase() async {
        let store = Store()
        let productID = Store.Tip.churu.productID
        let pending = await store.purchase(productID) {
            store.receiveTip(productID: Store.Tip.churubox.productID, revocationDate: nil)
            store.receiveTip(productID: productID, revocationDate: .now)
            return .pending
        }
        #expect(pending)
        store.panelDidClose()
        #expect(store.notice == .pending(productID: productID))
    }

    @Test("승인 대기는 실제 상품을 가리키며 다른 상품의 권한 변경으로 지워지지 않는다")
    func pendingPurchaseTracksItsProduct() {
        let rabbit = Store.productID(for: .rabbit)
        for productID in [Store.passProductID, rabbit] + Store.Tip.allCases.map(\.productID) {
            let store = Store()
            store.awaitApproval(for: productID)
            store.panelDidClose()
            store.apply(ownedProductIDs: [Store.productID(for: .shiba)])
            #expect(store.notice == .pending(productID: productID))
            if Store.unlocks(productID: productID, revocationDate: nil) {
                store.apply(ownedProductIDs: [productID])
                #expect(store.notice == nil)
            } else {
                store.receiveTip(productID: productID, revocationDate: nil)
                #expect(store.notice == .thanked)
            }
        }
    }

    @Test("패널을 닫은 동안 받은 후원 결과는 다음에 열었을 때 한 번만 보인다")
    func noticeSurvivesUntilPanelCloses() {
        let prices = Dictionary(uniqueKeysWithValues: Store.productIDs.map { ($0, "$0.99") })
        let store = Store(prices: prices)
        store.panelDidClose()
        store.receiveTip(productID: Store.Tip.churu.productID, revocationDate: nil)
        store.panelWillOpen()
        #expect(store.notice == .thanked)
        store.panelDidClose()
        store.panelWillOpen()
        #expect(store.notice == nil)
    }

    @Test("다른 구매와 복원을 취소하거나 복원 결과를 확인해도 이전 승인 대기는 남는다")
    func pendingApprovalSurvivesAnotherAction() async {
        let store = Store()
        let rabbit = Store.productID(for: .rabbit)
        store.awaitApproval(for: rabbit)
        await store.purchase(Store.passProductID) { .userCancelled }
        #expect(store.notice == .pending(productID: rabbit))
        await store.restore { throw StoreKitError.userCancelled }
        #expect(store.notice == .pending(productID: rabbit))
        await store.restore { }
        #expect(store.notice == .nothingToRestore)
        #expect(store.pendingProductIDs.contains(rabbit))
        store.panelDidClose()
        #expect(store.notice == .pending(productID: rabbit))
        await store.purchase(Store.Tip.churu.productID) { .pending }
        #expect(store.notice == .pending(productID: Store.Tip.churu.productID))
        store.receiveTip(productID: Store.Tip.churu.productID, revocationDate: nil)
        #expect(store.notice == .thanked)
        store.panelDidClose()
        #expect(store.notice == .pending(productID: rabbit))
    }

    @Test("복원 결과는 구매 내역 유무와 실패를 구분하고 취소는 알리지 않는다")
    func restoreResults() async {
        let store = Store()
        await store.restore { }
        #expect(store.notice == .nothingToRestore)
        await store.restore { store.apply(ownedProductIDs: [Store.productID(for: .rabbit)]) }
        #expect(store.notice == .restored)
        store.panelDidClose()
        #expect(store.notice == nil)
        await store.restore { throw URLError(.notConnectedToInternet) }
        #expect(store.notice == .restoreFailed)
        store.receiveTip(productID: Store.Tip.churu.productID, revocationDate: nil)
        #expect(store.notice == .restoreFailed)
        await store.restore { throw StoreKitError.userCancelled }
        #expect(store.notice == nil)
        #expect(!store.isBusy)
    }

    @Test("구매 실패는 해당 상품을 알리고 결제창 취소는 오류를 남기지 않는다")
    func purchaseFailureAndCancellation() async {
        let store = Store()
        let product = Store.productID(for: .fox)
        await store.purchase(product) { throw URLError(.notConnectedToInternet) }
        #expect(store.notice == .purchaseFailed(productID: product))
        await store.purchase(product) { throw StoreKitError.userCancelled }
        #expect(store.notice == nil)
        #expect(!store.isBusy)
        #expect(store.ownedProductIDs.isEmpty)
    }

    @Test("가격을 일부만 불러오면 받은 가격은 남기고 재시도를 안내한다")
    func partialPricesRemainAvailable() {
        let store = Store(prices: [Store.passProductID: "₩5,500"])
        #expect(store.displayPrice(for: Store.passProductID) == "₩5,500")
        #expect(store.displayPrice(for: Store.productID(for: .rabbit)) == nil)
        #expect(store.didFailLoadingProduct)
    }

    @Test("숨긴 동안 받은 츄르는 숨김을 풀지 않고 감사 문구만 남긴다")
    func tipWhilePausedStaysPaused() throws {
        let store = Store()
        let model = ButlerModel(defaults: try makeDefaults(), store: store)
        model.togglePause()
        let machine = model.machine

        store.receiveTip(productID: Store.Tip.churu.productID, revocationDate: nil)

        #expect(model.isPaused)
        #expect(model.machine == machine)
        #expect(store.notice == .thanked)
    }
}
