---
name: dev-tickets
description: >
  This skill should be used right after plan-check (and ui-design) approval, before writing code:
  "티켓 나눠줘", "작업 쪼개줘", "개발 순서 정해줘", "/dev-tickets", or when a large feature is added.
  It breaks the approved spec into tracer-bullet vertical slices (DB → API → screen → tests in one
  ticket), each with blocking tickets and acceptance criteria tied to spec AC numbers, gets the user's
  approval, and writes one file per ticket under docs/tickets/.
metadata:
  version: "0.1.0"
  based-on: "mattpocock/skills to-tickets (MIT)"
---

# 개발 티켓 나누기 (dev-tickets)

승인된 기획을 **세로로 자른 작은 작업(티켓)**으로 나눈다. 티켓 하나를 끝내면 화면에서 직접 확인할 수 있어야 한다.
dev-rules의 "기능 하나씩 만든다"를 실제 순서와 완성 기준으로 바꾸는 단계다.

## 위치
```
/plan-check 승인 → /ui-design 승인 → /dev-tickets → /dev-implement (티켓마다 반복) → /web-review → /dev-docs
```

## 1. 자료 읽기
- `docs/spec.md`(승인 기록·완성 기준 AC), `docs/plan.md`(특히 **사용자 이야기**·구현 결정·테스트 결정), `docs/data-flow.md`(CRUD 표), `docs/decisions.md`, `docs/glossary.md`, 있으면 `docs/ui-design.md`
- 티켓 제목·내용은 **용어집의 말**만 쓴다. 사용자 이야기가 모두 어느 티켓엔가 들어갔는지 확인한다(빠진 이야기 0개).
- 기존 코드가 있으면 구조를 훑는다. **먼저 정리하면 이후 작업이 쉬워지는 곳**(prefactor)을 찾는다 — "바꾸기 쉽게 만든 다음, 쉬운 변경을 한다."
- plan-check 승인이 없으면 멈추고 plan-check부터 하도록 안내한다.

## 2. 세로 조각으로 나누기

<규칙>
- 티켓 하나는 **모든 층을 얇게 관통**한다: DB(마이그레이션) → API → 화면 → 테스트. "API만", "화면만" 같은 가로 조각은 만들지 않는다.
- 끝나면 **혼자서 확인 가능**해야 한다(화면에서 클릭해 보거나 API를 호출해 볼 수 있음).
- 한 번의 작업 세션(새 대화 하나)에 끝낼 수 있는 크기.
- 짝 기능은 같이 묶거나 바로 이어지게 한다: 등록 티켓 다음에 수정·삭제 티켓(plan-check ① 짝 맞추기).
- **첫 티켓은 뼈대(walking skeleton)**: `docker compose up`으로 프론트·API·DB·Redis가 뜨고, 헬스 체크 API를 화면에서 호출하고, CI(품질 검사 포함)가 통과하는 상태. 정리(prefactor) 작업도 앞쪽에 둔다.
</규칙>

**넓은 변경은 예외**: 컬럼 이름 바꾸기·공통 타입 변경처럼 한 번에 수많은 곳이 깨지는 작업은 세로로 자를 수 없다. **확장 → 이전 → 축소** 순서로 나눈다.
1. 확장: 새 형태를 옛 형태 옆에 추가(아무것도 안 깨짐)
2. 이전: 사용하는 곳을 묶음(폴더·모듈) 단위로 옮김 — 묶음마다 티켓, 모두 1번에 막힘
3. 축소: 옛 형태 삭제 — 모든 이전 티켓에 막힘

각 티켓에 **막는 티켓**(먼저 끝나야 하는 티켓)을 적는다. 막는 티켓이 없으면 바로 시작 가능.

## 3. 사용자 확인
번호 목록으로 보여준다.
```
1. 뼈대: 로컬 실행·헬스 체크·CI         막는 티켓: 없음
   → docker compose up 후 화면에 "API 연결됨" 표시
2. 상품 등록 (사진 1장)                 막는 티켓: 1
   → 관리자가 상품을 등록하면 목록에 보인다 (AC-01, AC-02)
3. 상품 수정·삭제                        막는 티켓: 2
   → … (AC-03, AC-04)
```
묻는다:
- 크기가 적당한가? (너무 큼 / 너무 잘게)
- 막는 관계가 맞는가? (정말 먼저 끝나야 하는 것만 걸려 있는가)
- 합치거나 더 나눌 티켓이 있는가?

**승인될 때까지 고친다.** 승인 전에는 개발하지 않는다.

## 4. 티켓 파일 쓰기
`docs/tickets/NN-slug.md`로 **티켓마다 파일 하나**, 막는 티켓이 앞 번호가 되게 01부터 매긴다.
GitHub 이슈로 관리하자고 하면 `gh issue create`로 같은 내용을 올리고 막는 티켓은 이슈 번호로 적는다(사용자가 요청할 때만).

```markdown
# NN: {티켓 제목}

**만드는 것:** 사용자 입장에서 이 티켓이 끝나면 되는 일 (층별 작업 목록이 아니라 동작으로)

**막는 티켓:** 01, 02 / 없음(바로 시작)

**상태:** 대기 | 진행 중 | 완료 (커밋 abc1234)

**관련 기획:** AC-03, AC-04 · 사용자 이야기 2, 5 · 결정 [D-07] · CRUD 표 "상품" 행 · data-flow "가격 수정" 행

## 완성 기준
- [ ] 관리자가 상품 가격을 수정하면 목록·상세에 바로 반영된다
- [ ] 지난 주문의 가격은 바뀌지 않는다
- [ ] 수정 시 상품 캐시가 지워진다

## 확장성 메모 (dev-implement에서 확정)
- (늘어날 방향 → 데이터·코드 모양, 지금 구현 범위)

## 테스트할 경계 (dev-tdd에서 확정)
- (비워 두고 dev-implement 시작 때 사용자와 정한다)
```

- 파일 경로·코드 조각은 쓰지 않는다(금방 낡는다). 예외: 상태 흐름·스키마처럼 글보다 정확한 결정은 짧게 넣는다.
- `docs/tickets/README.md`에 전체 목록 표(번호·제목·막는 티켓·상태)를 만든다. **지금 시작할 수 있는 티켓**(막는 티켓이 모두 완료)을 표시한다.

## 다음 단계
- `/dev-implement`로 시작 가능한 티켓부터 하나씩 만든다.
- 개발 중 기획이 바뀌면 plan-check에서 결정을 고친 뒤 `grep "D-번호" docs/tickets/`로 영향받는 티켓만 고친다.

---
참고: [mattpocock/skills](https://github.com/mattpocock/skills) `to-tickets` (MIT) — 우리 스택과 승인 절차에 맞게 고쳐 씀.
