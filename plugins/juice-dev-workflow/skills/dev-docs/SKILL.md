---
name: dev-docs
description: >
  This skill should be used after development and web-review are done, to document what was
  actually built: "문서화해줘", "개발 문서 만들어줘", "API 문서", "연동 문서", "구조 설명 문서",
  "인수인계 문서", "/dev-docs", or when code changed and docs must be updated. It reads the real
  code and running API (FastAPI OpenAPI), then writes the API integration guide, flow diagrams
  (user flow, sequence diagrams), system architecture, database/cache/S3 structure, a
  run/deploy guide, a plain-language service guide and changelog for non-developers,
  and lists anything that differs from the approved spec. Also use for "서비스 설명서",
  "업데이트 내역", "릴리스 노트", "서비스 소개 문서".
metadata:
  version: "0.1.0"
---

# 개발 문서화 (dev-docs)

원칙: **기획서가 아니라 실제 코드와 실행 결과를 보고 쓴다.**
기획(`docs/spec.md`, `docs/data-flow.md`)과 다르게 만들어진 부분은 숨기지 않고 "기획과 다른 점"에 적는다.

## 위치

```
… → 개발(dev-rules) → /web-review 합격(🔴 0개) → /dev-docs → 👤 PM 확인 → 운영 배포
```
- web-review에서 🔴가 남아 있으면 먼저 고치도록 안내한다(문서화는 진행 가능하지만 "검수 미완료"라고 표시).
- 이후 코드가 바뀌면 **바뀐 부분의 문서도 같은 커밋에서** 고친다.

## 만드는 문서

| 파일 | 내용 | 양식 |
|---|---|---|
| `docs/README.md` | 문서 목차, 한 줄 소개, 문서 기준(커밋·날짜) | 아래 "목차" |
| `docs/architecture.md` | 시스템 구성도, 기술 스택, 폴더 구조, 환경(dev/prod), 환경변수, 실행·배포·롤백 | `references/architecture-template.md` |
| `docs/api.md` | API 연동 문서: 공통 규칙, 인증, 오류 형식, 엔드포인트별 요청·응답 예시 | `references/api-template.md` |
| `docs/openapi.json` | FastAPI가 만든 API 명세 원본(자동 추출) | 1단계 |
| `docs/flows.md` | 사용자 흐름도, 주요 기능 시퀀스 다이어그램, 데이터 변경 시 연쇄 처리 | `references/flows-template.md` |
| `docs/database.md` | ERD, 테이블 설명, Redis 키 목록, S3 경로 규칙 | `references/database-template.md` |
| `docs/service-guide.md` | **서비스 설명서** (비개발자용): 소개, 주요 기능, 사용 방법(스크린샷), 관리자 기능, 정책, FAQ, 최근 업데이트 | `references/service-guide-template.md` |
| `docs/CHANGELOG.md` | **업데이트 내역** (비개발자용): 버전별 새 기능·바뀐 점·고친 문제·주의 | `references/changelog-template.md` |

다이어그램은 모두 **Mermaid**로 쓴다(GitHub에서 바로 그림으로 보인다).

읽는 사람이 다르다: architecture·api·flows·database는 **개발자**, service-guide·CHANGELOG는 **PM·운영자·고객사**가 읽는다. 뒤의 두 문서에는 기술 용어(API, DB, 캐시 등)를 쓰지 않는다.

## 1단계. 실제 구현 모으기
1. **API 명세 추출** — 서버를 띄워 받거나, 코드에서 바로 뽑는다:
   ```bash
   curl -s http://localhost:8000/openapi.json -o docs/openapi.json
   # 서버를 못 띄우면
   cd backend && python -c "import json; from app.main import app; print(json.dumps(app.openapi(), ensure_ascii=False, indent=2))" > ../docs/openapi.json
   ```
2. 코드에서 읽는다:
   - `backend/app/routers/`(엔드포인트·권한), `schemas/`(요청·응답·검사 규칙), `services/`(S3·Redis 처리), `models/`·`alembic/`(테이블·관계)
   - `frontend/src/api/`(화면이 부르는 API), `pages|app/`(화면 목록·이동)
   - `docker-compose.yml`, `.env.example`, `.github/workflows/`, 인프라 설정
3. 기획 문서(`plan.md`, `spec.md`, `data-flow.md`, `decisions.md`, `glossary.md`, 있으면 `ui-design.md`)와 최신 검수 보고서(`docs/reviews/`)를 읽는다.

## 2단계. 문서 쓰기
양식대로 쓰고, 아래를 지킨다.
- **API 문서는 openapi.json의 모든 엔드포인트를 빠짐없이** 적는다. 엔드포인트마다:
  메서드·경로, 설명, 권한(비회원/회원/작성자/관리자), 요청(경로·쿼리·본문 필드 표: 이름·형식·필수·규칙), 응답 예시(성공), 오류(코드·언제), **부수 효과**(캐시 삭제·S3 삭제·알림 등), 이 API를 부르는 화면
- 예시 값은 **가짜 데이터**만 쓴다(`홍길동`, `user@example.com`, `010-0000-0000`). 실제 개인정보·토큰·비밀번호·계좌번호를 넣지 않는다.
- 환경변수는 **이름과 용도만** 적고 값은 쓰지 않는다(`.env.example` 기준).
- 시퀀스 다이어그램은 최소 **로그인(인증)**, **파일 업로드(S3 Presigned URL)**, **대표 등록→수정→삭제** 흐름을 그린다(해당 기능이 있을 때).
- 용어는 `glossary.md`의 말을 쓴다(서비스 설명서는 한글 용어, 개발 문서는 코드 이름을 괄호로 함께).
- 글은 짧게, 표 위주. 전문 용어는 처음 나올 때 괄호로 풀어쓴다.

### 서비스 설명서·업데이트 내역
- **처음 완성**(첫 배포 전): service-guide.md를 처음부터 만들고, CHANGELOG.md에 `v1.0.0 첫 공개`를 쓴다.
- **업데이트**(기능 추가·수정 후): 지난 버전 이후 바뀐 것을 모아 CHANGELOG.md 맨 위에 새 버전을 추가하고, service-guide.md에서 **바뀐 기능의 설명·스크린샷만** 고친 뒤 "최근 업데이트"를 갱신한다.
  - 바뀐 것 찾기: `git log --oneline {지난 버전 태그 또는 커밋}..HEAD`, spec.md 승인 기록, plan.md 변경 이력, 최근 검수 보고서
  - 버전 번호: 새 기능 → 두 번째 자리(1.1.0), 문제 수정만 → 세 번째 자리(1.0.1), 사용 방법이 크게 바뀌면 첫 자리(2.0.0)
- 기능 설명은 기획서가 아니라 **실제로 동작하는 화면 기준**으로 쓴다. 스크린샷은 web-review가 찍은 `docs/reviews/YYMMDD/`를 쓰고, 개인정보가 보이면 가린 것만 쓴다.
- 제품 효능·성능 수치(예: 포획률, 처리 속도)는 **근거 자료가 있을 때만** 쓰고 출처를 단다.
- 외부(고객사·투자사)에 보낼 판이 필요하면 사용자가 원할 때 docx/pdf 스킬로 변환한다. 외부 발송은 담당자 승인 후에 한다.

## 3단계. 대조 검사
문서를 저장하기 전에 확인하고, 결과를 `docs/README.md`의 "검사 결과"에 적는다.
- [ ] openapi.json 엔드포인트 수 = api.md 엔드포인트 수
- [ ] `frontend/src/api/`가 부르는 API가 모두 api.md에 있음 (없는 API를 부르는 화면이 없는지)
- [ ] models의 테이블 수 = database.md 테이블 수, 코드의 Redis 키·S3 경로가 모두 표에 있음
- [ ] `.env.example`의 변수가 모두 architecture.md에 있음
- [ ] Mermaid가 그려지는지: GitHub 미리보기 또는 HTML로 열어 확인 (문법 오류 0)
- [ ] 비밀 정보·실제 개인정보 없음 (`grep -iE "password|secret|AKIA|token"`으로 확인 후 예시 값인지 검토)
- [ ] service-guide.md의 기능 목록이 실제 화면과 일치 (없는 기능을 설명하지 않음), CHANGELOG 최신 버전이 이번 변경을 모두 포함
- [ ] **기획과 다른 점**: spec의 완성 기준·CRUD 표·data-flow 처리 방법과 실제 구현이 다른 곳을 모두 적음

## 4단계. 보고
문서는 Git에 커밋할 수 있게 `docs/`에 둔다(커밋은 사용자가 요청할 때). 채팅에 요약한다.

```
[개발 문서화] 프로젝트명 (기준 커밋 abc1234 · YY.MM.DD)
· API N개 · 화면 N개 · 테이블 N개 · 다이어그램 N개
· 개발 문서: docs/README.md (architecture · api · flows · database)
· 서비스 설명서: docs/service-guide.md · 업데이트 내역: docs/CHANGELOG.md (v버전)

⚠️ 기획과 다른 점
1. [기능] 기획: … / 실제: … → 기획 수정 or 코드 수정 결정 필요

❓ 확인 필요
1. 코드만으로 알 수 없는 것 (예: 운영 도메인, 담당자)

👉 확인 후 수정할 부분을 알려주세요.
```

## 목차 (`docs/README.md`)

```markdown
# {프로젝트명} 개발 문서
{한 줄 소개} · 기준: 커밋 {해시} · {YY.MM.DD} · 검수: {합격/조건부/미완료} (docs/reviews/{파일})

| 문서 | 이럴 때 보세요 |
|---|---|
| [구조](architecture.md) | 전체 구성, 실행·배포 방법 |
| [API 연동](api.md) | 프론트·외부에서 API를 붙일 때 |
| [흐름도](flows.md) | 기능이 어떤 순서로 동작하는지 |
| [데이터](database.md) | 테이블·캐시·파일 저장 구조 |
| [서비스 설명서](service-guide.md) | 서비스가 무엇이고 어떻게 쓰는지 (비개발자용) |
| [업데이트 내역](CHANGELOG.md) | 버전별로 무엇이 바뀌었는지 |
| [기획서](plan.md) · [기획 명세](spec.md) · [UI 결정](ui-design.md) | 왜 이렇게 만들었는지 |

## 기획과 다른 점
## 검사 결과
```
