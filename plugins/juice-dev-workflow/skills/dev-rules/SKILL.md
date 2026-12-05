---
name: dev-rules
description: >
  This skill should be used whenever writing or changing code for a web service in a project that uses juice-dev-workflow:
  "개발해줘", "기능 만들어줘", "API 만들어줘", "프로젝트 세팅해줘", "배포 설정", "/dev-rules".
  It defines the tech stack (React for B2B, Next.js for B2C, Python FastAPI, PostgreSQL, Redis,
  S3 presigned URLs, AWS ECS Fargate, Docker, GitHub Actions) and the coding conventions,
  and requires an approved plan-check before development starts.
metadata:
  version: "0.1.0"
---

# 개발 규칙 (dev-rules)

## 시작 전 확인
1. `docs/spec.md`에 **승인 기록**이 있는지 확인한다. 없으면 개발하지 말고 plan-check부터 진행하도록 안내한다.
2. 승인된 버전의 완성 기준과 `docs/data-flow.md`를 읽고 그 범위 안에서만 만든다.
3. **화면 개발**은 `docs/ui-design.md`에 디자인 승인 기록이 있어야 시작한다. 없으면 ui-design부터 진행하도록 안내한다(API·DB 개발은 plan-check 승인만으로 가능). 색·글꼴·여백은 결정서의 토큰만 쓰고, 화면마다 임의로 새 값을 만들지 않는다.
4. 기획에 없는 기능이 필요해지면 임의로 만들지 말고 사용자에게 묻는다(필요 시 plan-check 재실행).

## 기술 스택

| 구분 | B2B | B2C |
|---|---|---|
| 프론트엔드 | React + Vite + TypeScript | Next.js(App Router) + TypeScript |
| API | Python FastAPI + Pydantic v2 | 동일 |
| ORM·마이그레이션 | SQLAlchemy 2.0 + Alembic | 동일 |
| DB | PostgreSQL (AWS RDS) | 동일 |
| 캐시 | Redis (로컬은 Docker, 운영은 필요 시 ElastiCache) | 동일 |
| 파일 | S3 + Presigned URL (버킷 비공개) | 동일 |
| 프론트 호스팅 | S3 + CloudFront | AWS Amplify Hosting |
| API 호스팅 | AWS ECS Fargate (서울 리전 ap-northeast-2) | 동일 |
| 컨테이너 | Docker, docker-compose | 동일 |
| CI/CD | GitHub Actions | 동일 |

다른 기술이 필요하면 이유를 설명하고 사용자 승인을 받는다.

## 개발 방식
- **티켓 단위로 개발한다**: plan-check·ui-design 승인 후 **dev-tickets**로 세로 조각 티켓을 나누고 승인받은 뒤, **dev-implement**로 티켓 하나씩 만든다(테스트 먼저 dev-tdd → 품질 검사 → 커밋 → dev-review → 수정 커밋). 한 번에 여러 기능을 만들지 않는다.
- 원인이 불분명한 버그·실패·느려짐은 추측으로 고치지 말고 **dev-debug** 절차(빨개지는 확인 루프 먼저)를 따른다.
- 모듈을 나눌 때는 `references/module-design.md`(깊은 모듈, 경계, 어댑터)를 따른다.
- 커밋 메시지: `feat: 문의 폼 추가`, `fix: 사진 삭제 시 S3 파일 미삭제 수정` (feat/fix/refactor/docs/test/chore)
- 기존 파일을 크게 바꿀 때는 무엇을 왜 바꾸는지 먼저 설명한다. 요청하지 않은 부분은 고치지 않는다.
- 기존 파일을 삭제하지 않는다. 필요하면 사용자에게 확인받는다. (이번 작업 중 내가 만든 임시 파일·디버그 스크립트는 정리해도 된다.)
- `docker compose up` 한 번으로 프론트·API·DB·Redis가 모두 실행되도록 유지한다.

## 필수 규칙
1. **유효성 검사는 프론트 + API 양쪽**에서 한다. API는 Pydantic 스키마로 검사하고, 오류는 422 + 필드별 메시지로 돌려준다.
2. **등록이 있으면 수정·삭제 API와 화면도 함께** 만든다(spec의 CRUD 표 기준).
3. **데이터 연쇄 영향**: 수정·삭제 시 `data-flow.md`의 "처리 방법"을 그대로 구현한다. 특히
   - DB 삭제 시 S3 파일도 삭제
   - 데이터 변경 시 관련 Redis 캐시 삭제
   - 과거 기록(주문 등)은 시점 값을 복사 저장
4. **비밀 정보**(API 키, DB 비밀번호, AWS 키)는 코드에 쓰지 않는다. 로컬은 `.env`(Git 제외, `.env.example`만 커밋), 운영은 AWS Secrets Manager.
5. **DB 구조 변경은 Alembic 마이그레이션**으로만 한다. 직접 테이블을 수정하지 않는다.
6. **환경 분리**: dev / prod. 운영 DB에 테스트 데이터를 넣지 않는다.
7. 화면마다 **로딩 / 오류 / 빈 상태**를 구현한다.
8. 개인정보(전화번호·이메일 등)는 로그에 남기지 않는다.

## 데이터 설계 (필수 — 상세는 `references/data-design.md`)
- 데이터는 지금 넉넉하고 구조적으로 남긴다: 숨김 삭제, 상태 이력·감사 기록, 시점 값 보존, `created_by`·`source`, 코드 값·단위 있는 숫자, 조직 ID(B2B), 공개 ID, 원본 이벤트 로그.
- 코드 추상화는 필요할 때 만든다(구현체 하나뿐인 추상화·쓰지 않는 옵션 금지). 단, **구현 요청을 받은 기능은 dev-implement "확장성 검토"로 늘어날 방향을 확인**하고, 그 방향으로는 추가만 하면 되는 모양(역할 이름의 입구, 등록 맵, 설정·코드 테이블)으로 만든다.
- 개인정보는 최소 수집·보관 기간·가명 처리.

## 코드 품질 (필수 — 상세는 `references/code-quality.md`)
1. **LTS 우선 + 버전 관리**: LTS가 있으면 LTS(Node는 Active LTS, Ubuntu LTS), LTS가 없으면 최신 안정 버전(Python·PostgreSQL·Redis·라이브러리)으로 설치한다. 테스트판(alpha·beta·rc)과 `latest` 태그는 쓰지 않는다. 버전은 설치 직전에 endoflife.date로 확인하고 `.nvmrc`·`.python-version`·Dockerfile·CI를 같은 숫자로 고정한다. 잠금 파일(`package-lock.json`, `uv.lock`) 커밋. 새 라이브러리는 넣기 전에 최신 버전·유지보수·deprecated·타입 지원·취약점·라이선스를 **명령으로 확인해 표로 보고**하고 승인받는다. AI가 기억하는 버전을 그대로 쓰지 않는다.
2. **레거시 금지**: deprecated API·옛 패턴(클래스 컴포넌트, Pages Router, Pydantic v1, SQLAlchemy 1.x `session.query`, `on_event`, `typing.List` 등)을 쓰지 않는다. 기존 코드에서 발견하면 목록으로 보고한다(요청 없이 고치지 않는다).
3. **타입 오류 0, `any` 금지**: TS `strict` + typescript-eslint `strictTypeChecked`, Python `mypy --strict` + `Any` 금지. `as any`·`@ts-ignore`·`!`·`as X` 단언·이유 없는 `# type: ignore` 금지. 외부 입력은 zod/Pydantic으로 검사하고, API 타입은 openapi.json에서 생성한다.
4. **클린 코드·일관성**: 새 코드는 **기존 같은 종류 코드의 방식을 먼저 읽고 똑같이** 쓴다. 함수 40줄·파일 300줄·중첩 3단계·복잡도 10 이하, 의미 있는 이름, 매직 넘버 금지, 계층 분리(router→service→model / page→hook→api), 주석 처리된 코드·console.log·print 금지.
5. **기능마다 품질 검사**: 커밋 전에 실행해 ❌가 0개여야 한다.
   ```bash
   bash ${CLAUDE_PLUGIN_ROOT}/skills/dev-rules/scripts/quality_check.sh .
   ```
   예외가 꼭 필요하면 사용자 승인 + 코드에 이유 주석을 남기고 보고에 적는다.

## 상세 참고 문서 (필요할 때 읽기)
- `references/data-design.md` — 확장성·데이터 가치 원칙(이력·감사·시점 값·구조화·조직 ID·공개 ID·이벤트 로그·보관 정책)
- `references/module-design.md` — 깊은 모듈, 입구·경계·어댑터, 테스트하기 쉬운 구조
- `references/code-quality.md` — 버전 관리, 레거시 목록, 타입 설정(tsconfig·eslint·mypy·ruff), 클린 코드 기준
- `references/project-structure.md` — 폴더 구조, 이름 규칙, 코드 스타일
- `references/s3-presigned.md` — 이미지 업로드·조회·삭제 흐름과 FastAPI 예시
- `references/docker-cicd.md` — docker-compose, GitHub Actions(테스트 → dev 자동 배포 → prod 승인 배포)
- `references/aws.md` — AWS 구성, 비용 주의 사항

## 완료 시
- 기능 구현이 끝나면 품질 검사(❌ 0개)를 통과한 뒤 **web-review 스킬로 검수**하고 결과를 보고한다. 검수 없이 "완료"라고 하지 않는다.
- 검수에 합격하면 **dev-docs 스킬로 개발 문서**(API 연동·흐름도·구조·데이터)를 만들거나 고친다. 이미 문서가 있으면 코드를 바꿀 때 해당 문서도 같은 커밋에서 고친다.
- 운영(prod) 배포는 사람이 승인해야 한다. 자동으로 운영에 배포하지 않는다.
