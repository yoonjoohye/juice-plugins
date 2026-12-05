# 좋은 테스트 / 나쁜 테스트

## 좋은 테스트: 공개된 입구로 동작 확인

```python
# 좋음: API로 만들고 API로 확인한다
async def test_created_product_appears_in_list(client, admin_headers):
    res = await client.post("/api/v1/products", json={"name": "유인 트랩", "price": 39000}, headers=admin_headers)
    assert res.status_code == 201

    listing = await client.get("/api/v1/products")
    assert [p["name"] for p in listing.json()["items"]] == ["유인 트랩"]
```

```tsx
// 좋음: 사용자가 보는 것으로 확인한다
test("가격을 비우고 저장하면 오류 문구가 보인다", async () => {
  render(<ProductForm />);
  await userEvent.clear(screen.getByLabelText("가격 *"));
  await userEvent.click(screen.getByRole("button", { name: "저장" }));
  expect(screen.getByText("가격을 입력해주세요.")).toBeInTheDocument();
});
```

특징
- 호출하는 쪽·사용자가 신경 쓰는 동작을 확인
- 공개된 입구만 사용 → 내부를 바꿔도 살아남음
- 이름이 "어떻게"가 아니라 "무엇"을 말함
- 테스트 하나에 확인하려는 동작 하나

## 나쁜 테스트

```python
# 나쁨: 내부 함수 호출을 확인한다 (구현이 바뀌면 깨짐)
async def test_update_calls_repository(mocker, client):
    spy = mocker.patch("app.services.product.repository.update")
    await client.patch("/api/v1/products/1", json={"price": 1000})
    spy.assert_called_once()

# 나쁨: API로 저장하고 DB를 직접 조회해 확인한다 (뒷길)
async def test_create_saves_row(client, db):
    await client.post("/api/v1/products", json={"name": "A", "price": 1})
    row = await db.scalar(select(Product).where(Product.name == "A"))
    assert row is not None
# 좋음: GET /products/{id} 로 확인
```

```ts
// 나쁨: 기대값을 구현과 같은 방식으로 계산 → 항상 통과
test("합계", () => {
  const items = [{ price: 10 }, { price: 5 }];
  expect(total(items)).toBe(items.reduce((s, i) => s + i.price, 0));
});
// 좋음: 독립된 숫자
test("합계", () => {
  expect(total([{ price: 10 }, { price: 5 }])).toBe(15);
});
```

위험 신호
- 내부 모듈을 가짜로 바꿈 · 비공개 함수 테스트 · 호출 횟수/순서 확인
- 동작은 그대로인데 리팩터링하면 깨짐
- 이름이 "어떻게"를 설명함
- 입구 대신 DB·파일을 직접 열어 확인

## 연쇄 처리(부수 효과) 예외
S3 삭제·캐시 삭제처럼 API로 확인할 길이 없는 data-flow 처리는 바깥 저장소를 확인한다. 이름에 드러낸다.
```python
async def test_side_effect_deleting_product_removes_s3_images(client, admin_headers, s3):
    ...
    assert s3_object_exists(s3, key) is False
```
