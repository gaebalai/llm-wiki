---
name: llm-wiki
description: >-
  Karpathy식 자기 갱신형 위키. Obsidian Vault의 knowledge/raw/ 에 쌓인 생 소스(기사·영상 자막·논문·회의록·메모)를
  읽어 knowledge/wiki/ 아래에 구조화된 백과사전 페이지(개념·인물·도구)를 생성/갱신하고 index·log·백링크를 관리한다.
  사용자가 "raw 인제스트해줘", "위키 갱신해줘", "이거 wiki에 정리해줘", "llm-wiki", "knowledge 업데이트" 같은 요청을
  하거나, knowledge/raw/ 에 새 파일을 넣고 위키화를 원할 때 발동한다. raw는 절대 수정하지 않고 wiki만 쓴다.
metadata:
  version: "1.0.0"
  author: "jaewoo.kim"
---

# llm-wiki — Karpathy식 자기 갱신형 위키 (ingest)

## 무엇을 하는 스킬인가

사람은 `knowledge/raw/` 에 생 소스만 던져 넣는다. 이 스킬은 그 raw를 읽어 `knowledge/wiki/`
아래에 구조화된 백과사전 페이지를 **LLM이 직접 써낸다**. 사람의 책임은 "소재 투입", LLM의 책임은
"읽어내서 구조화하기"로 폴더 경계가 곧 책임 경계다.

핵심 불변식 (반드시 지킨다):

- **raw는 읽기 전용이다.** raw/ 아래 파일을 수정·삭제·이동하지 않는다. 추가만 사람이 한다.
- **wiki는 LLM만 쓴다.** 사람이 손으로 편집한다고 가정하지 않는다. 언제든 raw에서 재생성될 수 있다.
- **삭제하지 않는다.** 불필요해 보이는 wiki 페이지는 지우지 말고 `wiki/_archive/` 로 옮긴다.
- **1 페이지 = 1 개념 / 1 인물 / 1 도구.**
- **모든 wiki 페이지는 최소 1개의 `[[백링크]]`를 포함한다.**

## Vault 구조 (knowledge/ 하위 통합)

```
<Vault>/knowledge/
├── raw/                  # 사람이 추가하는 생 소스 (읽기 전용)
│   ├── articles/
│   ├── videos/
│   ├── papers/
│   ├── meetings/
│   └── english_vocab/
├── wiki/                 # LLM이 쓰는 구조화 노트
│   ├── index.md          # 허브. 카테고리별 입구 → 개별 노트 링크
│   ├── concepts/         # 개념 노트 (DDD, RAG 등)
│   ├── people/           # 인물 노트 (Fowler, Karpathy 등)
│   ├── tools/            # 도구·서비스 노트
│   ├── log.md            # 에이전트 작업 로그 (시간순 append)
│   └── _archive/         # 사람이 빼낸 폐기 후보 (삭제 대신 이동)
└── README.md             # 운용 규칙 (LLM이 읽는 계약서)
```

## 실행 절차

### STEP 0 — Vault 위치 확정

1. 현재 작업 폴더(혹은 Cowork에서 승인된 폴더)에서 `knowledge/raw/` 와 `knowledge/wiki/` 의 존재를 확인한다.
2. 없으면 사용자에게 Vault 경로를 묻고, 위 구조를 생성할지 확인받는다. 빈 디렉토리와 `wiki/index.md`,
   `wiki/log.md`, `README.md` 골격을 만든다 (`references/wiki-page-template.md` 와 본 문서의 README 규칙 참고).

### STEP 1 — 인제스트 대상 선정

- 사용자가 특정 파일을 지목하면 그 파일만 대상으로 한다.
- "새 raw 전부" 류 요청이면, `wiki/log.md` 에 이미 기록된 ingest 항목과 대조해 **아직 처리되지 않은**
  raw 파일만 추린다. (로그가 없으면 raw 전체가 대상.)
- raw frontmatter에 `quality:` 필드가 있으면 **quality 3 이상만** 대상으로 한다. (노이즈 차단)

### STEP 2 — 기존 wiki 전수 스캔 (중복 방지의 핵심)

**새 페이지를 만들기 전에 반드시 먼저** 다음을 LIST한다:

- `wiki/index.md` 전체
- `wiki/concepts/`, `wiki/people/`, `wiki/tools/` 의 **모든 파일 제목**

이 단계를 건너뛰면 "DDD" / "Domain-Driven Design" / "도메인 주도 설계" 같은 중복 페이지가 양산된다.
표제어가 의미적으로 겹치면 새로 만들지 말고 **기존 페이지를 갱신**한다. 별칭은 기존 페이지의
frontmatter `aliases:` 에 추가한다.

### STEP 3 — raw 읽고 엔티티 추출

대상 raw를 읽고, 위키화할 단위를 뽑는다:

- **개념(concepts)** — 용어·방법론·패턴
- **인물(people)** — 저자·발화자
- **도구(tools)** — 제품·서비스·라이브러리

각 엔티티를 STEP 2의 기존 목록과 대조해 "신규 생성" vs "기존 갱신"을 판단한다.

### STEP 4 — wiki 페이지 작성/갱신

- 페이지 형식은 `references/wiki-page-template.md` 를 따른다.
- 신규 페이지: 적절한 하위 폴더에 `<slug>.md` 로 생성. 본문에 출처 raw로의 백링크
  (`[[raw/articles/...]]`)와 관련 개념 백링크를 최소 1개 넣는다.
- 기존 페이지: 새 출처·요점·백링크를 **추가**(merge)한다. 기존 서술을 함부로 덮어쓰지 않는다.

### STEP 5 — index.md 갱신

- 새로 만든 노트로의 링크를 알맞은 카테고리 섹션에 추가한다.
- **index.md 가 50줄을 넘으면** 평면 나열을 멈추고 "카테고리별 입구"(상위 10개 내외) 2계층 구조로
  재편한다. 각 카테고리 안에서 개별 노트로 링크한다.

### STEP 6 — log.md 기록 & 보고

- `wiki/log.md` 끝에 한 줄씩 append: `YYYY-MM-DD ingested <raw 파일명> → created/updated [[페이지]] ...`
  (오늘 날짜는 환경의 현재 날짜를 쓴다.)
- 마지막에 사용자에게 요약 보고: 처리한 raw 수, 새로 만든 페이지, 갱신한 페이지, 건너뛴 항목(quality 미달 등).

## wiki 페이지 frontmatter 규칙

모든 wiki 페이지는 다음 frontmatter로 시작한다:

```yaml
---
title: <표제어>
type: concept | person | tool
aliases: [<별칭1>, <별칭2>]   # 중복 방지용. 다른 표기를 모은다.
sources: [[[raw/.../...]]]     # 근거가 된 raw 파일들
updated: YYYY-MM-DD
---
```

## 자주 하는 실수 (하지 말 것)

- raw 파일을 수정/요약해서 덮어쓰기 → **금지.** raw는 불변.
- STEP 2 스캔 없이 바로 새 페이지 생성 → 중복 양산.
- 백링크 없는 고립 노트 생성 → 최소 1개 백링크 필수.
- wiki 페이지를 직접 삭제 → `_archive/` 로 이동.
- log.md 갱신 누락 → 다음 ingest의 중복 처리 원인.

## 참고

- 페이지 템플릿: `references/wiki-page-template.md`
- 이 스킬은 ingest(raw→wiki)에 집중한다. 중복 머지·index 대규모 재편·아카이브 점검은
  사용자가 명시적으로 요청할 때 위 규칙을 적용해 수행한다.
