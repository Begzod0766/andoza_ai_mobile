# Seller Form Base Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Delete unused code, then move what the 8 seller product forms repeat into one shared base, with no change a seller or the server can see.

**Architecture:** A mixin on `ConsumerState` holds the shared fields, checks and submit flow; a scaffold widget draws the shared page; small widgets draw labels, hints, chips and swatches. Each form keeps its own fields, its validity rule and its repository call.

**Tech Stack:** Flutter, Riverpod 2, go_router, image_picker, flutter_test, gen-l10n.

**Spec:** `docs/superpowers/specs/2026-12-27-seller-form-base-design.md`

## Global Constraints

- Look, copy, validation rules and server requests do not change.
- `add_wallpaper_screen.dart`, `add_product_screen.dart`, `SellerMaterialRepository`, the router and the backend are not touched.
- The 8 existing form test files (71 `testWidgets` declarations) pass **unedited** after every commit.
- All `ValueKey`s, upload file names and the order of fields stay as they are.
- Price bounds: 1 000–20 000 000. Colour: `^#?[0-9A-Fa-f]{6}$`, sent as `#RRGGBB` upper case.
- No version bump, no store release. Merge only on the owner's word.
- Two PRs: Task 1 is PR 1 (branch `docs/seller-form-base`, so the spec and plan land with it). Tasks 2–8 are PR 2 (branch `refactor/seller-form-base`, from `origin/main`).
- Commits end with `Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>`.

## Review Focus

1. The server refuses the product (409, 429, no network): what was typed stays, the reason shows, «Saqlash» works again. → Task 2
2. The seller cancels the «qayta tekshiruv» dialog: nothing is sent and the form stays open. → Task 2
3. A photo is picked, then removed: the product is sent without a photo. → Task 2
4. A price exactly at a bound (1 000 or 20 000 000), typed with grouping spaces, is accepted; 999 and 20 000 001 are refused. → Task 2
5. Only a chip was picked, then back is pressed: the unsaved-changes dialog still appears. → Task 2

## File Structure

| File | Responsibility |
|---|---|
| `lib/screens/business/material_form/material_form_state.dart` | mixin: shared fields, checks, photo, submit flow; picker typedef |
| `lib/screens/business/material_form/material_form_scaffold.dart` | the shared page |
| `lib/screens/business/material_form/material_form_fields.dart` | label, hint, error line, note, chips, swatches, colour field, preview |
| `test/widget/material_form_test.dart` | tests of the base, through a tiny fake form |
| the 8 `add_*_screen.dart` forms | own fields, validity, repository call |

---

### Task 1: Remove unused code (PR 1)

**Files:**
- Delete in `lib/`: `features/seller_mode/seller_mode.dart`; `providers/{design_persistence,measurement,wallpaper}_provider.dart`; `repositories/{decoration,electrical,wallpaper}_repository.dart`; `utils/catalog_rail.dart`; `widgets/common/{device_rail,drag_drop_target,material_rail}.dart`; `widgets/room/room_canvas.dart`; `widgets/room_3d_rail.dart`
- Delete: `test/widget/room_canvas_test.dart`, `test/unit/catalog_rail_test.dart`
- Modify: `test/widget/{seller_mode,new_project_sheet,seller_panel_ux}_test.dart`, `lib/l10n/app_{uz,ru,en}.arb`, `docs/ARCHITECTURE.md`, `docs/API.md`

- [ ] **Step 1:** In `seller_mode_test.dart` drop the `seller_mode.dart` import and replace each `c.read(sellerModeProvider)` with `c.read(appModeProvider) == AppMode.seller`. Run `flutter test test/widget/seller_mode_test.dart`. Expected: PASS.
- [ ] **Step 2:** Delete the 13 files and 2 tests. Run `flutter analyze`. Expected: `No issues found!`
- [ ] **Step 3:** Commit `chore: remove 13 unused files`.
- [ ] **Step 4:** In the two tests that assert `findsNothing`, replace `l10n.newProjectWizardTitle` and `l10n.sellerHomeTitle` with their current Uzbek values from `app_uz.arb`, as string literals. Run both files. Expected: PASS.
- [ ] **Step 5:** With a throwaway script, list keys of `app_uz.arb` whose name is not a word in any non-generated `.dart` file of `lib/` or `test/`. Expected: 114. Remove each key and its `@key` from all three `.arb` files, keeping the order of the rest. Run `flutter gen-l10n`.
- [ ] **Step 6:** Run `flutter analyze` (a key still in use would be an undefined getter). Expected: `No issues found!` Run `flutter test`. Expected: all pass.
- [ ] **Step 7:** Docs: in `ARCHITECTURE.md` correct the provider count and the `sellerModeProvider` sentence; in `API.md` remove the rows «Bezak va elektr» and «Oboylar», after confirming with `git grep` that no remaining Dart file calls those endpoints. Commit `chore: remove 114 unused strings, update docs`.
- [ ] **Step 8:** Push and open PR 1.

---

### Task 2: The base, with the plumbing form on it

**Files:**
- Create: the three `material_form/` files and `test/widget/material_form_test.dart`
- Modify: `lib/screens/business/add_plumbing_screen.dart`, and `add_finish_screen.dart` (its `FinishImagePicker` moves out; it re-exports the name until Task 8)
- Test: `test/widget/add_plumbing_test.dart` (unedited)

**Interfaces — Produces:**

```dart
// material_form_state.dart
typedef FinishImagePicker = Future<XFile?> Function(ImageSource source);
Future<XFile?> defaultMaterialPicker(ImageSource source); // maxWidth 1600, imageQuality 88
typedef MaterialPhoto = ({List<int> bytes, String filename, String contentType});

mixin MaterialFormState<W extends ConsumerStatefulWidget> on ConsumerState<W> {
  // Each form gives:
  SellerMaterial? get editing;
  FinishImagePicker get imagePicker;
  String get photoStem;                       // 'plumbing' -> plumbing.png / plumbing.jpg
  List<TextEditingController> get extraFields; // the mixin listens to and disposes them
  bool get formValid;                         // own fields only
  bool get reviewedChanged;                   // own reviewed fields only, price excluded
  bool get hasExtraInput;                     // a chip or choice was picked
  bool get photoRequired => false;
  Future<void> save(SellerMaterialRepository repo, MaterialPhoto? photo);

  // Each form gets:
  late final TextEditingController nameField, priceField, brandField, hexField; // filled from editing
  bool get submitted; bool get busy; bool get saved; String? get submitError;
  List<int>? get photoBytes;
  bool get approved;
  bool get photoMissing;                      // submitted, required, none picked, not editing
  int? get priceValue;
  String get nameValue;                       // trimmed
  String get brandValue;                      // trimmed
  String? get colorValue;                     // '#RRGGBB' or null
  String? get changedName;                    // null when equal to editing.name
  int? get changedPrice;                      // null when equal to editing.priceUzs
  String? nameError(AppLocalizations l);
  String? priceError(AppLocalizations l);
  String? hexError(AppLocalizations l, {String? needed}); // needed: text for an empty field after submit
  bool get hasInput;                          // photo, any controller, or hasExtraInput
  Listenable get fields;                      // all controllers merged
  Future<void> pickPhoto(ImageSource source);
  void removePhoto();
  Future<void> submit();
}

// material_form_scaffold.dart
class MaterialFormScaffold extends StatelessWidget {
  const MaterialFormScaffold({super.key, required MaterialFormState form, required String title,
    required WidgetBuilder preview, required Widget photoHint, required List<Widget> Function() fields,
    double photoAspectRatio = 16 / 9, bool hintAbovePhoto = false});
}

// material_form_fields.dart
class FormLabel extends StatelessWidget { const FormLabel(String text); }
class FormHint extends StatelessWidget { const FormHint(String text, {TextStyle? style}); } // default caption, textGray
class FormErrorLine extends StatelessWidget { const FormErrorLine(String? text); }          // null -> nothing
class FormNote extends StatelessWidget { const FormNote(String text, {super.key}); }
class FormChips<T> extends StatelessWidget {
  const FormChips({required List<(T, String)> options, required T? value, required ValueChanged<T>? onPick,
    String Function(T)? keyOf, double runSpacing = DesignTokens.spacingSm});
}
class ColorNameChips extends StatelessWidget {  // 18 px dot + name (plumbing, building, plinth/radiator)
  const ColorNameChips({required List<(String, String)> presets, required String keyPrefix,
    required String? value, required ValueChanged<String>? onPick});
}
class ColorSwatches extends StatelessWidget {   // squares (ceiling, electrical, opening, paint)
  const ColorSwatches({required List<String> presets, required String keyPrefix,
    required String? value, required ValueChanged<String>? onPick});
}
class HexField extends StatelessWidget {
  const HexField({required Key fieldKey, required TextEditingController controller, required bool enabled,
    required String? errorText, Widget? prefixIcon});
}
class MaterialPreview extends StatelessWidget {
  const MaterialPreview({required List<int>? bytes, required String? url, required Widget placeholder,
    BoxFit fit = BoxFit.contain});
}
```

`submit()` order: mark submitted → stop unless name, price, photo and `formValid` are fine → for an approved row with a changed price or `reviewedChanged`, ask → `save` → invalidate `shopMaterialsProvider` → snack bar → pop. The snack bar is `finishSentForReview` for a new row, a row not approved, a reviewed change or a new photo; otherwise `finishUpdated`. Failure text: `mapErrorWithServerDetail`, or `finishFailed` when that is `errorGeneric`. `busy` and `setState` stay inside the mixin.

- [ ] **Step 1: Baseline pictures.** Before any edit, write an uncommitted `test/widget/seller_forms_golden_test.dart` that pumps all 8 forms, for every kind each accepts, in four states: empty, submitted empty, editing an approved row, photo picked. Load the app's fonts. Run `flutter test --update-goldens test/widget/seller_forms_golden_test.dart`, then again without the flag. Expected: PASS. Keep it and its images out of git through `.git/info/exclude`.
- [ ] **Step 2: Failing tests** in `material_form_test.dart`. The fake form has one chip (`hasExtraInput`, reviewed) and records each `save` with its photo:

```dart
testWidgets('price bounds, typed with spaces', ...);
  // '1 000' and '20 000 000' -> save called; '999' and '20 000 001' -> not called, finishPriceInvalid shown
testWidgets('colour code is normalised or refused', ...);
  // 'c9cdd2' -> colorValue '#C9CDD2'; '12345G' -> null and paintHexInvalid shown
testWidgets('a refused save keeps the form', ...);
  // save throws ApiException-style 409 with a detail -> detail shown, name still typed, second tap calls save again
testWidgets('cancelling the recheck sends nothing', ...);
  // approved row, chip changed, 'Bekor qilish' -> 0 saves, form still open, nothing busy
testWidgets('a removed photo is not sent', ...);
  // pick a.jpg, tap the trash badge, save -> photo == null
testWidgets('a png keeps its type', ...);
  // pick a.PNG -> filename '<stem>.png', contentType 'image/png'
testWidgets('only a chip picked still guards leaving', ...);
  // pick the chip, back -> unsaved-changes dialog; after a successful save -> no dialog
testWidgets('a failing picker says so', ...);
  // picker throws -> photoPickFailed snack bar
testWidgets('a required photo is asked for', ...);
  // photoRequired, submit -> finishNeedPhoto shown, 0 saves; editing -> not asked
```

- [ ] **Step 3:** Run `flutter test test/widget/material_form_test.dart`. Expected: FAIL, the files do not exist.
- [ ] **Step 4:** Create the three files by moving the bodies out of `add_plumbing_screen.dart`, not by rewriting them. Run the test. Expected: PASS.
- [ ] **Step 5:** Move `AddPlumbingScreen` onto the base. `save` calls `addPlumbing` or `updatePlumbing` with today's `_allFields` / `_changedFields`. Delete its `_Note` and every member the mixin now owns.
- [ ] **Step 6:** Run `flutter test test/widget/add_plumbing_test.dart test/widget/add_finish_test.dart test/widget/material_form_test.dart test/widget/seller_forms_golden_test.dart` and `flutter analyze`. Expected: PASS, no golden difference, no issues.
- [ ] **Step 7:** Commit `refactor(seller): shared material form base, plumbing on it`.

---

### Tasks 3–8: One form each, one commit each

**Consumes:** everything Task 2 produces. **Every task's steps:**

- [ ] Move the form onto the base, keeping the differences in its row.
- [ ] Run its own test file, `material_form_test.dart`, the golden test, and `flutter analyze`. Expected: PASS, no golden difference, no issues.
- [ ] Commit `refactor(seller): <form> form on the shared base`.

| Task | Form | What must stay different |
|---|---|---|
| 3 | `add_electrical` | stem `electrical`; `ColorSwatches` with `electricalPresets`; price label per metre for a cable |
| 4 | `add_building_material` | stem `material`; no variants; `colorValue` used only when the kind has a colour; pack and rate fields; own price label |
| 5 | `add_ceiling` | stem `ceiling`; a film's colour is required (`needed: ceilingNeedColor`), others optional; own price label |
| 6 | `add_plinth_radiator` | stem `plinth` or `radiator`; body material first; a panel clears the sections |
| 7 | `add_opening` | stem `door` or `window`; photo required; 4:3 photo; hint in `body2`; own titles; swatches use `paintPresets` |
| 8 | `add_paint`, then `add_finish` (two commits) | paint: stem `paint`, colour required and reviewed, `cover` fit, 24 px colour box in the hex field, enamel note under the name, pack before price, coverage after. finish: stem `finish`, photo required, 4:3, `cover` on white, hint above the photo, no brand or colour, a cleared thickness or face size counts as no change |

`photoMissing` differs in Task 7: a door or window being edited without a saved `imageUrl` is still asked for a photo (today's `_hasPhoto`), so `add_opening` overrides it. `add_finish` uses the mixin's rule: only a new product is asked.

After `add_finish`, remove its `FinishImagePicker` re-export; the forms import the type from `material_form_state.dart`.

- [ ] **Final step 1:** Run `git grep -nE "class _Note|class _EditNote|_confirmRecheck|const _minPrice" -- 'lib/screens/business/add_*'`. Expected: matches only in `add_wallpaper_screen.dart`, if any.
- [ ] **Final step 2:** Run `flutter analyze` and the full `flutter test`. Expected: no issues, all pass.
- [ ] **Final step 3:** Add one line about `material_form/` to `docs/ARCHITECTURE.md`, delete the golden test and its images, commit, push, open PR 2 with the before/after line counts.
