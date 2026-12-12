# Scan result room-type grid: implementation plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** On the «Skan natijasi» page, replace the sideways chip row with a 3-column icon grid that shows all 10 room types. After a pick, the grid folds into a «✓ type · O'zgartirish» line.

**Architecture:** Add a `RoomTypeGrid` widget next to the existing chips in `room_type_picker.dart`. Add a `ScanRoomTypeSection` that owns the folded/unfolded state. Then rewire `_roomTypeSection` on the review page to use the section. The room wizard and quick-room screens keep `RoomTypePicker` as is.

**Tech Stack:** Flutter, Material icons, flutter_test widget tests, ARB l10n (`flutter gen-l10n`).

**Spec:** `docs/superpowers/specs/2026-12-12-scan-room-type-grid-design.md`

## Global Constraints
- All user text goes through `AppLocalizations`. Add each key to `app_uz.arb` (with a `@key` description), `app_ru.arb` and `app_en.arb` together, then run `flutter gen-l10n`.
- `roomKabinet` labels: uz «Uy kabineti», ru «Домашний кабинет», en «Home study».
- Keep the tile keys `ValueKey('roomType_<type>')`; existing tests find types by them.
- Tiles must be at least 48 pt tall. Names wrap to at most 2 lines and are never cut off or spill out of the card.
- On this page the room type stays required, and a second tap on the picked tile keeps the pick.
- No server change.

## Review Focus
- A 320 pt wide phone with text scale 1.3: no tile overflows and all 10 are on screen inside the card. Test in Task 1.
- Russian labels are the longest («Домашний кабинет», «Учебный класс»): they must wrap, not overflow. Test in Task 1.
- An unknown type, tapping «Davom etish» while the grid is open: the card turns red and is scrolled into view. Test in Task 2.
- A known type, «O'zgartirish», then a different type picked: the plan saved on «Davom etish» carries the new type. Test in Task 2.
- A pick, «O'zgartirish», then the same tile tapped again: the card folds back with the same type, not cleared. Test in Task 2.

---

### Task 1: `RoomTypeGrid` widget and the label rename

**Files:**
- Modify: `lib/widgets/room/room_type_picker.dart`
- Modify: `lib/utils/room_type_size.dart` (add `IconData roomTypeIcon(String type)`)
- Modify: `lib/l10n/app_uz.arb`, `lib/l10n/app_ru.arb`, `lib/l10n/app_en.arb`
- Test: `test/widget/room_type_grid_test.dart`

**Interfaces:**
- Produces: `class RoomTypeGrid extends StatelessWidget { const RoomTypeGrid({super.key, required String? value, required ValueChanged<String> onPicked}); }`. It renders `kRoomTypes` in order, 3 per row, as tiles keyed `ValueKey('roomType_$type')`. `onPicked` fires with the tapped type, the already-picked one included; it never sends null.
- Produces: `IconData roomTypeIcon(String type)` with this mapping: mehmonxona `Icons.weekend_outlined`, yotoqxona `Icons.bed_outlined`, bolalar `Icons.child_care_outlined`, oshxona `Icons.kitchen_outlined`, kabinet `Icons.menu_book_outlined`, hammom `Icons.bathtub_outlined`, balkon `Icons.balcony_outlined`, dahliz `Icons.door_front_door_outlined`, ofis `Icons.business_center_outlined`, sinf `Icons.school_outlined`, anything else `Icons.home_outlined`.

- [ ] **Step 1: Write the failing tests** in `test/widget/room_type_grid_test.dart`:
  - `all ten tiles fit at 320pt and text scale 1.3`: set the surface to 320×700, wrap in `MediaQuery(textScaler: TextScaler.linear(1.3))` with the ru locale. For every type in `kRoomTypes`, expect `find.byKey(ValueKey('roomType_$type'))` to find one widget whose rect lies inside the grid's rect. Expect `tester.takeException()` to be null (no overflow).
  - `tapping a tile reports it, picked tile included`: `value: 'ofis'`, tap `roomType_ofis`, expect `onPicked('ofis')`; tap `roomType_sinf`, expect `onPicked('sinf')`.
  - `picked tile is marked selected`: `tester.getSemantics(find.byKey(ValueKey('roomType_ofis')))` has the `isSelected` flag, and `roomType_sinf` does not.
  - `kabinet is labelled Uy kabineti`: with the uz locale, `find.text('Uy kabineti')` finds one widget.
- [ ] **Step 2: Run** `flutter test test/widget/room_type_grid_test.dart`. Expected: FAIL (`RoomTypeGrid` is undefined).
- [ ] **Step 3: Implement** `roomTypeIcon` and `RoomTypeGrid`, and change the three `roomKabinet` values (keep the `@roomKabinet` description current). Run `flutter gen-l10n`.
  - Build the rows with `Row` and `Expanded` tiles (3 per row, padding the last row with empty `Expanded`s) instead of a fixed-height `GridView`, so a tile grows with two-line text.
  - Each tile is an `InkWell` with the icon above the label, wrapped in `Semantics(selected:, button: true)`.
  - The picked tile has a `DesignTokens.primaryBlue` fill with white icon and label; the others have a `DesignTokens.borderGray` hairline on white.
  - The label uses `maxLines: 2` and `textAlign: center`.
- [ ] **Step 4: Run** `flutter test test/widget/room_type_grid_test.dart test/widget/room_wizard_test.dart test/widget/quick_room_test.dart`. Expected: PASS. The wizard and quick-room screens are untouched.
- [ ] **Step 5: Commit**: `git add lib/widgets/room/room_type_picker.dart lib/utils/room_type_size.dart lib/l10n test/widget/room_type_grid_test.dart && git commit -m "feat(room-type): icon grid of all room types; Kabinet → Uy kabineti"`

### Task 2: Folding section on the scan result page

**Files:**
- Modify: `lib/screens/scanning/room_scan_review_page.dart` (`_roomTypeSection`, and the tile tap path through `_setRoomType`)
- Modify: `lib/widgets/room/room_type_picker.dart`: add `ScanRoomTypeSection`. Remove `compact`, `CompactChoiceChip` and `CompactChipRow` if nothing else uses them (`grep -rn "compact: true\|CompactChoiceChip\|CompactChipRow" lib`).
- Modify: `lib/l10n/app_*.arb`: add `scanReviewRoomTypeChange` («O'zgartirish» / «Изменить» / «Change»).
- Modify: `test/widget/room_scan_review_room_type_test.dart`, `test/widget/room_scan_review_openings_test.dart` (lines ~193–220 look for `ChoiceChip` under `roomType_*`; point them at the grid tiles instead)

**Interfaces:**
- Consumes: `RoomTypeGrid(value:, onPicked:)` from Task 1.
- Produces: `class ScanRoomTypeSection extends StatefulWidget { const ScanRoomTypeSection({super.key, required String? value, required ValueChanged<String> onPicked, required bool askedBecauseUnknown, required bool missing}); }`.
  - It starts unfolded when `value == null`; otherwise it starts folded.
  - Folded, it shows `Key('scan-room-type-folded')`: a ✓ icon, `roomTypeLabel(value)`, and a `TextButton` with `scanReviewRoomTypeChange` keyed `Key('scan-room-type-change')`.
  - A pick calls `onPicked` and folds. «O'zgartirish» unfolds.
  - Unfolded, when `askedBecauseUnknown` is true, it keeps today's framed card (`Key('scan-room-type-ask')`): title `wizardRoomTypeQuestion`, subtitle `scanReviewRoomTypeUnknown`, or `scanReviewRoomTypeRequired` plus a red border when `missing`. The grid sits below.
  - Unfolded with a known type (after «O'zgartirish»), it shows the label `scanReviewRoomType` above the grid, with no frame.
  - Fold and unfold use `AnimatedSize` (200 ms).

- [ ] **Step 1: Write the failing tests** in `room_scan_review_room_type_test.dart`, using its `_pump` and `_continue` helpers:
  - `unknown type shows the grid, a pick folds it`: `_plan(roomType: null)`. Expect `scan-room-type-ask` and the `roomType_sinf` tile. Tap `roomType_sinf`, then pumpAndSettle. Expect `scan-room-type-folded` and `find.text("O'quv xonasi")`. Expect no `roomType_ofis` tile.
  - `O'zgartirish unfolds; re-tapping the picked tile keeps it`: after the pick above, tap `scan-room-type-change`. Expect the grid. Tap `roomType_sinf` again. Expect it to fold with «O'quv xonasi».
  - `known type starts folded and can be changed`: `_plan(roomType: 'mehmonxona')`. Expect `scan-room-type-folded` with «Mehmonxona». Tap «O'zgartirish», tap `roomType_ofis`, then `_continue`. Expect the persisted override's `roomType == 'ofis'`. Read it from `_FakePersistence`, recording the `override` it gets.
  - `Continue with no type turns the card red and scrolls to it`: `_plan(roomType: null)`. Scroll the list to the bottom, then `_continue`. Expect `find.text(l10n.scanReviewRoomTypeRequired)`. Expect the `scan-room-type-ask` rect top to be ≥ 0 (visible). Expect the route to stay on the review page.
- [ ] **Step 2: Run** `flutter test test/widget/room_scan_review_room_type_test.dart`. Expected: FAIL.
- [ ] **Step 3: Implement** `ScanRoomTypeSection`, the new l10n key (`flutter gen-l10n`), and switch `_roomTypeSection` to it.
  - Pass `missing: _typeMissing && _plan.roomType == null` and `askedBecauseUnknown: _askType`.
  - `onPicked: _setRoomType`.
  - The section keeps its two places on the page: the top for unknown, below the openings editor for known. Keep `_askKey` on the top one.
- [ ] **Step 4: Update** `room_scan_review_openings_test.dart` for the grid tiles. A known-type plan now starts folded, so tap `scan-room-type-change` before tapping a tile.
- [ ] **Step 5: Run** `flutter analyze` (expect no issues) and `flutter test` (expect all pass).
- [ ] **Step 6: Screenshots**: render the page before (main) and after for an unknown type, a picked type and a known type, uz locale, 390×844. Save them to the shared notes folder `/Users/mac/Library/Application Support/Claude/side-session-notes/local_3ce3a773-1672-407c-b757-129cfbbb5bf0/room-type-grid/`. A golden-style widget test that writes PNGs, or the simulator, will do; only one iOS simulator run may happen at a time on this Mac.
- [ ] **Step 7: Commit and open the PR**:
  - `git add` the changed files plus the spec and this plan (`docs/superpowers/specs/2026-12-12-scan-room-type-grid-design.md`, `docs/superpowers/plans/2026-12-12-scan-room-type-grid.md`).
  - Commit `feat(scan-review): room type as an icon grid that folds after a pick`.
  - Push. Open the PR to `main` in `Begzod0766/andoza_ai_mobile` with `GH_TOKEN=$(gh auth token --user Begzod0766) gh pr create …`.
  - Do not merge.
