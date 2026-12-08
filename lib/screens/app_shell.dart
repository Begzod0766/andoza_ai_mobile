import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../features/app_mode/app_mode.dart';
import '../features/app_mode/mode_nav.dart';
import '../features/app_mode/nav_badges.dart';
import '../features/room_scan/pending_scan_store.dart';
import '../features/tour/home_tour_keys.dart';
import '../features/tour/home_tour_steps.dart';
import '../features/tour/startup_dialogs.dart';
import '../providers/business_provider.dart';
import '../l10n/app_localizations.dart';
import '../widgets/nav/magic_nav_bar.dart';
import '../features/new_project/new_project_sheet_state.dart';
import 'business/add_product_type_sheet.dart';
import 'business/portfolio_add_flow.dart';
import 'room_setup/new_project_sheet.dart';
import 'room_setup/new_project_sheet_layer.dart';
import 'scanning/flat_scan_review_page.dart';
import 'scanning/room_scan_review_page.dart';

/// Shared app shell: the bottom menu — per mode (see [modeNavSlots]): buyer
/// Uy / Do'kon / "+" / Ustalar / Profil, seller Uy / Buyurtmalar / "+" /
/// Murojaatlar / Profil, usta Uy / Do'kon / "+" / So'rovlar / Profil —
/// a shared nav-level element, not something any individual screen renders
/// itself. [MagicNavBar] draws five equal slots; the active one's icon sits
/// in a blue circle raised over a notch and slides to the tapped slot (owner
/// design of 2026-11-20, replacing the flat bar with a separate "+" button).
/// The "+" slot opens the new-project sheet (A3) — or, in «Sotuvchi rejimi»
/// (a shop owner's default, see [appModeProvider]), the "what do you add"
/// choice for a new product.
class AppShell extends ConsumerStatefulWidget {
  const AppShell({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> with WidgetsBindingObserver {
  String? _lastLocation;

  // Token restore happens at app bootstrap (SplashScreen) — before the auth
  // guard runs — not here: the shell only ever mounts once already
  // authenticated, so restoring here was dead code.

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // The shell mounts exactly once per authenticated session (see the
    // comment above), which makes it the one place to ask, at most once per
    // app open, whether a LiDAR scan interrupted before "Davom etish" (app
    // backgrounded, call came in, low-memory kill) should be resumed — see
    // PendingScanStore for why that scan survives at all.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Someone who registered as a shop owner or an usta goes straight to
      // that application; the interrupted-scan prompt is for everyone else.
      if (_openPendingBusinessSetup()) return;
      _offerPendingScan();
    });
    // A guest registering as a shop owner or an usta does it on /signup over
    // a shell that is already mounted: open the application once the sign-up
    // screen has closed.
    ref.listenManual<BusinessKind?>(pendingBusinessSetupProvider, (_, next) {
      if (next == null) return;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _openPendingBusinessSetup();
      });
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Counters on the menu are refreshed when the app comes back to the front.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;
    refreshNavBadges(ref, [for (final s in modeNavSlots(ref.read(appModeProvider))) s.badge]);
  }

  /// Opens the business application someone registered for, if any.
  bool _openPendingBusinessSetup() {
    final kind = ref.read(pendingBusinessSetupProvider);
    if (kind == null) return false;
    ref.read(pendingBusinessSetupProvider.notifier).state = null;
    ref.read(startupDialogShownProvider.notifier).state = true;
    context.push(kind == BusinessKind.usta ? '/business/apply/usta' : '/business/apply/shop');
    return true;
  }

  Future<void> _offerPendingScan() async {
    final flat = await PendingScanStore.hasPendingFlat();
    if (!flat && !await PendingScanStore.hasPending()) return;
    if (!mounted) return;
    if (ref.read(homeTourRunningProvider)) return;
    ref.read(startupDialogShownProvider.notifier).state = true;
    final l10n = AppLocalizations.of(context)!;
    final resume = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.pendingScanTitle),
        content: Text(l10n.pendingScanBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.pendingScanDiscard),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.pendingScanResume),
          ),
        ],
      ),
    );
    if (resume != true) {
      await PendingScanStore.clear();
      await PendingScanStore.clearFlat();
      return;
    }
    if (flat) {
      final loadedFlat = await PendingScanStore.loadFlat();
      if (loadedFlat == null || !mounted) return;
      GoRouter.of(context).push(
        '/scanning/roomplan/review-flat',
        extra: FlatScanReviewArgs(drafts: loadedFlat.drafts, scans: loadedFlat.scans),
      );
      return;
    }
    final loaded = await PendingScanStore.load();
    if (loaded == null || !mounted) return;
    GoRouter.of(context).push(
      '/scanning/roomplan/review',
      extra: RoomScanReviewArgs(draft: loaded.draft, scan: loaded.scan),
    );
  }

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;

    if (location == '/login') {
      return Scaffold(body: widget.child);
    }

    // A route change by anything but "+" (a tab, a deep link, a push
    // notification) leaves the sheet behind: close it.
    if (_lastLocation != null && location != _lastLocation) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) ref.read(newProjectSheetOpenProvider.notifier).state = false;
      });
    }
    _lastLocation = location;
    final sheetOpen = ref.watch(newProjectSheetOpenProvider);
    // No extendBody (see CLAUDE.md): the new-project sheet is stacked in the
    // body, above the menu, so the menu stays visible and tappable.
    return AppShellScope(
      child: Scaffold(
        body: Stack(
          children: [
            Positioned.fill(child: widget.child),
            const Positioned.fill(child: NewProjectSheetLayer()),
          ],
        ),
        bottomNavigationBar: _ShellNavBar(
          location: location,
          sheetOpen: sheetOpen,
          tourKeys: ref.watch(homeTourKeysProvider),
        ),
      ),
    );
  }
}

class _ShellNavBar extends ConsumerWidget {
  const _ShellNavBar({
    required this.location,
    required this.sheetOpen,
    required this.tourKeys,
  });

  final String location;
  final bool sheetOpen;
  final HomeTourKeys tourKeys;

  MagicNavItem _item(AppLocalizations l10n, AppMode mode, ModeNavSlot slot, int count) {
    // Tour targets exist only in the buyer menu.
    final buyer = mode == AppMode.buyer;
    switch (slot.route) {
      case null:
        return switch (plusActionFor(mode)) {
          // Short under the icon; the full "add a new project" is read out.
          PlusAction.newProject => MagicNavItem(
              icon: Icons.add,
              activeIcon: Icons.add,
              // «Новый проект» was cut to «Новый про…» in RU (QA 2026-12-08).
              label: l10n.navNewProjectShort,
              semanticLabel: l10n.navAddProject,
              key: tourKeys.of(HomeTourTarget.newProject),
            ),
          // Short under the icon; the full "add a product" is read out.
          PlusAction.addProduct => MagicNavItem(
              icon: Icons.add,
              activeIcon: Icons.add,
              label: l10n.sellerHomeAdd,
              semanticLabel: l10n.navAddProduct,
            ),
          // Short under the icon (RU «Добавить работу» was cut to
          // «Добавить р…»); the full "add a work" is read out.
          PlusAction.addPortfolioWork => MagicNavItem(
              icon: Icons.add_a_photo_outlined,
              activeIcon: Icons.add_a_photo,
              label: l10n.navAddWorkShort,
              semanticLabel: l10n.navAddWorkSemantic,
            ),
        };
      case '/':
        return MagicNavItem(icon: Icons.home_outlined, activeIcon: Icons.home, label: l10n.navHome);
      case '/shop/s1':
        return MagicNavItem(
          icon: Icons.storefront_outlined,
          activeIcon: Icons.storefront,
          label: l10n.navShop,
          key: buyer ? tourKeys.of(HomeTourTarget.shop) : null,
        );
      case '/masters/u1':
        return MagicNavItem(
          icon: Icons.groups_outlined,
          activeIcon: Icons.groups,
          label: l10n.navMasters,
          key: buyer ? tourKeys.of(HomeTourTarget.masters) : null,
        );
      case '/business/orders':
        return MagicNavItem(
          icon: Icons.receipt_long,
          activeIcon: Icons.receipt_long,
          label: l10n.navOrders,
          badgeCount: count,
        );
      case '/business/inquiries':
      case '/business/leads':
        return MagicNavItem(
          icon: Icons.chat_bubble_outline,
          activeIcon: Icons.chat_bubble,
          label: l10n.navInquiries,
          badgeCount: count,
        );
      default:
        return MagicNavItem(icon: Icons.person_outline, activeIcon: Icons.person, label: l10n.navProfile);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final mode = ref.watch(appModeProvider);
    final slots = modeNavSlots(mode);
    return MagicNavBar(
      // While the sheet is open the circle sits on "+"; closing it brings the
      // circle back to the tab of the current route.
      selectedIndex: sheetOpen && plusActionFor(mode) == PlusAction.newProject
          ? 2
          : tabIndexFor(mode, location),
      raisedBackground: sheetOpen,
      onTap: (i) {
        final route = slots[i].route;
        if (route == null) {
          // The sheet is only closed by "+" (any mode); it never starts the
          // mode's own action over it.
          if (sheetOpen) {
            ref.read(newProjectSheetOpenProvider.notifier).state = false;
            return;
          }
          switch (plusActionFor(mode)) {
            case PlusAction.addProduct:
              showAddProductTypeSheet(context);
            case PlusAction.addPortfolioWork:
              addPortfolioWork(context, ref);
            case PlusAction.newProject:
              showNewProjectSheet(context);
          }
          return;
        }
        ref.read(newProjectSheetOpenProvider.notifier).state = false;
        context.go(route);
      },
      items: [
        for (final slot in slots)
          _item(l10n, mode, slot, ref.watch(navBadgeCountProvider(slot.badge))),
      ],
    );
  }
}
