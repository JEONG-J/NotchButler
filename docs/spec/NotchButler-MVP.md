# 노치 집사 (NotchButler) — MVP 명세

- 작성: 2026-12-09 · 작성자 제옹(euijjang97)
- 한 줄: 맥북 노치 속에 작은 고양이 집사가 살고, 알림이 오면 노치 아래로 고개를 내민다.
- 배포: **Mac App Store**(2026-12-11 결정). DMG 직접 배포 경로(7장)도 유지한다.

## 1. 목적과 성공 기준

- 목적: 화면 녹화 5초만으로 "저거 뭐야? 나도 쓰고 싶다"가 나오는 앱. 인스타에서 나눠 주는 앱이기도 하다.
- 성공 기준 (이 5가지가 되면 MVP 완료)
  1. 노치가 있는 맥에서 고양이가 노치 가장자리에 걸터앉아 가끔 눈을 깜빡인다.
  2. 다른 앱의 알림 배너가 뜨면 고양이가 노치 아래로 고개를 내밀고 3초쯤 두리번거린 뒤 들어간다.
  3. 고양이를 클릭하면 놀라거나 하트를 띄운다.
  4. 3분간 입력이 없으면 졸고(zZ), 입력이 다시 들어오면 깬다.
  5. 서명된 `.dmg` 한 파일이 나온다.

## 2. 범위

포함
- 메뉴바 에이전트 앱 (`LSUIElement = true`, Dock 아이콘 없음). 메뉴바 아이콘 패널(캐릭터 우클릭 패널과 같음): 미리보기, 캐릭터 18종·털색 선택, 알림 반응 5종 선택·예시, 3초 뒤에 알림 반응 보기, 숨기기/다시 부르기, 로그인 시 실행, 정보, 종료.
- 노치 오버레이 창 + 고양이 스프라이트 + 상태 머신(idle / greet / peek / poke / sleep).
- 알림 도착 감지 (아래 4장).
- DMG 패키징 스크립트.

제외 (하지 않는다)
- 알림 **내용** 읽기. 도착 사실만 감지한다 (개인정보 이유로 내용에 접근하지 않는다).
- 사운드, 설정 창, 업데이트 자동 확인, 한국어·영어 밖의 언어, 통계·자체 서버 통신, 분석 SDK. (구매는 4.6 의 StoreKit 만 쓴다.)

## 3. 플랫폼·빌드 결정 (메인 세션의 결정, 근거 포함)

| 항목 | 결정 | 이유 |
|---|---|---|
| 앱 형태 | SwiftUI + AppKit 혼합. 창은 `NSPanel`, 안은 SwiftUI(`NSHostingView`) | 노치 위 레이어링은 AppKit 만 가능 |
| 최소 지원 | macOS 14.0 | 노치 맥은 macOS 12+ 지만 `@Observable` 사용을 위해 14. 더 낮추면 받는 사람이 늘지만 분기 비용이 큼 |
| 번들 ID | `com.app.notchbutler` (사용자 규칙: `com.app.` 접두사) | |
| 프로젝트 | 템플릿의 Tuist 를 쓴다(mise 로 설치). 단일 macOS 앱 타깃 + 테스트 타깃. 불필요한 위젯·Watch·Firebase·OAuth·CloudKit 키는 전부 지운다 | 템플릿 규약 유지. Tuist 가 설치 실패하면 `brew install xcodegen` 으로 대체해도 된다(이유를 보고) |
| 샌드박스 | ON(`app-sandbox` 만), Hardened Runtime ON | App Store 필수 조건, DMG 공증 조건. 창 목록 감지의 샌드박스 동작은 별도 확인 |
| 서명 | `Developer ID Application: euichan Jeong (8B8B4462NV)` | 이 맥 키체인에 있음. 공증 프로필은 아직 없음 (7장). 공증 전에는 macOS 15+ 에서 우클릭→열기로 열 수 없다 |
| 언어 모드 | Swift 6 언어 모드 + 엄격 동시성. UI 는 `@MainActor`, 상태는 `@Observable` | 사용자 규칙 |
| 경고 | Debug 에 `OTHER_SWIFT_FLAGS = $(inherited) -Werror DeprecatedDeclaration`. deprecated 경고 0개 | 사용자 절대 규칙. 대체 API 는 SDK 헤더로 확인 |
| 외부 의존성 | **없음** | 최소 변경 |
| 아트 | 외부 이미지 없이 코드로 그린 픽셀 스프라이트 (SwiftUI `Canvas`, 문자열 그리드 → 사각형, 보간 끔) | 에셋 관리 0, 선명한 픽셀 |

## 4. 핵심 동작 명세

### 4.1 노치 위치 계산 (순수 함수로 분리, 테스트 대상)
- 대상 화면: `NSScreen.screens` 중 `safeAreaInsets.top > 0` 인 첫 화면(내장 디스플레이). 없으면 `NSScreen.main` + 가짜 노치(가로 200pt 정도의 알약, 높이는 max(메뉴바, 16×픽셀), 픽셀은 최소 2pt) 로 대체해 노치 없는 맥에서도 동작.
- 노치 사각형 = 화면 상단 중앙. 너비 = `screen.frame.width - auxiliaryTopLeftArea.width - auxiliaryTopRightArea.width`, 높이 = `safeAreaInsets.top`. 좌표는 화면 좌표(AppKit, 좌하단 원점) 기준으로 정확히.
- `NSApplication.didChangeScreenParametersNotification` 에서 재계산(해상도 변경, 외부 모니터 연결·해제).

### 4.2 오버레이 창
- `NSPanel`, `.borderless` + `.nonactivatingPanel`, 배경 투명, 그림자 없음.
- 레벨은 메뉴바 위(예: `.statusBar` 이상에서 시작해 실제로 노치 위에 보이는 가장 낮은 레벨을 실측으로 고른다).
- `collectionBehavior = [.canJoinAllSpaces, .stationary, .fullScreenAuxiliary, .ignoresCycle]`.
- 평소엔 `ignoresMouseEvents = true`. 고양이가 보이는 영역에서만 클릭을 받아야 한다 (창 전체가 아래 앱의 클릭을 가로채면 안 된다). 구현은 hit-test 를 고양이 영역으로 제한하거나 상태에 따라 `ignoresMouseEvents` 를 토글.
- 창 크기: 노치 너비보다 좌우로 약간 넓고, 노치 아래로 고양이 머리가 나올 만큼 세로 여유.

### 4.3 고양이 상태 머신 (순수 로직 분리, 테스트 대상)
- `idle`: 노치 한쪽 가장자리에 걸터앉음. 3~6초 무작위 간격으로 눈 깜빡임, 가끔 꼬리 흔들기.
- `peek`: 알림 감지 시 진입. 노치 아래로 고른 알림 반응(기본 고개 내밀기·두리번)을 약 3초 보여 줌 → `idle`. 이미 peek 중에 알림이 또 오면 시간을 연장(스택하지 않음).
  설정 패널의 예시(`.previewed`)는 재생 중이어도 처음부터 다시 3초를 보여 준다.
- 알림 반응(`ReactionStyle`, UserDefaults `reactionStyle`, 기본 `peek`): 고개 내밀기 · 깜짝 점프 · 손 흔들기 · 거꾸로 대롱 · 편지 배달.
  쉬는 자세는 그대로이고, 반응이 가리는 영역은 고개 내밀기보다 최대 한 칸(3pt)만 더 넓거나 길다.
- `greet`: 앱을 켜거나 다시 부를 때마다(저장 플래그 없음) 노치에서 나와 손을 흔들어 인사(peek 와 같은 길이) → `idle`.
- `poke`: 클릭 시. 놀람 → 하트 → 1.5초 뒤 복귀. peek/sleep 중 클릭도 처리.
- `sleep`: 입력(키보드·마우스) 없이 3분(상수) 지나면 진입, zZ 표시. 입력이 다시 들어오면 `idle`. 입력 유휴 시간은 `CGEventSource.secondsSinceLastEventType` 로 폴링(권한 불필요).
- 시스템 "동작 줄이기"(Reduce Motion) 켜져 있으면 두리번·흔들기 같은 반복 움직임을 줄이고 상태 전환만 보여 준다.
- 캐릭터는 고양이(기본)·시바·토끼·햄스터·펭귄·판다·호랑이·여우·곰·코알라·돼지·개구리·병아리·부엉이·너구리·양·유니콘·아기 용까지 18종이다. 모두 빨간 나비넥타이를 맨다.
  모든 캐릭터가 같은 크기 틀(머리 16×12, 몸 16×6)을 써서 `NotchLayout`·상태 머신·타이밍은 캐릭터와 무관하다.
- 캐릭터마다 털색 2~3종. 고양이는 치즈/턱시도/회색 그대로다. 털색은 팔레트만 바꾼다.
- 고른 캐릭터(`character` 키)와 캐릭터별 털색(고양이 `furColor`, 나머지 `furColor.<캐릭터>`)을 UserDefaults 에 저장한다.
  고양이는 예전 `furColor` 키를 그대로 읽는다. 캐릭터를 바꾸면 노치의 모습이 바로 바뀌고 인사(`greet`)한다(숨김 중 제외).

### 4.4 알림 감지
- `NotificationWatcher`가 약 4Hz로 화면의 창 목록을 확인한다. 알림 센터 프로세스의 PID가 일치하고 레이어가 양수인 창 중 처음 관측한 뒤 새로 나타난 ID가 있으면 알림 도착으로 판단한다. 창 제목과 알림 내용은 읽지 않는다. [감지 근거](../claude/architecture.md)
- 감지 로직은 "창 목록 스냅샷 → 이벤트" 순수 함수로 분리해 테스트 가능하게.
- CPU 점유는 유휴 시 눈에 띄지 않아야 한다(폴링 주기·타이머 허용오차 확인).

### 4.5 메뉴바 패널 (텍스트가 잘리면 안 된다)
- `NSStatusItem` + `NSPopover`(`.transient`, 바깥 클릭·Esc 로 닫힘) 안의 SwiftUI 카드 패널. `NSMenu` 는 쓰지 않는다.
  메뉴바 아이콘을 누르면 아이콘 아래에, 캐릭터를 우클릭·Control-클릭하면 캐릭터 왼쪽에 같은 패널을 띄운다.
- 왼쪽 카드에는 미리보기 무대와 이름·소개, 잠긴 항목의 구매 영역, 캐릭터·알림 반응 탭, 구매 복원·후원 영역을 둔다.
  캐릭터는 4열로 3줄이 온전히 보이고 다음 줄 얼굴 일부가 보인다. 열었을 때 선택한 캐릭터가 보이게 한다.
  잠긴 캐릭터의 털색을 시험할 때는 노치의 집사와 저장값을 그대로 둔다.
- 알림 반응은 대표 그림·이름·설명이 있는 5행 목록이다. 열린 반응을 누르면 실제 노치에서 재생하고,
  같은 행을 다시 누르면 처음부터 재생한다. 숨김 중인 집사는 예시가 끝나면 다시 숨는다.
  잠긴 반응은 패널에서만 재생한다. 탭을 바꿔도 패널 높이는 같다.
  패널이 열려 있는 동안 노치 창을 패널보다 한 단계 위로 올려 예시가 가려지지 않게 한다.
- 오른쪽 타일: 불러보기(3초 뒤 고른 알림 반응, 패널을 닫음, 숨김 중 비활성), 숨기기/다시 부르기,
  자동 실행(`SMAppService.mainApp`, 켜지면 강조색 채움 + "켜짐"), 정보(버전), 종료.
  짧게 줄인 이름은 도움말(툴팁)과 VoiceOver 힌트에 전체 설명을 둔다.
- 메뉴바 아이콘은 캐릭터를 따른다: 고양이 `cat`, 시바 `dog`, 토끼 `hare`, 펭귄 `bird`, 판다 `teddybear`(SF Symbol, macOS 14 에서 확인),
  나머지 캐릭터는 머리 픽셀 template 이미지. 평소에는 채운 모양, 숨김 중에는 빈 모양.
- 모든 문구는 줄임표 없이 전부 보여야 한다.

### 4.6 인앱 구매와 후원

- Mac App Store판은 무료로 내려받을 수 있다. 고양이와 모든 고양이 털색, 알림 반응 고개 내밀기·편지 배달, 클릭 하트, 졸기, 숨기기, 로그인 시 실행은 무료다.
- 상품 20개 중 집사 패스와 캐릭터 입양 17종은 비소모성이고 가족 공유 대상이다. 집사 패스(`com.app.notchbutler.pass`, 기준가 US$3.99)는 유료 캐릭터 17종과 반응 3종, 이후 추가분을 연다. 낱개 입양은 해당 캐릭터만 연다.
- 츄르 2종은 소모성 후원이다. 구매해도 잠금이 풀리지 않는다. 표시 가격은 `Product.displayPrice`를 사용한다.
- `Transaction.currentEntitlements`로 보유 상품을 계산하고 앱 시작부터 `Transaction.updates`를 받는다. 검증에 실패하면 잠금을 유지하고, 환불·가족 공유 해제 시 보유한 다른 상품도 고려해 다시 판정한다.
- 저장된 선택이 잠겨 있을 때는 화면에서만 고양이·고개 내밀기를 사용한다. 원래의 선택은 덮어쓰지 않는다.
- 잠긴 항목을 누르면 무대에서 미리보고 이름·소개 아래에서 패스 또는 해당 캐릭터를 구매할 수 있다. 무대의 ✕로 취소한다.
  구매를 시작한 미리보기가 유지된 상태에서 잠금이 풀리면 선택을 적용한다. 미리보기를 닫거나 바꾼 뒤 도착한 승인으로 새 선택을 저장하지 않는다. 가격을 받지 못한 상품의 결제는 제공하지 않으며 나머지 상품은 계속 구매할 수 있다.
- 패스가 없을 때 패널 하단의 구매 복원(`AppStore.sync()`)을 제공한다. 성공·내역 없음·실패를 구분한다. 승인 대기 문구는 요청한 상품을 식별할 수 있어야 한다.
- 상세 동작과 검증 범위는 [패널과 노치 조작 개선](../superpowers/specs/2026-12-12-panel-interaction-fixes.md)에 기록한다.
- 하지 않는 것: 시작 시 결제창, 팝업, 타이머, 자동 평가 요청, 체험판, 한정 문구.
- 로컬 테스트 설정은 `NotchButler/NotchButler.storekit`(스킴 Run 액션에 연결, 앱 번들에는 넣지 않음).
- DMG 직접 배포판은 1.0.0의 캐릭터 8종과 반응 5개를 모두 열어 둔다. 스토어판의 새 캐릭터 10종과 결제 영역은 표시하지 않으며 상품·구매 내역을 조회하지 않는다. [배포판별 검증 기준](../superpowers/specs/2026-12-12-distribution-and-purchase-review.md)

## 5. 파일·구조 가이드 (구현자 재량, 단 책임은 분리)

- `NotchGeometry` (순수) / `NotificationWatcher` (창 목록 폴링) / `ButlerStateMachine` (순수) / `ButlerWindowController` (NSPanel) / `ButlerView` + `PixelSprite` (SwiftUI) / `Characters/`(캐릭터별 그리드·털색) / `AppMenu` + `ButlerPanelView`.
- 테스트(Swift Testing): `NotchGeometry` 좌표 계산(노치 있음/없음), 상태 머신 전이(알림·클릭·유휴·입력 복귀·peek 연장·예시 재시작), 알림 반응별 키프레임, 알림 스냅샷 diff.

## 6. 검증 (완료 기준)

1. `xcodebuild build` 성공, deprecated 경고 0개, 테스트 통과 — 원문 출력을 보고서에 붙인다.
2. 앱을 실제로 실행해 노치 부근을 `screencapture -R` 로 찍어 고양이가 보이는지 확인(이 맥북은 노치가 있는 내장 디스플레이). 스크린샷 경로를 보고.
3. `osascript -e 'display notification ...'` 로 알림을 띄워 peek 이 일어나는지 확인(스크린샷 또는 로그). 알림 권한 때문에 배너가 안 뜨면 그 사실을 보고하고 대안 경로로 확인.
4. 클릭 통과: 노치 영역 밖(메뉴바 다른 부분, 아래 앱)이 정상적으로 클릭되는지 확인.
5. CPU: 유휴 상태에서 앱 프로세스 CPU 사용률 측정값 보고.

## 7. 배포 (DMG)

- `scripts/make-dmg.sh`: 빌드(Release, Developer ID 서명, Hardened Runtime) → `diskutil image create` 로 DMG(앱 + Applications 바로가기 + 설치 창 배경·배치) → DMG 서명 → (프로필이 있으면) 공증·스테이플 → 결과 경로 출력. 의존 도구는 기본 설치된 것만(`create-dmg` 없음).
- 공증 자격 증명(Apple ID 앱 암호 또는 API 키)은 **사용자만 넣을 수 있다**. 스크립트는 환경변수 `NOTARY_PROFILE`(키체인 프로필명)이 있을 때만 공증하고, 없으면 "서명만 됨, 공증 안 됨: 받는 사람은 처음 열 때 시스템 설정 → 개인정보 보호 및 보안 → '그래도 열기'가 필요(macOS 15+ 는 우클릭→열기로 안 열림)" 경고를 출력하며 계속한다. 자격 증명을 요구·저장·로그에 남기지 않는다.
- 설치 창은 픽셀 고양이·노치 배경에 앱과 Applications 아이콘 위치를 고정한다. 배경·창 배치는 `scripts/dmg/` 에서 만든다. 앱 아이콘은 `Resources/AppIcon.icon`(Icon Composer)이다.
- GitHub Actions(`.github/workflows/release.yml`): `v*` 태그·수동 실행이면 secrets 의 Developer ID 인증서와 App Store Connect API 키로 서명·공증하고, 태그면 초안 릴리스에 첨부한다. `develop` 대상 PR 은 빌드·테스트만 한다. 절차는 `docs/claude/release.md`.
- 공증 안 된 DMG 의 한계는 README 에 정직하게 적는다. 공증하면 이 '그래도 열기' 단계가 없어진다.

## 8. 템플릿 정리 (구현 첫 단계)

- 이 폴더는 `GitTemplate` 복사본이다(`TEMPLATE_SETUP.md` 순서). `AppName`→`NotchButler`, `AppFoundation` 은 쓰지 않으면 삭제, `com.example.appname`→`com.app.notchbutler`, `YOUR-ORG`→`JEONG-J`.
- iOS 전용 항목은 지운다: Watch·Widget 타깃, Firebase·카카오·TMap 키, `network-router.md`·`response-dto-decoding.md`·`tools/openapi/`·`docs/openapi/`, Tuist CI 워크플로(쓰지 않으면), `deploy-ios` 스킬 등 쓰지 않는 스킬 링크는 깨지지 않게 정리.
- `CLAUDE.md`·`README.md` 의 `{{ }}` 를 이 앱 내용으로 채우고, 남은 플레이스홀더가 없는지 `TEMPLATE_SETUP.md` 4단계의 grep 으로 확인한다. 끝나면 `TEMPLATE_SETUP.md` 를 지운다.
- `LICENSE`(MIT)는 건드리지 않는다 — 유지 여부는 사용자에게 묻는다.
- **커밋하지 않는다**(커밋은 사용자 요청 시). 브랜치는 이미 `feat/notch-butler-mvp` 이다.

## 9. UI 문구 규칙 (사용자 절대 규칙)

모든 텍스트는 잘리거나 `…` 로 줄지 않고 전부 보여야 한다. `lineLimit` 으로 숨기지 않는다. 메뉴·정보 창 문구는 줄바꿈을 허용한다.
