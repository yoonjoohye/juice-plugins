# 흐름도 — {프로젝트명}

기준: 커밋 {해시} · {YY.MM.DD}

## 1. 사용자 흐름 (화면 이동)
```mermaid
flowchart LR
  A[홈] --> B[목록] --> C[상세]
  C -->|수정| D[수정 폼] -->|저장| C
  C -->|삭제 확인| B
```
- 권한별로 다르면 비회원 / 회원 / 관리자 흐름을 나눠 그린다.

## 2. 기능별 시퀀스 (누가 누구에게 무엇을 보내는지)

### 로그인
```mermaid
sequenceDiagram
  actor U as 사용자
  participant FE as 프론트
  participant API
  participant DB
  U->>FE: 이메일·비밀번호 입력
  FE->>API: POST /auth/login
  API->>DB: 사용자 조회·비밀번호 확인
  alt 성공
    API-->>FE: 200 토큰
    FE-->>U: 메인 화면 이동
  else 실패
    API-->>FE: 401
    FE-->>U: 오류 문구
  end
```

### 사진 업로드 (S3 Presigned URL)
```mermaid
sequenceDiagram
  actor U as 사용자
  participant FE as 프론트
  participant API
  participant S3
  participant DB
  U->>FE: 사진 선택
  FE->>API: POST /uploads/presign
  API-->>FE: upload_url, key
  FE->>S3: PUT upload_url (직접 업로드)
  FE->>API: POST /items (key 포함)
  API->>DB: 저장
  API-->>FE: 201
```

### {대표 기능} 등록 → 수정 → 삭제
```mermaid
sequenceDiagram
  participant FE as 프론트
  participant API
  participant DB
  participant R as Redis
  participant S3
  FE->>API: DELETE /items/{id}
  API->>DB: 삭제(또는 deleted_at 기록)
  API->>S3: 연결 파일 삭제
  API->>R: 관련 캐시 삭제
  API-->>FE: 204
```

## 3. 데이터 변경 시 연쇄 처리 (실제 구현 기준)
| 동작 | 바뀌는 곳 | 함께 처리되는 것 | 코드 위치 |
|---|---|---|---|
| 상품 가격 수정 | products | 목록 캐시 삭제, 지난 주문 가격 유지 | services/product.py |

## 4. 상태 변화 (주문·신청 등 상태가 있을 때)
```mermaid
stateDiagram-v2
  [*] --> 접수
  접수 --> 처리중
  처리중 --> 완료
  접수 --> 취소
```
