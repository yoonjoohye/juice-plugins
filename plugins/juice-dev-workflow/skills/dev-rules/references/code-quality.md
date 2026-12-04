# 코드 품질 규칙 (버전 관리 · 레거시 · 타입 · 클린 코드)

모든 항목은 **완료 전 품질 검사(`scripts/quality_check.sh`)에서 0건**이어야 한다. 예외는 사용자 승인 + 코드에 이유 주석.

---

## 1. 라이브러리 버전 관리

### 고정
- 잠금 파일 필수·커밋: 프론트 `package-lock.json`(설치는 `npm ci`), 백엔드 `uv.lock`(또는 `poetry.lock`).
- 런타임 버전 고정: `frontend/.nvmrc` + `package.json`의 `engines.node`, `backend/.python-version` + `pyproject.toml`의 `requires-python`. CI는 이 파일을 읽는다(`node-version-file`, `python-version-file`).
### 버전 선택 원칙: LTS 우선, 없으면 최신 안정 버전
설치·업그레이드·Docker 이미지·CI 모두 **LTS가 있으면 LTS**, LTS가 없으면 **최신 안정(정식) 버전**을 쓴다. 테스트판(alpha·beta·rc·canary·nightly)은 쓰지 않는다. 버전은 기억으로 정하지 않고 **설치 직전에 아래 명령으로 확인**한다.

| 대상 | 써야 하는 버전 | 확인 방법 |
|---|---|---|
| Node.js (LTS 있음) | **Active LTS** 메이저. Current·홀수 버전은 쓰지 않음. Maintenance LTS는 기존 프로젝트 유지용(업그레이드 권장) | `curl -s https://endoflife.date/api/nodejs.json` → `lts`가 날짜이고 `support`가 오늘 이후인 가장 높은 버전 |
| Python (LTS 없음) | **최신 안정 버전**. 핵심 라이브러리(FastAPI·Pydantic·SQLAlchemy·asyncpg 등)가 아직 정식 지원하지 않으면 그 바로 아래 버전을 쓰고 이유를 적는다. 버그 수정 지원이 끝난 버전은 쓰지 않음 | `curl -s https://endoflife.date/api/python.json` |
| PostgreSQL (LTS 없음) | 최신 안정 메이저 중 운영 RDS가 지원하는 가장 높은 버전(로컬 Docker도 같은 메이저) | endoflife.date/api/postgresql.json + AWS RDS 지원 버전 |
| Redis (LTS 없음) | 최신 안정 메이저 중 운영(ElastiCache)이 지원하는 버전, 로컬도 같은 메이저 | |
| CI 러너·베이스 OS (LTS 있음) | Ubuntu **LTS** 고정(`ubuntu-24.04` 등), `ubuntu-latest` 금지 | |
| 라이브러리 | LTS 라인이 있으면 LTS, 없으면 **최신 안정 버전**(`latest` dist-tag, alpha·beta·rc·canary·next 태그 금지) | `npm view <pkg> dist-tags` · `pip index versions <pkg>` |

- 버전은 메이저까지 고정한다: `.nvmrc`에 `26`처럼 숫자로 적는다(`lts/*`·`node`처럼 떠다니는 값 금지 — 빌드가 날마다 달라진다).
- Docker 이미지도 같은 버전으로 태그를 고정한다(`node:{LTS}-alpine`, `python:{버전}-slim`, `postgres:{RDS와 같은 메이저}`). `latest` 금지.
- `.nvmrc`·`engines.node`·Dockerfile·CI가 **같은 버전**인지 확인한다.
- Node는 매년 10월 새 LTS가 Active가 된다. 그 뒤 첫 개발 작업 때 업그레이드를 제안한다(임의로 올리지 않는다).

### 새 라이브러리를 넣기 전 (사용자에게 표로 보고)
| 확인 | 기준 | 확인 방법 |
|---|---|---|
| 정말 필요한가 | 표준 라이브러리·기존 의존성으로 안 되는가 | |
| 최신 안정 버전 | 그 버전으로 설치 | `npm view <pkg> version` · `pip index versions <pkg>` |
| 유지보수 | 최근 12개월 안에 릴리스, 저장소 archived 아님 | `npm view <pkg> time.modified` · GitHub |
| 지원 중단 여부 | deprecated 표시 없음 | `npm view <pkg> deprecated` · PyPI 분류(Inactive) |
| 타입 지원 | TS 타입 내장 또는 `@types/*` 있음, Python은 `py.typed` | |
| 보안 | 알려진 취약점 없음 | `npm audit` · `pip-audit` |
| 라이선스 | MIT·Apache-2.0·BSD 계열 (GPL 계열은 사용자 확인) | `npm view <pkg> license` |

> AI가 기억하는 버전은 오래됐을 수 있다. **버전·API 사용법은 반드시 명령이나 공식 문서로 확인**하고 쓴다.

### 정기 점검 (개발 시작·검수 때)
```bash
cd frontend && npm outdated && npm audit --audit-level=high
cd backend && uv pip list --outdated && pip-audit
```
- 메이저 버전이 **2개 이상 뒤처진** 의존성, EOL 런타임은 보고하고 업그레이드 계획을 묻는다(임의로 메이저 업그레이드하지 않는다).
- 저장소에 Dependabot(`.github/dependabot.yml`, npm·pip·docker·github-actions 주 1회)을 켠다.

---

## 2. 레거시 코드 금지

판별 기준: 공식 문서가 "deprecated / legacy / 권장하지 않음"이라고 한 것, 실행 시 Deprecation 경고가 나는 것, 지원 종료(EOL)된 런타임·라이브러리.

| 영역 | 레거시 (쓰지 않는다) | 대신 |
|---|---|---|
| React | 클래스 컴포넌트, 함수 컴포넌트의 `defaultProps`, `findDOMNode`, 문자열 ref, legacy context, Create React App | 함수 컴포넌트 + 훅, 기본값 매개변수, Vite |
| Next.js | 새 화면에 Pages Router, `getInitialProps`, `next/legacy/image`, App Router에서 `next/router` | App Router, 서버 컴포넌트, `next/image`, `next/navigation` |
| TS/JS | `var`, `namespace`, `enum`(새 코드), moment.js, `require`(ESM 프로젝트) | `const/let`, 모듈, 유니언 리터럴 `as const`, date-fns·dayjs·Intl, `import` |
| Pydantic | v1 API: `class Config`, `@validator`, `@root_validator`, `.dict()`, `.json()`, `parse_obj` | `model_config`, `@field_validator`, `@model_validator`, `model_dump()`, `model_dump_json()`, `model_validate()` |
| SQLAlchemy | 1.x 방식 `session.query(...)`, `declarative_base()` | 2.0 `select()` + `session.execute/scalars`, `DeclarativeBase` + `Mapped[]` |
| FastAPI | `@app.on_event("startup")` | `lifespan` |
| Python | `typing.List/Dict/Optional/Union`, `datetime.utcnow()`, `%`·`.format()` 문자열 | `list/dict`, `X \| None`, `datetime.now(UTC)`, f-string |

검사:
- 백엔드 테스트는 경고를 오류로: `pytest -W error::DeprecationWarning`(외부 라이브러리 경고는 `filterwarnings`로 해당 패키지만 예외 처리하고 보고).
- 프론트는 빌드·테스트 출력의 deprecated 경고를 0건으로 유지.
- Ruff `UP`(pyupgrade) 규칙으로 옛 문법 자동 탐지.

---

## 3. 타입 — `any` 금지

### TypeScript
`tsconfig.json`:
```json
{
  "compilerOptions": {
    "strict": true,
    "noUncheckedIndexedAccess": true,
    "noImplicitOverride": true,
    "noFallthroughCasesInSwitch": true,
    "exactOptionalPropertyTypes": true,
    "useUnknownInCatchVariables": true
  }
}
```
`eslint.config.js` (typescript-eslint `strictTypeChecked` + 아래 규칙은 **error**):
```js
rules: {
  "@typescript-eslint/no-explicit-any": "error",
  "@typescript-eslint/no-unsafe-assignment": "error",
  "@typescript-eslint/no-unsafe-member-access": "error",
  "@typescript-eslint/no-unsafe-call": "error",
  "@typescript-eslint/no-unsafe-return": "error",
  "@typescript-eslint/no-unsafe-argument": "error",
  "@typescript-eslint/no-non-null-assertion": "error",
  "@typescript-eslint/consistent-type-assertions": ["error", { assertionStyle: "never" }],
  "@typescript-eslint/ban-ts-comment": ["error", { "ts-expect-error": "allow-with-description" }],
  "@typescript-eslint/explicit-module-boundary-types": "error"
}
```
- 금지: `any`, `as any`, `<any>`, `@ts-ignore`, `@ts-nocheck`, `!`(non-null), 타입 단언 `as X`(`as const`만 허용).
- 모르는 값은 `unknown` + 타입 가드. **외부 입력(API 응답·폼·localStorage·URL)은 zod로 검사**한 뒤 쓴다.
- API 타입은 손으로 쓰지 않고 **`docs/openapi.json`에서 생성**한다: `npx openapi-typescript ../docs/openapi.json -o src/api/schema.d.ts`. 백엔드가 바뀌면 다시 생성해 타입 오류로 차이를 잡는다.

### Python
`pyproject.toml`:
```toml
[tool.mypy]
strict = true
disallow_any_explicit = true
disallow_any_generics = true
warn_unreachable = true
plugins = ["pydantic.mypy"]

[tool.ruff]
target-version = "py3XX"   # requires-python(버전 선택 원칙으로 정한 Python 버전)과 맞춘다
[tool.ruff.lint]
select = ["E","F","W","I","N","UP","B","SIM","C90","ANN","RUF","PL","PT","RET","ARG","ERA","T20"]
[tool.ruff.lint.mccabe]
max-complexity = 10
```
- 금지: `Any`, 타입 힌트 없는 함수, 코드 없는 `# type: ignore`. 불가피하면 `# type: ignore[코드]  # 이유` + 사용자 승인.
- 요청·응답은 Pydantic 모델, 내부 구조는 `dataclass`·`TypedDict`. `dict[str, Any]`로 넘기지 않는다.

---

## 4. 클린 코드 · 가독성 · 일관성

### 일관성이 1순위
- 새 코드를 쓰기 전에 **같은 종류의 기존 코드를 먼저 읽고 같은 방식**으로 쓴다(폴더 위치, 이름, 오류 처리, 응답 형식, 컴포넌트 구조).
- 기존 방식이 이 규칙과 다르면 섞지 말고 사용자에게 어느 쪽으로 맞출지 묻는다.
- 포맷은 도구가 정한다: Prettier, `ruff format`. 수동으로 다르게 맞추지 않는다.

### 크기 기준 (넘으면 나눈다)
| 대상 | 기준 |
|---|---|
| 함수 | 40줄 이하, 한 가지 일, 매개변수 4개 이하(넘으면 객체로) |
| 파일 | 300줄 이하 |
| React 컴포넌트 | 150줄 이하, 데이터 가져오기는 훅으로 분리 |
| 중첩 | if·for 3단계 이하 → 조기 반환(early return) |
| 복잡도 | 함수당 10 이하 (ruff C90, eslint `complexity`) |

### 이름
- 무엇인지 드러나게: `data`, `info`, `temp`, `handle2`, `flag` 금지 → `productList`, `isSubmitting`
- 불리언은 `is/has/can/should`, 함수는 동사로 시작(`fetchProducts`, `create_order`)
- 약어 금지(통용되는 `id`, `url`, `api` 제외). 같은 개념은 프로젝트 전체에서 **같은 단어**(예: product와 item을 섞지 않음)

### 구조
- 백엔드 계층: router(입출력만) → service(업무 규칙, S3·캐시 처리) → model. router에 업무 로직·쿼리 금지.
- 프론트: 화면(page) → 컴포넌트(UI만) / 훅(데이터·상태) / `api/`(호출). 컴포넌트 안에서 `fetch` 직접 호출 금지.
- 매직 넘버·문자열 금지 → 이름 있는 상수(`MAX_IMAGE_COUNT = 5`)
- 같은 코드가 **3번** 나오면 함수로 뺀다(2번까지는 두는 것이 더 읽기 쉬울 수 있다).
- 오류는 삼키지 않는다: 빈 `catch`/`except: pass` 금지. 사용자에게 보일 문구와 로그를 구분.

### 남기지 않는 것
- 주석 처리된 코드, `console.log`·`print`(로거 사용), 쓰지 않는 import·변수·파일, TODO(남기려면 이슈 번호와 함께)
- 주석은 "무엇"이 아니라 **"왜"**를 쓴다.
