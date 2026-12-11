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

/// 집사 패스(비소모성 인앱 구매)의 구매 상태와 구매·복원 흐름.
///
/// 구매 여부는 저장하지 않고 실행할 때마다 `Transaction.currentEntitlements` 로 다시 계산한다.
@MainActor
@Observable
final class Store {

    /// 구매·복원 뒤 패널에 한 줄로 알려 줄 결과
    enum Notice: Equatable {
        case pending
        case purchaseFailed
        case restoreFailed
        case nothingToRestore
    }

    // MARK: - Property

    static let passProductID = "com.app.notchbutler.pass"

    private(set) var hasPass: Bool
    /// `Product.displayPrice`. 상품을 아직 못 불러왔으면 `nil`
    private(set) var displayPrice: String?
    private(set) var didFailLoadingProduct = false
    /// 구매·복원이 진행 중이라 버튼을 잠근다.
    private(set) var isBusy = false
    private(set) var notice: Notice?

    @ObservationIgnored var onPassChange: (() -> Void)?

    @ObservationIgnored private var product: Product?
    @ObservationIgnored private var updatesTask: Task<Void, Never>?
    @ObservationIgnored private let logger = Logger(subsystem: "com.app.notchbutler", category: "store")

    /// 인자는 테스트·렌더에서 상태를 주입할 때만 쓴다. 앱은 `Store()` 후 `start()` 를 부른다.
    init(hasPass: Bool = false, displayPrice: String? = nil) {
        self.hasPass = hasPass
        self.displayPrice = displayPrice
    }

    // MARK: - Function

    /// 앱 시작 때 한 번 부른다. 밖에서 일어난 구매(승인·다른 맥·환불)를 계속 받는다.
    func start() {
        guard updatesTask == nil else { return }
        updatesTask = Task { [weak self] in
            for await result in Transaction.updates {
                if case .verified(let transaction) = result {
                    await transaction.finish()
                }
                await self?.refresh()
            }
        }
        Task {
            await refresh()
            await loadProductIfNeeded()
        }
    }

    /// 패널을 열 때마다 부른다. 지난 안내를 지우고, 못 불러온 상품은 다시 불러온다.
    func panelWillOpen() {
        if notice != .pending {
            notice = nil
        }
        Task { await loadProductIfNeeded() }
    }

    func loadProductIfNeeded() async {
        guard displayPrice == nil else { return }
        didFailLoadingProduct = false
        do {
            product = try await Product.products(for: [Self.passProductID]).first
        } catch {
            logger.error("상품 로드 실패: \(error.localizedDescription, privacy: .public)")
        }
        displayPrice = product?.displayPrice
        didFailLoadingProduct = product == nil
    }

    func purchase() async {
        guard let product, !isBusy else { return }
        isBusy = true
        notice = nil
        defer { isBusy = false }
        do {
            switch try await product.purchase() {
            case .success(.verified(let transaction)):
                await transaction.finish()
                await refresh()
            case .success(.unverified(_, let error)):
                logger.error("구매 검증 실패: \(error.localizedDescription, privacy: .public)")
                notice = .purchaseFailed
            case .pending:
                notice = .pending
            case .userCancelled:
                break
            @unknown default:
                notice = .purchaseFailed
            }
        } catch StoreKitError.userCancelled {
            return
        } catch {
            logger.error("구매 실패: \(error.localizedDescription, privacy: .public)")
            notice = .purchaseFailed
        }
    }

    func restore() async {
        guard !isBusy else { return }
        isBusy = true
        notice = nil
        defer { isBusy = false }
        do {
            try await AppStore.sync()
        } catch StoreKitError.userCancelled {
            return
        } catch {
            logger.error("구매 복원 실패: \(error.localizedDescription, privacy: .public)")
            notice = .restoreFailed
            return
        }
        await refresh()
        if !hasPass {
            notice = .nothingToRestore
        }
    }

    /// 검증에 실패한 거래는 세지 않는다. 환불·가족 공유 해제면 다시 잠긴다.
    func refresh() async {
        var owned = false
        for await result in Transaction.currentEntitlements {
            guard case .verified(let transaction) = result else { continue }
            if Self.unlocks(
                productID: transaction.productID,
                revocationDate: transaction.revocationDate
            ) {
                owned = true
            }
        }
        apply(hasPass: owned)
    }

    func apply(hasPass owned: Bool) {
        guard owned != hasPass else { return }
        hasPass = owned
        if owned {
            notice = nil
        }
        onPassChange?()
    }

    static func unlocks(productID: String, revocationDate: Date?) -> Bool {
        productID == passProductID && revocationDate == nil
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

/// 패널에서 눌러 본 잠긴 항목. 설정은 바꾸지 않고 미리보기만 하다가 패스를 사면 적용한다.
enum LockedPreview: Hashable, Sendable {
    case character(ButlerCharacter)
    case reaction(ReactionStyle)
}
