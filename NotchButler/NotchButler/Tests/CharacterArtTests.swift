//
//  CharacterArtTests.swift
//  NotchButlerTests
//
//  Created by 제옹(euijjang97) on 12/10/26.
//

import Foundation
import ServiceManagement
import StoreKit
import Testing
@testable import NotchButler

@Suite("캐릭터 픽셀 아트 — 모든 캐릭터·자세의 그리드 규칙")
struct CharacterArtTests {

    private static let characters = ButlerCharacter.allCases

    private func isValid(_ grid: PixelSprite.Grid, width: Int, height: Int) -> Bool {
        grid.count == height
            && grid.allSatisfy { $0.count == width }
            && grid.allSatisfy { $0.allSatisfy(PixelSprite.symbols.contains) }
    }

    @Test("원본 머리·몸·꼬리·발 그리드는 직사각형이고 팔레트 글자만 쓴다", arguments: characters)
    func sourceGrids(character: ButlerCharacter) {
        let art = character.art
        let symbols = PixelSprite.symbols
        let pieces = [art.head] + art.bodyFrames + art.tailFrames + [art.paw, art.openMouth]
        for piece in pieces {
            #expect(Set(piece.map(\.count)).count == 1, "\(character) 행 길이가 다르다")
            #expect(piece.allSatisfy { $0.allSatisfy(symbols.contains) }, "\(character)")
        }
        #expect(art.head.count == PixelSprite.headHeight)
        #expect(art.head.allSatisfy { $0.count == PixelSprite.headWidth })
        #expect(!art.bodyFrames.isEmpty)
        #expect(art.bodyFrames.allSatisfy { $0.count == PixelSprite.bodyHeight })
        #expect(art.bodyFrames.allSatisfy { $0.allSatisfy { $0.count == PixelSprite.headWidth } })
        #expect(art.paw.allSatisfy { $0.count == PixelSprite.pawWidth })
        #expect((2...3).contains(art.colors.count))
        #expect(Set(art.colors.map(\.id)).count == art.colors.count)
    }

    @Test("캐릭터마다 머리 그림이 다르다")
    func distinctHeads() {
        #expect(Set(Self.characters.map(\.art.head)).count == Self.characters.count)
    }

    @Test("모든 자세가 정해진 크기를 지킨다", arguments: characters)
    func poseSizes(character: ButlerCharacter) {
        let art = character.art
        for eyes in PixelSprite.Eyes.all {
            for mouthOpen in [false, true] {
                for frame in 0..<4 {
                    let sitting = PixelSprite.sitting(
                        art, eyes: eyes, tailFrame: frame, mouthOpen: mouthOpen
                    )
                    // 고양이 꼬리처럼 몸 아래로 늘어지는 꼬리가 있으면 몸 높이보다 길어진다.
                    #expect(sitting.count >= PixelSprite.sittingBodyHeight)
                    #expect(isValid(
                        sitting, width: PixelSprite.sittingWidth, height: sitting.count
                    ), "\(character) 앉기 \(eyes) \(frame)")
                }
                let peek = PixelSprite.peek(art, eyes: eyes, mouthOpen: mouthOpen)
                #expect(isValid(
                    peek, width: PixelSprite.peekWidth, height: PixelSprite.peekHeight
                ), "\(character) 내밀기 \(eyes)")
            }
        }
        #expect(isValid(PixelSprite.paw(art), width: PixelSprite.pawWidth, height: art.paw.count))
        #expect(PixelSprite.reachingPaw(art).count == art.paw.count + 2)
    }

    @Test("앉은 자세의 다리는 걸치는 선(15행) 아래에 있다", arguments: characters)
    func sittingLedge(character: ButlerCharacter) {
        let sitting = PixelSprite.sitting(
            character.art, eyes: .open(look: 0), tailFrame: 0, mouthOpen: false
        )
        let belowLedge = sitting[PixelSprite.sittingLedgeRow...]
        #expect(belowLedge.contains { $0.contains { $0 != "." } })
    }

    @Test("꼬리가 흔들리거나 귀·발이 움직이는 두 프레임이 서로 다르다", arguments: characters)
    func wiggleFrames(character: ButlerCharacter) {
        let art = character.art
        let first = PixelSprite.sitting(art, eyes: .open(look: 0), tailFrame: 0, mouthOpen: false)
        let second = PixelSprite.sitting(art, eyes: .open(look: 0), tailFrame: 1, mouthOpen: false)
        #expect(first != second)
    }

    /// 칸과 상하좌우 이웃이 모두 머리 안(빈칸 아님)이면 윤곽선이 아닌 얼굴 안쪽이다.
    private func isInside(_ head: [[Character]], column: Int, row: Int) -> Bool {
        let cells = [(0, 0), (1, 0), (-1, 0), (0, 1), (0, -1)]
        return cells.allSatisfy { dx, dy in
            let x = column + dx
            let y = row + dy
            return head.indices.contains(y) && head[y].indices.contains(x) && head[y][x] != "."
        }
    }

    @Test("눈·입은 얼굴 안에만 그려져 윤곽선을 끊지 않는다", arguments: characters)
    func eyesInsideFace(character: ButlerCharacter) {
        let art = character.art
        let head = art.head.map(Array.init)
        for eyes in PixelSprite.Eyes.all {
            for mouthOpen in [false, true] {
                let face = PixelSprite.face(art, eyes: eyes, mouthOpen: mouthOpen)
                for (row, line) in face.enumerated() {
                    for (column, symbol) in line.enumerated() where symbol != head[row][column] {
                        #expect(
                            isInside(head, column: column, row: row),
                            "\(character) \(eyes) 입:\(mouthOpen) (\(column),\(row))"
                        )
                    }
                }
            }
        }
    }
}

@Suite("ButlerModel — 캐릭터·털색 저장")
@MainActor
struct CharacterSelectionTests {

    private func makeDefaults() -> UserDefaults {
        let name = "CharacterSelectionTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: name)!
        defaults.removePersistentDomain(forName: name)
        return defaults
    }

    @Test("처음 켜면 고양이와 첫 번째 털색이다")
    func defaultSelection() {
        let model = ButlerModel(
            defaults: makeDefaults(), store: Store(ownedProductIDs: [Store.passProductID])
        )
        #expect(model.character == .cat)
        #expect(model.furColor == ButlerCharacter.cat.art.colors[0])
    }

    @Test("예전 버전의 furColor 키를 고양이 털색으로 읽는다")
    func legacyFurColor() {
        let defaults = makeDefaults()
        defaults.set("tuxedo", forKey: "furColor")
        let model = ButlerModel(
            defaults: defaults, store: Store(ownedProductIDs: [Store.passProductID])
        )
        #expect(model.character == .cat)
        #expect(model.furColor.id == "tuxedo")
    }

    @Test("고른 캐릭터와 캐릭터별 털색을 다시 켜도 기억한다")
    func persistsSelection() {
        let defaults = makeDefaults()
        let model = ButlerModel(
            defaults: defaults, store: Store(ownedProductIDs: [Store.passProductID])
        )
        model.select(ButlerCharacter.cat.art.colors[2])
        model.select(.panda)
        let pandaColor = ButlerCharacter.panda.art.colors[1]
        model.select(pandaColor)

        let reopened = ButlerModel(
            defaults: defaults, store: Store(ownedProductIDs: [Store.passProductID])
        )
        #expect(reopened.character == .panda)
        #expect(reopened.furColor == pandaColor)
        #expect(reopened.savedColor(for: .cat) == ButlerCharacter.cat.art.colors[2])
        #expect(defaults.string(forKey: "furColor") == ButlerCharacter.cat.art.colors[2].id)
    }

    @Test("잠긴 캐릭터의 임시 색은 선택과 저장값을 바꾸지 않고 미리보기를 닫으면 사라진다")
    func temporaryColor() {
        let defaults = makeDefaults()
        let model = ButlerModel(defaults: defaults)
        let catColor = ButlerCharacter.cat.art.colors[1]
        let rabbitColors = ButlerCharacter.rabbit.art.colors
        model.select(catColor)
        model.select(.rabbit)
        model.select(rabbitColors[1])
        model.select(.rabbit)

        #expect(model.panelCharacter == .rabbit)
        #expect(model.panelColor == rabbitColors[1])
        #expect(model.character == .cat)
        #expect(model.furColor == catColor)
        #expect(model.savedColor(for: .rabbit) == rabbitColors[0])
        #expect(defaults.string(forKey: "furColor") == catColor.id)
        #expect(defaults.string(forKey: "furColor.rabbit") == nil)
        #expect(defaults.string(forKey: "character") == nil)

        model.dismissPreview()
        #expect(model.panelCharacter == .cat)
        #expect(model.panelColor == catColor)
        model.select(.rabbit)
        #expect(model.panelColor == rabbitColors[0])
        model.select(rabbitColors[1])
        model.panelDidClose()
        #expect(model.lockedPreview == nil)
        model.store.apply(ownedProductIDs: [Store.passProductID])
        #expect(model.character == .cat)
    }

    @Test("미리보기 대상을 바꾸면 임시 색을 버리고 잠긴 반응은 노치에서 재생하지 않는다")
    func changePreview() {
        let model = ButlerModel(defaults: makeDefaults())
        let rabbitColors = ButlerCharacter.rabbit.art.colors
        model.select(.rabbit)
        model.select(rabbitColors[1])
        model.select(.fox)
        #expect(model.panelColor == ButlerCharacter.fox.art.colors[0])
        model.select(.rabbit)
        #expect(model.panelColor == rabbitColors[0])
        model.select(rabbitColors[1])
        model.preview(.hang)
        #expect(model.panelColor == model.furColor)
        #expect(model.machine.state == .idle)
        #expect(model.reactionStyle == .peek)
        model.select(.rabbit)
        #expect(model.panelColor == rabbitColors[0])
    }

    @Test("패널이 닫힌 뒤 입양 승인이 나면 미리 보던 색으로 적용하고 저장한다")
    func applyPreviewAfterApproval() async {
        let defaults = makeDefaults()
        let model = ButlerModel(defaults: defaults)
        let color = ButlerCharacter.rabbit.art.colors[1]
        let product = Store.productID(for: .rabbit)
        model.togglePause()
        model.select(.rabbit)
        model.select(color)
        await model.purchase(product) {
            await model.store.purchase(product) {
                model.panelDidClose()
                return .pending
            }
        }
        model.store.apply(ownedProductIDs: [product])

        #expect(model.character == .rabbit)
        #expect(model.furColor == color)
        #expect(defaults.string(forKey: "furColor.rabbit") == color.id)
        #expect(model.lockedPreview == nil)
        #expect(model.machine.state == .idle)
        #expect(model.isPaused)
    }

    @Test("다른 상품의 승인 대기는 새 미리보기를 유지하지 않는다")
    func unrelatedApproval() async {
        let model = ButlerModel(defaults: makeDefaults())
        model.select(.rabbit)
        let product = Store.productID(for: .rabbit)
        await model.purchase(product) {
            await model.store.purchase(product) { .pending }
        }
        model.select(.fox)
        model.panelDidClose()
        #expect(model.lockedPreview == nil)
        model.store.apply(ownedProductIDs: [Store.productID(for: .rabbit)])
        #expect(model.character == .cat)
    }

    @Test("이전 패스 승인이 새 미리보기의 임시 색을 저장하지 않는다",
          arguments: [ButlerCharacter.fox, .rabbit], [false, true])
    func previousPassApproval(character: ButlerCharacter, closePanel: Bool) async {
        let defaults = makeDefaults()
        let model = ButlerModel(defaults: defaults)
        model.select(.rabbit)
        await model.purchase(Store.passProductID) {
            await model.store.purchase(Store.passProductID) { .pending }
        }
        model.dismissPreview()
        model.select(character)
        model.select(character.art.colors[1])
        if closePanel {
            model.panelDidClose()
            #expect(model.lockedPreview == nil)
        }

        model.store.apply(ownedProductIDs: [Store.passProductID])
        #expect(model.lockedPreview == nil)
        #expect(!model.isLocked(character))
        #expect(model.character == .cat)
        #expect(defaults.string(forKey: "character") == nil)
        #expect(defaults.string(forKey: ButlerModel.colorKey(for: character)) == nil)
    }

    @Test("패스를 결제하는 중에 고른 다른 반응은 저장하거나 재생하지 않는다")
    func changeReactionDuringPurchase() async {
        let defaults = makeDefaults()
        let model = ButlerModel(defaults: defaults)
        model.select(.rabbit)
        await model.purchase(Store.passProductID) {
            model.preview(.hang)
            model.store.apply(ownedProductIDs: [Store.passProductID])
            return false
        }
        #expect(model.lockedPreview == nil)
        #expect(model.reactionStyle == .peek)
        #expect(defaults.string(forKey: ButlerModel.reactionStyleKey) == nil)
        #expect(model.machine.state == .idle)
    }

    @Test("이전 패스 승인이 끝나면 이후 환불과 복원에 영향을 주지 않는다")
    func restoreAfterOldApproval() async {
        let model = ButlerModel(defaults: makeDefaults())
        model.select(.rabbit)
        await model.purchase(Store.passProductID) {
            await model.store.purchase(Store.passProductID) { .pending }
        }
        model.select(.fox)
        model.store.apply(ownedProductIDs: [Store.passProductID])
        #expect(model.character == .cat)
        #expect(model.lockedPreview == nil)
        model.store.apply(ownedProductIDs: [])
        model.select(.fox)
        await model.store.restore { model.store.apply(ownedProductIDs: [Store.passProductID]) }
        #expect(model.character == .fox)
    }

    @Test("결제 중 팝오버가 닫힌 뒤 취소하면 미리보기를 버린다")
    func cancelledPurchaseClosesPreview() async {
        let model = ButlerModel(defaults: makeDefaults())
        model.select(.rabbit)
        await model.purchase(Store.passProductID) {
            await model.store.purchase(Store.passProductID) {
                model.panelDidClose()
                return .userCancelled
            }
        }
        #expect(model.lockedPreview == nil)
        model.store.apply(ownedProductIDs: [Store.passProductID])
        #expect(model.character == .cat)
    }

    @Test("자동 실행 결과는 실제 상태와 승인 필요·변경 실패를 구분한다")
    func loginItemStatus() {
        let pending = LoginItemState(status: .requiresApproval, requestedEnabled: true)
        #expect(pending.needsApproval)
        #expect(!pending.hasFailed)
        #expect(!pending.isEnabled)
        let failed = LoginItemState(status: .enabled, requestedEnabled: false)
        #expect(failed.hasFailed)
        #expect(failed.isEnabled)
        #expect(LoginItemState(status: .notRegistered, requestedEnabled: true).hasFailed)
        #expect(LoginItemState(status: .notFound).hasFailed)
        #expect(!LoginItemState(status: .enabled, requestedEnabled: true).hasFailed)
        #expect(!LoginItemState(status: .notRegistered).hasFailed)
    }

    @Test("저장된 털색이 목록에 없으면 첫 번째 색으로 돌아간다")
    func unknownColorFallsBack() {
        let defaults = makeDefaults()
        defaults.set("rabbit", forKey: "character")
        defaults.set("rainbow", forKey: "furColor.rabbit")
        let model = ButlerModel(
            defaults: defaults, store: Store(ownedProductIDs: [Store.passProductID])
        )
        #expect(model.character == .rabbit)
        #expect(model.furColor == ButlerCharacter.rabbit.art.colors[0])
    }
}
