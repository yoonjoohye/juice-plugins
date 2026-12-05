---
name: dev-review
description: >
  This skill should be used to review code changes since a fixed point (commit, branch, main):
  "코드 리뷰", "리뷰해줘", "변경 사항 봐줘", "/dev-review", and by dev-implement after each ticket.
  It runs two independent reviews in parallel subagents — Standards (dev-rules code-quality,
  project-structure, CLAUDE.md, plus a Fowler code-smell baseline) and Spec (the ticket, spec.md
  AC and data-flow handling) — and reports them side by side without merging. For runtime
  verification use web-review instead.
metadata:
  version: "0.1.0"
  based-on: "mattpocock/skills code-review (MIT)"
---

# 코드 리뷰 (dev-review)

변경된 코드를 **두 축**으로 따로 본다.
- **기준**: 우리 코딩 규칙을 지켰는가?
- **기획**: 티켓·기획이 요구한 것을 정확히 만들었는가?

규칙은 다 지켰는데 엉뚱한 것을 만들 수 있고, 요구는 정확히 했는데 규칙을 어길 수도 있다. 한 축이 다른 축을 가리지 않도록 **따로 검토하고 섞지 않는다.**
실행해서 확인하는 검수는 web-review가 한다. 이 스킬은 코드를 읽고 판단한다.

## 1. 기준점 정하기
- 사용자가 말한 기준점(커밋·브랜치·`main`·`HEAD~3`)을 쓴다. dev-implement에서 부르면 티켓 시작 커밋.
- 말하지 않았으면 묻는다.
- 확인: `git rev-parse <기준점>`이 되는지, 변경이 비어 있지 않은지. 여기서 실패해야 한다(하위 에이전트 안에서 실패하지 않게).
- 변경: `git diff --merge-base <기준점>` + 새 파일 `git ls-files --others --exclude-standard`, 커밋 목록 `git log <기준점>..HEAD --oneline`

## 2. 기획 자료 찾기 (순서대로)
1. 커밋 메시지의 티켓 번호(`#03`) → `docs/tickets/03-*.md`
2. 사용자가 준 경로
3. `docs/spec.md`(AC), `docs/data-flow.md`(처리 방법), `docs/decisions.md`(정책 결정), `docs/glossary.md`(용어 — 코드 이름이 용어집과 다르면 기준 축에서 지적), 있으면 `docs/ui-design.md`
4. 없으면 묻는다. "없다"고 하면 기획 축은 건너뛰고 보고에 적는다.

## 3. 기준 자료 모으기
- 반드시: `${CLAUDE_PLUGIN_ROOT}/skills/dev-rules/SKILL.md`, `references/code-quality.md`, `references/project-structure.md`, `references/module-design.md`, `references/data-design.md`
- 있으면: 프로젝트 `CLAUDE.md`, `CONTRIBUTING.md`, `CODING_STANDARDS.md`
- 먼저 `quality_check.sh`를 돌린다. **도구가 이미 잡는 것(타입·any·린트·포맷)은 리뷰에서 다시 지적하지 않는다** — 실패가 있으면 그 결과만 보고에 붙인다.
- 여기에 **코드 냄새 기본 목록**(`references/smells.md`)을 항상 더한다. 두 원칙:
  - **프로젝트 규칙이 이긴다.** 문서화된 규칙이 허용한 것은 냄새로 지적하지 않는다.
  - **냄새는 항상 판단 사항이다.** "기능 욕심 가능성"처럼 표시하고, 위반으로 단정하지 않는다.

## 4. 두 하위 에이전트를 동시에
Agent 도구로 **새 문맥**의 하위 에이전트 2개를 한 번에(포그라운드) 띄운다. 이 대화의 추측을 넘기지 않는다 — 판단이 내 쪽으로 쏠리지 않게.

**기준 에이전트에 넘길 것**
- 변경 확인 명령 2개와 커밋 목록
- 3단계에서 찾은 기준 파일 경로 목록 + `references/smells.md` **전문**
- 지시: "파일·변경 부분별로 (a) 문서화된 규칙 위반 — 규칙 출처(파일+항목)를 인용, (b) 기본 냄새 — 이름을 붙이고 해당 코드 인용. 규칙 위반은 확정일 수 있지만 냄새는 항상 판단 사항이며, 프로젝트 규칙이 냄새보다 우선한다. 도구가 잡는 것은 빼라. 일관성(같은 종류의 기존 코드와 같은 방식인지)도 본다. 600자 이내 항목 위주, 한국어로."

**기획 에이전트에 넘길 것**
- 변경 확인 명령 2개와 커밋 목록
- 기획 자료 경로(티켓·spec·data-flow·ui-design)
- 지시: "(a) 요구했는데 없거나 일부만 된 것, (b) 요구하지 않았는데 들어간 것(범위 초과), (c) 된 것처럼 보이지만 잘못 만든 것 — data-flow의 연쇄 처리(S3·캐시·과거 기록), 권한, 유효성 검사 양쪽(프론트+API) 포함. 각 항목에 근거 기획 문장을 인용. 600자 이내 항목 위주, 한국어로."

## 5. 모아서 보고
두 결과를 `## 기준`, `## 기획` 아래에 **그대로(가볍게 다듬기만)** 싣는다. 합치거나 순위를 다시 매기지 않는다.

```
[코드 리뷰] 기준점 abc1234 → HEAD (커밋 N개)
· 품질 검사: ❌ 0 / ⚠️ N

## 기준
1. [확정] backend/app/routers/product.py — 라우터에 쿼리 직접 작성 (code-quality.md 4장 "계층") …
2. [판단] 가능한 냄새: 데이터 뭉치 — (name, price, stock)이 세 함수에 함께 다님 …

## 기획
1. [빠짐] AC-04 "삭제 시 S3 이미지도 삭제" — 서비스에서 S3 삭제 없음 …

· 요약: 기준 N건(가장 심각: …) / 기획 N건(가장 심각: …)
```
마지막 줄은 **축마다** 가장 심각한 것 하나씩. 두 축을 통틀어 하나를 고르지 않는다.

- 고칠지는 사용자가 정한다. dev-implement 중이면 확정 항목은 고치고, 판단 항목은 묻는다.
- 기능 자체가 기획에 없던 것으로 드러나면 plan-check로 돌아가도록 안내한다.

---
참고: [mattpocock/skills](https://github.com/mattpocock/skills) `code-review` (MIT) — 우리 규칙 문서·품질 검사와 연결해 고쳐 씀.
