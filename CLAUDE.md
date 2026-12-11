# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

> **구조 안내**: 이 파일은 **프로젝트 요약 + 핵심 규칙 + 레퍼런스 인덱스**만 담는 허브입니다.
> 주제별 상세 내용은 `docs/claude/` 로 분리되어 있으며, **필요할 때 해당 파일을 `Read` 로 열어** 참고합니다.
> (컨텍스트 절약을 위해 `@import` 로 전체를 인라인하지 않습니다.)
> 다른 에이전트(Codex 등)는 `AGENTS.md`를 진입점으로 삼아 이 파일을 그대로 저장소 지침으로 읽는다.

## Project Overview

**노치 집사 (NotchButler)** — SwiftUI + AppKit, macOS 14.0+ 메뉴바 에이전트 앱

- **App Statement**: "노치에 사는 작은 집사 고양이"
- **목적**: 맥북 노치 가장자리에 나비넥타이를 맨 픽셀 고양이를 앉혀 두고, 알림이 오면 노치 아래로
  고개를 내밀어 알려 준다. 쓸모보다 "귀여워서 켜 두고 싶은" 앱이 목표다.
- **명세**: `docs/spec/NotchButler-MVP.md` — 범위·상태·검증 기준의 원본. 구현 판단은 명세를 근거로 한다.
- **번들 ID**: `com.app.notchbutler` (테스트 `com.app.notchbutler.tests`)
- **현재 버전**: 1.0.0

## 아키텍처 한눈에

```
NotchButlerApp(@main) ── AppMenu(NSStatusItem·설정 패널)
      └ AppDelegate ── ButlerModel(@Observable) ── ButlerStateMachine(순수)
                            │                      └ NotificationWatcher ── NotificationSnapshot(순수)
                            └ ButlerWindowController(NSPanel) ── ButlerView(Canvas) ── PixelSprite
                                                     └ NotchLayout(순수, NotchGeometry.swift)
```

- 순수 로직(`NotchLayout`·`ButlerStateMachine`·`NotificationSnapshot`)은 AppKit 상태에 의존하지 않게 두고 테스트한다.
- 단일 앱 타깃이다. 모듈 분리·DI 컨테이너·네트워크 계층은 없다.
- 상세: `docs/claude/architecture.md`

## 핵심 규칙 (항상 적용)

1. **UI 텍스트는 잘리거나 `…` 로 줄면 안 된다** — 메뉴·정보 창 문구 포함. `lineLimit` 으로 숨기지 않는다.
2. **deprecated 경고 0개** — Debug 는 `-Werror DeprecatedDeclaration` 로 막는다. 대체 API 는 SDK 헤더로 확인한다.
3. **권한 프롬프트가 필요한 기능을 넣지 않는다** — 알림 감지는 `CGWindowListCopyWindowInfo` 의 소유자 PID·레이어·창 ID 만 쓴다.
   창 제목·알림 내용은 읽지 않는다. 손쉬운 사용·화면 기록 권한이 필요한 방식은 사용자와 먼저 상의한다.
4. **외부 의존성(SPM 패키지 등)을 추가하지 않는다** — 그림은 SwiftUI `Canvas` 픽셀 아트로 그린다(이미지 에셋 없음).
5. **상태 관리는 `@Observable` 만** — `@StateObject`/`@ObservedObject`/`@Published` 금지.
6. **App Sandbox 켬, Hardened Runtime 켬** — Mac App Store 배포 전제(DMG 직접 배포 경로도 같은 설정). 엔타이틀먼트는 `app-sandbox` 하나만 두고, 추가는 사용자와 먼저 상의한다.
7. **식별자에 의미 없는 숫자 접미사 금지** — 역할이 드러나는 이름을 쓴다.
8. **커밋·PR·이슈에 AI 작성 흔적(attribution) 절대 금지** — `Co-Authored-By` 트레일러,
   generated-by 푸터 등 AI가 작성했음을 드러내는 문구를 어떤 Git/GitHub 산출물에도 추가하지 않는다.
9. **공증 자격 증명·비밀번호를 요구하거나 저장하지 않는다** — 공증은 사용자가 만든 키체인 프로필로만 한다.
10. **작업 브랜치·커밋·PR 형식은 `docs/claude/git-workflow.md`** 를 따른다. PR 본문은 `.github/pull_request_template.md` 구조 그대로.

## 코딩 스타일 (요약)

- 들여쓰기 4 spaces(탭 금지) · 줄 길이 최대 99자 · 외부 불필요 상태는 `private`
- View 내부 전용 상수는 `fileprivate enum Constants`
- 약어 금지(`id`/`URL`/`API` 등 도메인 표준만 허용) · 타입명을 이름에 박지 않기
- MARK: `// MARK: - Property` / `// MARK: - Body` / `// MARK: - Function`
- 소스 파일 헤더 작성자는 `제옹(euijjang97)` — `//  Created by 제옹(euijjang97) on {날짜}.`
- 문서·주석은 한국어
- 화면 문자열은 한국어 원문이 키이고, `Localizable.xcstrings` 에 en 번역을 함께 넣는다
- 상세 + 안티패턴 예시: `docs/claude/coding-style.md`

## 빌드 명령 (요약)

```bash
cd NotchButler && make bootstrap  # 최초 1회: mise + tuist 설치 (mise.toml 신뢰 필요 시 `mise trust`)
cd NotchButler && make generate   # 워크스페이스 생성
cd NotchButler && make build      # Debug 빌드 (platform=macOS)
cd NotchButler && make test       # Swift Testing 실행
cd NotchButler && make open       # Xcode 열기
cd NotchButler && make appstore   # App Store 아카이브 + 내보내기(업로드 안 함)
cd NotchButler && make render-panel  # 패널 ko/en PNG 렌더
```

- Tuist 버전은 `NotchButler/mise.toml`(`4.208.0`)로 고정. 빌드 설정은 매니페스트(`Project.swift`, `Tuist/ProjectDescriptionHelpers/`)에서만 바꾼다.
- 서명: 이 맥 키체인의 `Developer ID Application`(팀 `8B8B4462NV`) 수동 서명.
- CI: `.github/workflows/release.yml` — `develop` 대상 PR 은 빌드·테스트, `v*` 태그·수동 실행은 서명·공증 DMG(태그면 초안 릴리스).
- 상세: `docs/claude/build-and-modules.md`, `NotchButler/MAKEFILE_GUIDE.md`

## 상세 레퍼런스 (필요 시 Read)

| 주제 | 문서 | 언제 읽나 |
|------|------|----------|
| MVP 명세 | `docs/spec/NotchButler-MVP.md` | 기능 범위·상태·검증 기준 판단 |
| 빌드 & Tuist 설정 | `docs/claude/build-and-modules.md` | 빌드 설정·서명·타깃 변경 |
| 릴리스(서명·공증·DMG) | `docs/claude/release.md` | 배포·CI·설치 창 작업 |
| 아키텍처 / 상태 / 알림 감지 | `docs/claude/architecture.md` | 상태 머신·창·감지 로직 작업 |
| 픽셀 아트 & 화면 규칙 | `docs/claude/design-system.md` | 스프라이트·색·애니메이션·창 배치 작업 |
| 코딩 스타일 & 네이밍 | `docs/claude/coding-style.md` | 네이밍 판단이 필요할 때 |
| Git Workflow | `docs/claude/git-workflow.md` | 브랜치/커밋/PR/이슈 |
| PR 리뷰 규칙 & 체크리스트 | `docs/claude/pr-review.md` | PR 리뷰 작성 시 |
| Apple 프레임워크 · 스킬팩 | `docs/claude/apple-frameworks/INDEX.md` | SwiftUI·동시성 신규 API, 성능 측정(`xctrace`) |
