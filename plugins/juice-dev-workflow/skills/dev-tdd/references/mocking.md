# 가짜(mock)로 바꿀 곳

**시스템 바깥 경계에서만** 가짜를 쓴다.

| 대상 | 방법 |
|---|---|
| S3 | `moto`(Python) 또는 LocalStack 컨테이너 |
| 이메일·문자·알림톡·결제 등 외부 API | 우리 쪽 어댑터를 주입받게 만들고, 테스트에서는 메모리 어댑터 |
| 시간·난수 | 시간 함수를 주입하거나 `freezegun`, `vi.useFakeTimers()` |
| 프론트에서 부르는 우리 API | MSW (응답 형식은 openapi에서 생성한 타입을 따른다) |

가짜로 바꾸지 않는다
- **PostgreSQL·Redis** → docker의 테스트용 실제 서버(테스트마다 트랜잭션 롤백 또는 테이블 비우기)
- 우리가 만든 모듈·서비스·내부 함수 → 실제 코드로

## 바꾸기 쉽게 설계하기

**1. 바깥 의존성은 받아서 쓴다 (주입)**
```python
# 좋음: 테스트에서 메모리 어댑터를 넣을 수 있다
class OrderService:
    def __init__(self, notifier: Notifier) -> None:
        self._notifier = notifier

# 나쁨: 안에서 직접 만든다
class OrderService:
    def __init__(self) -> None:
        self._notifier = KakaoNotifier(os.environ["KAKAO_KEY"])
```
FastAPI에서는 `Depends`로 주입하고, 테스트에서 `app.dependency_overrides`로 바꾼다.

**2. 범용 요청 함수 대신 기능별 함수**
```ts
// 좋음: 기능마다 함수 → 가짜도 기능마다 한 모양
export const productApi = {
  list: (params: ListParams) => client.GET("/api/v1/products", { params: { query: params } }),
  update: (id: number, body: ProductUpdate) => client.PATCH("/api/v1/products/{id}", { params: { path: { id } }, body }),
};

// 나쁨: 하나의 fetch에 조건문 → 가짜에도 조건문이 생김
export const api = { request: (url: string, options: RequestInit) => fetch(url, options) };
```
