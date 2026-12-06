---
name: ui-design
description: >
  This skill should be used to decide UI/UX design before development when there is no designer:
  "UI 정해줘", "디자인 정해줘", "UIUX 결정", "/ui-design", "레퍼런스 찾아줘", "화면 디자인 추천",
  "디자인 시안 보여줘", or right after plan-check is approved. It maps each screen to a
  UIBowl category, pulls the most popular references through the UIBowl MCP, picks the best fit
  per screen with reasons, fixes design tokens and component rules, builds a free HTML design review
  (token swatches, user flow, grey-box wireframes, reference cards), and blocks development until the PM approves.
metadata:
  version: "0.1.0"
---

# UI/UX 결정 (ui-design)

디자이너가 없으면 AI는 화면마다 제각각인 "무난한" 디자인을 만든다.
개발 **전에** 실제로 많이 쓰이는 레퍼런스(UIBowl 인기순)에서 근거를 가져와
화면별 디자인과 공통 규칙(토큰·컴포넌트)을 정하고, 디자인 확인서(흐름도·화면 형태 포함)를 만들어 **PM 승인 후** 개발한다.

## 위치

```
/plan-check 승인 → /ui-design → 👤 PM 디자인 승인 → 개발(dev-rules) → /web-review
```

## 0단계. 준비
1. `docs/spec.md`(승인 기록 확인), `docs/data-flow.md`(화면 구성도·사용자 흐름도)를 읽는다.
   - plan-check 승인이 없으면 먼저 plan-check를 하도록 안내한다. (사용자가 "디자인만 먼저"라고 하면 진행하되 문서에 "기획 미승인"이라고 적는다.)
2. 확인할 것 — `docs/decisions.md`·`plan.md`에 이미 있으면 묻지 않는다. 없으면 plan-check 3단계와 같은 **라운드 형식(추천안 포함, "예"=추천 수락)**으로 한 번에 묻고, 답은 `decisions.md`에 `D-번호`(단계: UI)로 적는다:
   - 서비스 유형 B2B / B2C, 주 사용 기기(PC / 모바일 / 둘 다)
   - 주 사용자(나이대, 숙련도, 사용 빈도)
   - 브랜드 자료(로고, 대표 색, 폰트) 유무
   - 원하는 분위기 키워드 3개 이내(예: 신뢰감·깔끔·데이터 중심)
   - 좋아하는/싫어하는 참고 서비스

## 1단계. UIBowl 연결 확인
1. ToolSearch로 `uibowl`을 검색해 UIBowl MCP 도구를 불러온다(예: `mcp__uibowl__*`, `mcp__plugin_juice-dev-workflow_uibowl__*`).
2. 불러온 도구의 **스키마를 읽고** 카테고리·검색어·정렬(인기순)·플랫폼 파라미터 이름을 확인한다. 도구 이름·파라미터를 추측해서 호출하지 않는다.
3. 도구가 없거나 `Unauthorized`이면 **멈추고** 안내한다:
   > UIBowl MCP 로그인이 필요합니다. 터미널에서 `/mcp` → uibowl → Authenticate 후 다시 `/ui-design` 해주세요.
   - UIBowl 없이 진행하라고 하면 웹 검색 레퍼런스로 대체하고, 문서에 "UIBowl 미사용"이라고 표시한다. **레퍼런스를 지어내지 않는다.**

## 2단계. 화면 → 카테고리 매핑
1. spec의 화면 목록을 `references/category-map.md`의 화면 유형(로그인, 대시보드, 목록, 상세, 폼, 설정 등)으로 분류한다.
2. UIBowl이 제공하는 카테고리 목록을 도구로 먼저 조회해(있다면) 실제 카테고리명으로 매핑한다.
3. 같은 유형 화면은 묶어서 한 번만 찾는다(예: 상품 목록·주문 목록 → "목록/테이블").

## 3단계. 레퍼런스 수집 (인기순)
화면 유형마다:
1. 카테고리 + 플랫폼(웹/모바일)으로 **인기순 정렬**해 상위 10~20개를 가져온다.
   - 인기순 정렬 파라미터가 없으면 응답의 인기 지표(좋아요·저장·조회 수)로 직접 정렬한다. 지표도 없으면 "인기순 확인 불가"라고 적는다.
2. `references/category-map.md`의 **적합도 기준**(5개 항목, 각 0~2점)으로 점수를 매긴다.
3. 화면 유형마다 **후보 3개**(1순위 추천 + 대안 2개)를 고른다. 각 후보에 남긴다:
   - 서비스명·화면명, UIBowl 링크, 썸네일(가능하면), 인기 지표
   - 적합도 점수와 **가져올 점 2~3개 / 버릴 점 1개**
4. 레퍼런스는 구조·패턴만 참고한다. 다른 회사 로고·일러스트·문구·고유 브랜드 색을 그대로 쓰지 않는다.

## 4단계. 디자인 결정
레퍼런스를 바탕으로 결정하고 `docs/ui-design.md`에 쓴다(`references/ui-design-template.md`).
1. **공통 디자인 토큰**: 색(주색·보조·회색 단계·성공/경고/오류), 글꼴·크기 단계, 여백 단위(4/8px), 모서리 둥글기, 그림자, 반응형 기준(390 / 768 / 1440px)
   - 브랜드 자료가 있으면 우선한다. 글자·배경 명도 대비 4.5:1 이상인지 확인한다.
2. **공통 컴포넌트 규칙**: 버튼(주/보조/위험), 입력창·오류 문구 위치, 표, 카드, 모달·삭제 확인 창, 토스트, 빈 화면, 로딩(스켈레톤/스피너), 페이지 나누기
3. **화면별 결정**: 레이아웃, 채택한 레퍼런스와 이유, 화면 상태(로딩/성공/오류/빈 화면 — plan-check ④와 일치)
4. **UX 규칙**: 주요 작업까지 클릭 수, 저장·삭제 후 안내와 이동 화면, 키보드·터치 영역(44px 이상), 이탈 경고
5. 구현 방식: B2B는 기존 UI 라이브러리(예: shadcn/ui, Ant Design) 중 하나, B2C는 Tailwind + 자체 컴포넌트 등 **하나를 추천하고 이유**를 적는다(dev-rules 스택과 맞춘다).

## 5단계. 디자인 확인서 만들기 (HTML, 무료)
`docs/ui-review.html` 한 장으로 만든다. 양식은 `references/ui-review-template.html`을 그대로 쓴다.
순서: 한 줄 요약 → 디자인 방향(색·글자 크기·여백 견본) → 공통 컴포넌트 견본 → 사용자 흐름(Mermaid) → 화면 형태(와이어프레임) → 화면별 레퍼런스(후보 3개) → 질문 → 승인란

1. 템플릿 맨 위 `.tokens`의 CSS 변수를 4단계 토큰 값으로 바꾼다. 견본·와이어프레임은 이 변수만 쓴다.
2. **사용자 흐름**: `docs/data-flow.md`의 사용자 흐름도를 Mermaid로 옮기고, 분기(성공/오류/빈 화면)를 넣는다.
3. **화면 형태(와이어프레임)**: 주요 화면 3~5개를 PC(1440)·모바일(390) 나란히, **회색 박스 + 영역 이름**으로 위치와 크기만 그린다. 세부 디자인은 그리지 않는다.
4. **화면별 레퍼런스**: 후보 카드 3개(추천 테두리 강조). 썸네일은 UIBowl이 주는 이미지 주소를 쓰고, 없으면 "이미지 없음" 칸 + UIBowl 링크로 둔다. 이미지는 **내부 검토용**이다.
5. **캡처본(`docs/ui-review.png`)도 함께 만든다** — 사용자가 직접 공유할 때 쓰도록(자동으로 보내지 않는다). 설치 없이 맥의 Chrome으로 찍는다:
   ```bash
   "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" --headless=new --hide-scrollbars \
     --virtual-time-budget=4000 --window-size=1200,4200 --screenshot=docs/ui-review.png "file://$PWD/docs/ui-review.html"
   ```
   - 높이(4200)는 내용 길이에 맞춰 조정한다. Chrome이 없으면 web-review의 `scripts/smoke_check.py`(Playwright)를 쓴다.
   - 캡처본을 Read로 직접 열어 겹침·잘림·빈 칸·흐름도 오류를 고친다.

## 6단계. 승인
1. 확인서를 **로컬 브라우저로 연다**: `open docs/ui-review.html`. 아티팩트·외부 서비스에 업로드하거나 게시하지 않는다. 채팅에는 파일 경로와 추천 후보·핵심 결정만 짧게 적는다.
2. **"디자인 승인" 전에는 화면 개발을 시작하지 않는다.** (API·DB 개발은 plan-check 승인만으로 진행 가능)
3. 승인되면 `docs/ui-design.md` 승인 기록과 확인서 승인란에 날짜(YY.MM.DD)·버전·승인자·선택한 후보를 적는다.
4. 수정 요청이 오면 반영하고 버전을 올린다(`ui-review.html`의 버전 표시와 `ui-design.md` 승인 기록 갱신).

### 개발 중 디자인이 바뀔 때
- 바뀐 화면만 3~6단계를 다시 하고 버전을 올린다. 토큰이 바뀌면 전체 화면 영향 여부를 적는다.

## 채팅 보고 형식

```
[UI/UX 결정] 프로젝트명 (v버전)
· 화면 N개 → 화면 유형 N개 · 레퍼런스 N개 검토(UIBowl 인기순)
· 디자인 방향: 키워드 / 주색 #000000 / 글꼴
· 디자인 확인서: docs/ui-review.html (브라우저로 열림) · 캡처: docs/ui-review.png

🎨 화면별 추천
1. [로그인] 추천: 서비스A (적합도 9/10) — 이유 / 대안: B, C

❓ 결정이 필요한 질문
1. 질문 — A / B (추천: A, 이유)

👉 확인 후 "디자인 승인" 또는 바꿀 후보를 알려주세요.
```

## 다음 단계
- 승인 후 dev-rules에 따라 `docs/ui-design.md`의 토큰·컴포넌트 규칙대로 화면을 만든다.
- web-review에서 `docs/ui-design.md`와 실제 화면이 일치하는지 검사한다.
