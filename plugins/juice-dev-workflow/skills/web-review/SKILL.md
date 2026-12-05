---
name: web-review
description: >
  This skill should be used to verify that AI-built code or web pages actually work:
  "검수해줘", "/web-review", "잘 되는지 확인해줘", "QA 해줘", "테스트해줘",
  after finishing a feature under dev-rules, or after a fix to check nothing else broke.
  It runs the app, takes desktop/mobile screenshots, clicks through acceptance criteria,
  checks validation, CRUD and data side effects (DB, S3, Redis), and reports issues by severity.
metadata:
  version: "0.1.0"
---

# 실행 기반 검수 (web-review)

원칙: **코드를 읽고 추측하지 말고, 실제로 실행해서 증거로 확인한다.**
"아마 될 것이다"라고 쓰지 않는다. 확인한 것과 확인하지 못한 것을 구분한다.

## 1단계. 기준 불러오기
1. `docs/spec.md`의 승인된 **완성 기준**, `docs/data-flow.md`의 **데이터 흐름 표·CRUD 표·캐시 무효화 목록**, `docs/ui-design.md`(있으면)의 **디자인 토큰·화면별 결정**을 읽는다.
2. 문서가 없으면 요청 내용에서 "○○하면 → ○○된다" 기준을 3~10개 만들고 사용자 확인 후 진행한다.

## 2단계. 실행
1. `docker compose up -d`로 전체를 띄운다(없으면 프로젝트의 dev 명령, 정적 HTML은 `python3 -m http.server`).
2. 백엔드·프론트 단위 테스트를 먼저 돌린다(`pytest`, `npm test`). 실패하면 기록한다.
   이어서 품질 검사를 돌린다: `bash ${CLAUDE_PLUGIN_ROOT}/skills/dev-rules/scripts/quality_check.sh .` — 타입 오류·`any`·레거시·취약점 ❌는 **🔴 심각**으로 보고한다.
3. Playwright로 화면 검사를 한다. `scripts/smoke_check.py`를 출발점으로 쓴다.
   ```bash
   pip install playwright --break-system-packages && playwright install chromium
   python3 ${CLAUDE_PLUGIN_ROOT}/skills/web-review/scripts/smoke_check.py http://localhost:3000 /about /products --out docs/reviews/YYMMDD
   ```
   - PC(1440px)·모바일(390px) 전체 화면 스크린샷
   - 콘솔 에러, 실패한 네트워크 요청(4xx/5xx), 깨진 이미지 수집
4. 스크린샷을 Read 도구로 **직접 열어 눈으로 확인**한다(겹침·잘림·빈 화면).
5. 실행이 불가능한 환경이면 이유를 적고, 코드로만 본 항목은 "미실행 확인"으로 표시한다.

## 3단계. 완성 기준·기능 검사
완성 기준마다 Playwright 테스트를 `tests/e2e/`에 작성해 실행한다(다음 검수 때 재사용).
반드시 포함한다.
- **CRUD**: 등록 → 목록에 보임 → 수정 → 반영 확인 → 삭제 → 사라짐 확인. 사진은 업로드 → 교체 → 삭제까지.
- **유효성 검사**: 빈 값, 잘못된 형식, 너무 긴 값, 허용 안 되는 파일·용량을 일부러 넣어 막히는지, 오류 문구가 보이는지. API에도 직접 잘못된 요청을 보내 422가 오는지(프론트 우회 확인).
- **중복 제출**: 버튼 연타 시 한 번만 저장되는지.
- **화면 상태**: 로딩·오류·빈 상태가 보이는지.

## 4단계. 데이터 연쇄 영향 검사
데이터 흐름 표의 각 행에 대해 실제로 변경을 일으킨 뒤 확인한다.
- "쓰는 곳" 화면을 **전부** 열어 반영 여부 확인
- DB: 관련 테이블 값 확인(과거 기록은 유지되는지)
- S3: 삭제·교체 후 객체가 실제로 지워졌는지(`head_object` 404)
- Redis: 변경 후 옛 데이터가 보이지 않는지(캐시 키 삭제 확인)
- 숫자·합계(재고·개수·통계)가 맞는지

## 5단계. 체크리스트
`references/checklist.md`를 적용한다(작동, 화면, 내용, 코드 품질, 보안, dev-rules 준수).

## 6단계. 독립 검수 (중요 작업, 운영 배포 전에는 필수)
만든 AI가 스스로 검사하면 실수를 놓친다. Agent 도구를 쓸 수 있으면 `independent-reviewer` 에이전트에게
**완성 기준 + data-flow.md + 실행 방법 + 파일 위치만** 넘겨 2~4단계를 다시 수행하게 한다.
두 결과가 다르면 다시 실행해 어느 쪽이 맞는지 확인한다.

## 7단계. 보고
보고서를 `docs/reviews/YYMMDD_review.md`에 저장하고 채팅에 요약한다.

```
[검수 결과] 프로젝트명 (spec v버전)
· 종합: 합격 / 조건부 합격 / 불합격
· 완성 기준: N개 중 N개 통과 · 자동 테스트: N개 통과 / N개 실패

🔴 심각 (사용 불가·데이터 오류·보안)
1. 위치 — 문제 — 원인 — 고치는 방법

🟡 보통 (불편·오류 가능성)
⚪ 사소 (오타·미세한 디자인)

· 스크린샷: docs/reviews/YYMMDD/
· 미확인 항목: (실행 못 한 항목과 이유)
```

## 수정·재검수 규칙
- 문제를 찾으면 바로 고치지 말고 먼저 보고한다. 사용자가 요청하면 고친다.
- 고친 뒤에는 2~4단계를 다시 실행해 다른 곳이 망가지지 않았는지 확인한다(저장된 `tests/e2e/` 전체 재실행).
- **🔴가 0개가 될 때까지 반복**한다. 🟡·⚪ 처리 여부는 PM이 정한다.
- 기획에 없던 문제(기능 자체가 빠짐)는 plan-check로 돌아가도록 안내한다.
- 🔴의 원인이 분명하지 않으면 dev-debug로 진단한다(확인 루프 → 가설 → 재발 방지 테스트).
- 🔴가 0개가 되면 dev-docs로 개발 문서를 만들거나 고치도록 안내한다.
