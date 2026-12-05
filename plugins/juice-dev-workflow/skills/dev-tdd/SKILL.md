---
name: dev-tdd
description: >
  This skill should be used when building a feature or fixing a bug test-first: "테스트 먼저",
  "TDD", "레드 그린", "테스트 짜줘", "/dev-tdd", and by dev-implement for every ticket. It agrees
  the test seams with the user, then loops one failing test → minimal code at a time, testing
  behaviour through public interfaces (FastAPI endpoints with a real test Postgres/Redis,
  React hooks/components through what the user sees) and mocking only at system boundaries (S3,
  email, payment, time).
metadata:
  version: "0.1.0"
  based-on: "mattpocock/skills tdd (MIT)"
---

# 테스트 먼저 개발 (dev-tdd)

**실패하는 테스트 → 통과시키는 최소 코드**를 한 번에 하나씩 반복한다.
목표는 "테스트 개수"가 아니라 **오래 살아남는, 믿을 수 있는 테스트**다.
용어·사례는 `references/tests.md`(좋은/나쁜 테스트), `references/mocking.md`(가짜로 바꿀 곳)를 반복 중에 수시로 본다.

## 좋은 테스트란
- **겉으로 드러나는 동작**을 **공개된 입구**(API 엔드포인트, 서비스 함수, 화면)로 확인한다. 안쪽 구현을 들여다보지 않는다.
- 이름만 읽어도 기능 명세처럼 읽힌다: `test_admin_can_delete_product_and_it_disappears_from_list`
- 내부를 통째로 바꿔도(리팩터링) **동작이 같으면 테스트는 그대로 통과**한다.

## 1. 경계(seam) 정하기 — 테스트 쓰기 전에 반드시
**경계**: 안을 열지 않고 동작을 관찰할 수 있는 공개된 입구. 테스트는 경계에만 둔다.

이 티켓의 경계를 제안하고 **사용자 확인**을 받는다. 확인 안 된 경계에는 테스트를 쓰지 않는다.
모든 것을 테스트할 수 없으니, 중요한 흐름과 복잡한 규칙에 힘을 모으는 것이 목적이다.

| 우리 스택의 기본 경계 | 무엇으로 | 잡는 것 | 못 잡는 것 |
|---|---|---|---|
| API 엔드포인트 | pytest + httpx `AsyncClient` + **테스트용 실제 Postgres·Redis**(docker) | 입력 검사(422), 권한, 저장·조회, 캐시 삭제 | 화면 동작 |
| 서비스 함수(복잡한 업무 규칙) | pytest, 실제 DB | 계산·상태 변화·연쇄 처리 | HTTP 형식 |
| 화면 컴포넌트·훅 | Vitest + Testing Library (사용자가 보는 글자·역할로 찾기), API는 MSW로 대체 | 입력 오류 표시, 로딩·빈 화면·오류 상태 | 실제 서버 연동 |
| 사용자 흐름 | Playwright (`tests/e2e/`, web-review와 공유) | 화면 → API → DB 전체 | 느림 — 핵심 흐름만 |

제안 형식:
```
테스트할 경계 (확인 부탁드립니다)
1. PATCH /api/v1/products/{id} — 잡는 것: 가격 검사·권한·캐시 삭제 / 못 잡는 것: 목록 화면 반영
2. ProductForm 컴포넌트 — 잡는 것: 오류 문구·중복 제출 방지 / 못 잡는 것: 서버 검사
```
경계의 모양 자체(모듈을 어떻게 나눌지)가 애매하면 dev-rules `references/module-design.md`를 본다.

## 2. 반복 규칙
- **빨강 먼저.** 실패하는 테스트를 먼저 쓰고 **실제로 실패하는 것을 확인**한다. 그다음 통과시킬 만큼만 코드를 쓴다. 다음 테스트를 미리 생각한 코드나 기능을 넣지 않는다.
- **한 번에 하나.** 경계 하나, 테스트 하나, 최소 구현 하나.
- **세로로.** 테스트를 몰아서 다 쓰고 구현을 몰아서 하지 않는다(가로 조각). 테스트 하나 → 구현 하나 → 배운 것을 반영해 다음 테스트.
- **리팩터링은 반복 밖에서.** 정리는 dev-review 단계에서 한다.
- 기획의 완성 기준(AC)이 테스트 이름이나 설명에 드러나게 한다.

## 3. 하지 말 것
- **구현에 묶인 테스트**: 내부 함수를 가짜로 바꾸기, 비공개 함수 테스트, 입구가 아닌 뒷길로 확인(API로 저장하고 DB를 직접 조회해 확인). 신호: 동작은 같은데 리팩터링하면 깨진다.
  - 예외: data-flow의 **연쇄 처리**(S3 파일 삭제, 캐시 삭제)는 공개 입구로 확인할 방법이 없으면 경계 바깥 저장소를 확인해도 된다 — 이 경우 테스트 이름에 "부수 효과"임을 드러낸다.
- **정답을 코드처럼 계산하는 테스트**: `expect(add(a,b)).toBe(a+b)`처럼 기대값을 구현과 같은 방식으로 만든다. 기대값은 **독립된 근거**(손으로 계산한 숫자, 기획서 예시)에서 가져온다.
- **호출 횟수·순서 확인**(`toHaveBeenCalledWith`)을 동작 확인 대신 쓰기.
- 타입 규칙 예외: 테스트 코드도 `any`·`as`·`!` 금지(dev-rules와 동일). 테스트용 데이터는 팩토리 함수로 타입 있게 만든다.

---
참고: [mattpocock/skills](https://github.com/mattpocock/skills) `tdd` (MIT) — FastAPI·React 스택 기준으로 고쳐 씀.
