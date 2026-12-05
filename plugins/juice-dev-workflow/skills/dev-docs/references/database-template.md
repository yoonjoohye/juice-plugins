# 데이터 구조 — {프로젝트명}

기준: 커밋 {해시} · {YY.MM.DD} · 마지막 마이그레이션: {alembic revision}

## 1. ERD (테이블 관계)
```mermaid
erDiagram
  users ||--o{ orders : "주문한다"
  orders ||--|{ order_items : "포함한다"
  products ||--o{ order_items : "주문된다"
  products ||--o{ product_images : "가진다"
```

## 2. 테이블
### {테이블명} — {설명}
| 컬럼 | 형식 | 필수 | 설명 |
|---|---|---|---|
| id | bigint PK | ✔ | |
| created_at / updated_at | timestamptz | ✔ | |
| deleted_at | timestamptz | | 소프트 삭제 시 |

- 인덱스: {}
- 삭제 정책: {소프트 / 완전 삭제, 연결 데이터 처리}
- 개인정보 컬럼: {있으면 표시, 보관 기간}

## 3. 이력·감사·이벤트 (data-design.md)
| 대상 | 기록 방식 | 남기는 것 | 보관 기간 |
|---|---|---|---|
| 주문 상태 | order_status_history | 이전→다음 상태, 바꾼 사람, 시각, 사유 | 영구 |
| 가격·권한 변경 | audit_logs | 누가, 언제, 이전 값→이후 값 | 5년 |
| 사용자 행동 | events (추가만) | 이벤트 이름, 가명 사용자 ID, 시각, 속성 | 상세 13개월 → 집계 |

## 4. Redis 캐시
| 키 형식 | 담는 것 | 유지 시간(TTL) | 지워지는 때 |
|---|---|---|---|
| `product:{id}` | 상품 상세 | 1시간 | 상품 수정·삭제 시 |

## 5. S3 파일
| 경로 규칙 | 용도 | 허용 형식·용량 | 지워지는 때 |
|---|---|---|---|
| `products/{product_id}/{uuid}.jpg` | 상품 사진 | jpg·png·webp / 10MB | 사진 교체·상품 삭제 시 |

- 버킷: {이름} (비공개) · 조회 URL 유효 시간: {N}분
