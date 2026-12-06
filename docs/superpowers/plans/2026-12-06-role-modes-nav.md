# Rol rejimlari (xaridor / sotuvchi / usta) — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Every role gets its own bottom menu:
- seller: Uy · Buyurtmalar · [+] · Murojaatlar · Profil;
- usta: Uy (new usta panel) · Do'kon · [+] · Murojaatlar · Profil.

**Architecture:**
- The bool `sellerModeProvider` is replaced by `appModeProvider` (`AppMode` enum).
- Each mode's 5 slots are described by one pure config (`modeNavSlots`); `AppShell` reads that config.
- New `UstaPanelScreen`; `HomeRoute` picks the panel by mode.
- Backend does not change.

**Tech Stack:** Flutter, Riverpod (`FutureProvider`/`Notifier`), go_router `ShellRoute`, `shared_preferences`, flutter_test.

**Spec:** `docs/superpowers/specs/2026-12-06-role-modes-nav-design.md`. Read it before starting.

**Start condition:**
- Begin only after the PR of session `local_c0390c5d` («Mening do'konim» UI clean-up) is merged.
- Branch from fresh `origin/main` in its own worktree.

## Global Constraints

- Every user-facing string goes through `AppLocalizations`. Add each key to `lib/l10n/app_uz.arb` (with a `@key` description), `app_ru.arb` and `app_en.arb` together, then run `flutter gen-l10n`.
- `AppShell`'s `Scaffold` gets no `extendBody: true`.
- Routes that become tabs (`/business/orders`, `/business/inquiries`, `/business/leads`) stay inside the `ShellRoute`, with no `parentNavigatorKey`.
- The buyer (ordinary user) menu and screens stay byte-for-byte the same in behaviour.
- Do not change `pubspec.yaml` `version:`.
- Never log request or response bodies.
- Commit trailer: `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.
- Every task ends with `flutter analyze` → "No issues found!" and `flutter test` → all pass.

## Review Focus

1. **Roles not loaded yet, or the roles request failed** → buyer menu, no flicker into another mode. Tested in Task 1 and Task 4.
2. **Saved mode no longer matches the roles** (an usta role removed; an old `app_mode.buyer_preferred` from the seller era) → the role's default is used, and the old key is migrated once. Tested in Task 1.
3. **Switching mode while standing on a tab the new mode doesn't have** (e.g. on Buyurtmalar, switch to buyer) → app lands on `/`, no blank or stale tab. Tested in Task 7.
4. **Badge source fails or is still loading** → no badge and no crash; counts above 9 show «9+». Tested in Task 3 and Task 4.
5. **Deep link to `/business/orders` in buyer mode** → no slot highlighted, the back arrow is still shown, back goes to `/business`. Tested in Task 2 and Task 5.

---

### Task 1: `AppMode` and `appModeProvider`

**Files:**
- Create: `lib/features/app_mode/app_mode.dart`
- Modify: `lib/features/seller_mode/seller_mode.dart`
  - Reduce it to a single derived provider:
    ```dart
    final sellerModeProvider = Provider<bool>((ref) => ref.watch(appModeProvider) == AppMode.seller);
    ```
  - Remove the old `buyerModePreferredProvider`.
- Test: `test/unit/app_mode_test.dart`

**Interfaces:**
- Produces:
  - `enum AppMode { buyer, seller, usta }`
  - `List<AppMode> availableModes(AccountRoles roles)`. Order is the default first:
    - shop + usta → `[seller, usta, buyer]`
    - shop only → `[seller, buyer]`
    - usta only → `[usta, buyer]`
    - neither → `[buyer]`
  - `const appModePrefKey = 'app_mode.preferred'`; `const legacyBuyerPrefKey = 'app_mode.buyer_preferred'`.
  - `final appModePreferenceProvider = NotifierProvider<AppModePreference, AppMode?>(...)`.
    - `Future<void> set(AppMode mode)` stores `mode.name`.
    - `build()` loads asynchronously like today's `BuyerModePreference`.
    - On load, if `legacyBuyerPrefKey == true`, it treats the value as `AppMode.buyer`, writes `appModePrefKey` and removes the legacy key.
  - `final appModeProvider = Provider<AppMode>`:
    - roles `valueOrNull == null` → `buyer`;
    - otherwise the saved mode if it is in `availableModes(roles)`, else `availableModes(roles).first`.

- [ ] **Step 1: Write the failing tests** in `test/unit/app_mode_test.dart`, with a `ProviderContainer` and `accountRolesProvider` overridden:
  - `availableModes` returns the four lists above for: `AccountRoles(roles: ['user'])`, `['user','shop_owner']`, `['user','usta']`, `['user','shop_owner','usta']`.
  - roles still loading (a never-completing future) → `appModeProvider == AppMode.buyer`.
  - roles error → `AppMode.buyer`.
  - usta only, nothing saved → `AppMode.usta`.
  - usta only, saved `'seller'` → `AppMode.usta` (invalid for the roles).
  - shop + usta, saved `'usta'` → `AppMode.usta`.
  - `SharedPreferences.setMockInitialValues({legacyBuyerPrefKey: true})`, shop only → `AppMode.buyer`; afterwards prefs hold `appModePrefKey == 'buyer'` and no legacy key.
- [ ] **Step 2: Run** `flutter test test/unit/app_mode_test.dart`. Expected: FAIL (file/symbols missing).
- [ ] **Step 3: Implement** `app_mode.dart` as in the Interfaces block. Cut `seller_mode.dart` down to the derived provider.
- [ ] **Step 4: Update** `test/widget/seller_mode_test.dart` and `lib/screens/profile/e4_profile_settings_screen.dart:169`, which use `buyerModePreferredProvider`:
  - switching to buyer: `appModePreferenceProvider.notifier.set(AppMode.buyer)`;
  - switching back: `set(AppMode.seller)`;
  - test prefs `{buyerModePrefKey: true}` → `{appModePrefKey: 'buyer'}`.
  - The profile UI itself changes in Task 7.
- [ ] **Step 5: Run** `flutter test`. Expected: all PASS, including the unchanged seller-mode widget tests.
- [ ] **Step 6: Commit**: `feat(app-mode): AppMode enum and appModeProvider (seller pref migrated)`.

### Task 2: Per-mode menu config

**Files:**
- Create: `lib/features/app_mode/mode_nav.dart`
- Test: `test/unit/mode_nav_test.dart`

**Interfaces:**
- Consumes: `AppMode` (Task 1).
- Produces:
  - `enum PlusAction { newProject, addProduct, addPortfolioWork }`
  - `enum NavBadge { none, sellerOrders, sellerInquiries, ustaLeads }`
  - `class ModeNavSlot { final String? route; final NavBadge badge; }`. A null route means the "+" slot.
  - `List<ModeNavSlot> modeNavSlots(AppMode mode)` — exactly 5 slots:
    - buyer: `/`, `/shop/s1`, `+`, `/masters/u1`, `/profile`
    - seller: `/`, `/business/orders` (sellerOrders), `+`, `/business/inquiries` (sellerInquiries), `/profile`
    - usta: `/`, `/shop/s1`, `+`, `/business/leads` (ustaLeads), `/profile`
  - `PlusAction plusActionFor(AppMode mode)`: buyer→newProject, seller→addProduct, usta→addPortfolioWork.
  - `int? tabIndexFor(AppMode mode, String location)`:
    - `/` → 0;
    - otherwise match the first two path segments against each slot route's first two segments (so `/shop/s9` → 1 for buyer and usta);
    - `/business/orders/...` → 1 only in seller mode;
    - no match → null.
  - Keep `AppShell.tabIndexFor(String)` as a thin wrapper `tabIndexFor(AppMode.buyer, location)`, only if existing tests call it; otherwise delete it and update callers.

- [ ] **Step 1: Write the failing tests:**
  - `modeNavSlots(m).length == 5` for every mode; slot 2 route is null for every mode.
  - The exact route lists above.
  - `tabIndexFor(AppMode.seller, '/business/orders') == 1`.
  - `tabIndexFor(AppMode.seller, '/business/inquiries') == 3`.
  - `tabIndexFor(AppMode.buyer, '/business/orders') == null` (Review Focus 5).
  - `tabIndexFor(AppMode.usta, '/business/leads') == 3`.
  - `tabIndexFor(AppMode.usta, '/shop/s1/p/4') == 1`.
  - `tabIndexFor(AppMode.seller, '/masters/u1') == null`.
  - `tabIndexFor(any, '/profile/e5') == 4`.
- [ ] **Step 2: Run** `flutter test test/unit/mode_nav_test.dart`. Expected: FAIL.
- [ ] **Step 3: Implement** `mode_nav.dart`.
- [ ] **Step 4: Run** the test. Expected: PASS.
- [ ] **Step 5: Commit**: `feat(app-mode): per-mode bottom menu config`.

### Task 3: Badge on `MagicNavItem`

**Files:**
- Modify: `lib/widgets/nav/magic_nav_bar.dart`
- Modify: the three `.arb` files (new key `navBadgeSemantic`)
- Test: `test/widget/magic_nav_bar_test.dart` (existing file if present, otherwise create)

**Interfaces:**
- Produces:
  - `MagicNavItem({..., int badgeCount = 0})`.
  - The bar draws a small red pill on the icon's top-right:
    - text `'$badgeCount'`, or `'9+'` when `> 9`;
    - nothing when `0`.
  - The slot's semantics label becomes `l10n.navBadgeSemantic(label, count)` when count > 0.
  - Copy: uz `"{label}, {count} ta yangi"`, ru `"{label}, новых: {count}"`, en `"{label}, {count} new"`.

- [ ] **Step 1: Write failing widget tests:**
  - `badgeCount: 3` → `find.text('3')` found, `find.bySemanticsLabel('Murojaatlar, 3 ta yangi')` found;
  - `badgeCount: 12` → `find.text('9+')`;
  - `badgeCount: 0` → no badge text.
- [ ] **Step 2: Run.** Expected: FAIL.
- [ ] **Step 3: Implement** the badge, add the l10n key and run `flutter gen-l10n`.
- [ ] **Step 4: Run.** Expected: PASS.
- [ ] **Step 5: Commit**: `feat(nav): count badge on menu items`.

### Task 4: `AppShell` driven by the mode

**Files:**
- Modify: `lib/screens/app_shell.dart`
  - `_ShellNavBar`: replace `_routes` and the `sellerMode` branches.
  - `tabIndexFor` callers.
- Create: `lib/features/app_mode/nav_badges.dart`
- Create: `lib/screens/business/portfolio_add_flow.dart`
- Modify: `lib/screens/business/usta_portfolio_screen.dart` (its `_add` calls the shared flow)
- Modify: the `.arb` files: `navOrders` (uz «Buyurtmalar»), `navInquiries` (uz «Murojaatlar»), `navAddWork` (uz «Ish qo'shish», semantic `navAddWorkSemantic` uz «Portfolioga ish qo'shish»)
- Test: `test/widget/app_mode_shell_test.dart` (reuse `_pumpApp` from `seller_mode_test.dart` by copying it; add routes `/business/leads`, `/shop/s1`, `/masters/u1`, `/business/portfolio` as `Text` stubs)

**Interfaces:**
- Consumes:
  - `appModeProvider`, `modeNavSlots`, `plusActionFor`, `tabIndexFor` (Tasks 1–2);
  - `MagicNavItem.badgeCount` (Task 3).
- Produces:
  - `final navBadgeCountProvider = Provider.family<int, NavBadge>`. Values:
    - `sellerOrders` = count of `mySellerOrdersProvider` orders with `status == SellerOrderStage.accepted`;
    - `sellerInquiries` = `myStatsProvider` → `inquiriesNew`;
    - `ustaLeads` = count of `myLeadsProvider` with `status == LeadStatus.fresh`;
    - `none` = 0;
    - loading or error = 0.
  - Only providers of the current mode are watched, so a buyer triggers no business requests.
  - `Future<bool> addPortfolioWork(BuildContext context, WidgetRef ref)`:
    - the existing camera/gallery sheet → caption dialog → `addPortfolioItem` → `ref.invalidate(myPortfolioProvider)`;
    - returns true if uploaded; shows the error snackbar itself.
  - `AppShell` invalidates the current mode's badge source providers on `AppLifecycleState.resumed`.

- [ ] **Step 1: Write failing widget tests:**
  - **seller** (`_shopOwner` roles): labels in order `Uy, Buyurtmalar, Qo'shish(sellerHomeAdd), Murojaatlar, Profil`; no «Do'kon», no «Ustalar». Tapping «Buyurtmalar» shows `ORDERS LIST`. Inquiries badge shows `3` (from `_stats.inquiriesNew`); orders badge `1` (one `accepted` order).
  - **usta** (`AccountRoles(roles: ['user','usta'], ustaStatus: ModerationStatus.approved, ustaName: 'Ali usta')`, `myLeadsProvider` overridden with 2 fresh + 1 viewed): labels `Uy, Do'kon, Ish qo'shish, Murojaatlar, Profil`; leads badge `2`; tapping Murojaatlar shows `LEADS LIST`.
  - **buyer** (`AccountRoles(roles: ['user'])`): labels `Uy, Do'kon, Yangi loyiha, Ustalar, Profil`; no badges; the overridden business providers' fake functions record that they were never called.
  - **roles loading** (`accountRolesProvider` with a `Completer` never completed): buyer labels.
  - **badge source throws** (`myStatsProvider` throws, seller): menu renders with no inquiries badge.
- [ ] **Step 2: Run** `flutter test test/widget/app_mode_shell_test.dart`. Expected: FAIL.
- [ ] **Step 3: Implement**:
  - `nav_badges.dart` and `portfolio_add_flow.dart` (move the body of `_UstaPortfolioScreenState._add` there and keep `_busy` handling in the screen around the awaited call);
  - `_ShellNavBar` builds items from `modeNavSlots(mode)`;
  - "+" switches on `plusActionFor(mode)`: `showNewProjectSheet` / `showAddProductTypeSheet` / `addPortfolioWork`;
  - home-tour keys (`shop`, `newProject`, `masters`) are attached only when `mode == AppMode.buyer`.
- [ ] **Step 4: Run** `flutter test`. Expected: all PASS, `seller_mode_test.dart` included (update its label expectations where the old seller menu showed Do'kon/Ustalar).
- [ ] **Step 5: Commit**: `feat(app-mode): bottom menu per mode with badges; shared portfolio add flow`.

### Task 5: Screens that are tab roots

**Files:**
- Modify: `lib/screens/business/shop_orders_screen.dart`, `shop_inquiries_screen.dart`, `usta_leads_screen.dart` (AppBar leading)
- Modify: `lib/screens/home/seller_panel_screen.dart`, plus `seller_home_block.dart` if it links there. Change `context.push('/business/orders')` and `context.push('/business/inquiries')` to `context.go(...)`.
- Test: `test/widget/tab_root_screens_test.dart`

**Interfaces:**
- Consumes: `appModeProvider`, `tabIndexFor` (Tasks 1–2).
- Produces: `bool isTabRoot(WidgetRef ref, BuildContext context)` in `mode_nav.dart`, meaning `tabIndexFor(ref.watch(appModeProvider), GoRouterState.of(context).matchedLocation) != null`. Each of the three screens hides its back `IconButton` when true.

- [ ] **Step 1: Write failing tests:**
  - seller mode at `/business/orders` → no `Icons.arrow_back`;
  - buyer mode at `/business/orders` → `Icons.arrow_back` present, and tapping it lands on `/business` (Review Focus 5);
  - usta mode at `/business/leads` → no back arrow;
  - seller panel: tapping its orders entry and then the «Uy» tab leaves no orders page on the stack (`find.text('ORDERS LIST')` gone, panel shown).
- [ ] **Step 2: Run.** Expected: FAIL.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run** `flutter test`. Expected: PASS.
- [ ] **Step 5: Commit**: `feat(app-mode): orders/inquiries/leads act as tab roots`.

### Task 6: `UstaPanelScreen`

**Files:**
- Create: `lib/screens/home/usta_panel_screen.dart`
- Modify: `lib/screens/home/home_route.dart` (`switch (ref.watch(appModeProvider))` → `SellerPanelScreen` / `UstaPanelScreen` / `HomeWithProjectsScreen`)
- Modify: `.arb` files — keys below
- Test: `test/widget/usta_panel_test.dart`

**Interfaces:**
- Consumes: `myUstaProvider`, `myLeadsProvider`, `myPortfolioProvider`, `apartmentsProvider`, `accountRolesProvider`, `showNewProjectSheet`, `addPortfolioWork` (Task 4).
- Produces:
  - `const ustaIntroSeenKey = 'app_mode.usta_intro_seen'`;
  - the screen, with sections in spec order:
    1. header: `ustaName` + status chip;
    2. three equal-height stat cards (new / total / portfolio);
    3. up to 3 recent leads;
    4. portfolio strip + «Ish qo'shish»;
    5. «Mening loyihalarim»: last 3 apartments + «Hammasini ko'rish» → `/profile/e5` + «Yangi loyiha»;
    6. dismissible intro card on top until dismissed.
- New l10n keys (uz copy; ru/en translated):

  | Key | uz |
  |---|---|
  | `ustaPanelStatNew` | «Yangi» |
  | `ustaPanelStatTotal` | «Jami so'rov» |
  | `ustaPanelStatPortfolio` | «Portfolio» |
  | `ustaPanelRecent` | «Oxirgi so'rovlar» |
  | `ustaPanelNoLeads` | «Hali so'rov yo'q» |
  | `ustaPanelNoLeadsHint` | «Portfolio to'liq bo'lsa, mijozlar tezroq yozadi» |
  | `ustaPanelPortfolioEmpty` | «Ishlaringiz rasmini qo'shing — mijozlar shunga qarab tanlaydi» |
  | `ustaPanelProjects` | «Mening loyihalarim» |
  | `ustaPanelRejectedFix` | «Tuzatib qayta yuborish» |
  | `ustaPanelIntro` | «Endi bu sizning usta panelingiz. Loyihalaringiz pastda, to'liq xaridor ilovasi — Profil → Xaridor rejimi» |

  Reuse existing keys for «Ish qo'shish» (`navAddWork`), «Yangi loyiha» (`newProjectTitle`), «Hammasini ko'rish» and the status names (`business_labels.dart`).
- Navigation:
  - stat «Yangi» / «Jami so'rov» and every recent lead → `context.go('/business/leads')`;
  - stat «Portfolio» → `context.push('/business/portfolio')`;
  - rejected status → `context.push('/business/usta/edit')`;
  - project tap → the same route the Home project card opens (look up `_ProjectCard` in `home_with_projects_screen.dart:519` and reuse that path builder; extract it if private).

- [ ] **Step 1: Write failing widget tests:**
  - approved usta, 2 fresh + 1 viewed leads, 4 portfolio items, 1 apartment: shows `'Ali usta'`, the approved chip, stat values `2`, `3`, `4`; the three stat cards have equal height (`tester.getSize` equal); 3 recent leads; «Mening loyihalarim» with `Mening uyim`.
  - tap stat «Yangi» → `LEADS LIST`; tap «Hammasini ko'rish» under projects → `PROJECTS LIST`; tap «Yangi loyiha» → new-project sheet visible.
  - empty usta (0 leads, 0 portfolio, 0 apartments) → `ustaPanelNoLeads` and `ustaPanelPortfolioEmpty` texts; no crash.
  - rejected usta → `ustaPanelRejectedFix` button → `USTA EDIT` stub.
  - intro: first pump shows `ustaPanelIntro`; tap close → gone; re-pump with same prefs → still gone; prefs `ustaIntroSeenKey == true`.
  - `HomeRoute`: usta mode → `UstaPanelScreen`; seller → `SellerPanelScreen`; buyer → `HomeWithProjectsScreen`.
  - last item visible above the nav bar: scroll to the bottom; the projects button's rect bottom ≤ the nav bar's top.
- [ ] **Step 2: Run.** Expected: FAIL.
- [ ] **Step 3: Implement** the screen and `HomeRoute`; run `flutter gen-l10n`.
- [ ] **Step 4: Run** `flutter test`. Expected: PASS.
- [ ] **Step 5: Commit**: `feat(usta): usta panel as Home in usta mode`.

### Task 7: Profile mode switcher

**Files:**
- Modify: `lib/screens/profile/e4_profile_settings_screen.dart` (the `isShopOwner` `_MenuTile` around line 157)
- Modify: `.arb` files: `ustaModeToUsta` (uz «Usta rejimiga qaytish»), `ustaModeToUstaHint` (uz «So'rovlar, portfolio va loyihalaringiz»)
- Test: extend `test/widget/app_mode_shell_test.dart`

**Interfaces:**
- Consumes: `availableModes`, `appModeProvider`, `appModePreferenceProvider` (Task 1).
- Behaviour: one `_MenuTile` per mode in `availableModes(roles)` except the current one.
  - Labels:
    - buyer → existing `sellerModeToBuyer` / `sellerModeToBuyerHint`;
    - seller → existing `sellerModeToSeller` / `sellerModeToSellerHint`;
    - usta → the new keys.
  - Tap: `await set(mode)`, then `context.go('/')`.
  - With only `[buyer]` there is no tile.
  - The existing «projects» tile hide rule (`!sellerMode`) becomes `mode == AppMode.buyer || mode == AppMode.usta`.

- [ ] **Step 1: Write failing tests:**
  - shop + usta in seller mode → two tiles (to usta, to buyer).
  - Tap «Usta rejimiga qaytish» → usta menu labels, and location `/` (Review Focus 3: start at `/business/orders`, switch, assert `ORDERS LIST` is gone and the usta panel is shown).
  - Plain user → no mode tile.
  - Usta only in buyer mode → one tile «Usta rejimiga qaytish».
- [ ] **Step 2: Run.** Expected: FAIL.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run** `flutter test`. Expected: PASS.
- [ ] **Step 5: Commit**: `feat(app-mode): profile switcher for all business modes`.

### Task 8: Clean-up, device check, PR

**Files:**
- Delete: `lib/features/seller_mode/seller_mode.dart` if `sellerModeProvider` has no readers left (`git grep sellerModeProvider`); otherwise keep it as the one-line derived provider.
- Modify: `docs/ARCHITECTURE.md` — a short "Rol rejimlari" paragraph pointing at `lib/features/app_mode/`.

- [ ] **Step 1:** Run `git grep -n "sellerModeProvider\|buyerModePref"`. Expected: only the derived provider, or nothing.
- [ ] **Step 2:** Run `flutter analyze && flutter test`. Expected: "No issues found!", all tests pass.
- [ ] **Step 3: Simulator check**:
  - simulator «iPhone 17 Pro (Andoza)», debug build with prod defines (see CLAUDE.md);
  - owner's account, already signed in; never sign out;
  - screenshots: seller menu + Buyurtmalar tab + Murojaatlar tab; switch to buyer and back;
  - leave the app in seller mode at the end;
  - save screenshots in `docs/handoff/qa-<date>-role-modes/` (not committed).
  - Usta mode is covered by widget tests only, unless a test usta account exists.
- [ ] **Step 4: Commit** the docs; push the branch; open a PR (body ends with `🤖 Generated with [Claude Code](https://claude.com/claude-code)`).
- [ ] **Step 5:** Merge only on the owner's «merge qil».
