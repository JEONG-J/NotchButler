# 개인정보 처리방침 초안

> 게시 전에 `<...>` 자리를 채운다. 본문은 1.0.0 소스에서 확인한 사실만 적었다(2026-12-12 확인).
> 근거: 직접 작성한 네트워크 코드 없음(구매는 시스템 StoreKit), 엔타이틀먼트는 `com.apple.security.app-sandbox` 하나(나가는 연결 권한 없음),
> 알림 감지는 `NotificationWatcher` 의 `CGWindowListCopyWindowInfo` 소유자 PID·레이어·창 번호만 사용,
> 설정은 `ButlerModel` 의 `UserDefaults`, 진단 로그는 `os.Logger`.

---

## 한국어

**노치 집사 개인정보 처리방침**

시행일: `<게시 날짜>`
개발자: `<개발자 이름>` · 문의: `<연락처 이메일 또는 지원 URL>`

노치 집사는 개인정보를 수집하지 않습니다.

1. **수집하는 정보 없음** — 앱은 이름, 이메일, 위치, 사용 기록 등 어떤 개인정보도 수집하지 않습니다.
2. **외부 전송 없음** — 앱은 개발자나 제3자의 서버와 통신하지 않으며, 어떤 데이터도 보내지 않습니다.
   광고, 분석, 추적 도구를 사용하지 않습니다.
3. **알림 감지 방식** — 알림 배너가 화면에 나타났는지 알기 위해, macOS 가 제공하는 창 목록에서
   알림 센터 창의 존재 여부(프로세스 번호, 창 층위, 창 번호)만 확인합니다. 알림의 내용, 보낸 앱,
   창 제목은 읽지 않으며 저장하지도 않습니다.
4. **입력 없음 시간** — 집사가 졸도록, 마지막 키보드·마우스 입력 뒤 지난 시간만 확인합니다.
   무엇을 입력했는지는 알 수 없고 기록하지 않습니다.
5. **기기에 저장하는 정보** — 고른 캐릭터, 털색, 알림 반응 같은 설정만 이 Mac 의 앱 설정에 저장합니다.
6. **권한** — 화면 기록, 손쉬운 사용, 알림 권한을 요청하지 않습니다.
7. **어린이** — 앱은 누구의 정보도 수집하지 않으므로 어린이의 정보도 수집하지 않습니다.
8. **구매** — Mac App Store판에서는 Apple이 집사 패스·캐릭터 입양·츄르 후원의 가격 조회와 결제를 처리합니다.
   패스와 입양은 구매 내역을 복원할 수 있습니다. 소모성 후원은 복원되지 않습니다.
   앱은 이 Mac에서 거래를 확인하며 개발자에게 결제 수단이나 Apple 계정 정보를 보내지 않습니다.
   구매에는 Apple의 개인정보 처리방침이 적용됩니다.
9. **변경** — 이 방침이 바뀌면 이 페이지에 새 시행일과 함께 게시합니다.

---

## English

**Notch Butler Privacy Policy**

Effective date: `<publication date>`
Developer: `<developer name>` · Contact: `<contact email or support URL>`

Notch Butler does not collect personal data.

1. **No data collected** — The app does not collect any personal information, such as your name,
   email, location or usage history.
2. **No data sent to us** — The app does not communicate with any developer or third-party server
   and sends no data to them. It uses no advertising, analytics or tracking tools.
3. **How notifications are detected** — To know when a notification banner appears, the app checks
   only whether a Notification Center window exists in the window list macOS provides (process
   number, window layer and window number). It never reads or stores notification content, the
   sending app or window titles.
4. **Idle time** — So the butler can doze off, the app checks only how much time has passed since the
   last keyboard or mouse input. It cannot see and does not record what you type.
5. **Stored on your Mac** — Only your settings, such as the chosen character, coat color and
   reaction, are saved in the app's preferences on this Mac.
6. **Permissions** — The app does not ask for Screen Recording, Accessibility or Notifications
   permission.
7. **Children** — The app collects no one's data, including children's.
8. **Purchases** — In the Mac App Store edition, Apple handles pricing and payment for Butler Pass,
   individual adoptions and tips. You can restore the pass and adoptions. Tips cannot be restored.
   The app verifies transactions on this Mac and does not send payment or Apple Account details
   to the developer. Apple's privacy policy applies to purchases.
9. **Changes** — If this policy changes, the new version will be posted on this page with a new
   effective date.
