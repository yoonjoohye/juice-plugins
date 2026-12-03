"""기본 화면 검사: PC/모바일 스크린샷, 콘솔 에러, 실패한 요청, 깨진 이미지.

사용법:
  python3 smoke_check.py <기본 URL> [경로 ...] [--out 폴더]
  예) python3 smoke_check.py http://localhost:3000 / /products --out docs/reviews/261203
"""
import argparse
import json
from pathlib import Path

from playwright.sync_api import sync_playwright

VIEWPORTS = {"pc": {"width": 1440, "height": 900}, "mobile": {"width": 390, "height": 844}}


def check(base: str, paths: list[str], out: Path) -> dict:
    out.mkdir(parents=True, exist_ok=True)
    report = {}
    with sync_playwright() as p:
        browser = p.chromium.launch()
        for path in paths:
            url = base.rstrip("/") + "/" + path.lstrip("/")
            name = path.strip("/").replace("/", "_") or "home"
            page_result = {}
            for vp_name, vp in VIEWPORTS.items():
                page = browser.new_page(viewport=vp)
                console_errors, failed = [], []
                page.on("console", lambda m: console_errors.append(m.text) if m.type == "error" else None)
                page.on("pageerror", lambda e: console_errors.append(str(e)))
                page.on("response", lambda r: failed.append(f"{r.status} {r.url}") if r.status >= 400 else None)
                page.on("requestfailed", lambda r: failed.append(f"FAILED {r.url}"))
                try:
                    page.goto(url, wait_until="networkidle", timeout=30000)
                except Exception as e:  # noqa: BLE001
                    console_errors.append(f"페이지 열기 실패: {e}")
                broken = page.evaluate(
                    "() => [...document.images].filter(i => i.complete && i.naturalWidth === 0).map(i => i.src)"
                )
                overflow = page.evaluate(
                    "() => document.documentElement.scrollWidth > window.innerWidth"
                )
                shot = out / f"{name}_{vp_name}.png"
                page.screenshot(path=str(shot), full_page=True)
                page_result[vp_name] = {
                    "screenshot": str(shot),
                    "console_errors": console_errors,
                    "failed_requests": failed,
                    "broken_images": broken,
                    "horizontal_overflow": overflow,
                }
                page.close()
            report[url] = page_result
        browser.close()
    (out / "smoke_report.json").write_text(json.dumps(report, ensure_ascii=False, indent=2), encoding="utf-8")
    return report


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("base")
    ap.add_argument("paths", nargs="*", default=["/"])
    ap.add_argument("--out", default="docs/reviews/latest")
    args = ap.parse_args()
    report = check(args.base, args.paths or ["/"], Path(args.out))
    issues = 0
    for url, vps in report.items():
        for vp, r in vps.items():
            n = len(r["console_errors"]) + len(r["failed_requests"]) + len(r["broken_images"]) + int(r["horizontal_overflow"])
            issues += n
            status = "OK" if n == 0 else f"문제 {n}건"
            print(f"[{vp:6}] {url} → {status}")
    print(f"\n결과 저장: {args.out}/smoke_report.json (총 문제 {issues}건)")


if __name__ == "__main__":
    main()
