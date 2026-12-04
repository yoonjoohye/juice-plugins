# 시스템 구조 — {프로젝트명}

기준: 커밋 {해시} · {YY.MM.DD}

## 1. 한눈에 보기

```mermaid
flowchart LR
  U[사용자 브라우저] --> FE[프론트엔드<br/>CloudFront+S3 또는 Amplify]
  FE -->|HTTPS /api/v1| API[FastAPI<br/>ECS Fargate]
  API --> DB[(PostgreSQL<br/>RDS)]
  API --> R[(Redis<br/>캐시)]
  API -->|Presigned URL 발급| S3[(S3<br/>파일)]
  U -->|업로드·조회| S3
  GH[GitHub Actions] -->|배포| FE
  GH -->|이미지 빌드·배포| API
```

| 구성 요소 | 역할 | 기술 | 위치(dev / prod) |
|---|---|---|---|
| 프론트엔드 | 화면 | React(B2B) / Next.js(B2C) | {URL} / {URL} |
| API | 업무 처리 | FastAPI | {URL} / {URL} |
| DB | 데이터 저장 | PostgreSQL | {RDS 이름} |
| 캐시 | 자주 보는 데이터 빠르게 | Redis | {} |
| 파일 | 사진·첨부 | S3 (비공개 + Presigned URL) | {버킷 이름} |

## 2. 기술 스택
| 구분 | 사용 기술·버전 |
|---|---|
| 프론트엔드 | |
| API | |
| DB·ORM | |
| 테스트 | pytest · Vitest · Playwright |
| 배포 | Docker · GitHub Actions · AWS |

## 3. 폴더 구조
```
(실제 폴더 트리 — 주요 폴더만, 각 줄에 역할 주석)
```

## 4. 화면 목록
| 화면 | 경로(URL) | 권한 | 부르는 API |
|---|---|---|---|

## 5. 환경과 설정
| 환경 | 용도 | 배포 방법 |
|---|---|---|
| local | 개발자 PC | `docker compose up` |
| dev | 테스트 서버 | main 브랜치 푸시 시 자동 |
| prod | 운영 | 사람이 승인 후 배포 |

### 환경변수 (값은 쓰지 않는다)
| 이름 | 용도 | 필요한 곳 | 운영 보관 위치 |
|---|---|---|---|
| DATABASE_URL | DB 접속 | API | AWS Secrets Manager |

## 6. 실행·배포·되돌리기
- 로컬 실행: `cp .env.example .env` → `docker compose up -d` → {프론트 URL}, {API 문서 URL /docs}
- 테스트: `{명령}`
- DB 변경: `alembic revision --autogenerate -m "…"` → `alembic upgrade head`
- 배포: {GitHub Actions 흐름 요약}
- 되돌리기(롤백): {방법}

## 7. 외부 연동
| 서비스 | 용도 | 연결 방식 | 키 보관 |
|---|---|---|---|

## 8. 알려진 제약·주의 사항
- {예: 파일 최대 10MB, 이미지 캐시 1시간}
