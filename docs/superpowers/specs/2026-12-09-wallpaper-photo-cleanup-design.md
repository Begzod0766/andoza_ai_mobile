# Wallpaper photo cleanup — design (2026-12-09)

## Why

Sellers add a roll wallpaper on «Oboy qo'shish» (`lib/screens/business/add_wallpaper_screen.dart`).
The photo becomes the wall texture in the web Studio. A photo taken in a shop is tilted,
shows the rolls and the rack around the sheet, and has uneven light and glare. Tiled on a
wall it looks wrong (dark corners repeat, the rack shows, seams show).

Target: a flat, front-on, evenly lit, tileable texture **that keeps the real pattern**. It is
a product for sale, so nothing may be invented.

## Goals / non-goals / anti-goals

- Goals: straighten and crop the sheet on the phone; even out the light and tame glare on
  the server; make the edges meet when tiled; let the seller choose cleaned or original.
- Non-goals: detecting the true pattern repeat; recolouring; cleaning old library images;
  admin UI for the stored original.
- Anti-goals (a failure even if it "works"): a new pattern, motif or colour that is not in the
  photo; any paid AI call by default or during development; a seller blocked from saving
  because cleanup failed.

## Constraints

- Free by default. Paid AI only after the owner's explicit word (see "Later: AI").
- Backend changes go in `andoza_ai` (separate PR); mobile in `andoza_ai_mobile`.
- Existing rules: dedup by sha256 of the uploaded bytes, 15 MB limit, approved photo is
  locked, all text through `AppLocalizations`.

## Approaches considered

| | How | Trade-off |
|---|---|---|
| **A (chosen)** | Phone: document scanner (camera) or manual 4-corner crop (gallery), perspective warp on device. Server: stateless cleanup endpoint (numpy + Pillow). Seller picks cleaned / original. | Two moving parts, but the server algorithm can be tuned without a store release; the warp is where the user's eye is needed, so it stays on the phone. |
| B | Everything on the phone in Dart | No server work, but heavy pixel work in Dart is slow and every tweak needs an app release (store review). |
| C | AI image edit for every photo | Best-looking, but paid, and generative models redraw the pattern — breaks the "real product" rule. Kept only as an optional extra. |

Change from the brief: **no OpenCV**. The backend already ships numpy + Pillow
(`app/services/pano_seam.py`, `design_image.py`), which cover blur, resampling and
arithmetic. Glare is tamed by compressing highlights, not by inpainting — inpainting
paints new texture, which the anti-goals forbid. This avoids a ~60 MB dependency.

## Design

### Mobile (andoza_ai_mobile)

1. **Camera** button → `cunning_document_scanner` 3.1 (`ScannerSource.camera`; ML Kit
   Document Scanner on Android, VisionKit on iOS): auto edge detection, corner adjust,
   perspective warp, one page.
2. **Gallery** button → the same plugin with `ScannerSource.gallery`: system photo
   picker, then the plugin's own 4-corner cropper and warp (both platforms; without Play
   services Android falls back to the plugin's built-in cropper).
   - Settings: Android `AndroidScannerMode.base` (crop only: no grayscale/enhance
     filters, no ML "clean" brush, which can paint over the pattern); iOS JPEG at
     quality 0.9, filter `original`, filter bar hidden.
   - The plugin's cropper has no Uzbek strings; it follows the phone language
     (Russian/English). Accepted: building our own cropper costs more than it gives.
   - If the plugin throws (e.g. iOS simulator, no camera), fall back to `image_picker`
     as today (no crop), so the seller is never stuck.
   - No resizing on the phone: the server caps the cleaned image at 2048 px, and the
     15 MB upload limit covers a full-size scan.
3. The flat photo is sent to `POST /seller/wallpapers/clean`. While it runs: a progress
   line «Rasm tozalanmoqda…». On success the preview shows a two-choice toggle
   **Tozalangan | Asl** (default Tozalangan). On failure: Asl only, with a one-line note
   «Tozalab bo'lmadi — asl rasm ishlatiladi». Saving is never blocked.
4. Save uploads the chosen image as `file` (as now) and, when the cleaned one is chosen,
   the flat original as `original`. Same in edit mode while the photo can be replaced.
5. Seams for tests: scanner, picker and cleaner are injectable.

### Backend (andoza_ai)

- `app/services/wallpaper_cleanup.py` — `clean_wallpaper(data: bytes) -> bytes`, pure
  function, deterministic (same input → same bytes, so sha256 dedup still works):
  1. Decode, EXIF-transpose, RGB, downscale to long side ≤ 2048.
  2. **Light**: luminance blurred at radius ≈ long side / 6 (done on a small copy, scaled
     back) gives the lighting; each pixel's RGB is multiplied by mean / lighting, gain
     clipped to [0.6, 1.8].
  3. **Glare**: where luminance stands well above its local level (radius ≈ long/40) and
     saturation is low, the excess is compressed (scaled down, feathered mask). Pixels
     are only darkened toward their surroundings; no texture is copied or painted.
  4. **Tileable**: a crossfade of the opposite edges over a band of 4 % of each side
     (output is that much smaller), so the last column flows into the first and the
     last row into the first. Skipped for images under 256 px.
  5. JPEG quality 88. An image that cannot be decoded → 422.
- `POST /seller/wallpapers/clean` — approved shop only (same guard as create), multipart
  `file`, same type/size checks (`read_wallpaper_image`), runs the cleanup in a thread,
  answers `image/jpeg` bytes. Stores nothing.
- `POST /seller/wallpapers` and `PATCH /seller/wallpapers/{id}` take an optional
  `original` file, stored under `wallpapers/originals/…`; new nullable column
  `wallpapers.original_storage_key` (Alembic migration). `WallpaperOut` gains
  `original_url` (null when none). Replacing the photo replaces/clears the original.

### Later: AI «Yaxshilash» (not built)

An optional button after cleanup: an image-edit model (Gemini 2.5 Flash Image / gpt-image
/ Flux Kontext, ≈ $0.02–0.04 per image) asked only to remove reflections, with a
before/after preview, never on by default, behind a server kill switch and a per-shop
daily cap. **Nothing is built or called until the owner says yes.**

## Left to the builder

Exact thresholds (tuned on synthetic tests), copy wording in ru/en, handle styling.

## Builder's calls (check these)

- numpy + Pillow instead of OpenCV; highlight compression instead of inpainting.
- Warp on the phone, not on the server, so "Asl" is already straightened.
- The plugin's cropper for gallery photos instead of a hand-built one (not in Uzbek).
- Android scanner in `base` mode, so ML Kit cannot recolour or erase parts of the pattern.
- Cleanup endpoint is stateless; only the saved choice and its original are stored.
- Cleaned is the default choice when cleanup succeeds.
