# Street Zaika banners + responsiveness Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Ship four new on-brand app banners, prove the website and app hold up on every screen size, and push the branch to GitHub.

**Architecture:** Banners are generated once with Pillow from food photos already in the repo and bundled as app assets (the app's existing fallback path). The website is audited in a real browser (Playwright driving the installed Edge) against the production build; fixes go into the owning components. The app is verified with its own Flutter test suite, including `test/responsive`.

**Tech Stack:** Python 3.14 + Pillow (asset generation, scratchpad venv), Next.js 16 / Tailwind 3 (website), Flutter ≥ 3.47 / Dart ^3.6 (app), Playwright (audit only, not a project dependency).

**Spec:** `docs/superpowers/specs/2026-12-22-street-zaika-banners-responsive-design.md`

## Global Constraints

- Colours: brand orange `#F97316`, ink `#1C1917`, amber accent `#FBBF24`; headline face Yatra One (same as the logo).
- Banner copy is slogans only, no claims. Titles, in order: "Discover the zaika in every gully", "Find your next favourite stall", "Walk a food trail", "Know a hidden gem? Add it".
- Banner files: `mobile/assets/images/banner_1.jpg` … `banner_4.jpg`, 1200×560 JPEG.
- Text safe area (carousel is 1.64:1 at 320pt phones up to 3.14:1 at 600pt, `BoxFit.cover`): every glyph and the mark inside x 157–1043, y 105–455 of the 1200×560 canvas.
- Website widths: 320, 375, 414, 768, 1024, 1366, 1920 px.
- Do not delete unused images; no website banner section; no change to admin banners.
- Git: commit as `Saransh Jaiswal <98379163+Saranshjais@users.noreply.github.com>`; work stays on branch `street-zaika-rebrand`; push that branch to `origin` (github.com/Saranshjais/hungry-bird); never push `main`.

## Review Focus

- 320pt-wide phone (banner slot 1.64:1): headline and mark fully visible → pinned by the safe-area assertion and the crop preview in Task 2.
- 431–600pt-wide screens (foldables, small tablets portrait; slot up to 3.14:1): nothing clipped top/bottom → same assertion, 3.14:1 preview in Task 2.
- 320px website with long live city/stall names: no sideways scroll → overflow check in Task 3.
- Live API asleep/slow (Render cold start): pages still lay out in their loading/error state → Task 3 audit waits for network idle and records whichever state rendered.
- Logged-out visit to account/admin pages: redirect to login, and the login layout holds at every width → Task 3 audits `/account` and `/admin` logged out.

---

### Task 1: Flutter SDK + baseline app tests

**Files:**
- Modify (only if a test fails because of the rebrand): files under `mobile/lib`, `mobile/test`

**Interfaces:**
- Produces: `FLUTTER=C:\Users\user\dev\flutter\bin\flutter.bat` used by Tasks 2 and 4.

- [ ] **Step 1: Install the latest stable Flutter (≥ 3.47.0) to `C:\Users\user\dev\flutter`** from the official release zip (version from `releases_windows.json`); do not edit PATH.
- [ ] **Step 2: Verify** — Run: `flutter --version` → shows stable ≥ 3.47.0.
- [ ] **Step 3: Resolve packages** — Run in `mobile/`: `flutter pub get` → exit 0 (package is now `street_zaika_app`).
- [ ] **Step 4: Static check** — Run: `flutter analyze` → no errors (infos/warnings recorded, not fixed unless caused by the rename).
- [ ] **Step 5: Run the whole suite** — Run: `flutter test` → all pass. Any failure caused by the rename is fixed in the owning file and re-run.
- [ ] **Step 6: Commit** fixes (if any): `git commit -m "app: fix tests after rename"`.

### Task 2: New app banners

**Files:**
- Create (scratchpad, not repo): `tools/make_banners.py`
- Modify: `mobile/assets/images/banner_1.jpg`, `banner_2.jpg`, `banner_3.jpg`; Create: `banner_4.jpg`
- Modify: `mobile/lib/models/app_content.dart` (`AppBanner.fallback`)
- Modify: `mobile/test/responsive/harness.dart` (`_assetImages` gains `assets/images/banner_4.jpg`)
- Test: `mobile/test/models_test.dart`

**Interfaces:**
- Consumes: `brand.mark()`, `brand.font()` from the scratchpad `tools/brand.py`.
- Produces: `AppBanner.fallback` — 4 entries, `title` = the Global Constraints titles in order, `assetImage` = `assets/images/banner_<n>.jpg`.

- [ ] **Step 1: Write the failing test** in `mobile/test/models_test.dart`:

```dart
test('fallback banners are the four Street Zaika slogans with bundled art', () {
  expect(AppBanner.fallback.map((b) => b.title), [
    'Discover the zaika in every gully',
    'Find your next favourite stall',
    'Walk a food trail',
    'Know a hidden gem? Add it',
  ]);
  for (var i = 0; i < 4; i++) {
    final asset = AppBanner.fallback[i].assetImage!;
    expect(asset, 'assets/images/banner_${i + 1}.jpg');
    expect(File(asset).existsSync(), isTrue, reason: asset);
  }
});
```

- [ ] **Step 2: Run it** — `flutter test test/models_test.dart` → FAIL (3 titles, old copy).
- [ ] **Step 3: Generate the art** with `make_banners.py`: photo fills the canvas, ink gradient behind the copy side, Yatra One headline (white, key word in orange/amber), one short supporting line, flame-S mark; asserts every text/mark box lies inside the safe area and writes 1200×560 JPEG (quality 88) plus a preview sheet with centre crops at 1.64:1 and 3.14:1. Photos: pick from `frontend/public/banner1-6.jpg`, `frontend/public/banners/*.jpeg`, `mobile/assets/images/onboarding_*.jpg` (text-free only).
- [ ] **Step 4: Review the preview sheet** — headline readable and uncut in both crops for all four.
- [ ] **Step 5: Update `AppBanner.fallback` and `_assetImages`** to the four banners.
- [ ] **Step 6: Run** — `flutter test` → all pass (incl. `test/responsive`).
- [ ] **Step 7: Commit** — `git commit -m "app: new Street Zaika home banners"` with the four JPEGs, `app_content.dart`, `harness.dart`, `models_test.dart`.

### Task 3: Website responsiveness audit and fixes

**Files:**
- Create (scratchpad, not repo): `audit/audit.mjs`, `audit/package.json` (Playwright, `channel: 'msedge'`)
- Modify: whichever `frontend/src/**` files own a finding

**Interfaces:**
- Consumes: production build served by `npx next start -p 3123` in `frontend/`.
- Produces: `audit/report.json` — per page × width: `{ url, width, overflowX: boolean, offenders: [{selector, right}], screenshot }`.

- [ ] **Step 1: Write the audit**: for each page (`/`, `/city/jaipur`, a live `/vendor/<id>` taken from the city page, `/search?q=chaat`, `/about`, `/premium`, `/download`, `/contact`, `/reviews`, `/login`, `/register`, `/forgot-password`, `/account`, `/admin`, `/privacy`, `/terms`, `/cookies`, `/submit-vendor`) × each width: load, wait for network idle, scroll to the bottom in steps (so in-view animations fire), record `overflowX = scrollWidth > innerWidth + 1` and up to 5 elements whose `getBoundingClientRect().right > innerWidth + 1`, full-page screenshot.
- [ ] **Step 2: Run it** — `node audit.mjs` → report written; review every `overflowX` row and the 320/375/768/1366 screenshots for overlap, clipping and unreadable text.
- [ ] **Step 3: Fix each finding** in its owning component (Tailwind responsive classes; no global `overflow-x: hidden` band-aids).
- [ ] **Step 4: Rebuild and re-run** — `npm run build` → exit 0; `node audit.mjs` → zero `overflowX` rows; spot-check fixed screenshots.
- [ ] **Step 5: Commit** — `git commit -m "website: responsive fixes"` (only if fixes were needed).

### Task 4: Push

- [ ] **Step 1: Final checks** — `pytest` in `backend/` → all pass; `flutter test` → all pass; `npm run build` → exit 0; `git status` clean apart from files that are not ours (`data/social_discovery/` stays untracked).
- [ ] **Step 2: Push** — `git push -u origin street-zaika-rebrand` → branch created on GitHub.
- [ ] **Step 3: Verify** — `git ls-remote origin street-zaika-rebrand` returns the local `HEAD` hash; `main` on origin unchanged (`13bed81`).
