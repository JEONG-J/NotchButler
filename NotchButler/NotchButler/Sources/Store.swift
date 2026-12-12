//
//  Store.swift
//  NotchButler
//
//  Created by 제옹(euijjang97) on 12/11/26.
//

import Foundation
import Observation
import StoreKit
import os

/// 인앱 구매(집사 패스·캐릭터 낱개·츄르 후원)의 구매 상태와 구매·복원 흐름.
///
/// 구매 여부는 저장하지 않고 실행할 때마다 `Transaction.currentEntitlements` 로 다시 계산한다.
@MainActor
@Observable
final class Store {

    enum Distribution {
        case appStore
        case direct
    }

    /// 구매·복원 뒤 패널에 한 줄로 알려 줄 결과
    enum Notice: Equatable {
        case pending(productID: String)
        case purchaseFailed(productID: String)
        case restored
        case restoreFailed
        case nothingToRestore
        case thanked
    }

    /// 아무것도 열지 않는 소모성 후원
    enum Tip: String, CaseIterable {
        case churu
        case churubox

        var productID: String { "com.app.notchbutler.tip.\(rawValue)" }
    }

    // MARK: - Property

    static let passProductID = "com.app.notchbutler.pass"

    static let productIDs: [String] = [passProductID]
        + ButlerCharacter.allCases.filter { !$0.isFree }.map { productID(for: $0) }
        + Tip.allCases.map(\.productID)

    let distribution: Distribution
    let availableCharacters: [ButlerCharacter]
    var supportsPurchases: Bool { distribution == .appStore }

    /// 지금 가진 패스·낱개 상품
    private(set) var ownedProductIDs: Set<String>
    /// 상품별 `Product.displayPrice`. 아직 못 불러온 상품은 없다.
    private var prices: [String: String]
    private(set) var didFailLoadingProduct = false
    /// 구매·복원이 진행 중이라 버튼을 잠근다.
    private(set) var isBusy = false
    /// 일회성 결과를 닫으면 아직 승인되지 않은 가장 최근 상품을 다시 보여 준다.
    private(set) var pendingProductIDs: [String] = []
    private var resultNotice: Notice?
    var notice: Notice? {
        resultNotice ?? pendingProductIDs.last.map { .pending(productID: $0) }
    }

    @ObservationIgnored var onEntitlementChange: (() -> Void)?
    /// 츄르를 받았을 때
    @ObservationIgnored var onTip: (() -> Void)?

    @ObservationIgnored private var products: [String: Product] = [:]
    @ObservationIgnored private var isLoadingProducts = false
    @ObservationIgnored private var unresolvedPurchaseID: String?
    @ObservationIgnored private var updatesTask: Task<Void, Never>?
    @ObservationIgnored private var refreshTask: Task<Void, Never>?
    @ObservationIgnored private let logger = Logger(subsystem: "com.app.notchbutler", category: "store")

    /// 보유 상품과 가격은 테스트·렌더에서만 주입한다.
    init(
        distribution: Distribution = .appStore,
        ownedProductIDs: Set<String> = [],
        prices: [String: String]? = nil
    ) {
        self.distribution = distribution
        availableCharacters = switch distribution {
        case .appStore: ButlerCharacter.allCases
        case .direct: [.cat, .shiba, .rabbit, .hamster, .penguin, .panda, .tiger, .fox]
        }
        self.ownedProductIDs = ownedProductIDs
        self.prices = prices ?? [:]
        if let prices {
            didFailLoadingProduct = prices.count < Self.productIDs.count
        }
    }

    var hasPass: Bool { ownedProductIDs.contains(Self.passProductID) }

    /// 낱개로 입양했는지(패스는 따지지 않는다)
    func owns(_ character: ButlerCharacter) -> Bool {
        ownedProductIDs.contains(Self.productID(for: character))
    }

    func displayPrice(for productID: String) -> String? {
        prices[productID]
    }

    static func productID(for character: ButlerCharacter) -> String {
        "com.app.notchbutler.character.\(character.rawValue)"
    }

    // MARK: - Function

    /// 앱 시작 때 한 번 부른다. 밖에서 일어난 구매(승인·다른 맥·환불)를 계속 받는다.
    func start() {
        guard supportsPurchases, updatesTask == nil else { return }
        updatesTask = Task { [weak self] in
            for await result in Transaction.updates {
                if case .verified(let transaction) = result {
                    await self?.complete(transaction)
                } else {
                    await self?.refresh()
                }
            }
        }
        Task {
            await refresh()
            await loadProductsIfNeeded()
        }
    }

    /// 패널이 닫힌 동안 도착한 안내는 그대로 두고, 못 불러온 상품만 다시 요청한다.
    func panelWillOpen() {
        guard supportsPurchases else { return }
        Task { await loadProductsIfNeeded() }
    }

    func panelDidClose() {
        resultNotice = nil
    }

    func loadProductsIfNeeded(
        using fetch: ([String]) async throws -> [Product] = { try await Product.products(for: $0) }
    ) async {
        guard supportsPurchases, !isLoadingProducts else { return }
        let missing = Self.productIDs.filter { prices[$0] == nil }
        guard !missing.isEmpty else { return }
        isLoadingProducts = true
        defer { isLoadingProducts = false }
        didFailLoadingProduct = false
        do {
            for product in try await fetch(missing) {
                products[product.id] = product
                prices[product.id] = product.displayPrice
            }
        } catch {
            logger.error("상품 로드 실패: \(error.localizedDescription, privacy: .public)")
        }
        didFailLoadingProduct = prices.count < Self.productIDs.count
    }

    /// 이번 구매가 새로 승인 대기에 들어갔을 때만 true 를 돌려준다.
    func purchase(_ productID: String) async -> Bool {
        guard let product = products[productID] else { return false }
        return await purchase(productID) { try await product.purchase() }
    }

    @discardableResult
    func purchase(
        _ productID: String, using buy: () async throws -> Product.PurchaseResult
    ) async -> Bool {
        guard supportsPurchases, !isBusy else { return false }
        isBusy = true
        unresolvedPurchaseID = productID
        resultNotice = nil
        defer {
            unresolvedPurchaseID = nil
            isBusy = false
        }
        do {
            switch try await buy() {
            case .success(.verified(let transaction)):
                await complete(transaction)
            case .success(.unverified(_, let error)):
                logger.error("구매 검증 실패: \(error.localizedDescription, privacy: .public)")
                resultNotice = .purchaseFailed(productID: productID)
            case .pending:
                guard unresolvedPurchaseID == productID, !ownedProductIDs.contains(productID)
                else { return false }
                awaitApproval(for: productID)
                return true
            case .userCancelled:
                break
            @unknown default:
                resultNotice = .purchaseFailed(productID: productID)
            }
        } catch StoreKitError.userCancelled {
            return false
        } catch {
            logger.error("구매 실패: \(error.localizedDescription, privacy: .public)")
            resultNotice = .purchaseFailed(productID: productID)
        }
        return false
    }

    func awaitApproval(for productID: String) {
        pendingProductIDs.removeAll { $0 == productID }
        pendingProductIDs.append(productID)
    }

    /// 검증된 거래를 끝내고 후원 인사와 권한 갱신을 한다.
    private func complete(_ transaction: Transaction) async {
        await transaction.finish()
        receiveTip(productID: transaction.productID, revocationDate: transaction.revocationDate)
        await refresh()
    }

    /// 환불되지 않은 츄르면 고맙다고 알린다. 아무것도 열지 않는다.
    func receiveTip(productID: String, revocationDate: Date?) {
        guard revocationDate == nil, Tip.allCases.contains(where: { $0.productID == productID })
        else { return }
        // 소모성 후원은 보유 목록에 없고, 승인 이벤트가 결제창 응답보다 먼저 올 수 있다.
        if unresolvedPurchaseID == productID { unresolvedPurchaseID = nil }
        pendingProductIDs.removeAll { $0 == productID }
        if resultNotice == nil { resultNotice = .thanked }
        onTip?()
    }

    func restore() async {
        await restore {
            try await AppStore.sync()
            await refresh()
        }
    }

    func restore(syncAndRefresh: () async throws -> Void) async {
        guard supportsPurchases, !isBusy else { return }
        isBusy = true
        resultNotice = nil
        defer { isBusy = false }
        do {
            try await syncAndRefresh()
            resultNotice = ownedProductIDs.isEmpty ? .nothingToRestore : .restored
        } catch StoreKitError.userCancelled {
            return
        } catch {
            logger.error("구매 복원 실패: \(error.localizedDescription, privacy: .public)")
            resultNotice = .restoreFailed
        }
    }

    /// 조회가 겹치면 구매·복원 결과도 마지막 조회가 반영될 때까지 기다린다.
    func refresh(
        using fetch: @escaping @MainActor () async -> Set<String> = { await Store.entitlements() }
    ) async {
        guard supportsPurchases else { return }
        refreshTask?.cancel()
        refreshTask = Task {
            let owned = await fetch()
            guard !Task.isCancelled else { return }
            apply(ownedProductIDs: owned)
            refreshTask = nil
        }
        while let current = refreshTask { await current.value }
    }

    /// 검증에 실패한 거래는 세지 않는다. 환불·가족 공유 해제면 다시 잠긴다.
    private static func entitlements() async -> Set<String> {
        var owned: Set<String> = []
        for await result in Transaction.currentEntitlements {
            guard case .verified(let transaction) = result else { continue }
            if Self.unlocks(
                productID: transaction.productID,
                revocationDate: transaction.revocationDate
            ) {
                owned.insert(transaction.productID)
            }
        }
        return owned
    }

    func apply(ownedProductIDs owned: Set<String>) {
        guard owned != ownedProductIDs else { return }
        pendingProductIDs.removeAll { owned.contains($0) }
        ownedProductIDs = owned
        onEntitlementChange?()
    }

    /// 패스와 캐릭터 낱개만 잠금을 푼다.
    static func unlocks(productID: String, revocationDate: Date?) -> Bool {
        revocationDate == nil && (productID == passProductID
            || ButlerCharacter.allCases.contains {
                !$0.isFree && self.productID(for: $0) == productID
            })
    }
}

// MARK: - 무료 범위

// 무료인 것만 적는다. 새 case 는 따로 손대지 않아도 패스에 포함된다.

extension ButlerCharacter {
    var isFree: Bool { self == .cat }
}

extension ReactionStyle {
    var isFree: Bool { self == .peek || self == .letter }
}

/// 패널에서 눌러 본 잠긴 항목. 설정은 바꾸지 않고 미리보기만 하다가 열리면 적용한다.
enum LockedPreview: Hashable, Sendable {
    case character(ButlerCharacter)
    case reaction(ReactionStyle)
}
