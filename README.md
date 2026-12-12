<div align="center">

# 노치 집사 (NotchButler)

**"노치에 사는 작은 집사 고양이"**

맥북 노치 가장자리에 나비넥타이를 맨 픽셀 고양이가 앉아 있다가, 알림이 오면 노치 아래로 고개를 내밀어 알려 줍니다.

[![Swift](https://img.shields.io/badge/Swift-6-orange.svg)]()
[![macOS](https://img.shields.io/badge/macOS-14.0+-black.svg)]()

</div>

---

## 📖 소개

메뉴바에만 사는 작은 앱입니다. Dock 아이콘이 없고, 고양이가 있는 자리 말고는 클릭이 그대로 아래 앱으로 통과합니다.

- 🐱 **노치 위의 고양이** — 노치 왼쪽 가장자리에 걸터앉아 눈을 깜빡이고 가끔 꼬리를 흔듭니다.
- 🔔 **알림이 오면 두리번** — 알림 배너가 뜨면 노치 아래로 고개를 내밀어 좌우를 살핍니다. 알림 내용은 읽지 않습니다.
- 💗 **콕 찌르면 하트** — 고양이를 클릭하면 깜짝 놀랐다가 하트를 띄웁니다.
- 💤 **3분 동안 손을 떼면 잠** — 키보드·마우스 입력이 없으면 zZ 를 띄우며 졸고, 입력이 돌아오면 깹니다.
- 🐾 **집사 18종(Mac App Store판)** — 고양이·시바·토끼·햄스터·펭귄·판다·호랑이·여우·곰·코알라·돼지·개구리·병아리·부엉이·너구리·양·유니콘·아기 용. 모두 빨간 나비넥타이를 맸고, 캐릭터마다 털색을 2~3가지 고를 수 있습니다.
- 🎨 **카드형 패널** — 메뉴바 아이콘을 누르거나 캐릭터를 우클릭하면 미리보기, 캐릭터·알림 반응 탭, 자주 쓰는 버튼이 한 장에 모인 패널이 열립니다.

노치가 없는 맥에서는 메뉴바 가운데에 검은 알약 모양의 가짜 노치를 그립니다.
"동작 줄이기"가 켜져 있으면 두리번·꼬리 흔들기 같은 반복 움직임을 줄입니다.

## 캐릭터 미리보기와 구매

Mac App Store판에서 고양이와 알림 반응 두 가지(고개 내밀기·편지 배달)는 무료입니다.
잠긴 캐릭터를 누르면 노치에 있는 집사는 그대로 두고 패널에서 털색을 미리 볼 수 있습니다.
원하는 캐릭터만 입양하거나 집사 패스로 모든 캐릭터와 반응을 열 수 있습니다.
츄르는 개발자를 응원하는 소모성 후원입니다. 구매해도 캐릭터나 반응이 열리지 않습니다.

DMG 직접 배포판은 기존 1.0.0의 캐릭터 8종(고양이부터 여우까지)과 알림 반응 5종을 모두 무료로 제공합니다.
이 버전에는 추가 캐릭터 10종과 구매·복원·후원 메뉴가 없습니다.

## 🔒 권한과 개인정보

- 별도 권한을 요청하지 않습니다. 알림 감지는 화면에 떠 있는 창 목록에서 알림 센터 창이 새로 나타났는지만 봅니다.
- 창 제목·알림 내용·화면 이미지는 읽지 않습니다.

## ⚙️ 빌드

```bash
cd NotchButler
make bootstrap   # 최초 1회: mise + tuist 설치
make generate    # 워크스페이스 생성
make build       # Debug 빌드
make test        # 테스트
```

## 📚 개발 문서

| 주제 | 문서 |
|------|------|
| 📝 MVP 명세 | [NotchButler-MVP.md](docs/spec/NotchButler-MVP.md) |
| 🏗️ 아키텍처 | [architecture.md](docs/claude/architecture.md) |
| 📐 핵심 규칙 & 코딩 컨벤션 | [CLAUDE.md](CLAUDE.md) · [coding-style.md](docs/claude/coding-style.md) |
| 🎨 픽셀 아트 & 화면 규칙 | [design-system.md](docs/claude/design-system.md) |
| 🧱 빌드 설정 (Tuist) | [build-and-modules.md](docs/claude/build-and-modules.md) |
| ⚙️ 빌드 & 실행 | [NotchButler/MAKEFILE_GUIDE.md](NotchButler/MAKEFILE_GUIDE.md) |
| 📦 릴리스(서명·공증) | [release.md](docs/claude/release.md) |
| 🔀 Git 워크플로우 | [git-workflow.md](docs/claude/git-workflow.md) |
| 🔍 PR 리뷰 | [pr-review.md](docs/claude/pr-review.md) |
| 🍎 Apple 프레임워크 · 스킬팩 | [apple-frameworks/INDEX.md](docs/claude/apple-frameworks/INDEX.md) |

## 📦 배포

Mac App Store 로 배포합니다(App Sandbox). DMG 직접 배포 경로(Developer ID 서명 + Hardened Runtime)도 유지합니다. 아래는 DMG 안내입니다.

**설치**: DMG 를 열고 고양이 아이콘을 `Applications` 로 끌어다 놓은 뒤, Applications 에서 실행합니다. Dock 이 아니라 메뉴바에 나타납니다.

공증한 DMG 는 인터넷에서 받았다는 확인 창에서 '열기'를 누르면 됩니다. 공증하지 않은 DMG(직접 빌드한 것 등)는 시스템 설정 → 개인정보 보호 및 보안 → '그래도 열기'가 필요합니다(macOS 15+ 는 우클릭→열기로 열리지 않음).

**릴리스**: `v*` 태그를 올리면 GitHub Actions 가 서명·공증한 DMG 를 초안 릴리스에 첨부합니다. secrets 등록이 먼저 필요합니다 — [release.md](docs/claude/release.md).

---

<div align="center">

**Made with ❤️ by 제옹(euijjang97)**

</div>
