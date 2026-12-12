# Architecture — 상태 · 창 · 알림 감지

> 노치 집사의 구성 요소와 데이터 흐름, 상태 머신, 알림 감지 방식에 대한 상세 레퍼런스.
> 핵심 요약은 `CLAUDE.md`, 기능 범위는 `docs/spec/NotchButler-MVP.md` 참고.

- 작성자: 제옹(euijjang97)

## 구성 요소

단일 앱 타깃(`NotchButler/NotchButler/Sources/`)이다. 파일 하나가 책임 하나를 맡는다.

| 파일 | 책임 | 순수 여부 |
|------|------|----------|
| `NotchButlerApp.swift` | `@main` 앱(빈 `Settings` 장면), `AppDelegate`(모델·메뉴 소유, 창 생성·시작) | — |
| `AppMenu.swift` | `NSStatusItem`(캐릭터를 따르는 아이콘, 숨김 중 빈 모양)과 `NSPopover`(`.transient`). 아이콘 클릭·캐릭터 우클릭이 같은 패널을 연다. 로그인 항목·정보 창 | — |
| `ButlerPanelView.swift` | 패널 SwiftUI: 미리보기 무대, 구매 줄, `PanelTab` 탭(캐릭터: 4열 3줄 스크롤 격자+털색 / 알림 반응: 한 줄 목록), 동작 타일 | — |
| `Store.swift` | StoreKit 2 인앱 구매: 상품·구매·복원·가진 상품 ID(`ownedProductIDs`)·츄르 후원, 무료 항목 정의(`isFree`), `LockedPreview` | 잠금 판정부 순수 |
| `ReactionStyle.swift` | 알림 반응 5종(이름·설명·패널 그림 순간) | 데이터 |
| `ButlerModel.swift` | 상태 머신을 시간·입력·알림에 연결. 4Hz 폴링, 깜빡임·꼬리 타이머, 캐릭터·캐릭터별 털색·알림 반응 저장, 반응 예시(`preview(_:)`) | — |
| `ButlerStateMachine.swift` | `idle`/`greet`/`peek`/`poke`/`sleep` 전이 규칙 | 순수 |
| `NotificationWatcher.swift` | `NotificationSnapshot`(창 목록 → 도착 판정, 순수) + 폴러 | 판정부 순수 |
| `NotchGeometry.swift` | `NotchLayout` — 화면 값 → 노치·창·고양이 영역 좌표 | 순수 |
| `ButlerWindowController.swift` | 투명 `NSPanel`, 클릭 통과 토글, 클릭 → poke, 화면 변경 시 재배치 | — |
| `ButlerView.swift` | `TimelineView` + `Canvas` 로 상태별 한 프레임을 그림. 노치 아래 머리 키프레임은 순수 `PeekPose` | — |
| `PixelSprite.swift` | 캐릭터 데이터를 자세 그리드(앉기·내밀기·발)로 조립, 하트·!·zZ, 색 팔레트, 그리기 | 그리드 순수 |
| `Characters/` | `ButlerCharacter`(18종 이름·소개·아이콘)와 캐릭터별 `CharacterArt` 그리드·털색 | 데이터 |

## 데이터 흐름

```
CGWindowList(4Hz) ─▶ NotificationWatcher ─┐
CGEventSource 유휴 시간 ───────────────────┼─▶ ButlerModel.apply(event) ─▶ ButlerStateMachine
NSEvent 클릭(패널) ────────────────────────┘          │ @Observable
                                                     ├─▶ ButlerView (TimelineView/Canvas)
                                                     └─▶ onStateChange ─▶ 클릭 영역 재계산
```

- 관찰 값(`machine`·`isPaused`·`isBlinking`·`tailFrame`·`character`·`furColor`)은 `ButlerView.body` 에서 읽는다.
- `select(_:)` 로 캐릭터를 바꾸면 그 캐릭터의 저장된 털색을 불러오고, 숨김 중이 아니면 `.started` 를 넣어 인사한다.
  `Canvas` 클로저 안에서 읽으면 관찰이 추적되지 않는다.
- 상태가 실제로 바뀔 때만 `machine` 을 대입해 불필요한 다시 그리기를 막는다.

## 배포판과 집사 패스 잠금

- `AppDelegate`가 `DIRECT_DISTRIBUTION` 조건에서만 `Store(distribution: .direct)`를 주입한다. 기본값은 `.appStore`다.
- 직접 배포판은 `availableCharacters`에 1.0.0의 8종을 담고 반응 5개를 모두 연다. `supportsPurchases`가 꺼져 있으므로 StoreKit 구독·가격 조회·구매·복원을 시작하지 않는다. 스토어판에서 저장한 새 캐릭터는 설정을 지우지 않고 고양이로 표시한다.

### Mac App Store판

- `NotchButlerApp` 이 `store.start()` 를 불러 `Transaction.updates` 수신, 권한 계산, 상품 로드를 시작한다.
- 상품은 20개다. 집사 패스, 캐릭터 입양 17개(비소모성), 츄르 2개(`Store.Tip`, 소모성).
- 해제 조건은 패스 또는 캐릭터 상품 ID + 검증 통과 + `revocationDate == nil` (`Store.unlocks`). 소모성은 아무것도 열지 않는다.
- 캐릭터는 고양이·패스·입양(`Store.owns`) 중 하나면 열린다. 반응은 무료이거나 패스일 때만 열린다.
- `ButlerModel.character`·`furColor`·`reactionStyle` 은 저장된 선택에서 계산한 값이다. 잠겨 있으면 고양이·`peek` 이고 저장값은 그대로 둔다.
- 잠긴 캐릭터를 누르면 패널의 `panelCharacter`와 `panelColor`가 해당 캐릭터와 임시 털색을 보여 준다. 실제 노치는 계속 `character`와 `furColor`를 읽는다.
  미리보기를 취소하거나 대상을 바꾸면 임시 털색을 버린다. 미리보던 캐릭터의 잠금이 풀릴 때만 `entitlementDidChange()`에서 그 색을 선택하고 저장한다.
- 패널의 구매 버튼은 `ButlerModel.purchase(_:)`를 거친다. 구매창 때문에 팝오버가 닫혀도 해당 구매와 연결된 미리보기는 결과를 받을 때까지 유지한다. 미리보기를 바꾸거나 닫으면 이전 구매가 나중에 승인돼도 새 선택을 자동 저장하지 않는다.
  `Store`는 일회성 결과와 승인 대기 상품을 구분한다. 팝오버가 닫힌 뒤 도착한 결과는 다음에 열었을 때도 보인다.
  누락된 가격은 패널을 다시 열거나 다시 시도를 누르면 요청한다. 이미 받은 가격은 그대로 유지한다.
- 구매 권한 조회가 겹치면 이전 작업을 취소하고 최신 조회 결과만 반영한다. 후원 승인이 대기 응답보다 빨리 도착하면 같은 상품의 대기 표시를 되살리지 않는다. 승인 대기는 앱 실행 중 상품별로 추적한다. 같은 후원 상품을 여러 번 요청한 경우 개별 거래까지 구분하지 않는다.
- 구매 흐름: 패널 → `Store.purchase(productID)` → `complete`(`finish()` → 츄르면 `onTip` → `currentEntitlements` 재계산) → `onEntitlementChange`. 승인 대기 건은 `Transaction.updates` 가 같은 경로를 탄다. `onTip` 은 집사 하트(`poke`)다. 복원은 `AppStore.sync()` 뒤 재계산.

## 상태 머신

| 상태 | 진입 | 끝 |
|------|------|----|
| `idle` | greet·peek·poke 종료, sleep 중 입력 | — |
| `greet` | 시작·다시 부르기(`.started`) | 3초 뒤 `idle`. 알림·클릭이 오면 끊김 |
| `peek` | 알림 도착·반응 예시(`.previewed`, 어느 상태에서든) | 3초 뒤 `idle`. peek 중 알림은 끝나는 시각만 연장, 예시는 처음부터 다시 |
| `poke(fromPeek:)` | 클릭(어느 상태에서든) | 1.5초 뒤 `idle` |
| `sleep` | `idle` 에서 입력 없이 180초 | 입력이 돌아오면 `idle` |

- 시간은 모두 `handle(_:at:)` 의 `now` 로 받는다. 테스트는 고정 시각으로 전이를 검증한다.
- `previousState` 로 들어오는 동작(노치에서 미끄러져 나오기 등)을 고른다.

## 알림 감지 (실측 근거)

공개 API 로 다른 앱의 알림을 구독할 수 없어 창 목록을 폴링한다. macOS 27.2 실측(2026-12-09):

- 배너가 뜨면 알림 센터(`com.apple.notificationcenterui`)가 **화면 전체 크기, 레이어 23** 창을 온스크린으로 올리고,
  배너가 사라지면 내린다. 같은 창 ID 를 재사용한다.
- 소유자 이름은 시스템 언어에 따라 바뀐다("알림 센터"). 그래서 이름이 아니라 번들 ID → PID 로 거른다.
- 같은 프로세스의 데스크톱 위젯 창은 음수 레이어라 `layer > 0` 으로 제외한다.
- 판정: 직전 스냅샷에 없던 창 ID 가 온스크린 목록에 들어오면 "도착". 첫 폴링은 기준선만 잡는다.
- 한계: 배너 창이 떠 있는 동안 연달아 온 알림은 같은 창 안에서 바뀌므로 새 도착으로 잡히지 않는다.

## 창과 클릭 통과

- 패널은 `.statusBar` 레벨(25). 실측상 메뉴바 창은 24, 알림 배너 창은 23이다.
- `ButlerScene.frame(at:)`은 그릴 위치와 클릭 영역을 함께 결정한다. `NotchLayout.sitting`과 `peeking`은 이동량, 가려진 행, 편지 높이를 반영해 `Placement`를 반환한다.
  클릭 영역은 보이는 몸 또는 머리의 사각형이다. 꼬리·앞발·하트는 제외하고 숨김 상태에서는 비워 둔다.
- 기본은 `ignoresMouseEvents = true`다. 기존 `TimelineView`에서 클릭 영역이 바뀔 때와 마우스 이동·상태 변경 때 커서 위치를 다시 확인한다.
  별도 타이머 없이 정지한 커서 아래로 집사가 움직이는 경우에도 대응한다. 창과 이벤트 좌표를 모두 확인한 뒤 클릭을 처리한다.
- 패널 클릭은 로컬 모니터에서 `poke()` 로 바꾸고 이벤트를 소비한다. 우클릭·Control-클릭은 `AppMenu.showPanel(relativeTo:of:)` 로 캐릭터 왼쪽에 패널을 띄운다
  (클릭한 프레임의 영역을 저장해 뷰 좌표로 변환한다). 패널을 열 때 `NSApp.activate()` 로 첫 클릭·Esc 가 바로 먹게 한다.
- 설정 패널이 열려 있는 동안 `AppMenu.onPanelWindowChange` 로 노치 창 레벨을 팝오버 창 레벨 + 1 로 올리고, 닫히면 `.statusBar` 로 되돌린다.
  패널을 연 채 고른 알림 반응 예시가 팝오버에 가리지 않게 하기 위해서다.
- 숨김 중 반응 예시는 상태 머신을 걸터앉은 상태로 되돌린 뒤 노치 안에서 시작하는 peek 만 그리고, 3초 뒤 시계를 다시 멈춘다.
  숨김 중에는 클릭 통과가 그대로라 예시 머리를 눌러도 poke 가 되지 않는다.
- transient 팝오버는 아이콘을 누르는 순간 먼저 닫히므로, 닫힌 지 0.3초 안의 아이콘 클릭은 다시 열지 않는다.
- `NSApplication.didChangeScreenParametersNotification` 에서 `NotchLayout.current()` 를 다시 계산한다.

## 동시성

- Swift 6 언어 모드. 모델·창 컨트롤러·감시자는 `@MainActor`.
- `NSEvent` 는 `Sendable` 이 아니므로 모니터 클로저에서 필요한 값(종류·창)만 꺼내 `MainActor.assumeIsolated` 안으로 넘긴다.
- 폴링은 `Task.sleep(for:tolerance:)` 로 돌려 타이머 병합 여지를 준다.
