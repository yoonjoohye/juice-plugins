# juice-dev-workflow

Juice AI 개발 워크플로우 플러그인 (개인용).

```
/plan-check → 📋 기획 확인서 → 👤 PM 승인
     ↓
/ui-design → 🎨 UIBowl 인기 레퍼런스 → 디자인 확인서(흐름도·와이어프레임) → 👤 PM 디자인 승인
     ↓
개발 (dev-rules)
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
| 스킬 | plan-check | 기획 구멍 찾기(짝 맞추기·유효성·데이터 연쇄 영향·화면 상태·체크리스트) + 기획 확인서 + 승인 + 구멍을 메꾼 완성 기획서 |
| 스킬 | ui-design | 화면→카테고리 매핑, UIBowl 인기순 레퍼런스 수집·적합도 채점, 디자인 토큰·컴포넌트 규칙 결정, HTML 디자인 확인서(토큰 견본·사용자 흐름·와이어프레임·후보 비교) + 승인 |
| 스킬 | dev-rules | 기술 스택·코딩 규칙, 코드 품질(버전 관리·레거시 금지·타입 오류 0·`any` 금지·클린 코드·일관성) + 품질 검사 스크립트. 승인 없이 개발 시작 금지, 완료 시 검수 의무 |
| 스킬 | web-review | 실행 기반 검수(스크린샷, 클릭 테스트, CRUD, 유효성, DB·S3·Redis 영향) |
| 스킬 | dev-docs | 개발 후 문서화: API 연동(openapi 추출)·시퀀스/흐름도·시스템 구성도·ERD·Redis/S3 구조·실행/배포, 서비스 설명서·업데이트 내역(비개발자용), 기획과 다른 점 표시 |
| 에이전트 | independent-reviewer | 작업 과정을 모르는 독립 검수자 |
| MCP | uibowl | UIBowl 레퍼런스 검색 (`https://uibowl.io/api/mcp`, 플러그인 설치 시 자동 등록) |

## 처음 한 번 설정 (ui-design용)
- **UIBowl**: 설치 후 `/mcp` → uibowl → Authenticate 로 로그인
- 연결이 안 돼 있으면 ui-design이 멈추고 안내합니다. 레퍼런스를 지어내지 않습니다.

## 기술 스택
B2B: React · B2C: Next.js · API: FastAPI · DB: PostgreSQL · 캐시: Redis · 파일: S3 Presigned URL · 서버: AWS ECS Fargate · Docker · GitHub Actions

## 프로젝트에 생기는 문서
- `docs/plan.md` 완성 기획서 (최초 기획 + 보완한 구멍 + 결정, 출처 표시)
- `docs/spec.md` 완성 기준·승인 기록
- `docs/data-flow.md` 다이어그램·데이터 흐름 표·CRUD 표
- `docs/plan-review.html` 기획 확인서
- `docs/ui-design.md` 디자인 토큰·컴포넌트 규칙·화면별 레퍼런스·디자인 승인 기록
- `docs/ui-review.html` 디자인 확인서
- `docs/reviews/` 검수 보고서·스크린샷
- `docs/README.md` 개발 문서 목차 · `architecture.md` 구조 · `api.md`+`openapi.json` API 연동 · `flows.md` 흐름도 · `database.md` 데이터 구조
- `docs/service-guide.md` 서비스 설명서 · `docs/CHANGELOG.md` 업데이트 내역 (비개발자용)
- `tests/e2e/` 재사용 클릭 테스트

## 프로젝트 CLAUDE.md에 넣을 한 줄 (권장)
```
이 프로젝트는 juice-dev-workflow를 따른다: 개발 전 /plan-check 승인 → /ui-design 디자인 승인, 개발은 dev-rules, 완료 후 /web-review → /dev-docs.
```
