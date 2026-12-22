# Street Zaika app banners + responsiveness check — design

Date: 2026-12-22 · Status: approved by owner in conversation

## Intent
After the HungryBird → Street Zaika rebrand, the promo banners still look like patched AI art
(typos such as "EVRY GULLY", headlines baked into the picture). The owner wants good-looking
Street Zaika banners and a proper check that the product works on every screen size, so the
rebrand looks finished rather than find-and-replaced.

## Findings that shape the work
- The only place banners appear is the mobile app's home carousel (`BannerCarousel`,
  `mobile/lib/screens/home/home_widgets.dart`): 168pt tall, ~90% of the width on phones
  (≈2:1), ~420pt wide on tablets (≈2.5:1), images `BoxFit.cover`.
- When the admin has not published banners the app shows three bundled fallbacks
  (`AppBanner.fallback`, `mobile/lib/models/app_content.dart`). They are 3:2 with text baked in,
  so cover-cropping cuts their headlines.
- Admin-published banners already get their title drawn by the app; no change needed there.
- The website shows no banners; the Flask templates that used `backend/.../img/banners` are never
  rendered. Neither is in scope.

## Goals
- 4 new bundled app banners, consistent with the new logo: real food photos already in the
  repo, headline in the logo face (Yatra One), short supporting line, orange `#F97316` / ink
  `#1C1917`, small flame-S mark.
- All text inside a centre safe area so nothing is cropped at any carousel ratio
  (1.64:1 on a 320pt phone up to 3.14:1 at 600pt wide; tablets above 600pt are ~2.4:1).
- Slogans only, no claims (keeps the rule stated on `AppBanner.fallback`). Proposed:
  "Discover the zaika in every gully", "Find your next favourite stall", "Walk a food trail",
  "Know a hidden gem? Add it".
- Responsiveness audit of the website (home, city, vendor, search, about, premium, login,
  register, account, download, contact, legal pages, admin) at 320, 375, 414, 768, 1024, 1366
  and 1920 px in a real browser, scrolling each page so animated sections render; flag sideways
  overflow, overlaps and clipping; fix; re-check with screenshots.
- Install the Flutter SDK (~2 GB) and run the app's existing tests, including the
  `test/responsive` screen-size suite (small phones to tablets).

## Non-goals
- No banner section on the website; no change to how admin banners work.
- No deletion of the unused banner images.
- No push to `main`: work goes to branch `street-zaika-rebrand` on
  github.com/Saranshjais/hungry-bird, because `main` deploys to the live site and API.

## Anti-goals
- Banner text that gets cut off or is unreadable on a small phone.
- Fake claims (ratings, download counts, "verified") in bundled artwork.

## Approaches considered
1. **Designed artwork with text baked in, inside a safe area** (chosen). Full control over the
   brand typography; matches how fallbacks work today; no app code change.
2. Text-free photos with the title drawn by the app (as admin banners are). Always crisp, but
   uses the app body font instead of the logo face and needs app code changes.
3. New AI-generated imagery. Costs credits and AI text is unreliable (the old typos came from
   this); real photos are already in the repo.

## Left to the builder
Photo choice and crop per banner, exact layout, sizes (target 1200×560 plus 2× source), and
the fixes the audit finds.
