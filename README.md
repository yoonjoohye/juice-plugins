# juice-plugins

Juice 개인 Claude Code 플러그인 모음.

## 포함된 플러그인
| 이름 | 설명 |
|---|---|
| juice-dev-workflow | 기획 점검(/plan-check) → UI/UX 결정(/ui-design, UIBowl 레퍼런스) → 티켓 개발(/dev-tickets → /dev-implement: TDD·코드 리뷰·버그 진단, 규칙 dev-rules) → 실행 기반 검수(/web-review) → 개발 문서화(/dev-docs) |

## 프로젝트에만 설치하기
적용할 프로젝트 폴더에서 Claude Code를 열고:
```
/plugin marketplace add yoonjoohye/juice-plugins
/plugin install juice-dev-workflow@juice-plugins --scope project
```

## 업데이트
```
/plugin marketplace update juice-plugins
```
