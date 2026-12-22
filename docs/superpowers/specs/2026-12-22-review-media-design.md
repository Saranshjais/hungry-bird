# Review photos and videos

**Status:** design approved 2026-12-22. This file is also the build contract for the backend, website, admin and mobile parts.

**Why:** people trust a stall more when they see real food from real customers.

## Behaviour

- A review = stars + optional comment + up to **5 photos** (10 MB each) + **1 video** (50 MB, 60 s).
- Attaching files needs a login. Text-only guest reviews keep working as today.
- Accepted: JPG, PNG, WebP, HEIC/HEIF, MP4, MOV, WebM. Checked from the file's own bytes, with a clear message on refusal.
- Reviews and files go live immediately. The existing Report button covers bad content.
- Vendor page: square, same-size, cropped thumbnails under each review, plus a "Customer photos & videos" strip.
  Tapping one opens it full screen and uncropped (swipe / arrows to move, videos with controls).
- Users can edit or delete their own review and remove single files from it.
- Admins (area `reviews`): edit the comment text, remove a single file, delete the whole review. Stars are never edited.
- Locked premium vendors never expose reviews or media to people without access.
- Without Cloudinary keys everything else works, and the "Add photos / video" control is hidden.

## Size reduction (Cloudinary)

- Photo: stored at max 2000 px on the long side, never enlarged, high automatic quality, upright, no GPS/EXIF.
  Only the reduced file is kept.
- Video: MP4 (H.264/AAC), max 1280 px on the long side (720p), never enlarged. Shown as "Processing" until ready.
  The original is deleted once the reduced file exists.
- Browsers and apps get the smallest format they support; lists use small square thumbnails.

## Approaches

- **Cloudinary (chosen):** converts HEIC/MOV and compresses off our server. Needs an account and keys.
- Database storage: no account, but fills quickly, and cannot convert HEIC/MOV.
- Converting on our own server: one small worker; video conversion could take the site down.

## API contract

Media object, used everywhere:

```json
{"id": 7, "type": "image", "status": "ready", "url": "https://...", "thumb_url": "https://...",
 "width": 1500, "height": 2000, "duration": null}
```

- `type`: `image` | `video`. `status`: `ready` | `processing` | `failed` (images are always `ready`).
- `failed` media is returned only to the review's owner and to admins; `processing` is visible to everyone.
- `thumb_url`: square 400x400 JPG/auto image. For a video it is a still frame. May be null while processing.
- `url`: full image, or the MP4 for a video. Null unless `ready`. `duration`: seconds, videos only.

| Call | Who | Result |
|---|---|---|
| `GET /api/app/config` | all | adds top-level `review_media: {enabled, max_photos, max_photo_bytes, max_videos, max_video_bytes, max_video_seconds}` |
| `GET /api/vendors/<id>` | all | every review has `media: [...]` (empty list if none), oldest first |
| `POST /api/vendors/<id>/rate` | as today | returned `review` has `media` |
| `POST /api/reviews/<id>/media` | review owner | multipart, ONE file in field `file` -> 201 `{success, media: {...}}` |
| `GET /api/reviews/<id>/media` | all who can see the vendor | `{success, media: [...]}`, used to poll while a video is processing |
| `DELETE /api/reviews/<id>/media/<media_id>` | review owner | `{success: true}` |
| `DELETE /api/reviews/<id>` | review owner | `{success, avg_rating, total_ratings}` |
| `POST /api/review-media/notify` | Cloudinary, signature verified | 200 |
| `GET /api/admin/reviews` | reviews area | each review has `media: [...]` |
| `PUT /api/admin/reviews/<id>` | reviews area | body `{review_text}` (max 1000, empty clears it) -> `{message, review: {id, review_text}}` |
| `DELETE /api/admin/reviews/<id>/media/<media_id>` | reviews area | `{message}` |

Errors are `{success: false, error, code}`: `UNAUTHORIZED` 401, `FORBIDDEN` 403, `PREMIUM_REQUIRED` 403,
`UNSUPPORTED_MEDIA` 400, `MEDIA_LIMIT` 400, `VIDEO_TOO_LONG` 400, `FILE_TOO_LARGE` 413, `MEDIA_NOT_CONFIGURED` 503,
`MEDIA_UPLOAD_FAILED` 502. The `error` text is written for people and can be shown as is.

**Client flow:** post the review first, then upload files one at a time to the returned review id. A failed file never
loses the review: keep it in the form with its error and a retry. While any media is `processing`, poll the GET every 5 s,
for at most 3 minutes and only while the page is open.

## Configuration

`CLOUDINARY_CLOUD_NAME`, `CLOUDINARY_API_KEY`, `CLOUDINARY_API_SECRET` on Render (documented in README and render.yaml).

## To confirm with a real account

HEIC on the free plan, metadata removal and upright photos, large-video conversion, deletion of originals.
