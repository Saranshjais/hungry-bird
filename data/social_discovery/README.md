# Jaipur social-media vendor discovery (Dec 2026)

**151 new Jaipur street-food vendors** found through YouTube food vlogs, Instagram creators (via the blogs and news that
quote them), Quora, Facebook, local blogs and news. They are not in `jaipur_vendor_documented_sample.csv`,
`jaipur_vendor_candidates.csv`, `hidden_gem_candidates.csv` or `jaipur-streetfood.csv`. Research date: 2026-12-22.

| | Count |
|---|---|
| Premium hidden gems | **84**: 46 STRICT, 38 SOFT (see below) |
| Popular vendors | 67 |
| Confidence HIGH / MEDIUM / LOW | 82 / 53 / 16 |
| With map coordinates | 57 |
| With reference photos | 135 vendors, 199 photos |
| Cited source links | 401. Vendors cited by YouTube 127, blogs 53, news 11, Quora 4, Instagram 4, Facebook 3 |

Categories: kachori/samosa 30 · non-veg 24 · chaat/street food 17 · breakfast 17 · sweets 14 · chai 8 · lassi/dairy 7 ·
fast food 7 · small eatery 7 · paan 5 · kulfi 3 · Rajasthani 3 · namkeen 3 · late night 3 · juice 2 · other 1.

## Files

| File | What it is |
|---|---|
| `gallery.html` | **Open this first.** Browse every vendor with photos, map links and sources, and filter by hidden gem, category or confidence. Works offline from this folder. |
| `jaipur_social_vendors_all.csv` | Full research table, one row per vendor (`HB-SOC-0001`…), every field. |
| `jaipur_hidden_gems_premium.csv` | The 84 hidden-gem rows only. |
| `admin_import_READY.csv` | 109 vendors ready for **Admin → Vendors → Bulk import** (HIGH/MEDIUM confidence; for hidden gems, the delivery-app check is done). Tested against the real bulk-upload endpoint: 109 imported, 0 skipped. |
| `admin_import_HOLD_needs_checks.csv` | 42 vendors to import only after the checks below (LOW confidence, or a hidden gem whose Zomato/Swiggy check is missing). |
| `sources.csv` | Provenance ledger: every source URL, creator, date, views, and what it says. |
| `image_credits.csv` | Every photo in `images/`, with its creator, original URL and source page. |
| `possible_duplicates.csv` | Pairs that might be the same shop. Kept separate until checked on site (project rule). |
| `jaipur_already_in_project.csv` | Finds that turned out to be in the existing data (1: Karodiya Kachori Bhandar). |
| `vendors.json` | Everything above in one JSON file (feeds the gallery). |
| `vendor_photos_to_publish.csv` | 30 shops already on the live site whose address was matched, with the prepared photo (`images/ready/`, git-ignored), credit and source page. |
| `publish_vendor_photos.py` | Uploads those photos through the admin API. Checks only, unless run with `--publish`. Only publish photos whose creators gave permission. |

## What the key columns mean

- **track**: `hidden_gem` (Premium) or `popular`. A vendor is a hidden gem only if no delivery-app listing was found
  **and** sources describe it as an old, family-run, unlisted or social-media-only shop or cart.
- **hidden_gem_strength**
  - `STRICT`: web search found no Zomato/Swiggy/magicpin/EazyDiner listing, it has fewer than 300 reviews in
    our Maps dataset (or isn't in it at all), and it isn't on OpenStreetMap.
  - `SOFT`: the delivery check is still missing, or it is fairly visible on Maps (e.g. Sampat Namkeen has 880 reviews).
- **on_delivery_apps**: `no_listing_found` / `listed` / `not_checked`. This comes from web search, not from opening the apps.
- **in_maps_dataset**: matching row in `../jaipur-streetfood.csv` (name, review count), or `no match` (low Maps visibility).
- **coords_source**: where `lat`/`lng` came from. The options are a Google Maps link the creator posted, OpenStreetMap,
  or the project's own Maps dataset (matched by name and area). No address was geocoded. Rows without
  coordinates have a `maps_search_link`, which is a Google Maps search for the name and landmark, not a pin.
- **confidence**: HIGH = 2+ independent creators/sources agree on name and location; MEDIUM = one good source with a
  clear location; LOW = thin or vague.

## Rules followed

These are the same as the rest of `data/`. Nothing is invented, and unknown means empty. Every vendor has at least one
source URL that was actually opened. Prices and hours are "as stated" by a source and unverified. Phone numbers are
left empty on purpose: creators often post them, but none could be confirmed as the shop's own displayed number.
Chains and big sit-down restaurants are excluded. Copycat names (Lassiwala, Sahu, Gopi Kachori…) are kept separate by
location. A random 15-source spot check matched the live videos and pages.

## Reels, videos and cover photos (media pass, 2026-12-22)

**533 links for 137 of the 151 vendors** (77 of the 84 hidden gems): 508 YouTube videos, 19 YouTube Shorts,
5 Instagram reels and 1 Instagram post. 14 vendors have none.

| File | What it is |
|---|---|
| `vendor_media.csv` | One row per vendor + link: platform, creator, date, views/likes, caption excerpt, `match_level`, saved cover image. |
| `media_needs_review.csv` | 84 links that opened but did not pass the rule, or could not be opened. Each has the reason. |
| `vendor_instagram_accounts.csv` | The shops' own Instagram accounts: 1 confirmed, 28 unconfirmed (search result only). |
| `images/media/` | 317 cover images of the reels and videos (git-ignored, third-party, internal review only). |

Every link was opened live on 2026-12-22 (no login) and its real creator, caption/title, date and counts were read.
`match_level` says why it is attached to the vendor:

- `named+area` (353): the post's own text names the vendor **and** its area or landmark. Strongest.
- `named+jaipur` (73): the title names the vendor and Jaipur. Not accepted when several Jaipur shops share the name.
- `from-cited-article` (2): embedded in the article we cite for that vendor, and the caption describes it.
- `cited-source` (105): a video the earlier research cited for the vendor. It is still live, but its title and
  description do not name the vendor (usually a multi-stop food tour). Watch it before using it.

Limits to know:

- **Instagram is thin.** Instagram cannot be searched without logging in, and web search returns only profile pages.
  The 10 reels/posts found all came from embeds in news and blog articles; 8 opened and 6 passed. Photo-only posts
  cannot be opened without login.
- **Matching is by text**, so Hindi-only titles are missed, and a shop named after a product (e.g. Sambhar Fini)
  can attract a video about the product. Nobody watched the videos; spot-check before publishing.
- **Videos were not downloaded.** They belong to their creators. Link to or embed them; do not re-upload them as
  the app's own reels without the creator's permission.
- The unconfirmed Instagram accounts are not in the import files. Only Fascinated Filtro's account
  (`@fascinated_filtro_`, which posted its own reel) was filled in.

## Before publishing (curator to-dos)

1. **Run the missing delivery checks.** 35 hidden gems and 30 popular vendors are `not_checked`, because the research
   ran out of its web-search quota. Search Zomato and Swiggy for each one. If it is listed, change it to popular.
2. **Watch the Zomato boycott.** Business Today (2026-09-10) reports that 60+ Jaipur halwais pulled out of Zomato.
   For sweet shops, "not on Zomato" is weak evidence on its own, so check Swiggy and magicpin too.
3. **Decide the possible duplicates.** The 3 pairs in `possible_duplicates.csv`, plus these, which the researchers flagged:
   - Gopi Kachori Wala and Saini's Kachoriwala, both at the Bagadia Bhawan corner.
   - SP DSP Golgappe and Lala Ji Patashi, both in Tripolia, and both names resemble the existing *Danger Special Patashi*.
   - Kalkatta Chaat Bhandar (High Court Gate 5) and the existing *Rama Kishana Kalkatti Chat*.
4. **Very viral "hidden gems".** Vinod Jain Kadhi Kachori, SP DSP Golgappe and Kishan Pakode Wala have millions of
   views. They are not on delivery apps, but you may prefer to make them popular.
5. **Content-policy calls.**
   - Achchu Pulao and Amjad Bhai Biryani sell beef/buffalo ("bade ka") dishes.
   - Alija Biryani and some haleem/iftar items are Ramzan-only.
6. **Photos.** Everything in `images/` belongs to the credited creators. It is git-ignored and for internal review only.
   `image_url` is left empty in the import files. Use your own photos or get the creator's permission before publishing.
7. **Field visits.** Bulk-imported vendors go live straight away as "verified" (but not "Checked by Street Zaika"). Use
   `admin_import_READY.csv` if that is acceptable. Otherwise visit them first, starting with the STRICT hidden gems.

## Sources that could not be used

- **Reddit:** blocked (403) for automated access.
- **Quora:** pages blocked; only search snippets were used.
- **Instagram:** reel captions aren't indexed, so Instagram coverage comes from the blogs and news that quote creators.
- **News sites:** several were blocked for automated access (Dainik Bhaskar, News18, NDTV, Jagran, Times of India,
  Hindustan Times, Indian Express). Rajasthan Patrika did work.

## Most useful creators for ongoing discovery

YouTube: Virtual Banjara · Jaipur Food Xplorer · WeTubeBoys · Beautiful Gulabi Nagri · jaipurhunger_stories ·
Jaipurian Rajat (Sanganer / South Jaipur) · INDIA EAT MANIA · khanawithmarjina · Globalecentre (Ramganj non-veg) ·
mister jaipur · Bhukkad Bazaar · Foodie Life Of Addy (thelas).

Instagram, via Slurrp's "as recommended by city foodies" lists: @foodiesimmy · @highonflame · @thefoodiedevi ·
@foodmapjaipur · @jaipurfoodcoaster · @jaipurbuzz · @kraviings · @crazy.junkies · @jaipurfoodblogs ·
@jaipurkafoodie · @jaipur_blogger · @foodwalksjaipur · @fntjaipur.

## Unnamed leads worth a field visit

All of these are cited in the research but had no shop name, so they are not in the tables:
- A 60-year-old chaat shop opposite the University of Rajasthan (8:30 AM – 2:30 PM).
- A 70–75-year-old chaat shop in Ghee Walon ka Rasta.
- A litti-chokha stall near Akshaya Patra, Jagatpura.
- A dal pakodi pushcart at Badi Chaupar.
- A kanji vada stall at Choti Chaupar.
- A kadhi kachori stall opposite Ganesh Mandir, Badi Chaupar.
- A samosa chaat stall opposite Subodh School, Rambagh.
- A Mathura-style bedai stall at 26°54'19.4"N 75°48'12.4"E (Virtual Banjara).
- An egg-quesadilla cart at Statue Circle.
