# llm-wiki

**Karpathy식 자기 갱신형 위키** 스킬 — Claude Cowork / Claude Code 용.

Obsidian Vault의 `knowledge/raw/` 에 던져 넣은 생 소스(기사·영상 자막·논문·회의록·메모)를 읽어,
`knowledge/wiki/` 아래에 구조화된 백과사전 페이지(개념·인물·도구)를 **LLM이 직접 써내는** 스킬입니다.

> 사람은 소재(raw)만 모으고, 위키(wiki)는 알아서 자란다.
> 폴더 경계가 곧 책임 경계 — `raw/` 는 사람, `wiki/` 는 LLM.


---

## 핵심 동작

`raw/` 의 새 파일 → **ingest** → `wiki/` 페이지 생성·갱신 + `index.md`·`log.md`·백링크 관리.

지키는 불변식:

- **raw는 읽기 전용** — raw 파일을 수정·삭제·이동하지 않는다.
- **wiki는 LLM만 작성** — 언제든 raw에서 재생성될 수 있다.
- **삭제 금지** — 폐기 후보는 지우지 말고 `wiki/_archive/` 로 이동.
- **1 페이지 = 1 개념 / 1 인물 / 1 도구**, 모든 페이지에 백링크 최소 1개.
- **중복 방지** — 새 페이지 생성 전 기존 wiki 제목을 전수 스캔.

---

## 설치 방법

### A. Claude Cowork (데스크톱 앱) — `.skill` 파일로 설치

1. `.skill` 패키지를 빌드합니다(이미 `dist/llm-wiki.skill` 이 있으면 생략 가능):

   ```bash
   ./build-skill.sh
   ```

2. Cowork 앱의 **스킬 설치 UI**에서 [dist/llm-wiki.skill](dist/llm-wiki.skill) 을 불러옵니다.
3. 설치 후 자연어로 호출하면 됩니다 (아래 사용법 참고).

> 다른 PC나 동료에게 배포할 때는 이 `dist/llm-wiki.skill` 파일 하나만 전달하면 됩니다.

### B. Claude Code / 로컬 — 심볼릭 링크로 등록

이 저장소를 클론한 PC에서 바로 쓰려면 전역 스킬 폴더에 링크합니다:

```bash
ln -s "$(pwd)/skill" ~/.claude/skills/llm-wiki
```

Cowork·Claude Code 양쪽에서 `llm-wiki` 스킬로 발견됩니다.

---

## 사용법

### 1) Vault 준비

Obsidian Vault 아래에 다음 구조를 둡니다 (스킬이 없으면 만들어 줍니다):

```
<Vault>/knowledge/
├── raw/         # 사람이 추가하는 생 소스 (읽기 전용)
│   ├── articles/  videos/  papers/  meetings/  english_vocab/
├── wiki/        # LLM이 쓰는 구조화 노트
│   ├── index.md   concepts/  people/  tools/  log.md  _archive/
└── README.md    # 운용 규칙
```

### 2) raw에 소재 투입

`knowledge/raw/` 아래에 파일을 추가합니다. 명명 규칙은 `YYYY-MM-DD_slug.md`,
frontmatter에 출처 URL·수집일·미디어 종류를 적습니다. 선택적으로 `quality: 1~5`
(3 미만은 ingest 제외 대상).

### 3) 스킬 호출

Cowork에서 knowledge 폴더 접근을 승인한 뒤 자연어로 부릅니다:

- *"raw 인제스트해줘"*
- *"이 파일 wiki에 정리해줘"*
- *"knowledge 업데이트해줘"*
- `/llm-wiki`

그러면 스킬이 다음을 수행합니다:

1. 대상 raw 선정 (quality 3 이상, 미처리분만)
2. 기존 wiki 전수 스캔 (중복 방지)
3. 개념·인물·도구 추출
4. wiki 페이지 신규 생성 / 기존 페이지 merge 갱신
5. `index.md` 링크 추가 (50줄 초과 시 2계층 재편)
6. `log.md` 기록 후 요약 보고

동작 예시는 [_testvault/](_testvault/) 에서 실제 ingest 결과를 확인할 수 있습니다.

---

## 디렉토리 구조

```
llm-wiki/
├── skill/                       # 스킬 원본
│   ├── SKILL.md                 # 스킬 정의 (절차·불변식)
│   └── references/
│       └── wiki-page-template.md  # 페이지·index·log·README 견본
├── build-skill.sh               # .skill 패키징 스크립트
├── dist/
│   └── llm-wiki.skill           # Cowork 설치 파일
├── _testvault/                  # 동작 검증 예시
├── claude-cowork-karpathy-llm-wiki.md  # 배경 개념 글
├── README.md
└── LICENSE
```

---

## 재패키징

`skill/SKILL.md` 나 `skill/references/` 를 수정한 뒤:

```bash
./build-skill.sh   # → dist/llm-wiki.skill 갱신
```

`skill/assets/` 폴더를 추가해도 자동으로 패키지에 포함됩니다.

---

## License

[MIT](LICENSE) © 2026 Jaewoo Kim
