# juice-dev-workflow

Juice AI 개발 워크플로우 플러그인 (개인용).

```
/plan-check → 📋 기획 확인서 → 👤 PM 승인
     ↓
개발 (dev-rules)
     ↓
/web-review → 실행 테스트 + 데이터 영향 확인 → 보고 (중요 작업은 독립 검수)
     ↓
🔴 있으면 수정 → /web-review 다시 / 기능 변경 → /plan-check 다시
```

## 구성
| 종류 | 이름 | 역할 |
|---|---|---|
| 스킬 | plan-check | 기획 구멍 찾기(짝 맞추기·유효성·데이터 연쇄 영향·화면 상태·체크리스트) + 기획 확인서 + 승인 |
| 스킬 | dev-rules | 기술 스택·코딩 규칙. 승인 없이 개발 시작 금지, 완료 시 검수 의무 |
| 스킬 | web-review | 실행 기반 검수(스크린샷, 클릭 테스트, CRUD, 유효성, DB·S3·Redis 영향) |
| 에이전트 | independent-reviewer | 작업 과정을 모르는 독립 검수자 |

## 기술 스택
B2B: React · B2C: Next.js · API: FastAPI · DB: PostgreSQL · 캐시: Redis · 파일: S3 Presigned URL · 서버: AWS ECS Fargate · Docker · GitHub Actions

## 프로젝트에 생기는 문서
- `docs/spec.md` 완성 기준·승인 기록
- `docs/data-flow.md` 다이어그램·데이터 흐름 표·CRUD 표
- `docs/plan-review.html` 기획 확인서
- `docs/reviews/` 검수 보고서·스크린샷
- `tests/e2e/` 재사용 클릭 테스트

## 프로젝트 CLAUDE.md에 넣을 한 줄 (권장)
```
이 프로젝트는 juice-dev-workflow를 따른다: 개발 전 /plan-check 승인, 개발은 dev-rules, 완료 후 /web-review.
```
