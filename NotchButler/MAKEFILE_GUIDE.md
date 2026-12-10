# NotchButler Makefile 사용 가이드

모두 **같은 Tuist 버전**으로 작업하도록 만든 래퍼입니다.
`mise.toml` 에 고정된 Tuist 버전을 `mise exec --` 로 감싸 실행합니다.

- 작성자: 제옹(euijjang97)

> 모든 명령은 `NotchButler/` 디렉터리에서 실행합니다.
> ```bash
> cd NotchButler
> ```

---

## 1. 최초 환경 구축

```bash
brew install mise                              # 이미 있으면 생략
echo 'eval "$(mise activate zsh)"' >> ~/.zshrc # 셸 설정(최초 1회)
mise trust mise.toml                           # 새로 클론한 폴더라면
make bootstrap                                 # mise.toml 의 tuist 설치
make generate                                  # NotchButler.xcworkspace 생성
```

공식 문서: https://mise.jdx.dev/getting-started.html

## 2. 자주 쓰는 명령

| 명령 | 하는 일 |
|------|--------|
| `make generate` (`make gen`) | 워크스페이스/프로젝트 생성. 파일을 추가·삭제했거나 매니페스트를 바꾼 뒤 실행 |
| `make generate-open` | 생성 후 Xcode 로 열기 |
| `make open` | 워크스페이스 열기(없으면 먼저 생성) |
| `make build` | Debug 빌드 (`platform=macOS`) |
| `make build CONFIGURATION=Release` | Release 빌드 |
| `make test` | Swift Testing 실행 |
| `make pick` / `make test-pick` | 스킴을 골라 빌드/테스트 (fzf 있으면 fuzzy) |
| `make edit` | Tuist 매니페스트 편집 모드 |
| `make graph` | 의존성 그래프(`graph.png`) |
| `make doctor` | mise·tuist·xcodebuild 버전 확인 |
| `make help` | 전체 타겟 목록 |

## 3. 정리

| 명령 | 하는 일 |
|------|--------|
| `make clean` | Tuist 생성물(`Derived`, `.xcodeproj`, `.xcworkspace`) 제거 |
| `make clean-dd` | 로컬 DerivedData 제거 |
| `make reset` | `clean` + `clean-dd`. 꼬였을 때 전체 초기화 |

## 4. 문제 해결

- `mise ERROR ... not trusted` → `mise trust mise.toml`
- `NotchButler.xcworkspace 없음` → `make generate`
- 서명 오류(`Developer ID Application` 인증서 없음) → 키체인에 팀 `8B8B4462NV` 의 Developer ID 인증서가 있는지 확인.
  다른 맥에서 빌드만 확인할 때는 `xcodebuild ... CODE_SIGN_IDENTITY=- build` 처럼 애드혹 서명으로 덮어쓸 수 있다.
