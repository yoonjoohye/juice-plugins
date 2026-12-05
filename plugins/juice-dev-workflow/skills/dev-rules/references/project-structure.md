# 폴더 구조와 코드 스타일

## 폴더 구조
```
project/
├── CLAUDE.md
├── docker-compose.yml
├── .env.example
├── .github/workflows/
│   ├── ci.yml              # 테스트
│   └── deploy.yml          # dev 자동 / prod 승인 배포
├── docs/
│   ├── plan.md             # 완성 기획서 (구멍 보완 포함)
│   ├── decisions.md        # 결정 기록 (D-번호) — 결정은 여기에만
│   ├── glossary.md         # 용어집 (한글 용어 + 코드 이름)
│   ├── adr/                # 되돌리기 어려운 결정의 이유 0001-slug.md
│   ├── questions/          # 외부 확인 설문지
│   ├── tickets/            # 개발 티켓 (dev-tickets) NN-slug.md + README.md 목록
│   ├── spec.md             # 기획 명세 + 승인 기록
│   ├── data-flow.md        # 다이어그램, 데이터 흐름 표, CRUD 표
│   ├── plan-review.html    # 기획 확인서
│   ├── ui-design.md        # UI 결정서 (+ ui-review.html 디자인 확인서)
│   ├── README.md           # 개발 문서 목차 (dev-docs)
│   ├── architecture.md     # 시스템 구조·실행·배포
│   ├── api.md, openapi.json# API 연동 문서
│   ├── flows.md            # 흐름도·시퀀스 다이어그램
│   ├── database.md         # ERD·Redis 키·S3 경로
│   ├── service-guide.md    # 서비스 설명서 (비개발자용)
│   ├── CHANGELOG.md        # 업데이트 내역
│   └── reviews/            # 검수 보고서, 스크린샷
├── frontend/               # React(B2B) 또는 Next.js(B2C)
│   └── src/
│       ├── components/     # 재사용 UI
│       ├── pages|app/      # 화면
│       ├── api/            # API 호출 함수
│       └── hooks/
├── backend/
│   ├── app/
│   │   ├── main.py
│   │   ├── core/           # 설정, 보안, DB 세션
│   │   ├── models/         # SQLAlchemy 모델
│   │   ├── schemas/        # Pydantic 스키마(유효성 검사)
│   │   ├── routers/        # API 엔드포인트
│   │   ├── services/       # 비즈니스 로직(S3, 캐시 처리 포함)
│   │   └── tests/
│   ├── alembic/
│   ├── pyproject.toml
│   └── Dockerfile
└── tests/e2e/              # Playwright 클릭 테스트 (web-review가 저장)
```

## 이름 규칙
| 대상 | 규칙 | 예 |
|---|---|---|
| React 컴포넌트 | PascalCase | `ProductCard.tsx` |
| 함수·변수(TS) | camelCase | `fetchProducts` |
| Python 함수·변수 | snake_case | `get_product` |
| Python 클래스 | PascalCase | `ProductCreate` |
| DB 테이블·컬럼 | snake_case, 테이블은 복수형 | `product_images.s3_key` |
| API 경로 | kebab-case, 복수형 명사 | `GET /api/v1/products/{id}` |
| 환경변수 | UPPER_SNAKE | `DATABASE_URL` |

## API 규칙
- 경로 앞에 `/api/v1`
- 등록 `POST /items` · 목록 `GET /items` · 상세 `GET /items/{id}` · 수정 `PATCH /items/{id}` · 삭제 `DELETE /items/{id}`
- 목록은 페이지네이션(`?page=&size=`) 기본
- 오류 응답 형식 통일: `{ "detail": "메시지", "errors": [{ "field": "email", "message": "이메일 형식이 아닙니다" }] }`
- 모든 테이블에 `created_at`, `updated_at`. 삭제 정책은 spec에 따름(소프트 삭제 시 `deleted_at`)

## 코드 스타일
- TypeScript: ESLint(typescript-eslint strictTypeChecked) + Prettier, `strict: true`, `any` 금지
- Python: Ruff(lint+format) + mypy strict, 타입 힌트 필수, `Any` 금지
- 상세 기준·설정 파일 예시: `code-quality.md`
- 테스트: 백엔드 pytest, 프론트 Vitest, 화면 흐름 Playwright
- 주석은 "왜"를 쓴다. 한국어 주석 허용
