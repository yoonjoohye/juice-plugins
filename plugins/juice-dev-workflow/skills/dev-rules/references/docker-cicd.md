# Docker와 GitHub Actions

## docker-compose.yml (기본 틀)
```yaml
services:
  db:
    image: postgres:{RDS와 같은 메이저}   # code-quality.md 버전 선택 원칙 (LTS 우선, 없으면 최신 안정)
    environment:
      POSTGRES_DB: app
      POSTGRES_USER: app
      POSTGRES_PASSWORD: ${POSTGRES_PASSWORD}
    ports: ["5432:5432"]
    volumes: [pgdata:/var/lib/postgresql/data]
  redis:
    image: redis:{ElastiCache와 같은 메이저}
    ports: ["6379:6379"]
  minio:            # 로컬용 S3
    image: minio/minio
    command: server /data --console-address ":9001"
    ports: ["9000:9000", "9001:9001"]
  backend:
    build: ./backend
    env_file: .env
    depends_on: [db, redis, minio]
    ports: ["8000:8000"]
  frontend:
    build: ./frontend
    depends_on: [backend]
    ports: ["3000:3000"]
volumes:
  pgdata:
```

## Redis 사용 규칙
- 용도: 자주 읽는 데이터 캐시, 세션, 요청 횟수 제한(폼 스팸 방지)
- 캐시 키 이름: `{도메인}:{종류}:{id}` 예) `product:detail:12`
- 모든 캐시에 만료 시간(TTL) 설정 (기본 10분)
- 데이터 변경 시 `data-flow.md`의 "캐시 무효화 목록"대로 삭제
- 운영 ElastiCache는 월 비용이 발생하므로 트래픽이 늘었을 때 사용자 승인 후 추가. 그 전에는 캐시 없이도 동작하도록 작성.

## GitHub Actions
```
push / PR → ci.yml: 린트 + 테스트 (실패 시 중단)
main 병합 → deploy.yml: 이미지 빌드 → ECR 업로드 → dev 자동 배포
           → prod 배포는 GitHub Environment "production" 승인자 승인 후
```

### ci.yml 예시
```yaml
name: CI
on: [push, pull_request]
jobs:
  backend:
    runs-on: ubuntu-24.04   # Ubuntu LTS 고정 (latest 금지)
    services:
      postgres:
        image: postgres:{RDS와 같은 메이저}   # code-quality.md 버전 선택 원칙 (LTS 우선, 없으면 최신 안정)
        env: { POSTGRES_PASSWORD: test, POSTGRES_DB: test }
        ports: ["5432:5432"]
      redis:
        image: redis:{ElastiCache와 같은 메이저}
        ports: ["6379:6379"]
    steps:
      # 액션 버전도 최신 안정 메이저로 (Dependabot github-actions가 갱신)
      - uses: actions/checkout@v4
      - uses: actions/setup-python@v5
        with: { python-version-file: backend/.python-version }
      - run: pip install -e "backend[dev]" pip-audit
      - run: cd backend && ruff check . && ruff format --check . && mypy app && pytest -W error::DeprecationWarning && pip-audit
  frontend:
    runs-on: ubuntu-24.04   # Ubuntu LTS 고정 (latest 금지)
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-node@v4
        with: { node-version-file: frontend/.nvmrc }   # Node 버전은 .nvmrc 한 곳에서 관리 (Active LTS 숫자, 예: 26)
      - run: cd frontend && npm ci && npx tsc --noEmit && npx eslint . --max-warnings 0 && npm audit --audit-level=high && npm test && npm run build
```

### 배포 원칙
- AWS 인증은 **OIDC 역할(AssumeRole)** 사용. 액세스 키를 GitHub Secrets에 저장하지 않는다.
- prod job에는 `environment: production` 지정 → 저장소 설정에서 승인자 지정.
- 배포 후 헬스체크(`GET /health`) 실패 시 이전 버전으로 롤백.
