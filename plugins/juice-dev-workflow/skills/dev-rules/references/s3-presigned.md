# S3 이미지 업로드 (Presigned URL)

## 원칙
- S3 버킷은 **퍼블릭 액세스 차단**. 업로드·조회 모두 Presigned URL로만.
- 서버는 파일 내용을 받지 않는다(프론트가 S3에 직접 업로드).
- DB에는 URL이 아니라 **`s3_key`만** 저장한다(URL은 매번 발급).

## 흐름
```
1. 프론트 → POST /api/v1/uploads/presign {filename, content_type, size}
   API: 형식(jpg/png/webp)·용량(기본 10MB) 검사 → key 생성(uploads/{yyyy}/{mm}/{uuid}.{ext})
   → PUT용 Presigned URL(유효 5분) + key 반환
2. 프론트 → S3에 PUT (Content-Type 일치)
3. 프론트 → POST /api/v1/products/{id}/images {s3_key}
   API: S3 head_object로 실제 업로드 확인 → DB 저장 → 관련 캐시 삭제
4. 조회: API가 GET용 Presigned URL(유효 1시간)을 만들어 응답에 포함
5. 삭제·교체: DB 삭제와 함께 S3 delete_object → 관련 캐시 삭제
```

## 구멍 방지
- 3번을 하지 않고 이탈한 **고아 파일**: `uploads/` 경로에 S3 수명 주기 규칙(예: 태그 없는 임시 파일 1일 후 삭제) 또는 주기적 정리 작업
- 여러 장: `sort_order` 컬럼, 순서 변경 API
- 대표 이미지 삭제 시 다음 이미지를 대표로 지정
- S3 CORS: 허용 Origin을 서비스 도메인으로 제한, 메서드 PUT/GET

## FastAPI 예시
```python
# app/services/storage.py
import uuid, boto3
from datetime import datetime
from app.core.config import settings

s3 = boto3.client("s3", region_name=settings.AWS_REGION)
ALLOWED = {"image/jpeg": "jpg", "image/png": "png", "image/webp": "webp"}
MAX_SIZE = 10 * 1024 * 1024

def create_upload_url(content_type: str, size: int) -> dict:
    if content_type not in ALLOWED:
        raise ValueError("허용되지 않는 파일 형식입니다")
    if size > MAX_SIZE:
        raise ValueError("파일 용량은 10MB 이하여야 합니다")
    now = datetime.utcnow()
    key = f"uploads/{now:%Y/%m}/{uuid.uuid4()}.{ALLOWED[content_type]}"
    url = s3.generate_presigned_url(
        "put_object",
        Params={"Bucket": settings.S3_BUCKET, "Key": key, "ContentType": content_type},
        ExpiresIn=300,
    )
    return {"upload_url": url, "s3_key": key}

def create_view_url(key: str) -> str:
    return s3.generate_presigned_url(
        "get_object", Params={"Bucket": settings.S3_BUCKET, "Key": key}, ExpiresIn=3600
    )

def delete_file(key: str) -> None:
    s3.delete_object(Bucket=settings.S3_BUCKET, Key=key)
```

## 로컬 개발
- docker-compose에 MinIO(S3 호환)를 두고 `S3_ENDPOINT_URL`로 전환하거나, dev 전용 버킷 사용.
