# App Store 제품 페이지 자료

노치 집사 1.0.0의 Mac App Store 스크린샷·홍보 이미지·문구 모음이다. 2026-12-12에 패널과 인앱 구매 심사 이미지 생성 방식을 갱신했다.

| 경로 | 내용 | 크기 |
|------|------|------|
| `screenshots/{ko,en}/01-peek.png` ~ `05-panel.png` | Mac 제품 페이지 스크린샷 5장 | 2880x1800 |
| `iap-review-screenshot.png` · `iap-review-screenshot-tips.png` | 패스·토끼 입양과 츄르 후원 2종의 심사 화면(영어) | 2880x1800 |
| `iap-review/<캐릭터 ID>.png` | 나머지 입양 16종의 개별 심사 화면(영어) | 2880x1800 |
| `promo/{ko,en}/header.png` | 헤더 이미지(홍보용, 아래 주의 참고) | 3840x1646 |
| `promo/{ko,en}/search.png` | 검색 결과 이미지(홍보용, 아래 주의 참고) | 1920x1280 |
| `metadata.md` | 이름·부제·프로모션 텍스트·설명·키워드·카테고리(글자 수 포함) | — |
| `privacy.md` | 개인정보 처리방침 초안(ko·en) | — |

모든 PNG 는 알파 채널이 없다. 확인:
`sips -g hasAlpha -g pixelWidth -g pixelHeight docs/appstore/*/*/*.png docs/appstore/iap-review*.png docs/appstore/iap-review/*.png`

## 다시 만들기

```bash
cd NotchButler && make render-appstore                     # ko·en 모두
cd NotchButler && make render-appstore RENDER_LANGUAGES=en # 한 언어만
```

- 영어 렌더에서 심사 이미지 18장을 만든다. 개별 파일의 이름은 상품 ID에서 `com.app.notchbutler.character.`를 뺀 값이다. 토끼는 패스와 함께 `iap-review-screenshot.png`에 표시한다. 가격은 `PanelRenderTests.samplePrices`의 예시 값이다. 제출 전 App Store Connect의 등록 가격과 대조한다.
- 검수용으로 별도 폴더에 저장할 때는 `STORE_ASSET_DIR=<절대경로>`를 지정한다. 렌더 후 `NotchButler/`에서 `make build`로 샌드박스 빌드를 복구한다.
- 생성 코드: `NotchButler/NotchButler/Tests/AppStoreRenderTests.swift`
  (`APPSTORE_RENDER_DIR` 환경 변수가 있을 때만 도는 테스트라 `make test` 에서는 건너뛴다).
- 언어는 `xcodebuild -testLanguage` 로 고르고, 앱의 `Localizable.xcstrings` 문자열(캐릭터·반응 이름,
  패널 문구)을 그대로 쓴다. 홍보 문구는 같은 파일의 `MarketingCopy` 에 있다.
- 화면 기록 권한 없이 만든다. 실제 앱 뷰(`ButlerScene`·`ButlerPanelView`)를 같은 상태 머신으로 돌려
  오프스크린 창에 그린 뒤 배경·문구와 합성한다. 노치는 화면 위쪽 검은 모양만 그린다.

## 주의: 헤더·검색 결과 이미지

Apple 문서 기준으로 헤더 이미지와 검색 결과 이미지는 **iOS·iPadOS 27 앱 전용**이라
**Mac App Store 제품 페이지에는 올릴 수 없다.** 여기 있는 두 이미지는 웹·SNS 등에 쓸 홍보 자료로 만들었다.
나중에 iOS·iPadOS 앱을 낼 때 쓸 수 있도록 Apple 안전 영역 안에 그림과 글자를 두었다.

- 헤더(3840x1646): 아트 안전 영역 1646x661, 위치 x1097 y493.
- 검색 결과(1920x1280): 3840x2560 기준 안전 영역 최대 2168x1030(x836 y765)을 절반으로 줄인 영역.
