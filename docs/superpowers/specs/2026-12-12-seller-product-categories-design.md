# Seller product categories — design (2026-12-12)

Owner's request (2026-12-12): «Kategoriyalash kere mahsulotlani masalan: oboy, mebel, kafel,
parket i keyin mebelni tanlaganda qaysi turdagi mebelligini ichida tanlash kere … Kafelni
tanlagandan keyin ham glansoviy yoki matoviy ekanligini … so'rashi kerak».

## Why

A shop today can add only furniture (3D model from a photo) and wallpaper. Tile and parquet
shops cannot list anything themselves: the material catalogue that the Studio floor picker
and the estimate already read is filled by the admin only. The furniture type is a dropdown
deep in the form, mixed with a separate «room» dropdown. The owner wants a seller to pick
the product category first (wallpaper, furniture, tile, parquet), then the furniture type,
and for tile the finish (glossy/matte), so products land in the right place for buyers.

## Decisions taken with the owner (2026-12-12)

1. **Furniture types** — one picture grid, no separate room question (11 types):
   Oshxona mebeli, Yotoqxona mebeli, Divan/kreslo, Stol, Stul, Shkaf/javon, Bolalar mebeli,
   Ofis mebeli, Hammom mebeli, Yoritish, Boshqa.
2. **Tile fields** (all required): photo, name, finish Glossy/Matte, size (30×30, 30×60,
   60×60, 60×120 or «other» typed in), where (Floor / Wall / Both), price so'm/m².
   Not asked: ceramic/porcelain, m² per box, country.
3. **Parquet** — one card «Parket / laminat»; inside, type Parket or Laminat. Fields: photo*,
   name*, type*, price so'm/m²*, thickness mm (optional). No finish, class or wood species.
4. **Moderation** — tile and parquet go through admin review like furniture and wallpaper.
   Existing catalogue rows stay approved.
5. **Approach A** (below).
6. **Website seller page** (andozaai.uz `pages/seller/`): option 1: its furniture form gets
   the same 11 types and loses the room list now; tile/parquet on the website is a later,
   separate task.

## Goals

- «Nima qo'shasiz?» sheet shows 4 cards: Mebel · Oboy · Kafel · Parket/laminat.
- Furniture form: type is a required icon grid at the top; the room dropdown goes.
- New seller forms for tile and for parquet/laminate; add, edit, delete; status shown.
- Seller «My products» and the seller home counts include tile/parquet.
- After approval, a tile/parquet product appears in the Studio floor picker, on the shop page
  (app and web) and in estimates, exactly like admin-entered materials do today.
- Buyers filtering furniture (Studio library, web shop page, app) see the new types.

## Non-goals

- No 3D/texture generation step for tile or parquet (the photo is the swatch/texture).
- No paid AI calls; no photo cleanup for tile/parquet (that is wallpaper's PR #113).
- The Studio wall-tile panel keeps its built-in tile set (size + face). Shop wall tiles reach
  it through the price-by-size median, as today; listing shop wall tiles there is later work.
- No new top-level categories beyond the four.

## Anti-goals

- An unreviewed seller price reaching anyone's estimate (the estimate uses the median of all
  shops' tiles of a size when no product is picked).
- Any existing product disappearing or changing meaning after the migration.
- Breaking store app versions 1.0.7 (iOS) / 1.0.8 (Android) or the web.

## Approaches considered

| | Approach | Trade-off |
|---|---|---|
| **A — chosen** | Seller tile/parquet are rows of the existing `materials` table, with new columns (status, finish, size, surface, thickness) and new `/seller/materials` endpoints | Studio, estimate and shop pages already read `materials`; every public read must also require «approved» |
| B | A new seller-finishes table | Studio, estimate and shop pages would all need wiring to a second source of the same thing |
| C | Put tile/parquet into the wallpaper table as new `kind`s | The estimate does not price m² goods from wallpapers; wrong home |

The owner picked A (2026-12-12).

## Design

### Category tree

```
Mebel ─ type: oshxona · karavot(Yotoqxona mebeli) · divan(Divan/kreslo) · stol · stul ·
        shkaf(Shkaf/javon) · bolalar · ofis · hammom · lampa(Yoritish) · boshqa
Oboy  ─ (unchanged form)
Kafel ─ finish glossy|matte · size · surface pol|devor|both · price/m²   → materials.category = plitka
Parket/laminat ─ type parket|laminat · price/m² · thickness?             → materials.category = parket | laminat
```

### Backend (andoza_ai)

**Furniture types.** `FURNITURE_CATEGORIES` gains `oshxona`, `bolalar`, `ofis`, `hammom`.
Existing codes keep their meaning (scan matching and the AI designer use `karavot`, `divan`,
`stol`, `stul`, `shkaf`); only their display labels change. No data migration.

**Materials columns** (one Alembic migration, additive, safe on prod):

| Column | Type | Notes |
|---|---|---|
| `status` | varchar(16) NOT NULL, server default `'approved'`, CHECK in (pending, approved, rejected) | existing rows become approved |
| `moderation_note` | text NULL | reject reason |
| `finish` | varchar(8) NULL, CHECK in (glossy, matte) | tile only |
| `tile_w_mm`, `tile_h_mm` | integer NULL, both set or both null | tile only, short side first |
| `surface` | varchar(8) NULL, CHECK in (pol, devor, both) | tile only |
| `thickness_mm` | numeric(4,1) NULL | parquet/laminate only |
| `uploaded_by` | uuid NULL, FK users ON DELETE SET NULL | set for seller-added rows; null for admin/seed rows |

Admin-entered rows leave the new columns null; null `surface` means «any».

**Visibility.** One helper (e.g. `material_live()` = `is_active` AND `status='approved'` AND
`in_open_shop`) replaces the ad-hoc filters in every public/buyer path: `GET /materials`,
the estimate catalogue loader, `estimate.py`, `ai.py`, `orders.py`, `room_state.py`. Admin
material endpoints still see everything.

**`GET /materials`** gains an optional `surface` param: `pol` returns rows whose surface is
null, `pol` or `both`; `devor` likewise. Absent = unchanged behaviour (old clients).
The cache key includes it.

**Seller endpoints** (`/seller/materials`, approved shop required, like wallpapers):
- `GET` — the `plitka`/`parket`/`laminat` rows of the caller's shop **that a seller uploaded**
  (`uploaded_by` not null), every status. Admin/seed rows in the same shop are neither listed
  nor editable by the seller. *(My call.)*
- `POST` multipart — `category` (plitka|parket|laminat), `name`, `price_uzs`, `file` (photo),
  plus `finish`, `tile_w_mm`, `tile_h_mm`, `surface` for plitka (required there, refused
  otherwise) and optional `thickness_mm` for parket/laminat. Stores the photo with the same
  storage helper wallpapers use, sets `image_url`/`texture_key`, `unit='m2'`, `status='pending'`,
  `pbr_roughness` = 0.15 glossy / 0.7 matte / 0.5 parquet/laminate. Respects the same
  unapproved-items limit as wallpapers (`_require_pending_room`).
- `PATCH /{id}` and `DELETE /{id}` — an approved photo cannot be replaced (as wallpapers);
  editing a rejected row resubmits it (pending). **Changing price, size, finish, surface,
  type or thickness of an approved row sends it back to pending** (it leaves the Studio,
  shop pages and estimates until approved again); a name-only edit stays approved. The app
  warns before saving such an edit. *(My call, from the anti-goal.)*
- Server-side price bounds per m² (builder's call on numbers, e.g. 1 000 – 20 000 000 so'm)
  so a typo is refused before review.

**Moderation.** `GET /admin/moderation/pending` gains `materials: [...]` (old admin web ignores
it); `POST /admin/moderation/materials/{id}/approve|reject` set status/note like wallpapers.

**Estimate.** Tile size comes from `tile_w_mm/tile_h_mm` when set, else from the name as today
(`tile_size_mm`). Medians follow `surface`: floor tile groups leave out `surface='devor'`
rows, wall tile groups leave out `surface='pol'` rows (null/both count for both). The plan
maps which `finish:plitka*` keys price the floor and which the wall. *(My call.)*

### Web (andoza_ai frontend)

- Admin moderation page lists pending tile/parquet (photo, name, shop, category, finish,
  size, surface, price) with approve/reject.
- Studio floor picker (`WallFloorTargetPanel`, `AddObjectSheet`) passes `surface=pol` when
  listing tiles.
- Website seller furniture form (`pages/seller/SellerModelFormDialog.tsx`, `ModelEditDialog`):
  the 11 types, no room dropdown; `room_type` derived on create as in the app.
- Furniture labels/filters gain the 4 new types and the relabels in `furnitureCatalog.ts`,
  `ShopHome.tsx`, `lib/api/admin.ts` and uz/ru/en locales.

### Mobile (this repo)

- **Sheet** (`add_product_type_sheet.dart`): 2×2 grid of 4 cards; Kafel and Parket/laminat
  open the new routes (root navigator, like the other business editors).
- **Furniture form** (`add_product_screen.dart`): required 11-tile icon grid at the top
  (no default, so nothing is filed as «divan» by accident); the room dropdown is removed.
  `room_type` is derived so Studio room filtering keeps working: oshxona→oshxona,
  karavot→yotoqxona, hammom→hammom, otherwise null (every room). Only on create: editing an
  existing item never sends `room_type`, so stored values stay. *(My call.)*
- **Tile form** and **parquet/laminate form**: one new screen with a mode, photo
  (camera/gallery), fields as decided, unsaved-changes guard, edit via `extra`.
  Size: chips for the four sizes plus «Boshqa» revealing two cm fields.
- **My products** (`shop_products_screen.dart`): third tab «Kafel va parket» with status
  chips, edit, delete; seller home counts include these rows.
- **Repository/models**: a new `seller_material_repository.dart` and model, so PR #113's edits
  to `business_repository.dart` do not collide; only the `.arb` files are shared (append-only).
- **Labels**: furniture type labels for the new codes wherever the app shows a category
  (seller form, product tiles, buyer furniture cards/filters), uz/ru/en.

### Compatibility

- Old apps never call `/seller/materials`; a furniture item with a new type shows as the
  app's fallback label (to be confirmed per screen in the plan). In release builds the old
  seller edit dropdown shows an empty type for such an item instead of crashing (Flutter's
  value-in-items check is a debug assert); accepted. *(My call.)*
- Old web/admin ignore the new `materials` field in the moderation response.
- Migration only adds columns with defaults/nulls; downgrade drops them.

## Left to the builder

- Exact price bounds, photo size limits (reuse wallpaper's), icon choices for the 11 types.
- Whether pending rows also set `is_active=false` as a second guard (allowed; not required).
- Test layout (pytest for endpoints/migration/visibility/estimate size; vitest for web;
  widget tests for the sheet, grid and forms).
