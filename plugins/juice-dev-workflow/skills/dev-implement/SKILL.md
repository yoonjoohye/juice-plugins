---
name: dev-implement
description: >
  This skill should be used to build a ticket from docs/tickets/: "개발해줘", "티켓 진행해줘",
  "NN번 만들어줘", "다음 티켓", "/dev-implement". It picks a ready ticket, agrees test seams,
  builds it test-first with dev-tdd, runs type checks and the quality gate, commits, then runs
  dev-review and commits fixes. Optionally works independent tickets in parallel subagents.
metadata:
  version: "0.1.0"
  based-on: "mattpocock/skills implement, implement-spec (MIT)"
---

# 티켓 구현 (dev-implement)

티켓 하나를 **테스트 먼저 → 구현 → 품질 검사 → 커밋 → 코드 리뷰 → 수정 커밋** 순서로 끝낸다.
규칙(스택·코딩·품질)은 dev-rules를 따른다.

## 0. 시작 전
1. `docs/tickets/`가 없으면 dev-tickets부터 하도록 안내한다(아주 작은 수정은 예외 — 사용자에게 확인).
2. 사용자가 티켓을 지정하면 그 티켓을, 아니면 **지금 시작할 수 있는 티켓**(막는 티켓이 모두 완료) 중 번호가 가장 작은 것을 고른다. **티켓 제목을 말하고** 시작한다.
3. 티켓의 "관련 기획"(spec AC, data-flow 행, ui-design 화면)을 읽는다.
4. 같은 종류의 기존 코드를 먼저 읽는다(일관성 — dev-rules `code-quality.md` 4장).
5. `main`이면 브랜치를 만든다: `feat/NN-slug`. 티켓 상태를 "진행 중"으로 바꾼다.
6. 시작 커밋을 기억한다(리뷰 기준점): `git rev-parse HEAD`

## 0.5 확장성 검토 (구현 요청을 받은 기능은 반드시)
코드를 쓰기 전에, 이 기능이 **앞으로 늘어날 방향**을 생각하고 늘어날 때 **기존 코드를 고치지 않고 추가만 하면 되는 모양**으로 설계한다. 구현은 지금 필요한 것만 한다.

1. 늘어날 방향을 뽑는다(티켓·plan.md·decisions.md·회사 사업 방향 기준):
   | 방향 | 예 |
   |---|---|
   | 고객사·사용자 수 | 고객사 1곳 → 여러 곳, 관리자 1명 → 권한별 여러 명 |
   | 제품·기기 종류 | 포충기 한 모델 → 여러 모델·펌웨어 버전 |
   | 수단·채널 | 알림: 메일 → 카카오 알림톡·문자·앱 푸시 / 로그인: 자체 → 소셜 |
   | 국가·언어·통화 | 국내 → 수출(영·중·일), 원화 → 외화 |
   | 규모·빈도 | 하루 수십 건 → 기기 데이터 분 단위 수천 건 |
   | 연동 | 외부 시스템(ERP·조달·정부 시스템)·API 공개 |
2. 방향마다 정한다:
   - **데이터**: `references/data-design.md`대로 지금 넣는다(조직 ID, 종류·채널 코드 값, 다국어·통화 값, 이벤트 로그).
   - **코드 모양**: 늘어날 때 **추가만** 하면 되게 —
     - 수단이 늘어날 곳은 **역할 이름의 입구**로 감싼다: `send_kakao()`가 아니라 `notifier.send(recipient, message)` (지금 구현체는 하나여도 된다)
     - 종류별 분기는 `if/elif` 줄줄이 대신 **등록 맵**(종류 코드 → 처리기)
     - 바뀔 값은 코드 대신 **설정·코드 테이블**
     - API는 필드 추가로 확장(기존 응답 깨지지 않게), 목록은 페이지 나누기·필터 기본
   - **지금 만들지 않는 것**: 쓰이지 않는 구현체, 아직 없는 화면, 미리 만드는 옵션.
3. 결과를 사용자에게 짧게 보여주고 확인받은 뒤 티켓 파일에 **"확장성 메모"**로 적는다:
   ```
   확장성 메모 (확인 부탁드립니다)
   · 알림 수단 늘어남 → notifier 입구 + channel 코드 값(지금은 email만 구현)
   · 기기 모델 늘어남 → trap_models 코드 테이블 + 모델별 처리기 맵(지금 1개)
   · 고객사 늘어남 → 모든 테이블 organization_id (B2B 기본)
   ```
   확인된 확장 지점은 dev-review의 "쓸데없는 일반화"로 지적하지 않는다.

## 1. 테스트 경계 정하기
dev-tdd 스킬의 "경계 정하기"대로, 이 티켓에서 테스트할 경계를 제안하고 **사용자 확인**을 받는다. 확정된 경계를 티켓 파일에 적는다.

## 2. 만들기 (dev-tdd 반복)
- 경계마다 **실패하는 테스트 1개 → 통과시키는 최소 코드** 를 반복한다(dev-tdd).
- 수시로 확인한다:
  - 타입 검사: 프론트 `npx tsc --noEmit`, 백엔드 `mypy app` — **바꿀 때마다**
  - 지금 고치는 테스트 파일만: `pytest path/to/test_x.py`, `npx vitest run path/to/x.test.ts`
- 다 되면 **전체 테스트 한 번**: `pytest`, `npm test`
- 화면이 있으면 브라우저로 직접 열어 티켓의 완성 기준을 눌러 본다.

## 3. 품질 검사 → 커밋
```bash
bash ${CLAUDE_PLUGIN_ROOT}/skills/dev-rules/scripts/quality_check.sh .
```
- ❌가 0개가 될 때까지 고친다. (⚠️는 보고에 적는다)
- 커밋: `feat: 상품 수정·삭제 (#03)` — 티켓 번호를 넣는다.

## 4. 코드 리뷰 → 수정 커밋
- dev-review 스킬을 **0단계의 시작 커밋 기준**으로 실행한다.
- 지적된 것 중 고칠 것을 고치고(사소한 판단 사항은 사용자에게 묻는다) 품질 검사를 다시 통과한 뒤 커밋: `refactor: 리뷰 반영 (#03)`
- 리팩터링은 이 단계에서 한다(2단계 테스트 반복 중에는 하지 않는다).

## 5. 마무리
- 티켓 완성 기준 체크, 상태를 "완료 (커밋 해시)"로, `docs/tickets/README.md` 표 갱신.
- 새로 시작할 수 있게 된 티켓을 알려준다.
- 보고:
```
[티켓 완료] NN: 제목
· 테스트: 새로 N개 · 전체 N개 통과 · 품질 검사 ❌ 0 (⚠️ N)
· 커밋: abc1234 (구현), def5678 (리뷰 반영)
· 리뷰: 기준 N건 / 기획 N건 → 반영 N건, 보류 N건(이유)
· 다음 시작 가능: NN, NN
```
- 기능 묶음(또는 전체 티켓)이 끝나면 web-review로 실행 검수를 한다.

## 병렬 진행 (사용자가 "병렬로", "한꺼번에"라고 할 때만)
서로 막지 않는 티켓이 여러 개면 동시에 진행할 수 있다.
1. 통합 브랜치를 만든다: `feat/{기능묶음}`
2. 시작 가능한 티켓마다 **새 하위 에이전트**(Agent 도구, `isolation: "worktree"`)를 띄운다. 넘기는 것은 **파일 경로만**(티켓·spec·data-flow·dev-rules) — 내용을 다시 적지 않는다. 각 에이전트는 통합 브랜치에서 시작해 1~3단계를 하고, 끝나기 전에 통합 브랜치 최신을 자기 브랜치에 합친다.
3. 끝난 티켓은 통합 브랜치에 합치고, 새로 시작 가능해진 티켓을 이어서 띄운다.
4. 모든 티켓이 끝나면 통합 브랜치 전체에 dev-review → 수정은 새 하위 에이전트 하나가 한 번에.
5. 남은 worktree를 정리한다.
- 같은 파일을 많이 건드리는 티켓끼리는 병렬로 하지 않는다(충돌).

---
참고: [mattpocock/skills](https://github.com/mattpocock/skills) `implement`, `implement-spec` (MIT) — 우리 품질 검사·승인 절차에 맞게 고쳐 씀.
