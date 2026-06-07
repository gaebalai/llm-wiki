# wiki 페이지 템플릿 모음

llm-wiki 스킬이 `knowledge/wiki/` 아래에 페이지를 쓸 때 따르는 형식 견본이다.
실제 작성 시 표제어·내용은 raw에서 추출한 것으로 채운다.

---

## 1. 개념 노트 (wiki/concepts/<slug>.md)

```markdown
---
title: Domain-Driven Design
type: concept
aliases: [DDD, 도메인 주도 설계, Domain Driven Design]
sources: [[[raw/articles/2026-05-26_fowler-harness-engineering]]]
updated: 2026-06-08
---

# Domain-Driven Design

## 한 줄 정의
복잡한 도메인을 모델 중심으로 설계해, 코드와 비즈니스 언어를 일치시키는 접근.

## 요점
- 유비쿼터스 언어 / 바운디드 컨텍스트 / 애그리거트 등 핵심 개념.
- (raw에서 뽑은 구체 포인트들.)

## 관련 노트
- [[concepts/bounded-context]]
- [[people/martin-fowler]]

## 출처
- [[raw/articles/2026-05-26_fowler-harness-engineering]]
```

---

## 2. 인물 노트 (wiki/people/<slug>.md)

```markdown
---
title: Martin Fowler
type: person
aliases: [Fowler, 마틴 파울러]
sources: [[[raw/articles/2026-05-26_fowler-harness-engineering]]]
updated: 2026-06-08
---

# Martin Fowler

## 한 줄 소개
소프트웨어 설계·리팩터링·아키텍처 분야의 저술가.

## 관련 작업·발언
- (raw에서 뽑은 발언/저작/관점.)

## 관련 노트
- [[concepts/domain-driven-design]]

## 출처
- [[raw/articles/2026-05-26_fowler-harness-engineering]]
```

---

## 3. 도구 노트 (wiki/tools/<slug>.md)

```markdown
---
title: Obsidian
type: tool
aliases: [옵시디언]
sources: [[[raw/articles/...]]]
updated: 2026-06-08
---

# Obsidian

## 한 줄 정의
로컬 Markdown 기반 지식 관리 앱. 백링크·그래프 뷰 지원.

## 요점
- (용도·특징.)

## 관련 노트
- [[concepts/second-brain]]

## 출처
- [[raw/articles/...]]
```

---

## 4. index.md 초기 골격

```markdown
# Knowledge Wiki — Index

이 위키는 llm-wiki 스킬이 자동 생성/갱신한다. 사람이 직접 편집하지 않는다.

## Concepts
- (생성된 개념 노트 링크)

## People
- (생성된 인물 노트 링크)

## Tools
- (생성된 도구 노트 링크)
```

> index.md 가 50줄을 넘으면 위 평면 구조 대신 "카테고리별 입구" 2계층으로 재편한다.

---

## 5. log.md 형식

```markdown
# Ingest Log

2026-06-08 ingested raw/articles/2026-05-26_fowler-harness-engineering → created [[concepts/harness-engineering]], updated [[people/martin-fowler]], [[index]]
```

---

## 6. README.md (Vault 운용 규칙 — LLM이 읽는 계약서)

```markdown
# knowledge Vault 운용 규칙

## raw/에 추가
- 사람이 자유롭게 추가해도 된다. 명명 규칙은 `YYYY-MM-DD_slug.md`.
- 원본 URL / 수집일 / 미디어 종류를 frontmatter에 적는다.
- 선택: `quality: 1~5` (나중에 다시 읽고 싶은 수준). 3 미만은 ingest 제외 대상.

## wiki/에 변경
- 반드시 LLM(llm-wiki 스킬)을 거친다. 사람이 직접 편집하지 않는다.
- 1 노트 = 1 개념 / 1 인물 / 1 도구. 모든 노트에 백링크 최소 1개.
- log.md에 모든 변경을 시간순으로 append.

## 삭제
- raw는 삭제하지 않는다(추가만).
- wiki는 손으로 지우지 않는다. 폐기 후보는 `_archive/`로 이동.
```
