# 노치 집사 수익화 설계 (Mac App Store 유료 출시)

조사일 2026-12-11. 숫자와 가격에는 모두 출처를 달았다. 확인하지 못한 값은 '확인 필요'로 적었다.
판매량·매출 예측은 하지 않는다. 사용한 스킬은 product-marketing, customer-research, aso(맥 스토어
규격 부분 제외), pricing, paywalls(모바일 구독 참고 문서)이다. 제품 맥락은 [`.agents/product-marketing.md`](../../.agents/product-marketing.md)에 있다.

## 1. 결론

**모델 확정(2026-12-11): 사용자가 아래 안을 확정했다. 1단계 앱 구현과 스토어 등록 준비를 구분한다.** 무료 반응은 고개 내밀기·편지 배달이다.

**상품 확장(2026-12-11, 사용자 승인): 패스 하나에서 낱개 입양 + 패스 + 후원(10개)으로 바꿨다.** 같은 날 캐릭터 10종을 더해 상품은 20개다. 설계는 [`2026-12-11-iap-lineup-design.md`](../superpowers/specs/2026-12-11-iap-lineup-design.md)에 있다. 구현 후 실결제·샌드박스는 확인하지 않았다.

| 상품 | 유형 | 기준가 | 가족 공유 |
|---|---|---|---|
| 집사 패스 1개 | 비소모성 | US$3.99 | 켬 |
| 캐릭터 입양 17개(시바·토끼·햄스터·펭귄·판다·호랑이·여우·곰·코알라·돼지·개구리·병아리·부엉이·너구리·양·유니콘·아기 용) | 비소모성 | 각 US$0.99 | 켬 |
| 츄르 한 개 | 소모성 | US$0.99 | 해당 없음 |
| 츄르 한 상자 | 소모성 | US$4.99 | 해당 없음 |

**처음 권장한 모델: 무료 다운로드 + 비소모성 인앱 구매 하나("집사 패스"), 기준가 US$3.99.** 가족 공유를 켠다.

- 무료: 고양이(털색 전부), 알림 반응 2종(고개 내밀기·편지 배달), 클릭 하트, 졸기.
- 집사 패스: 나머지 캐릭터 17종, 반응 3종, 이후 업데이트로 늘어나는 캐릭터·소품 전부.

이유는 세 가지다.

1. 이미 무료 공증 DMG(1.0.0)가 있고, 코드와 그림이 MIT 라이선스로 공개돼 있다. 그래서 "돈을 내야 받을 수 있는 앱"으로는 설득력이 약하고, "써 보고 마음에 드는 캐릭터를 데려오는 앱"이 맞다.
2. 경쟁 펫 앱의 가격은 일회성 $3.99~$4.99에 모여 있다. Notch Pet은 유료 $3.99, MenuBar Pets Pro는 $4.99다.
3. 리뷰에서 가장 많이 나온 불만은 쪼갠 시즌 팩, 반복 결제 팝업, 평가 팝업이다. 그래서 시즌 팩 없이 구성하고, 구매 버튼은 사용자가 먼저 누를 때만 보이게 한다.

구독은 권하지 않는다. 서버가 없고 계속 드는 비용도 없어 구독을 정당화할 근거가 없다.

**대안 — 유료 다운로드 $2.99~$3.99.**

- 장점: 구현이 0이다.
- 약점: 무료 DMG·공개 저장소와 경쟁하고, 써 보지 않고 사야 한다.
- 판단: 리스크 정리(6장)를 하지 않을 때만 고려한다.

**수수료 계산 (세금 제외 전 단순 계산).**

- Small Business Program 수수료 15% 기준으로, $3.99 × 0.85 = 구매 1건당 약 $3.39. 구매자 N명이면 약 $3.39 × N.
- 근거: [Apple Small Business Program](https://developer.apple.com/app-store/small-business-program/)
- 실제 정산액은 지역 세금과 환율에 따라 다르다.

**원화 가격은 확인 필요.**

- 기준 국가 가격을 정하면 나머지 174개 스토어 가격이 자동으로 맞춰진다. 출처: [Set a price](https://developer.apple.com/help/app-store-connect/manage-app-pricing/set-a-price/)
- 한국 스토어에 표시될 실제 원화 값은 App Store Connect 가격표에서 확인해야 한다.

## 2. 경쟁 비교

| 앱 | 형태 | 가격 | 특징·평판 | 출처 |
|---|---|---|---|---|
| Notch Pet | 맥 스토어 유료 | $3.99, IAP 없음, 가족 공유 | 노치 펫 6종(여우·앵무새 등), 기능 최소. 평점 수 부족으로 미표시 | [App Store](https://apps.apple.com/us/app/notch-pet/id6455990267?mt=12) |
| MenuBar Pets | 무료+IAP | Pro $4.99 일회성 | 걷는 캐릭터 20+, 매달리는 캐릭터 12+, 사진으로 커스텀 캐릭터. 평점 부족 | [App Store](https://apps.apple.com/us/app/menubar-pets/id6766222004) |
| RunCat | 무료+IAP | 직접 그린 러너 $1.99(NZ), 전체 러너 ฿299 / R$49.90 / ¥1,300. 미국 원가는 확인 필요 | CPU 속도로 달리는 고양이. 가벼움 칭찬, 기본 고양이 변경·통계 삭제 불만 | [TH](https://apps.apple.com/th/app/runcat/id1429033973) · [BR](https://apps.apple.com/br/app/runcat/id1429033973) · [JP](https://apps.apple.com/jp/app/runcat/id1429033973) · [NZ](https://apps.apple.com/nz/app/runcat/id1429033973) (검색 결과 스냅샷) |
| Dockitty | 무료+IAP | Premium $9.99, 할로윈·크리스마스 팩 각 $2.99 | 독에 사는 고양이, 시즌 팩. 리뷰에 "rip-off", 다른 맥에서 복원 실패 | [App Store](https://apps.apple.com/app/id6743999434) |
| Pettery | 무료+유료 펫 | 팩 $2.99, 전체 $9.74, 단품 $1.49(2026-12-31까지 출시가) | 배터리로 밥 먹는 펫, 무료 3종 + 65종 판매. 라이선스 온라인 확인 1회 | [MacRumors 포럼](https://forums.macrumors.com/threads/pettery-a-battery-pet-for-your-mac-menu-bar-free-optional-pet-packs.2493645/) |
| Halo: Notch Utility | 무료+IAP | 평생 $24.99, 월 $2.99 | 노치 위젯 + 픽셀 펫 먹이 주기. 이메일·기기 ID·대략 위치 수집 | [App Store](https://apps.apple.com/app/id6810963055) |
| NotchNook | 직접 판매 | Pro 평생 $15 또는 월 $3, Classic $10 또는 월 $2, 체험 48시간 | 노치 유틸. 예전 $40·체험 1시간은 비판받음. Setapp 89%(약 1,400건), 권한 불만 | [lo.cafe](https://lo.cafe/notchnook) · [Digital Trends](https://digitaltrends.com/computing/macbook-notch-redeemed) · [Setapp](https://setapp.com/apps/notchnook/customer-reviews) |
| Alcove | 직접 판매 | 공식 페이지 $12.99, 2차 출처 $14.99(체험 72시간) — 출처마다 다름 | 노치 유틸, macOS 15+ | [tryalcove.com](https://tryalcove.com) |
| Boring Notch | 무료 오픈소스 | 무료(후원만) | GPL-3.0, 별 11.6k. 노치 음악·캘린더·파일 선반 | [GitHub](https://github.com/TheBoredTeam/boring.notch) |
| Mac Pet | 직접 판매 | "Buy Now - $9.99"(일회성인지 확인 필요) | 뽀모도로 + 펫, 노치·메뉴바 모드 | [mac-pet.com](https://mac-pet.com) |
| Bongo Cat (참고, Steam) | 무료+DLC | DLC ₩4,920~₩9,850 | 32,586건 중 96% 긍정. 무작위 모자 드롭 확률(전설 50만 분의 1), FOMO 이벤트 비판 | [Steam](https://store.steampowered.com/app/3419430/Bongo_Cat/) · [GameGrin](https://www.gamegrin.com/reviews/bongo-cat-review) |
| Pixel Pals (참고, iOS) | 무료+프리미엄 | 월 $1.99, 연 $14.99, 평생 $49.99, 먹이 $0.99/$4.99 | 3.8만 평가 4.6★. 무료 개·고양이, 유료 16종 + 2마리 동시 | [App Store](https://apps.apple.com/app/id6443919232) |

**위치 판단.**

- 노치 + 알림 배너 반응 + 권한 0을 묶은 펫은 조사 범위 안에서 찾지 못했다(확인 필요: 전수 조사는 아님).
- 가격은 펫 앱 구간($3.99~$4.99)에 두고, 노치 유틸 구간($10~$25)과는 겨루지 않는다.

## 3. 사람들이 돈을 내는 이유와 내지 않는 이유

경쟁 앱 리뷰·포럼 요약이다. 1차 사용자 데이터가 아니므로 확신도는 **중간**이다(리뷰 수가 적고 Reddit 원문은 직접 확인하지 못함).

**돈을 내는 이유**

- 캐릭터가 더 많았으면 좋겠다. Notch Pet 리뷰의 커스터마이즈 요청, RunCat "전체 러너" 상품, Pettery 65종 판매, Pixel Pals 유료 16종에서 보인다. → 확신도 높음
- 귀엽고 단순해서 기분이 좋아진다. RunCat·Notch Pet 리뷰에서 보인다.
- 가볍다(CPU를 거의 안 쓴다). RunCat 리뷰, Mac Pet의 "1% 미만 CPU" 문구에서 보인다.
- 더 많이 상호작용하고 싶다. Notch Pet 리뷰, Pixel Pals 먹이 상품에서 보인다.

**돈을 내지 않거나 지우는 이유**

- 결제·평가 팝업이 잦다. Pixel Pals 리뷰는 빠르게 탭하거나 앱을 열 때 결제창이 뜬다고 하고, Notch Pet 리뷰는 평가 요청 때문에 지우겠다고 했다. → 확신도 높음
- 시즌 팩이 비싸게 느껴진다. Dockitty 할로윈 팩 리뷰에 "rip-off"라는 표현이 있다.
- 다른 맥에서 복원이 안 된다. Dockitty 리뷰에서 나왔다.
- 권한을 요구한다. NotchNook Setapp 리뷰, NotiSprite의 위치·캘린더 권한에서 보인다.
- 가격이 높거나 체험이 짧다. NotchNook 예전 $40·1시간 체험 비판(Digital Trends)이다.
- 무작위 뽑기와 FOMO 이벤트. Bongo Cat 리뷰 비판이다.

**설계에 반영한 것**

- 시즌 팩으로 쪼개지 않는다. 전부를 여는 패스를 두고, 한 마리만 원하면 낱개로 입양한다.
- 결제창은 사용자가 먼저 누를 때만 띄운다.
- 평가 요청을 자동으로 띄우지 않는다.
- 복원 버튼을 눈에 잘 띄게 둔다.
- 권한은 계속 0으로 둔다.
- 뽑기·한정 판매는 하지 않는다.

## 4. 수익 요소 후보 (우선순위 순)

난이도 S는 하루 안팎, M은 며칠, L은 구조 변경이다. 파일 경로는 `NotchButler/NotchButler/Sources/` 기준이다.

### 4-1. 집사 패스 (비소모성 IAP 하나) — 유료, 1단계

- **왜 사나:** 무료 고양이로 반응을 경험한 뒤, 패널에서 다른 캐릭터를 미리 보고 데려오고 싶어진다.
- **경쟁 대비:**
  - Dockitty처럼 시즌 팩을 팔지 않는다. 낱개 입양은 패스와 함께 둔다.
  - Pixel Pals처럼 구독을 강요하지 않는다.
  - 가족 공유를 켜고, 앞으로 추가되는 콘텐츠도 포함한다.
- **난이도:** M.
- **건드리는 파일:**
  - 새 파일 `Store.swift`: StoreKit 2 `Product`·`Transaction.currentEntitlements`·`AppStore.sync()`, `@Observable`.
  - `ButlerModel.swift`: 잠금 여부, 잠긴 선택값 되돌리기.
  - `ButlerPanelView.swift`: `CharacterCell`·`ReactionCell` 잠금 표시, 구매 줄.
  - `AppMenu.swift`: 구매 복원 메뉴.
  - `Localizable.xcstrings`.
  - `Project.swift`: 로컬 테스트용 `.storekit` 파일.
- **제약 충돌:**
  - StoreKit은 시스템 프레임워크라 SPM이 필요 없고, 네트워크 코드도 직접 쓰지 않는다.
  - 다만 In-App Purchase 기능을 켤 때 엔타이틀먼트가 추가되는지는 확인 필요다. 추가된다면 규칙 6에 따라 사용자와 상의한다.
  - 개인정보 라벨을 "Data Not Collected"로 유지할 수 있는지도 확인 필요다(구매 정보는 Apple이 처리).
- **정책 근거:** [App Review Guidelines](https://developer.apple.com/app-store/review/guidelines/)
  - 3.1.1: 잠금 해제는 IAP로만 하고, 복원 수단이 있어야 한다.
  - 2.4.5(vi): 라이선스 키 화면을 금지한다.
  - [가족 공유](https://developer.apple.com/help/app-store-connect/configure-in-app-purchase-settings/turn-on-family-sharing-for-in-app-purchases/): 한 번 켜면 끌 수 없다.

### 4-2. 업데이트마다 새 캐릭터 — 유료(패스에 포함), 1~2단계

- **왜 사나:** 캐릭터 수 요구가 가장 강한 신호다(3장). 패스 하나로 계속 늘어나니 "한 번 사면 계속 받는다"는 이유가 생긴다.
- **경쟁 대비:**
  - 모든 캐릭터가 같은 나비넥타이·눈을 공유하는 세계관이 장점이다.
  - Notch Pet 6종보다 시작이 많다(18종).
- **난이도:** 캐릭터당 S.
  - 16×12 머리와 16×6 몸 격자를 공유하므로 대부분 그림 데이터 작업이다.
  - 새 `Characters/CharacterArt+{동물}.swift`, `Characters/ButlerCharacter.swift`(case·털색), `Localizable.xcstrings`를 건드린다.
- **제약 충돌:** 없음. 코드로 그린 픽셀 아트다.

### 4-3. 소품 옷장 (모자·안경·나비넥타이 색) — 유료(패스에 포함), 2단계

- **왜 사나:**
  - 꾸미기 욕구가 있다(Notch Pet 커스터마이즈 요청, Bongo Cat 모자 인기).
  - 계절 소품(산타 모자 등)을 **패스에 넣어** 무료로 계속 보내 준다.
- **경쟁 대비:** Dockitty의 $2.99 시즌 팩과 Bongo Cat의 확률형 드롭을 반대로 뒤집은 방식이다. 뽑기도 한정 판매도 없다.
- **난이도:** M.
  - `PixelSprite.swift`: 기존 `overlay`로 머리 위에 겹친다.
  - 새 `Accessory` 열거형, `ButlerModel.swift`(UserDefaults 키), `ButlerPanelView.swift`(옷장 섹션), `ButlerView.swift`(그리는 순서)를 건드린다.
  - 나비넥타이 색은 공통 팔레트라 `PixelSprite.color(for:fur:)` 수정이 필요하다.
- **제약 충돌:** 없음. 날짜로 계절 소품을 보여 주는 것은 로컬 시계만 쓴다.

### 4-4. 알림 반응 추가 — 유료(패스에 포함), 1~2단계

- **왜 사나:** 이 앱만의 핵심 순간이 알림 반응이다. 반응 종류가 곧 고유 콘텐츠다.
- **경쟁 대비:** 알림에 반응하는 펫은 경쟁 앱에 없다(조사 범위 안).
- **난이도:** 반응당 M.
  - `ReactionStyle.swift`(case), `ButlerView.swift`(`PeekPose`·`drawPeek`), `ButlerPanelView.swift`(`ReactionCell` 미리보기), `Localizable.xcstrings`를 건드린다.
  - 상태 머신은 그대로다.
- **제약 충돌:** 없음.

### 4-5. 멀티 디스플레이 — **무료**, 2단계

- **왜 무료인가:** Notch Pet·RunCat 리뷰의 반복 불만이다. 결제 이유가 아니라 별점을 지키는 기본 품질이다.
- **경쟁 대비:** 경쟁 펫 앱의 약점을 메운다.
- **난이도:** M~L. `ButlerWindowController.swift`(화면별 패널), `NotchGeometry.swift`(`NotchLayout`), `AppDelegate.swift`(화면 변경 감지)를 건드린다.
- **제약 충돌:** 없음.

### 4-6. 쓰다듬기·친밀도 (로컬 카운터) — 무료 기본 + 패스 반응, 2단계

- **왜 사나:** 상호작용 요구(Notch Pet 리뷰)가 있다. 클릭 횟수에 따라 집사가 더 반갑게 반응하면 애착이 생긴다.
- **경쟁 대비:**
  - Pixel Pals의 먹이처럼 소모성 결제를 하지 않는다.
  - 서버 없이 UserDefaults 숫자 하나로 처리한다.
- **난이도:** M. `ButlerModel.swift`(카운터), `ButlerStateMachine.swift`(`poke` 분기), `ButlerView.swift`(`drawPoke` 변형)를 건드린다.
- **제약 충돌:** 없음. 수집·전송이 없다.
- **주의:** "며칠 안 오면 슬퍼함" 같은 압박 장치는 넣지 않는다.

### 4-7. 졸기·대기 모션 다양화 — 유료(패스에 포함), 2단계

- **왜 사나:** 하루 종일 보는 모습이라 변화가 곧 "살아 있는 느낌"이다.
- **난이도:** M. `ButlerView.swift`(`drawIdle`·`drawSleep`), `PixelSprite.swift`를 건드린다.
- **제약 충돌:** 없음.

### 4-8. 팁(소모성 "츄르 사 주기") — 유료 선택, 1단계(2026-12-11 앞당김)

- **왜 사나:** 이미 패스를 산 팬이 더 응원하고 싶을 때 쓴다. Pixel Pals 먹이 상품($0.99/$4.99)이 참고다.
- **난이도:** S. `Store.swift`, `ButlerPanelView.swift`를 건드린다.
- **제약 충돌:** 없음.
- **주의:** 팁으로 기능을 열지 않는다(소모성으로 기능을 열면 복원 문제가 생긴다).

### 4-9. 두 마리 동시 (노치 양쪽) — 유료(패스에 포함), 3단계 후보

- **왜 사나:** Pixel Pals는 "2마리 동시"를 프리미엄 혜택으로 판다.
- **난이도:** L. `NotchGeometry.swift`, `ButlerWindowController.swift`, `ButlerModel.swift`, `ButlerView.swift` 전반을 건드린다.
- **제약 충돌:** 없음. 노치 오른쪽 공간이 메뉴바 아이콘과 겹치는지 검증해야 한다.

### 상의 필요 (제약과 충돌하는 아이디어)

| 아이디어 | 충돌하는 제약 | 메모 |
|---|---|---|
| 앱별 반응·필터("메시지면 편지, 메일이면 점프") | 규칙 3: 현재 감지는 어느 앱 알림인지 모른다. 알려면 배너 내용·창 제목을 읽어야 한다 | 수요는 있을 수 있으나 권한 0이라는 차별점을 잃는다 |
| 소리(알림 효과음·골골송) | 명세 제외 범위 | 끄기 기본값이라도 명세 변경이 필요하다 |
| iCloud 동기화(구매 외 설정) | 네트워크·엔타이틀먼트 추가 | 구매 자체는 StoreKit이 기기 간 복원하므로 필요성이 낮다 |
| 사진으로 커스텀 펫 만들기 | 사용자 선택 파일 엔타이틀먼트, "이미지 에셋 없음" 원칙 | MenuBar Pets Pro의 핵심 기능이다 |
| 구독 | 서버·계속 비용이 없어 정당화가 어렵다. 3.1.2 의무가 생긴다 | 권하지 않음 |
| DMG 직접 판매(Stripe·라이선스 키) | 라이선스 서버·네트워크가 필요하다 | 맥 스토어 앱에는 라이선스 키를 쓸 수 없다(2.4.5(vi)) |
| 뽀모도로·위젯 | 명세 범위 밖, 정체성이 흐려진다 | Mac Pet·Halo 영역 |

## 5. 무료/유료 경계와 결제 지점

**경계 원칙.** 무료만으로도 "노치에서 고개를 내미는 고양이"라는 핵심 경험이 완전해야 한다. 유료는 "다른 친구들과 꾸미기"다.

| | 무료 | 집사 패스 |
|---|---|---|
| 캐릭터 | 고양이(털색 전부) | + 나머지 17종(1장 표의 입양 목록), 이후 추가분 |
| 알림 반응 | 고개 내밀기, 편지 배달 | + 깜짝 점프·손 흔들기·거꾸로 대롱, 이후 추가분 |
| 클릭 하트·졸기·숨기기·로그인 시 실행 | 포함 | 포함 |
| 멀티 디스플레이(2단계) | 포함 | 포함 |
| 소품 옷장·계절 소품(2단계) | 미리보기만 | 포함 |

무료 반응은 고개 내밀기와 편지 배달 두 가지로 확정했다. 이 표는 Mac App Store판을 기준으로 한다.

**결제 지점은 두 곳이다: 패널에서 잠긴 칸을 누를 때, 패널 아래 "츄르 사 주기"를 누를 때.**

1. 잠긴 캐릭터·반응 칸은 그대로 보이되, 오른쪽 위에 자물쇠를 표시한다.
2. 누르면 기존 `StageView`가 그 캐릭터·반응을 **실제로 재생**한다. 설정은 바뀌지 않는다.
3. 이름·소개 아래에 카드 폭을 채우는 버튼을 세로로 쌓는다: "집사 패스 · {현지 가격}"(둘째 줄 "캐릭터·알림 반응 전부 열기"),
   잠긴 캐릭터면 그 아래 "{이름}만 입양 · {현지 가격}". 닫기는 무대 모서리의 ✕ 버튼이다.
   가격은 `Product.displayPrice`를 쓴다. 금액을 하드코딩하지 않는다.
4. 구매하면 미리보던 항목이 바로 적용된다.
5. 패널 아래 "츄르 사 주기"를 누르면 두 버튼이 펼쳐진다. 사면 노치의 집사가 하트를 띄우고
   "츄르 고마워요"가 보인다. 아무것도 열지 않는다.

**하지 않는 것**

- 앱 시작 시 결제창, 일정 시간 뒤 팝업, 노치 위에서 하는 광고성 동작.
- 클릭 연타로 결제창 띄우기.
- 가짜 카운트다운·"한정" 문구.
- 자동 평가 요청. 평가 링크는 정보 창에만 둔다.

**복원**

- 패널 하단에 "구매 복원"을 둔다(`AppStore.sync()`). 패스를 가진 사람에게는 숨긴다.
- 실행할 때마다 `Transaction.currentEntitlements`로 상태를 다시 계산해 다른 맥에서도 풀리게 한다.
- Dockitty의 복원 실패 불만을 반면교사로 삼는다.

**문구 규칙**

- 결제 줄 문구도 잘리면 안 된다. `lineLimit`·`…`을 쓰지 않는다.
- 패널 폭에서 넘치면 버튼을 세로로 쌓는다(`ViewThatFits`).
- ko/en 모두 `Localizable.xcstrings`에 넣는다.

**체험판은 따로 두지 않는다.**

- $0 비소모성 "N일 체험"도 정책상 가능하다(3.1.1).
- 하지만 무대 미리보기가 체험 역할을 하므로 구현 비용만 늘어난다.

## 6. 유료 출시 전에 정리할 위험

1. **저장소가 공개이고 MIT 라이선스다.**
   - 현재 `LICENSE`는 MIT이고, `gh repo view` 기준 저장소는 PUBLIC이다. 누구나 코드와 픽셀 아트 격자(`Characters/*.swift`)를 합법적으로 빌드·재배포할 수 있고, 유료 콘텐츠도 포함된다.
   - 선택지(사용자 결정 필요):
     - (a) 다음 버전부터 저장소를 비공개로 돌린다.
     - (b) 앞으로 커밋에 다른 라이선스를 적용한다. 단, 이미 MIT로 공개한 커밋은 되돌릴 수 없다.
     - (c) 공개는 유지하고 패스 콘텐츠만 비공개 저장소로 분리한다.
   - 커밋 작성자는 사용자 본인 계정 두 개뿐이라(`git shortlog`) 재라이선스에 다른 기여자 동의는 필요 없어 보인다. 확인 필요.
   - 명세상 `LICENSE` 변경은 사용자와 먼저 상의한다.
2. **무료 DMG 1.0.0이 이미 있다.**
   - 공개 노션 페이지 배포분과 GitHub 릴리스 `v1.0.0`(현재 초안 상태)이다.
   - DMG 사용자는 캐릭터 8종·반응 5종을 이미 무료로 갖고 있다. 맥 스토어판에서 그중 일부를 패스로 묶으면 "원래 무료였던 걸 잠갔다"는 인상을 줄 수 있다.
   - StoreKit IAP는 맥 스토어 배포판에서만 동작하므로 DMG판에는 결제를 붙일 수 없다.
   - 2026-12-12 구현 기준으로 [직접 배포판](../claude/release.md)은 기존 무료 8종과 반응 5개를 유지하고 결제 영역을 숨긴다. DMG를 실제로 추가 배포할지는 별도 결정한다.
   - 출시 안내 제안
     - 노치 집사 소개 페이지에서 맥 스토어로 안내한다.
     - 패스의 "새로 늘어나는 콘텐츠"를 강조한다.
   - 맥 스토어 첫 출시라 스토어 안의 기존 구매자는 없다. 그래서 `originalAppVersion`으로 기존 사용자를 구분하는 처리는 필요 없다.
     - [originalAppVersion 문서](https://developer.apple.com/documentation/storekit/apptransaction/originalappversion.md): macOS에서는 `CFBundleShortVersionString`이고, 샌드박스 값은 항상 "1.0"이다.
   - 나중에 유료 다운로드에서 무료+IAP로 바꾸게 되면 그때 이 값을 쓴다.
3. **결제 구현의 신뢰.**
   - 복원 실패, 다른 맥에서 잠김, 가족 공유 누락은 곧바로 1점 리뷰로 이어진다(Dockitty 사례).
   - `.storekit` 로컬 테스트와 샌드박스 계정 테스트 항목을 출시 체크리스트에 넣는다.
   - 가족 공유는 켜면 끌 수 없으니 처음부터 결정한다.

**그 밖의 위험**

- 이름 "노치 집사 / NotchButler" 상표 충돌 여부: 확인 필요.
- 무료 → 유료 가격 변경 시 기존 사용자 처리에 대한 Apple 공식 문서는 찾지 못했다. 예약 가격 변경 기능만 확인했다([Schedule price changes](https://developer.apple.com/help/app-store-connect/manage-app-pricing/schedule-price-changes-for-apps)).
- Small Business Program은 가입해야 적용되고, 회계월 종료 15일 뒤부터 적용된다. 출시 전에 가입한다([출처](https://developer.apple.com/app-store/small-business-program/)).
- 엔타이틀먼트(In-App Purchase)와 개인정보 라벨 변화 여부: 확인 필요(4-1 참고).

## 7. 로드맵

**1단계 — 맥 스토어 출시**

1. 6장 위험 1·2 결정: 저장소 공개 범위·라이선스, DMG 추가 배포 여부.
2. App Store Connect 작업:
   - Paid Apps Agreement 체결, Small Business Program 가입.
   - 1장 표의 상품 20개 등록(비소모성 18개는 가족 공유 켬).
3. 앱 구현:
   - `Store.swift`, 잠금 표시와 무대 미리보기 결제 줄, 구매 복원.
   - 무료/패스 경계 적용(5장 표).
4. 메타데이터 수정: 설명에 "고양이는 무료, 다른 친구들은 집사 패스" 한 줄, 인앱 구매 표기.
5. 검증: `.storekit` 로컬 테스트, 샌드박스 구매·복원, 두 번째 맥 복원, 패널 문구 잘림(ko/en).

**2단계 — 업데이트 (패스 가치 키우기)**

1. 멀티 디스플레이(무료) — 별점 방어.
2. 새 캐릭터 1~2종씩 정기 추가.
3. 소품 옷장 + 계절 소품(패스 포함, 한정 판매 없음).
4. 알림 반응·졸기 모션 추가.
5. 쓰다듬기·친밀도(로컬).
6. 이후 후보: 두 마리 동시.

가격 조정은 App Store Connect 지표(다운로드 대비 구매)를 본 뒤 신규 구매자 기준으로만 한다. 이미 산 사람은 그대로 둔다.

## 확인하지 못한 것

- RunCat 미국·한국 스토어 가격. 페이지가 404·429로 응답해 다른 나라 스냅샷만 확인했다.
- 한국 원화 가격 표기. App Store Connect 가격표가 필요하다.
- MenuBar Pets의 실제 판매 상태. 리스팅은 확인했으나 평점·출시일은 없다.
- Mac Pet $9.99의 결제 방식, Boring Notch의 배포 외 수익 모델.
- Reddit 원문 반응(직접 접근하지 못함). 1차 사용자 인터뷰·설문은 없다.
- In-App Purchase 기능의 macOS 엔타이틀먼트 추가 여부, 개인정보 라벨 영향.
- Apple "Supporting business model changes" 문서 본문. 제목만 받았다.
