# {프로젝트명} 데이터 흐름 (data-flow)

## 1. 화면 구성도
```mermaid
flowchart TD
  Home[메인] --> List[제품 목록]
  List --> Detail[제품 상세]
  Detail --> Inquiry[문의하기]
  Admin[관리자] --> ProductAdmin[제품 관리]
```

## 2. 사용자 흐름도
```mermaid
flowchart LR
  A[방문] --> B[제품 확인] --> C[문의 작성] --> D{유효성 검사}
  D -- 통과 --> E[저장 + 담당자 알림] --> F[완료 화면]
  D -- 실패 --> C
```

## 3. 데이터 흐름도 (ERD + 저장소)
```mermaid
erDiagram
  PRODUCT ||--o{ PRODUCT_IMAGE : has
  PRODUCT ||--o{ INQUIRY : about
  PRODUCT {
    int id
    string name
    int price
  }
  PRODUCT_IMAGE {
    int id
    string s3_key
    int sort_order
  }
```

## 4. 데이터 흐름 표
| 입력/변경 | 저장되는 곳 (DB·S3·Redis) | 이 데이터를 쓰는 곳 | 바뀌면 생기는 영향 | 처리 방법 |
|---|---|---|---|---|
| 제품 가격 수정 | products | 목록, 상세, 주문 내역 | 지난 주문 가격 | 주문 시점 가격을 orders에 복사 저장 |
| 제품 사진 삭제 | S3 + product_images | 목록 썸네일, OG 이미지 | 빈 이미지 | S3 객체 삭제 + 대표 이미지 재지정 + 캐시 삭제 |

## 5. CRUD 표
C=등록, R=조회, U=수정, D=삭제. **C가 있는데 U·D가 없으면 구멍.**

| 화면 \ 데이터 | 제품 | 제품 사진 | 문의 |
|---|---|---|---|
| 관리자-제품 관리 | C R U D | C R U D | |
| 제품 상세 | R | R | C |
| 관리자-문의 관리 | | | R U D |

## 6. 캐시(Redis) 무효화 목록
| 캐시 키 | 담는 데이터 | 지워야 하는 시점 |
|---|---|---|
| product:list | 제품 목록 | 제품 등록·수정·삭제 시 |
