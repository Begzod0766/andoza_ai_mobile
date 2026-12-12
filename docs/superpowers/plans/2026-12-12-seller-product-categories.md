# Seller product categories Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Sellers pick a category first (Mebel / Oboy / Kafel / Parket-laminat). Furniture gets an 11-type grid. Tile and parquet/laminate become seller-added, admin-reviewed rows of the existing `materials` catalogue.

**Architecture:** The backend adds moderation, tile and parquet columns to `materials`, a `material_live()` visibility rule, `/seller/materials` CRUD, material moderation and surface-aware tile medians. The web gets the furniture types, the material moderation UI and the floor-picker surface filter. Mobile gets the 4-card sheet, the type grid, one finish form (tile or board mode), and a third tab in «My products».

**Tech Stack:** FastAPI + SQLAlchemy async + Alembic + pytest (stubbed DB); React + vitest; Flutter + Riverpod + go_router + widget tests.

**Spec:** `docs/superpowers/specs/2026-12-12-seller-product-categories-design.md` (this repo).

**Repos / branches:**
- Backend + web: `~/Projects/andoza_ai-wt-seller-categories`, branch `claude/seller-product-categories`. One PR to `master`.
- Mobile: this worktree, branch `claude/seller-product-categories-8bfcf6`. One PR to `main`.

## Global Constraints

- Furniture codes: existing `divan, stol, stul, karavot, shkaf, lampa, boshqa` stay. New: `oshxona, bolalar, ofis, hammom`.
  Display: oshxona «Oshxona mebeli», karavot «Yotoqxona mebeli», divan «Divan / kreslo», stol «Stol», stul «Stul», shkaf «Shkaf / javon», bolalar «Bolalar mebeli», ofis «Ofis mebeli», hammom «Hammom mebeli», lampa «Yoritish», boshqa «Boshqa». Grid order is exactly this.
- `room_type` is derived on **create only**: oshxona→`oshxona`, karavot→`yotoqxona`, hammom→`hammom`, else null. An edit never sends `room_type`.
- Seller material categories: `plitka` (Kafel), `parket`, `laminat`. Unit is always `m2`.
- Tile sizes offered (cm): 30×30, 30×60, 60×60, 60×120, plus «Boshqa» (two cm fields). Stored as mm, short side first.
- `finish`: `glossy` | `matte` (tile only, required). `surface`: `pol` | `devor` | `both` (tile only, required). `thickness_mm`: optional, parket/laminat only, range 2–30.
- `pbr_roughness`: glossy 0.15, matte 0.7, parket/laminat 0.5.
- Price bounds: 1 000 ≤ `price_uzs` ≤ 20 000 000 so'm/m².
- Migration: additive only. `status` gets server default `'approved'`. Revision `1786000063`, down_revision `1786000062`; renumber if master moved.
- Everything users see goes through i18n: mobile `.arb` uz/ru/en together (with `@key` in uz); web locales uz/ru/en.
- Mobile: new routes use `parentNavigatorKey: _rootNavigatorKey`. New seller-material API code goes in **new files**, not `business_repository.dart` (PR #113 edits it).
- Never log request or response bodies. No paid AI calls.

## Review Focus

1. **Approved row edited to a wild price** → returns to pending and leaves `/materials` and the estimate. Test in B4 (`test_price_edit_on_approved_goes_pending`) and B2 (pending is not live).
2. **Admin/seed tile in a seller's shop** (`uploaded_by` null) → absent from `GET /seller/materials`; PATCH/DELETE answer 404. Test in B4 (`test_admin_rows_invisible_to_seller`).
3. **Old client calls `GET /materials` without `surface`** → same rows as before (null-surface and admin rows included). Test in B3 (`test_no_surface_param_unchanged`).
4. **Tile «Boshqa» size typed as 0, empty, or 1×500** → refused in the app before upload; the server refuses sides outside 50–2000 mm. Tests in B4 (`test_tile_size_bounds`) and M4 (`custom size validation`).
5. **Old app opens an item of a new furniture type** → the backend still returns the plain code, with no alias layer; the seller form's label switch falls back to «Boshqa». Pinned by B1 (`test_new_types_round_trip`).

---

## Backend (andoza_ai)

### Task B1: New furniture types

**Files:**
- Modify: `backend/app/schemas/admin_catalog.py` (`FURNITURE_CATEGORIES`)
- Test: `backend/tests/test_seller.py`

**Interfaces:** Produces `FURNITURE_CATEGORIES` = the 7 old codes + `oshxona, bolalar, ofis, hammom`.

- [ ] **Step 1: Failing test** `test_new_types_round_trip`: upload furniture with `category="oshxona"` → 201, and `out.category == "oshxona"`. Then PATCH `category="hammom"` → 200. `category="kafel"` → 422. Reuse the stubs that `test_seller.py` uses for the furniture upload.
- [ ] **Step 2:** Run `cd backend && pytest tests/test_seller.py -k new_types -q`. Expect FAIL with 422.
- [ ] **Step 3:** Add the 4 codes.
- [ ] **Step 4:** Rerun. Expect PASS. Then run `pytest tests/test_seller.py tests/test_admin_catalog.py -q`.
- [ ] **Step 5:** Commit `feat(catalog): four new furniture types (oshxona, bolalar, ofis, hammom)`.

### Task B2: Material moderation columns + `material_live()`

**Files:**
- Create: `backend/alembic/versions/1786000063_material_seller_fields.py`
- Modify: `backend/app/models/material.py`, `backend/app/models/store.py` (helper), `routers/catalog.py`, `routers/ai.py` (lines ~78, ~417, ~523), `routers/orders.py:48`, `routers/room_state.py:63`, `routers/estimate.py:152`, `services/estimate_catalog.py:~237`
- Test: `backend/tests/test_material_live.py`

**Interfaces:**
- Produces model columns `status: str` (default `"approved"`), `moderation_note: str | None`, `finish: str | None`, `tile_w_mm: int | None`, `tile_h_mm: int | None`, `surface: str | None`, `thickness_mm: float | None`, `uploaded_by: uuid | None`.
- Produces `material_live() -> ColumnElement[bool]` in `app/models/store.py`: `Material.is_active & (Material.status == "approved") & in_open_shop(Material)`.

- [ ] **Step 1: Failing tests**
  - `test_columns_and_defaults`: `Material.__table__.c.status.server_default.arg == "approved"`. The CHECK constraints `ck_materials_status`, `ck_materials_finish`, `ck_materials_surface` and `ck_materials_tile_size_pair` exist in `Material.__table__.constraints`.
  - `test_live_clause_requires_approved`: compile `select(Material).where(material_live())` with the postgres dialect. Assert `"materials.status = "` and `"is_active"` are in the SQL.
  - `test_public_list_uses_live`: patch the DB as `test_catalog_materials.py` does. Capture the statement executed by `GET /api/v1/materials`. Assert its compiled SQL contains `materials.status`.
  - `test_estimate_loader_uses_live`: same check for the estimate catalogue loader query.
- [ ] **Step 2:** Run `pytest tests/test_material_live.py -q`. Expect FAIL.
- [ ] **Step 3:** Write the migration. It adds the 8 columns: `status` String(16) NOT NULL server_default `'approved'`; `uploaded_by` UUID FK `users.id` ON DELETE SET NULL, indexed. It adds the 4 CHECKs (`status IN (pending,approved,rejected)`, `finish IS NULL OR finish IN (glossy,matte)`, `surface IS NULL OR surface IN (pol,devor,both)`, `(tile_w_mm IS NULL) = (tile_h_mm IS NULL)`). Downgrade drops them. Mirror everything in the model with `__table_args__`. Add the helper. Swap the existing ad-hoc `is_active`/`in_open_shop` filters in the listed buyer paths for `material_live()`. Admin routers stay unchanged.
- [ ] **Step 4:** Rerun the new tests. Then run `pytest tests/test_catalog_materials.py tests/test_estimate_catalog.py tests/test_estimate_router.py tests/test_closed_shop_hidden.py -q`. Expect PASS. Check that `alembic heads` shows one head.
- [ ] **Step 5:** Commit `feat(materials): moderation and tile/board columns; buyers see approved only`.

### Task B3: `GET /materials?surface=`

**Files:** Modify `routers/catalog.py`. Test `tests/test_catalog_materials.py`.

**Interfaces:** Produces the query param `surface: Literal["pol","devor"] | None`. `pol` matches `surface IS NULL OR surface IN ('pol','both')`, and `devor` works the same way. The cache key includes surface (`materials:v3:...`). `MaterialOut` gains `finish`, `tile_w_mm`, `tile_h_mm`, `surface`, `thickness_mm` (all optional).

- [ ] **Step 1: Failing tests:** `test_surface_pol_filter` (SQL contains `materials.surface IS NULL OR materials.surface IN`), `test_no_surface_param_unchanged` (no `materials.surface` in SQL), `test_bad_surface_422`.
- [ ] **Step 2:** Run. Expect FAIL. **Step 3:** Implement. **Step 4:** Run `pytest tests/test_catalog_materials.py -q`. Expect PASS.
- [ ] **Step 5:** Commit `feat(materials): surface filter on the public list`.

### Task B4: `/seller/materials` CRUD

**Files:**
- Create: `backend/app/routers/seller_materials.py` (an APIRouter with prefix `/seller/materials`, included in `main.py` next to `seller.router`), and `SellerMaterialOut` in `backend/app/schemas/seller.py`.
- Reuse from `routers/seller.py`: `_require_store`, `_require_approved_store`, `_store_wallpaper_image(file, data, folder="materials")`. Reuse `read_wallpaper_image` for the size/type limits.
- Test: `backend/tests/test_seller_materials.py` (stubs as in `test_seller_wallpapers.py`).

**Interfaces:**
- `SellerMaterialOut`: `id, category, name, price_uzs, image_url, status, moderation_note, finish, tile_w_mm, tile_h_mm, surface, thickness_mm, created_at`.
- `GET /seller/materials -> list[SellerMaterialOut]`: rows with `store_id == caller's store`, `uploaded_by IS NOT NULL` and `category IN (plitka, parket, laminat)`, newest first.
- `POST` multipart: `file`, `category`, `name` (1–200), `price_uzs`, plus `finish`, `tile_w_mm`, `tile_h_mm`, `surface`, `thickness_mm` → 201 `SellerMaterialOut`, `status="pending"`, `unit="m2"`, `uploaded_by=user.id`, `image_url=public url of stored key`, `texture_key=key`, roughness per Global Constraints.
- `PATCH /{id}` multipart (every field optional, `file` optional) and `DELETE /{id}` → 204.
- At most 50 pending materials per store → 429.

- [ ] **Step 1: Failing tests:**
  - `test_create_tile_pending`: plitka with glossy, 600/600 mm, pol, 150000 → 201. Check `status=="pending"`, `finish=="glossy"`, `unit=="m2"`, `pbr_roughness==0.15`, and `uploaded_by` set.
  - `test_tile_requires_tile_fields`: plitka without `finish` → 422, without `surface` → 422.
  - `test_tile_size_bounds`: `tile_w_mm=0` → 422, `tile_w_mm=4000` → 422. The pair is stored short side first: (1200, 600) → `tile_w_mm=600, tile_h_mm=1200`.
  - `test_board_rejects_tile_fields`: parket with `finish` → 422. Laminat with `thickness_mm=8` → 201 and `pbr_roughness==0.5`.
  - `test_price_bounds`: 999 → 422, 20_000_001 → 422.
  - `test_unapproved_store_403`.
  - `test_admin_rows_invisible_to_seller`: a row with `uploaded_by=None` in the caller's store is not listed, and PATCH/DELETE on it → 404. A foreign store's row → 404.
  - `test_price_edit_on_approved_goes_pending`: an approved row with a new price → `status=="pending"`. A name-only edit → stays `approved`.
  - `test_photo_on_approved_409`.
  - `test_rejected_edit_resubmits`: rejected + any edit → pending, note cleared.
  - `test_pending_cap_429`.
  - `test_delete_204`: hard delete is OK here. Picked materials in saved rooms resolve through `material_live()` and simply stop pricing; this matches the admin delete.
- [ ] **Step 2:** Run. Expect FAIL. **Step 3:** Implement. **Step 4:** Run `pytest tests/test_seller_materials.py -q`. Expect PASS.
- [ ] **Step 5:** Commit `feat(seller): shops add tile and parquet/laminate, pending review`.

### Task B5: Material moderation

**Files:** Modify `routers/admin_moderation.py` and its schemas (`PendingOut` gains `materials: list[PendingMaterialOut] = []`). Test `tests/test_moderation_materials.py` (pattern of `test_moderation_wallpapers.py`).

**Interfaces:** `PendingMaterialOut` = `SellerMaterialOut` + `store_id`, `store_name`. Endpoints `POST /admin/moderation/materials/{id}/approve` → 204 sets `approved`, clears the note. `POST /admin/moderation/materials/{id}/reject` with body `RejectIn` → 204 sets `rejected` + note. Both answer 409 on a row that is not pending.

- [ ] **Step 1: Failing tests:** `test_pending_lists_materials`, `test_approve_material`, `test_reject_material_with_note`, `test_non_admin_403`, `test_not_pending_409`.
- [ ] **Step 2–4:** Run → FAIL. Implement. Run `pytest tests/test_moderation_materials.py tests/test_moderation_wallpapers.py -q` → PASS.
- [ ] **Step 5:** Commit `feat(moderation): approve/reject shop tile and parquet`.

### Task B6: Estimate: tile size from columns, surface-aware medians

**Files:** Modify `services/estimate_catalog.py` (`pick_median_finishes`) and `services/smeta.py` (`_tile_stand_in` and its callers at ~1167 wall, ~1287 backsplash, ~1943 floor; floor tile line ~1287 `by_material["tile"]`). Test `tests/test_estimate_catalog.py`.

**Interfaces:**
- `material_tile_size(m: Material) -> tuple[int, int] | None`: the columns when both are set, else `tile_size_mm(m.name_uz)`.
- `pick_median_finishes` keeps every existing key unchanged. For plitka it **also** fills `f"{key}@pol"` and `f"{key}@devor"` for `key` in (`finish:plitka`, `tile_size_key(size)`). A row joins `@s` when `surface is None or surface in (s, "both")`.
- `_tile_stand_in(catalog, sizes, surface: str | None = None)`: tries the `@surface` key first, then the plain key. Wall and backsplash pass `"devor"`; the floor passes `"pol"`.

- [ ] **Step 1: Failing tests:**
  - `test_size_from_columns_beats_name`: name «Kafel 30x30» with columns 600/600 → grouped under `finish:plitka:600x600`.
  - `test_surface_groups`: a devor-only tile is absent from `finish:plitka@pol` and present in `finish:plitka@devor` and plain `finish:plitka`.
  - `test_stand_in_prefers_surface`: with a cheap wall tile and a dear floor tile, `_tile_stand_in(cat, [], "pol")` returns the floor tile.
- [ ] **Step 2–4:** Run → FAIL. Implement. Run `pytest tests/test_estimate_catalog.py tests/test_estimate_router.py tests/test_backsplash.py -q` → PASS.
- [ ] **Step 5:** Commit `feat(estimate): tile size from the product, medians by floor/wall`.

## Web (andoza_ai frontend)

### Task W1: Furniture types on the web

**Files:** `frontend/src/lib/furnitureCatalog.ts` (`FurnitureCategory`, `CATEGORY_LABELS`), `components/dokon/ShopHome.tsx:39`, `lib/api/admin.ts:13` (`ADMIN_FURNITURE_CATEGORIES`), `pages/dokon/admin/labels.ts` (`CATEGORY_KEYS`), `pages/seller/SellerModelFormDialog.tsx` (11 types in Global Constraints order, room `<select>` removed, `room_type` from `roomTypeFor(category)` on create), `pages/seller/ModelEditDialog.tsx` (11 types, no room field, never sends `room_type`), locales uz/ru/en (`studio.lib.category.*` and the admin category keys; relabel the existing 7, add 4).
New helper: `frontend/src/lib/furnitureTypes.ts`, which exports `FURNITURE_TYPES: readonly FurnitureCategory[]` (grid order) and `roomTypeFor(c: FurnitureCategory): 'oshxona'|'yotoqxona'|'hammom'|null`.

- [ ] **Step 1: Failing tests:** `furnitureTypes.test.ts` (order and `roomTypeFor` map). Update `SellerPage.test.tsx` / `ModelEditDialog.test.tsx`: no room select; creating with «Oshxona mebeli» posts `category=oshxona, room_type=oshxona`; an edit posts no `room_type`.
- [ ] **Step 2–4:** Run `cd frontend && npx vitest run src/lib/furnitureTypes.test.ts src/pages/seller` → FAIL. Implement. Rerun → PASS. Then run `npx tsc --noEmit`.
- [ ] **Step 5:** Commit `feat(web): 11 furniture types, no separate room on the seller form`.

### Task W2: Admin moderation shows tile/parquet

**Files:** `frontend/src/lib/api/seller.ts` (the `materials?: PendingMaterial[]` type plus `approveMaterial(id)` and `rejectMaterial(id, note)`), `pages/dokon/admin/ModerationQueue.tsx` (a section that lists photo, name, shop, category label, finish, size «60×60 sm», surface, price/m², with approve/reject like wallpapers), locales.

- [ ] **Step 1: Failing test** in `ModerationQueue.test.tsx`: a pending tile renders «Glyanets», «60×60», «Pol». Approve calls `POST /admin/moderation/materials/{id}/approve`. A response with no `materials` key renders as before.
- [ ] **Step 2–4:** vitest → FAIL. Implement. Rerun → PASS.
- [ ] **Step 5:** Commit `feat(admin): review shop tile and parquet`.

### Task W3: Floor picker asks for floor tiles

**Files:** `lib/api/materials.ts` (`MaterialParams.surface?: 'pol'|'devor'`), `components/studio/design-panel/WallFloorTargetPanel.tsx:63`, `components/studio/AddObjectSheet.tsx:192` (pass `surface: 'pol'` when the category is `plitka`; add it to the query key).

- [ ] **Step 1: Failing test** (new `WallFloorTargetPanel.surface.test.tsx`, `getMaterials` mocked): floor type tile → called with `{category:'plitka', surface:'pol', …}`. Parquet → no surface.
- [ ] **Step 2–4:** vitest → FAIL. Implement. Rerun → PASS. Then run the full `npx vitest run` and `npx tsc --noEmit`, and `cd backend && pytest -q`.
- [ ] **Step 5:** Commit `feat(studio): floor tile list shows floor tiles only`. Push. Open PR → `master` (do not merge).

## Mobile (this repo)

### Task M1: Furniture type grid

**Files:**
- Create: `lib/screens/business/furniture_types.dart`. Exports `const furnitureTypes = ['oshxona','karavot','divan','stol','stul','shkaf','bolalar','ofis','hammom','lampa','boshqa']`, `String furnitureTypeLabel(AppLocalizations l, String code)` (unknown → «Boshqa»), `IconData furnitureTypeIcon(String code)`, `String? roomTypeFor(String code)`, and the widget `FurnitureTypeGrid({required String? value, required ValueChanged<String> onChanged, bool enabled = true})` (3 columns, icon + label, selected tile highlighted, no horizontal scroll).
- Modify: `lib/screens/business/add_product_screen.dart`: grid at the top of the form under a heading; `_category` starts null; submitting without one shows `addProductNeedType` and scrolls to the grid; the room dropdown and `_rooms` are removed; `createProduct(roomType: roomTypeFor(_category!))`.
- Modify `.arb` ×3: keys `furnitureTypeOshxona`, `…Karavot`, `…Divan`, `…Stol`, `…Stul`, `…Shkaf`, `…Bolalar`, `…Ofis`, `…Hammom`, `…Lampa`, `…Boshqa`, plus `addProductType` (heading) and `addProductNeedType`. uz/ru/en text: uz as in Global Constraints. ru: «Кухонная мебель, Мебель для спальни, Диван / кресло, Стол, Стул, Шкаф / стеллаж, Детская мебель, Офисная мебель, Мебель для ванной, Освещение, Другое». en: «Kitchen, Bedroom, Sofa / armchair, Table, Chair, Wardrobe / shelving, Kids, Office, Bathroom, Lighting, Other».
- Test: `test/widget/furniture_type_grid_test.dart`.

- [ ] **Step 1: Failing tests:** all 11 labels visible at a 320-pt width with no overflow (and again at text scale 1.3). Tapping «Stul» calls `onChanged('stul')`. `roomTypeFor` → oshxona/yotoqxona/hammom/null. In AddProductScreen, «Xona» is no longer found and submitting with no type shows the `addProductNeedType` text.
- [ ] **Step 2:** Run `flutter gen-l10n && flutter test test/widget/furniture_type_grid_test.dart`. Expect FAIL.
- [ ] **Step 3:** Implement. **Step 4:** Rerun → PASS.
- [ ] **Step 5:** Commit `feat(seller): furniture type as an 11-tile grid, room derived`.

### Task M2: Seller material model, repository, provider

**Files:** Create `lib/models/seller_material.dart`, `lib/repositories/seller_material_repository.dart`, and `lib/providers/seller_material_provider.dart`. Test `test/unit/seller_material_test.dart`.

**Interfaces:**
- `enum SellerMaterialCategory { plitka, parket, laminat }` (wire name = enum name).
- `class SellerMaterial { id, category, name, priceUzs, imageUrl, status (ModerationStatus), moderationNote, finish (String?), tileWMm, tileHMm, surface, thicknessMm, createdAt; factory fromJson }`.
- `SellerMaterialRepository(ApiClient)`: `Future<List<SellerMaterial>> list()`; `Future<SellerMaterial> add({required List<int> bytes, required String filename, required String contentType, required SellerMaterialCategory category, required String name, required int priceUzs, String? finish, int? tileWMm, int? tileHMm, String? surface, double? thicknessMm})`; `Future<SellerMaterial> update(String id, {…same optional fields, List<int>? bytes})`; `Future<void> delete(String id)`. All use `uploadFiles` / `delete`, like the wallpapers.
- Providers: `sellerMaterialRepositoryProvider`, `shopMaterialsProvider` (`FutureProvider.autoDispose<List<SellerMaterial>>`). A 404 (backend without the endpoint yet) yields `[]`, so the seller home counts never break.

- [ ] **Step 1: Failing tests:** `shopMaterialsProvider` gives `[]` on an `ApiException(404)`; `fromJson` for a tile and a laminat (null tile fields). `add` sends `category=plitka`, `finish=matte`, `tile_w_mm=300`, `tile_h_mm=600`, `surface=both` (fake ApiClient, as in `business_repository_test.dart`).
- [ ] **Step 2–4:** Run → FAIL. Implement. Rerun → PASS.
- [ ] **Step 5:** Commit `feat(seller): seller material model and repository`.

### Task M3: Finish form (tile / board)

**Files:** Create `lib/screens/business/add_finish_screen.dart`: `AddFinishScreen({required FinishKind kind, SellerMaterial? material})` with `enum FinishKind { tile, board }`. Routes in `lib/config/router.dart`: `/business/add-tile` and `/business/add-board` (root navigator; `extra` = `SellerMaterial?` for edit). `.arb` ×3 for every label below. Test `test/widget/add_finish_test.dart`.

Form, top to bottom:
- **Tile:** photo (camera/gallery, as in AddProductScreen); name; «Yuzasi» segmented Glyanets/Mat; «O'lchami» chips 30×30 · 30×60 · 60×60 · 60×120 · Boshqa (Boshqa shows two cm fields, each 5–200); «Qayerga» segmented Pol/Devor/Ikkalasiga; «Narxi, so'm/m²».
- **Board:** photo; name; «Turi» segmented Parket/Laminat; price/m²; «Qalinligi, mm (ixtiyoriy)».
- Every required field shows its own error on submit. Uses `UnsavedChangesGuard`. Submit → repository `add`/`update` → snackbar «Tekshiruvga yuborildi» → pop, and invalidate `shopMaterialsProvider`.
- Edit of an approved row: the photo is locked. Changing price, size, finish, surface, type or thickness shows a confirm dialog («Narx yoki xususiyat o'zgarsa, mahsulot qayta tekshiruvga tushadi») before saving.
- Server errors map like the wallpaper form: 429 → too many pending; 409 → photo locked; else a generic error.

- [ ] **Step 1: Failing tests:** an empty tile submit shows the finish, size, surface, price and photo errors. «Boshqa» with 0 → error. A valid tile calls `add` with mm values 600/600 and `surface=both` (fake repo through a provider override). Board mode shows no finish/size/surface fields. An approved edit with a changed price shows the confirm dialog.
- [ ] **Step 2–4:** Run → FAIL. Implement. Rerun → PASS.
- [ ] **Step 5:** Commit `feat(seller): tile and parquet/laminate forms`.

### Task M4: 4-card sheet, «My products» tab, home counts

**Files:**
- `lib/screens/business/add_product_type_sheet.dart`: `enum AddProductType { furniture, wallpaper, tile, board }`; a 2×2 grid (Mebel, Oboy, Kafel «Glyanets yoki mat, o'lcham, m² narx», Parket / laminat «Parket yoki laminat, m² narx»); tile → `/business/add-tile`, board → `/business/add-board`.
- `lib/screens/business/shop_products_screen.dart`: third tab «Kafel va parket» (the TabController length becomes 3), a list of `shopMaterialsProvider` with the same status filter chips, a tile showing photo, name, category label, «60×60 sm · Glyanets · Pol» or «Laminat · 8 mm», price/m², status, and edit/delete. The FAB on tab 3 opens a two-option bottom sheet: Kafel / Parket-laminat.
- `lib/screens/home/seller_home_block.dart`: «In catalog», «In review» and the rejected count include `shopMaterialsProvider` rows. Refresh also invalidates it.
- `.arb` ×3 for the new strings.
- Tests: update `test/widget/shop_products_test.dart`, `seller_home_block_test.dart`, and a new `test/widget/add_product_type_sheet_test.dart`.

- [ ] **Step 1: Failing tests:** the sheet shows 4 cards, and tapping Kafel pushes `/business/add-tile`. The products screen has 3 tabs, and the third lists a pending tile with «Tekshiruvda». The home «In review» count = pending furniture + wallpapers + materials.
- [ ] **Step 2–4:** Run → FAIL. Implement. Rerun → PASS.
- [ ] **Step 5:** Commit `feat(seller): tile/parquet in the add sheet, products tab and home counts`.

### Task M5: Docs + full check + PR

- [ ] Update `docs/API.md` (the `/seller/materials` endpoints and fields, `/materials?surface`, furniture types) and `docs/ARCHITECTURE.md` if it lists the business screens.
- [ ] Run `flutter gen-l10n && flutter analyze && flutter test`. Expect no issues and all tests passing.
- [ ] Commit `docs: seller materials and furniture types`. Push. Open PR → `main` (do not merge). Note that it depends on andoza_ai's PR (the new endpoints 404 on the old backend; the tab then shows an error state, and furniture/wallpaper are unaffected).
