# 인앱 구매 상품 확장 설계 (낱개 + 패스 + 후원)

> 이 설계는 10개 상품을 다룬 초기안이다. [캐릭터 10종 추가](2026-12-11-panel-tabs-characters-design.md) 이후에는 [20개 전체 상품 목록](../../appstore/metadata.md)을 기준으로 한다. 열리는 항목과 버튼 배치는 [최신 명세](../../spec/NotchButler-MVP.md)를 따른다.

작성 2026-12-11. 상태: **승인** (2026-12-11). 최종 구현은 [배포판과 구매 흐름 최종 점검](2026-12-12-distribution-and-purchase-review.md)을 참조한다.
가격 근거와 경쟁 비교는 [`docs/appstore/monetization.md`](../../appstore/monetization.md)에 있다.

## 목적

상품이 "집사 패스" 하나뿐이라 선택지가 없다. 한 마리만 원하는 사람은 낮은 값에 데려가고,
더 응원하고 싶은 사람은 후원할 수 있게 한다. 무료 범위(고양이, 반응 2종)는 바꾸지 않는다.

## 검토한 방법

| 방법 | 장단점 | 결정 |
|---|---|---|
| 낱개 + 패스 + 후원 | 문턱이 낮고 패스가 상대적으로 싸 보인다. 등록할 상품이 10개다 | **선택** |
| 패스 + 후원 | 상품 3개로 가볍다. 한 마리만 원하는 사람은 여전히 못 산다 | 제외 |
| 구독 | 서버·계속 비용이 없어 명분이 약하다 | 제외 |

## 상품

| 상품 | 제품 ID | 유형 | 기준가 | 가족 공유 |
|---|---|---|---|---|
| 집사 패스 | `com.app.notchbutler.pass` | 비소모성 | US$3.99 | 켬 |
| 시바 입양 | `com.app.notchbutler.character.shiba` | 비소모성 | US$0.99 | 켬 |
| 토끼 입양 | `com.app.notchbutler.character.rabbit` | 비소모성 | US$0.99 | 켬 |
| 햄스터 입양 | `com.app.notchbutler.character.hamster` | 비소모성 | US$0.99 | 켬 |
| 펭귄 입양 | `com.app.notchbutler.character.penguin` | 비소모성 | US$0.99 | 켬 |
| 판다 입양 | `com.app.notchbutler.character.panda` | 비소모성 | US$0.99 | 켬 |
| 호랑이 입양 | `com.app.notchbutler.character.tiger` | 비소모성 | US$0.99 | 켬 |
| 여우 입양 | `com.app.notchbutler.character.fox` | 비소모성 | US$0.99 | 켬 |
| 츄르 한 개 | `com.app.notchbutler.tip.churu` | 소모성 | US$0.99 | 해당 없음 |
| 츄르 한 상자 | `com.app.notchbutler.tip.churubox` | 소모성 | US$4.99 | 해당 없음 |

- 제품 ID와 상품 유형은 App Store Connect에 만든 뒤에는 바꿀 수 없다. 가족 공유는 켜면 끌 수 없다.
- 캐릭터 상품 ID는 `ButlerCharacter.rawValue`를 쓴다. 따라서 이 값은 앞으로 바꾸지 않는다.

## 잠금 규칙

- 캐릭터: 고양이이거나, 패스를 가졌거나, 그 캐릭터를 입양했으면 열린다.
- 반응: 고개 내밀기·편지 배달이거나 패스를 가졌으면 열린다. 낱개로 팔지 않는다.
- 이후 추가되는 캐릭터: 패스에 자동 포함하고, 낱개 상품을 함께 등록한다.
- 환불·가족 공유 해제로 권한이 사라지면 다시 잠기고 고양이·기본 반응으로 돌아간다(지금과 같다).
- 낱개를 산 뒤 패스를 사도 할인은 없다.

## 화면

**잠긴 캐릭터를 눌렀을 때** (무대에서 미리보기, 버튼은 세로로 쌓는다)

```
[ 무대: 시바 미리보기 ]
[ 시바 입양하기 · US$0.99          ]
[ 집사 패스로 모두 데려오기 · US$3.99 ]
              나중에
```

**잠긴 반응을 눌렀을 때:** 패스 버튼과 "나중에"만 보인다.

**패널 아래쪽:** `구매 복원` 옆에 `츄르 사 주기` 링크를 둔다. 누르면 그 자리에 두 버튼이 펼쳐진다.
사면 노치의 집사가 하트를 띄우고, 패널에 "츄르 고마워요" 한 줄이 보인다. 아무것도 잠금 해제하지 않는다.

- 패스를 가진 사람에게는 `구매 복원`을 숨기고 `츄르 사 주기`만 보인다.
- 구매 버튼은 사용자가 먼저 누를 때만 보인다. 팝업·반복 안내는 없다.
- ko/en 모두 잘리지 않게 한다(`lineLimit`·`…` 금지).

## 바뀌는 곳

| 파일 | 내용 |
|---|---|
| `Sources/Store.swift` | `hasPass` 하나에서 가진 제품 ID 집합과 상품별 가격으로 바꾼다. 소모성 거래는 `finish()` 후 고마움 처리(`Transaction.updates`의 승인 대기 건 포함) |
| `Sources/ButlerModel.swift` | 잠금 판정, 구매 직후 미리보던 항목 적용, 후원 하트 |
| `Sources/ButlerPanelView.swift` | 구매 버튼 2개, 후원 펼침 영역 |
| `Resources` 문자열(`Localizable.xcstrings`) | ko/en 추가 |
| `NotchButler.storekit` | 상품 9개 추가 |
| `Tests/StoreTests.swift`, `Tests/AppStoreRenderTests.swift` | 잠금 규칙 테스트, 패널 렌더 갱신 |
| `docs/appstore/metadata.md`·`monetization.md`, `docs/claude/architecture.md` | 상품 구성 갱신 |
| `docs/appstore/iap-review-screenshot.png`와 스토어 스크린샷 | 구매 화면이 바뀌므로 다시 만든다 |

## 하지 않는 것

- 구독, 시즌 팩, 뽑기, 한정 판매.
- 새 캐릭터·소품 제작(별도 작업).
- 권한·엔타이틀먼트·외부 의존성 추가.

## 검증

- `make build`, `make test`, deprecated 경고 0개.
- 잠금 규칙 단위 테스트: 낱개, 패스, 환불, 소모성은 아무것도 열지 않음.
- ko/en 패널 렌더로 문구 잘림 확인.
- 실제 구매·복원은 `.storekit` 로컬 실행과 샌드박스 계정으로 따로 확인해야 한다.

## 사용자가 할 일 (구현 승인과 별개)

App Store Connect에서 Paid Apps Agreement 체결, 위 표의 상품 10개 등록, 심사 정보·스크린샷 업로드.
