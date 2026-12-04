#!/usr/bin/env bash
# 품질 검사: LTS · 타입 · any 금지 · 린트 · 레거시 · 버전 · 보안
# 사용: bash quality_check.sh [프로젝트 루트] (기본: 현재 폴더)
# 결과: 항목별 통과/실패 표, 실패가 있으면 종료 코드 1
set -uo pipefail

ROOT="${1:-.}"
FE="$ROOT/frontend"
BE="$ROOT/backend"
FAIL=0
RESULTS=()

run() { # run "이름" 폴더 명령...
  local name="$1" dir="$2"; shift 2
  echo "━━ $name"
  if (cd "$dir" && "$@"); then RESULTS+=("✅ $name"); else RESULTS+=("❌ $name"); FAIL=1; fi
}

zero_hits() { # zero_hits "이름" 폴더 정규식 [glob...]
  local name="$1" dir="$2" pattern="$3"; shift 3
  local includes=()
  for g in "$@"; do includes+=(--include="$g"); done
  echo "━━ $name"
  local hits
  hits=$(grep -rnE "$pattern" "$dir" "${includes[@]}" \
    --exclude-dir=node_modules --exclude-dir=.next --exclude-dir=dist --exclude-dir=.venv \
    --exclude-dir=alembic --exclude="*.d.ts" 2>/dev/null || true)
  if [ -z "$hits" ]; then RESULTS+=("✅ $name"); else echo "$hits"; RESULTS+=("❌ $name ($(echo "$hits" | wc -l | tr -d ' ')건)"); FAIL=1; fi
}

# ── 버전 확인: LTS 우선, 없으면 최신 안정 (인터넷 필요) ─────────────────────────────
check_lts() {
  echo "━━ 런타임 버전 확인 (LTS 우선, 없으면 최신 안정)"
  local today; today=$(date +%Y-%m-%d)
  if [ -f "$FE/.nvmrc" ]; then
    local want; want=$(tr -d ' v\n' < "$FE/.nvmrc" | cut -d. -f1)
    local status
    status=$(curl -fsS --max-time 10 https://endoflife.date/api/nodejs.json 2>/dev/null | python3 -I -c "
import json,sys
d=json.load(sys.stdin); t=sys.argv[1]; w=sys.argv[2]
active=max((int(r['cycle']) for r in d if r.get('lts') and str(r.get('support',''))>t), default=0)
me=next((r for r in d if r['cycle']==w), None)
if me is None: print('unknown', active)
elif int(w)==active: print('active', active)
elif me.get('lts') and str(me.get('eol',''))>t: print('maint', active)
else: print('bad', active)" "$today" "$want" 2>/dev/null)
    case "${status%% *}" in
      active) RESULTS+=("✅ Node $want = Active LTS") ;;
      maint)  RESULTS+=("⚠️ Node $want = Maintenance LTS — Active LTS ${status##* }로 업그레이드 권장") ;;
      bad)    RESULTS+=("❌ Node $want 는 LTS가 아니거나 지원 종료 — Active LTS ${status##* } 사용"); FAIL=1 ;;
      *)      RESULTS+=("⚠️ Node LTS 확인 못 함(인터넷 또는 .nvmrc 형식)") ;;
    esac
  elif [ -d "$FE" ]; then RESULTS+=("❌ frontend/.nvmrc 없음 (Node 버전 고정 필요)"); FAIL=1; fi
  if [ -f "$BE/.python-version" ]; then
    local py; py=$(cut -d. -f1,2 < "$BE/.python-version" | tr -d ' \n')
    local pstat
    pstat=$(curl -fsS --max-time 10 https://endoflife.date/api/python.json 2>/dev/null | python3 -I -c "
import json,sys
d=json.load(sys.stdin); t=sys.argv[1]; w=sys.argv[2]
key=lambda c: tuple(int(x) for x in c.split('.'))
stable=[r for r in d if str(r.get('releaseDate',''))<=t]
newest=max((r['cycle'] for r in stable), key=key)
me=next((r for r in d if r['cycle']==w), None)
if me is None: print('unknown', newest)
elif w==newest: print('latest', newest)
elif str(me.get('support',''))>t: print('older', newest)
else: print('bad', newest)" "$today" "$py" 2>/dev/null)
    case "${pstat%% *}" in
      latest) RESULTS+=("✅ Python $py = 최신 안정 버전") ;;
      older)  RESULTS+=("⚠️ Python $py — 최신 안정 ${pstat##* } 있음 (라이브러리 미지원 등 이유가 있으면 유지, 문서에 기록)") ;;
      bad)    RESULTS+=("❌ Python $py 버그 수정 지원 종료 — 최신 안정 ${pstat##* } 사용"); FAIL=1 ;;
      *)      RESULTS+=("⚠️ Python 버전 확인 못 함(인터넷 또는 .python-version 형식)") ;;
    esac
  elif [ -d "$BE" ]; then RESULTS+=("❌ backend/.python-version 없음 (Python 버전 고정 필요)"); FAIL=1; fi
  local floating
  floating=$(grep -rnE "runs-on:[[:space:]]*ubuntu-latest|image:[[:space:]]*[a-z/]+(:latest)?[[:space:]]*$|FROM[[:space:]]+[a-z/]+(:latest)?[[:space:]]*$" \
    "$ROOT/.github" "$ROOT/docker-compose.yml" "$ROOT/compose.yml" "$FE/Dockerfile" "$BE/Dockerfile" 2>/dev/null || true)
  if [ -z "$floating" ]; then RESULTS+=("✅ 이미지·러너 버전 고정")
  else echo "$floating"; RESULTS+=("❌ latest/태그 없는 이미지·러너 ($(echo "$floating" | wc -l | tr -d ' ')건)"); FAIL=1; fi
}
check_lts

if [ -d "$FE" ]; then
  zero_hits "TS any 금지" "$FE/src" ':[[:space:]]*any\b|<any>|as any\b|any\[\]|Array<any>|Record<[^>]*any>' "*.ts" "*.tsx"
  zero_hits "TS 타입 무시 금지(@ts-ignore/@ts-nocheck)" "$FE/src" '@ts-ignore|@ts-nocheck' "*.ts" "*.tsx"
  zero_hits "TS non-null(!) 금지" "$FE/src" '[]A-Za-z0-9_)]!(\.|\[|\))' "*.ts" "*.tsx"
  # 타입 단언(as X)은 import 별칭과 구분이 어려워 ESLint consistent-type-assertions로 검사한다
  zero_hits "console.log 금지" "$FE/src" 'console\.log\(' "*.ts" "*.tsx"
  zero_hits "레거시 React/Next 패턴" "$FE/src" 'extends (React\.)?(Pure)?Component\b|\.defaultProps[[:space:]]*=|findDOMNode|next/legacy/image|getInitialProps|from ["'"'"']moment["'"'"']' "*.ts" "*.tsx"
  run "TS 타입 검사(tsc)" "$FE" npx --no-install tsc --noEmit
  run "ESLint(경고 0)" "$FE" npx --no-install eslint . --max-warnings 0
  run "npm 보안 취약점(high 이상)" "$FE" npm audit --audit-level=high
  echo "━━ npm 오래된 의존성 (참고)"; ( cd "$FE" && npm outdated || true )
  [ -f "$FE/package-lock.json" ] && RESULTS+=("✅ package-lock.json 있음") || { RESULTS+=("❌ package-lock.json 없음"); FAIL=1; }
fi

if [ -d "$BE" ]; then
  zero_hits "Python Any 금지" "$BE/app" '\bAny\b' "*.py"
  zero_hits "Python 이유 없는 type: ignore 금지" "$BE/app" '# type: ignore($|[^\[])' "*.py"
  zero_hits "print 금지" "$BE/app" '^[[:space:]]*print\(' "*.py"
  zero_hits "레거시 Pydantic v1/SQLAlchemy 1.x/FastAPI" "$BE/app" '@validator\b|@root_validator|class Config:|\.parse_obj\(|\.dict\(\)|session\.query\(|declarative_base\(|on_event\(|utcnow\(\)|from typing import .*\b(List|Dict|Optional|Union)\b' "*.py"
  run "Ruff 린트" "$BE" ruff check .
  run "Ruff 포맷" "$BE" ruff format --check .
  run "mypy strict" "$BE" mypy app
  run "pytest (Deprecation 경고=오류)" "$BE" pytest -q -W error::DeprecationWarning
  if command -v pip-audit >/dev/null; then run "pip 보안 취약점" "$BE" pip-audit; else RESULTS+=("⚠️ pip-audit 미설치 — 보안 검사 못 함"); fi
fi

echo; echo "━━━━━━━━ 품질 검사 결과 ━━━━━━━━"
printf '%s\n' "${RESULTS[@]}"
[ $FAIL -eq 0 ] && echo "종합: 통과" || echo "종합: 실패 — ❌ 항목을 모두 고쳐야 완료입니다"
exit $FAIL
