# juice-dev-workflow

Juice AI 개발 워크플로우 플러그인 (개인용).

```
/plan-check → ❓ 질문 라운드(추천안 포함) → 이해 확인 → 📋 기획서·확인서 한 번에 → 👤 PM 승인
     ↓
/ui-design → 🎨 UIBowl 인기 레퍼런스 → 디자인 확인서(흐름도·와이어프레임) → 👤 PM 디자인 승인
     ↓
/dev-tickets → 세로 조각 티켓 나누기 → 👤 승인
     ↓
/dev-implement (티켓마다) → dev-tdd 테스트 먼저 → 품질 검사 → 커밋 → dev-review → 수정 커밋
     │  규칙: dev-rules · 어려운 버그: /dev-debug
     ↓
/web-review → 실행 테스트 + 데이터 영향 확인 → 보고 (중요 작업은 독립 검수)
     ↓
🔴 있으면 수정 → /web-review 다시 / 기능 변경 → /plan-check 다시
     ↓ 🔴 0개
/dev-docs → API 연동 문서 · 흐름도 · 시스템 구조 · 데이터 구조 + 서비스 설명서 · 업데이트 내역
```

## 구성
| 종류 | 이름 | 역할 |
|---|---|---|
| 스킬 | plan-check | 구멍 찾기 규칙으로 질문 나무를 만들고 추천안을 붙여 라운드로 질문(사실은 AI가 조사) → 결정 기록·용어집·ADR을 그때그때 기록 → 같은 이해 확인 후 기획서·명세·흐름·확인서를 한 번에 작성 → 승인. 모르는 건 외부 설문지로 |
| 스킬 | ui-design | 화면→카테고리 매핑, UIBowl 인기순 레퍼런스 수집·적합도 채점, 디자인 토큰·컴포넌트 규칙 결정, HTML 디자인 확인서(토큰 견본·사용자 흐름·와이어프레임·후보 비교) + 승인 |
| 스킬 | dev-rules | 기술 스택·코딩 규칙, 코드 품질(버전 관리·레거시 금지·타입 오류 0·`any` 금지·클린 코드·일관성) + 품질 검사 스크립트. 승인 없이 개발 시작 금지, 완료 시 검수 의무 |
| 스킬 | web-review | 실행 기반 검수(스크린샷, 클릭 테스트, CRUD, 유효성, DB·S3·Redis 영향) |
| 스킬 | dev-docs | 개발 후 문서화: API 연동(openapi 추출)·시퀀스/흐름도·시스템 구성도·ERD·Redis/S3 구조·실행/배포, 서비스 설명서·업데이트 내역(비개발자용), 기획과 다른 점 표시 |
| 스킬 | dev-tickets | 승인된 기획을 세로 조각(DB→API→화면→테스트) 티켓으로 나누고 막는 관계·완성 기준(AC)을 붙여 승인 |
| 스킬 | dev-implement | 티켓 하나를 테스트 먼저 → 품질 검사 → 커밋 → 코드 리뷰 → 수정 커밋으로 완료 (선택: 병렬 하위 에이전트) |
| 스킬 | dev-tdd | 테스트 경계 합의 후 빨강→초록 한 번에 하나, 공개 입구로 동작 확인, 바깥 경계만 가짜로 |
| 스킬 | dev-review | 두 축 코드 리뷰(기준: 우리 규칙+코드 냄새 / 기획: 티켓·AC·data-flow)를 독립 하위 에이전트로 |
| 스킬 | dev-debug | 버그 진단: 빨개지는 확인 루프 → 재현·줄이기 → 가설 3~5개 → 계측 → 재발 방지 테스트 → 정리 |
| 에이전트 | independent-reviewer | 작업 과정을 모르는 독립 검수자 |
| MCP | uibowl | UIBowl 레퍼런스 검색 (`https://uibowl.io/api/mcp`, 플러그인 설치 시 자동 등록) |

## 처음 한 번 설정 (ui-design용)
- **UIBowl**: 설치 후 `/mcp` → uibowl → Authenticate 로 로그인
- 연결이 안 돼 있으면 ui-design이 멈추고 안내합니다. 레퍼런스를 지어내지 않습니다.

## 기술 스택
B2B: React · B2C: Next.js · API: FastAPI · DB: PostgreSQL · 캐시: Redis · 파일: S3 Presigned URL · 서버: AWS ECS Fargate · Docker · GitHub Actions

## 프로젝트에 생기는 문서
- `docs/tickets/` 개발 티켓(번호·막는 티켓·완성 기준·상태)
- `docs/decisions.md` 결정 기록(D-번호) · `docs/glossary.md` 용어집 · `docs/adr/` 결정 이유 · `docs/questions/` 외부 확인 설문지
- `docs/plan.md` 완성 기획서 (사용자 이야기·화면별 기능·정책·구현/테스트 결정, 출처 [D-번호] 표시)
- `docs/spec.md` 완성 기준·승인 기록
- `docs/data-flow.md` 다이어그램·데이터 흐름 표·CRUD 표
- `docs/plan-review.md` 기획 확인서 (Markdown — 업로드하지 않음)
- `docs/ui-design.md` 디자인 토큰·컴포넌트 규칙·화면별 레퍼런스·디자인 승인 기록
- `docs/ui-review.html` 디자인 확인서 (로컬 브라우저로 열기 — 업로드하지 않음)
- `docs/reviews/` 검수 보고서·스크린샷
- `docs/README.md` 개발 문서 목차 · `architecture.md` 구조 · `api.md`+`openapi.json` API 연동 · `flows.md` 흐름도 · `database.md` 데이터 구조
- `docs/service-guide.md` 서비스 설명서 · `docs/CHANGELOG.md` 업데이트 내역 (비개발자용)
- `tests/e2e/` 재사용 클릭 테스트

## 프로젝트 CLAUDE.md에 넣을 한 줄 (권장)
```
이 프로젝트는 juice-dev-workflow를 따른다: 개발 전 /plan-check 승인 → /ui-design 디자인 승인, 개발은 /dev-tickets → /dev-implement(규칙 dev-rules), 완료 후 /web-review → /dev-docs.
```

## 출처
기획 질문 방식(plan-check)과 개발 단계 스킬(dev-tickets·dev-implement·dev-tdd·dev-review·dev-debug, module-design)은 [mattpocock/skills](https://github.com/mattpocock/skills)(MIT)를 참고해 한국어로 옮기고 우리 스택·승인 절차에 맞게 고쳤습니다. 라이선스: [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md)
