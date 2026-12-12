# Product Marketing Context

**Document version:** v3
**Last updated:** 2026-12-11

> 코드·문서(`CLAUDE.md`, `docs/spec/NotchButler-MVP.md`, `docs/appstore/metadata.md`, `README.md`)와
> 경쟁 앱 공개 페이지 조사로 자동 작성한 초안이다. 확인하지 못한 칸은 '확인 필요'로 둔다.
> 저장소가 공개(MIT)이므로 이 파일을 커밋하기 전에 공개해도 되는 내용인지 사용자가 확인한다.

## Product Overview
**One-liner:** 노치에 사는 작은 집사 고양이 — 알림 배너가 뜨면 노치 아래로 고개를 내미는 픽셀 펫.
**What it does:** 맥북 노치 옆에 나비넥타이를 맨 픽셀 캐릭터를 앉혀 둔다. 알림 배너 창이 나타나면
노치 아래로 고개를 내밀어 알리고, 클릭하면 하트를 띄우며, 3분 동안 입력이 없으면 존다.
캐릭터 18종, 캐릭터마다 털색 2~3가지, 알림 반응 5가지를 메뉴바 패널에서 고른다.
**Product category:** 데스크톱 펫 / 메뉴바 펫 / 노치 앱 (App Store 카테고리: 엔터테인먼트)
**Product type:** macOS 메뉴바 에이전트 앱(macOS 14.0+, App Sandbox, 네트워크·서버 없음)
**Business model:** 확정(2026-12-11): Mac App Store 무료 다운로드 + 인앱 구매 20개 — 집사 패스("Butler Pass", US$3.99) 1개, 캐릭터 입양 17개(각 US$0.99, 패스와 함께 가족 공유), 츄르 후원 2개.
무료는 고양이와 알림 반응 2종. 현재 배포 중인 1.0.0 은 무료 DMG(공증). 상세는 `docs/appstore/monetization.md`.

## Target Audience
**Target companies:** 해당 없음(B2C 개인).
**Decision-makers:** 노치 있는 MacBook 을 쓰는 개인 사용자.
**Primary use case:** 일하는 화면 한쪽에 귀여운 존재를 두고, 알림이 왔다는 사실을 부드럽게 알아차린다.
**Jobs to be done:**
- 기능적: 알림 배너가 떴다는 걸 시야 위쪽에서 한 번 더 알아차리기
- 감정적: 작업 중에 기분이 풀리는 작은 귀여움 곁에 두기
- 사회적: 내 맥을 나만의 취향으로 꾸미기(캐릭터·털색 고르기) — 확인 필요(근거는 경쟁 앱 리뷰뿐)
**Use cases:**
- 오래 앉아 일하는 개발자·디자이너·학생이 노치 옆에 펫을 켜 둔다
- 노치를 "쓸모 있게" 또는 "덜 거슬리게" 만들고 싶은 사용자
- 픽셀 아트·도트 캐릭터를 좋아하는 사용자

## Personas
B2C 단일 구매자라 B2B 페르소나 표는 생략한다. 1차 리뷰 데이터가 없어 경쟁 앱 리뷰로 만든 가설이다.

| Persona | Cares about | Challenge | Value we promise |
|---------|-------------|-----------|------------------|
| 귀여움 수집가 | 캐릭터 수·꾸미기·색 | 무료 펫 앱은 종류가 적고, 유료 팩은 비싸게 느낌 | 18종+털색+반응을 한 번에 |
| 노치 실용파 | 가벼움, 권한 요구 없음 | 노치 유틸은 권한·CPU·가격 부담 | 권한 프롬프트 0, 네트워크 0 |
| 프라이버시 민감층 | 데이터 수집 여부 | 알림 앱은 내용을 읽을까 걱정 | 알림 내용·창 제목을 읽지 않음, Data Not Collected |

## Problems & Pain Points
**Core problem:** 알림 배너는 놓치기 쉽고, 작업 화면은 삭막하다. 노치는 그냥 검은 구멍이다.
**Why alternatives fall short:**
- 노치 유틸(NotchNook·Alcove)은 기능이 많고 비싸며 권한을 요구한다(Setapp 리뷰에 권한 불만)
- 데스크톱 펫(RunCat·Dockitty)은 노치·알림과 연결되지 않는다
- 펫 앱의 유료 팩·잦은 결제/평가 팝업이 귀여움을 깬다(Pixel Pals·Notch Pet·Dockitty 리뷰)
**What it costs them:** 확인 필요(1차 인터뷰 없음).
**Emotional tension:** "귀여운데 돈을 계속 뜯기는 느낌"과 "권한을 줘도 되나" 하는 불안.

## Competitive Landscape
**Direct:** Notch Pet($3.99 유료, 6종) — 기능이 최소이고 멀티 디스플레이·상호작용 요청이 리뷰에 있음.
MenuBar Pets(무료+Pro $4.99) — 메뉴바에 매달리는 펫, 노치·알림 연동 없음.
**Secondary:** RunCat(무료+IAP, CPU 속도 표시 고양이), Dockitty(무료+IAP $9.99, 독 고양이·시즌 팩),
Pettery(무료+팩, 배터리 펫) — 알림 연동 없음.
**Indirect:** NotchNook($15 평생/$3 월), Alcove, Boring Notch(무료 오픈소스, GPL-3.0) 같은 노치 유틸.
"그냥 안 쓰기"(macOS 기본 알림만 사용).
출처는 `docs/appstore/monetization.md` 의 경쟁 비교표에 있다.

## Differentiation
**Key differentiators:**
- 노치 + 알림 배너 반응을 묶은 펫(조사 범위 안에서 같은 조합은 찾지 못함 — 확인 필요)
- 권한 프롬프트 없음(창 존재만 확인), 데이터 수집 없음, 네트워크 없음
- 이미지 에셋 없이 코드로 그린 픽셀 아트, 18종 캐릭터가 같은 나비넥타이·눈을 공유하는 통일된 세계관
**How we do it differently:** `CGWindowListCopyWindowInfo` 의 소유자 PID·레이어·창 ID 만 보고 배너를 감지한다.
**Why that's better:** 설치 즉시 동작하고, 알림 내용을 맡기지 않아도 된다.
**Why customers choose us:** 확인 필요(출시 전).

## Objections
| Objection | Response |
|-----------|----------|
| 알림 내용을 읽는 거 아니야? | 배너 창이 나타났는지만 확인한다. 권한을 요청하지 않는다. |
| 노치 없는 맥인데? | 화면 위 가운데에 작은 노치 모양을 그리고 그 옆에 앉는다. |
| 집중 모드에서는? | 배너가 실제로 뜰 때만 반응한다(한계로 명시). |
| 어느 앱 알림인지 알려 줘? | 못 한다. 알림 내용을 읽지 않는 설계의 대가다. |

**Anti-persona:** 알림 내용 요약·앱별 필터가 필요한 생산성 사용자, 노치 없는 외장 모니터만 쓰는 사용자.

## Switching Dynamics
**Push:** 기존 노치 앱의 권한 요구·가격, 펫 앱의 공격적 결제·평가 팝업.
**Pull:** 노치에서 고개를 내미는 귀여운 반응, 권한 0, 가벼움.
**Habit:** 기본 알림 배너로도 충분하다는 습관.
**Anxiety:** "백그라운드에서 계속 도는 앱이 배터리·CPU 를 먹을까"(경쟁 앱 리뷰에서 저 CPU 칭찬이 반복).

## Customer Language
**How they describe the problem:** 확인 필요(1차 데이터 없음). 경쟁 리뷰에서 "too many prompts", "rip-off"
같은 표현이 보임 — 출처는 monetization.md.
**How they describe us:** 확인 필요(출시 전).
**Words to use:** 집사, 고개를 쏙 내밀어요, 노치 옆, 픽셀, 나비넥타이, 권한을 요청하지 않아요
**Words to avoid:** 생산성 극대화, AI, 감시·모니터링, "알림을 읽어요"
**Glossary:**
| Term | Meaning |
|------|---------|
| 집사 | 노치 옆에 앉은 캐릭터 |
| 고개 내밀기(peek) | 알림 배너가 뜰 때의 반응 |
| 알림 반응 | 고개 내밀기·깜짝 점프·손 흔들기·거꾸로 대롱·편지 배달 5종 |

## Brand Voice
| Attribute | Means | Doesn't mean | Example line |
|-----------|-------|--------------|--------------|
| 다정함 | 해요체, 작은 동작 묘사 | 과한 애교·이모지 남발 | "노치 아래로 고개를 쏙 내밀어 알려 줘요." |
| 정직함 | 한계를 먼저 말함 | 과장 | "알림 내용과 창 제목은 읽지 않아요." |
| 작음 | 짧은 문장, 기능 나열 최소 | 생산성 도구 말투 | "노치 옆에 사는 작은 픽셀 집사" |

**Tone by context:**
- Support: 해요체, 원인과 할 일을 한 문장씩
- Launch: 캐릭터 동작 묘사 중심
- Errors: 사과보다 해결 방법 먼저
- Sales: 결제 화면도 집사 말투, 압박 문구 금지
- Social: 확인 필요
**Terms we own:** 노치 집사, 집사 패스
**Never use (and why):** "한정"·"곧 사라져요"(가짜 긴박감은 귀여움을 깨고 리뷰 불만 유발)

## Proof Points
**Metrics:** 확인 필요(출시 전, 수치 없음).
**Customers:** 확인 필요.
**Testimonials:** 확인 필요.
**Value themes:**
| Theme | Proof |
|-------|-------|
| 프라이버시 | Data Not Collected, 권한 프롬프트 0 (metadata.md) |
| 귀여움 | 캐릭터 18종·털색·반응 5종 (ButlerCharacter.swift, ReactionStyle.swift) |

## Goals
**Business goal:** Mac App Store 인앱 구매 수익화.
**Conversion action:** 무료 다운로드 → 집사 패스 구매(확정).
**Current metrics:** 확인 필요(측정 수단 없음, 분석 SDK 넣지 않음 — App Store Connect 지표만 가능).

## Learnings
*Decisions and tested lessons. Newest first. Keep it to about 20 active entries.*
| Date | Learning | Evidence | Applies to | Status |
|------|----------|----------|------------|--------|
| | | | | |

## Changelog
*Newest first. One line per revision: what changed and why.*
- v3 (2026-12-11) — 캐릭터 18종, 인앱 구매 상품 20개 반영.
- v2 (2026-12-11) — 비즈니스 모델 확정(무료 + 집사 패스 IAP).
- v1 (2026-12-11) — Initial context.
