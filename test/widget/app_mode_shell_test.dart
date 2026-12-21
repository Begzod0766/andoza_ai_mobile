import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tamir_uy_mobile_flutter/features/app_mode/app_mode.dart';
import 'package:tamir_uy_mobile_flutter/features/app_mode/mode_hint.dart';
import 'package:tamir_uy_mobile_flutter/screens/home/mode_switcher.dart';
import 'package:tamir_uy_mobile_flutter/screens/home/home_with_projects_screen.dart';
import 'package:tamir_uy_mobile_flutter/screens/home/seller_panel_screen.dart';
import 'package:tamir_uy_mobile_flutter/features/new_project/new_project_sheet_state.dart';
import 'package:tamir_uy_mobile_flutter/screens/business/portfolio_add_flow.dart';
import 'package:tamir_uy_mobile_flutter/screens/home/usta_panel_screen.dart';
import 'package:tamir_uy_mobile_flutter/widgets/nav/magic_nav_bar.dart';
import 'package:tamir_uy_mobile_flutter/features/tour/home_tour_store.dart';
import 'package:tamir_uy_mobile_flutter/l10n/app_localizations.dart';
import 'package:tamir_uy_mobile_flutter/models/api/api.dart';
import 'package:tamir_uy_mobile_flutter/models/business_profile.dart';
import 'package:tamir_uy_mobile_flutter/models/user_model.dart';
import 'package:tamir_uy_mobile_flutter/providers/apartment_provider.dart';
import 'package:tamir_uy_mobile_flutter/providers/auth_provider.dart';
import 'package:tamir_uy_mobile_flutter/providers/business_provider.dart';
import 'package:tamir_uy_mobile_flutter/providers/estimate_api_provider.dart';
import 'package:tamir_uy_mobile_flutter/repositories/estimate_repository.dart';
import 'package:tamir_uy_mobile_flutter/providers/orders_provider.dart';
import 'package:tamir_uy_mobile_flutter/repositories/auth_repository.dart';
import 'package:tamir_uy_mobile_flutter/screens/app_shell.dart';
import 'package:tamir_uy_mobile_flutter/screens/home/home_route.dart';
import 'package:tamir_uy_mobile_flutter/screens/profile/e4_profile_settings_screen.dart';

const _shopOwner = AccountRoles(
  roles: ['user', 'shop_owner'],
  storeStatus: ModerationStatus.approved,
  storeName: 'Mebel Markaz',
);

final _products = [
  const ShopProduct(
      id: 'p1', name: 'Divan Milano', category: 'divan', priceUzs: 1200000,
      status: ModerationStatus.approved, isActive: true),
];

final _wallpapers = [
  ShopWallpaper(
      id: 'w1', name: 'Tulqin', url: '', status: 'pending', priceUzs: 150000,
      createdAt: DateTime(2026)),
];

final _orders = [
  SellerOrder(
    id: 'o1',
    dealerName: 'Mebel Markaz',
    totalUzs: 2400000,
    status: SellerOrderStage.accepted,
    createdAt: DateTime(2026, 12, 1),
    lines: const [
      SellerOrderLine(productName: 'Divan Milano', unit: 'dona', quantity: 2, unitPriceUzs: 1200000),
    ],
  ),
];

const _stats = SellerStats(
  productsTotal: 2,
  productsApproved: 1,
  productsPending: 1,
  visible: 1,
  inquiriesTotal: 5,
  inquiriesNew: 3,
  placementsTotal: 17,
);

final _oneProject = [
  Apartment(
    id: 'srv-1',
    userId: 'user-1',
    name: 'Mening uyim',
    address: 'Chilonzor',
    createdAt: DateTime(2026, 1, 1),
    renovationStage: 1,
    rooms: [
      RoomOut(id: 'room-1', apartmentId: 'srv-1', name: 'Xona', updatedAt: DateTime(2026, 1, 1)),
    ],
  ),
];

class _Repo implements AuthRepository {
  @override
  Future<void> clearSession() async {}

  @override
  dynamic noSuchMethod(Invocation i) => null;
}

class _Auth extends AuthNotifier {
  _Auth(super.repo) {
    state = const AuthAuthenticated(user: User(id: 'u1', username: 'ali'), token: 'u');
  }
}

/// Counts estimate previews; every room costs 12.5 mln.
class _CountingEstimates implements EstimateRepository {
  var calls = 0;

  @override
  Future<Estimate> preview(String roomId) async {
    calls++;
    return Estimate(
      id: 'e-$roomId',
      roomId: roomId,
      totalUzs: 12500000,
      totalMin: 12500000,
      totalMax: 12500000,
      createdAt: DateTime(2026),
    );
  }

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

late AppLocalizations l10n;

final _rootKey = GlobalKey<NavigatorState>();

Future<ProviderContainer> _pumpApp(
  WidgetTester t, {
  required AccountRoles roles,
  String initial = '/',
  Map<String, Object> prefs = const {},
  List<Override> extra = const [],
  bool settle = true,
}) async {
  SharedPreferences.setMockInitialValues({homeTourDoneKey: true, ...prefs});
  t.view.physicalSize = const Size(800, 1800);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  final repo = _Repo();
  final router = GoRouter(
    navigatorKey: _rootKey,
    initialLocation: initial,
    routes: [
      ShellRoute(
        builder: (context, state, child) => AppShell(child: child),
        routes: [
          GoRoute(path: '/', builder: (_, _) => const HomeRoute()),
          GoRoute(path: '/profile', builder: (_, _) => const E4ProfileSettingsScreen()),
          GoRoute(path: '/business/orders', builder: (_, _) => const Text('ORDERS LIST')),
          GoRoute(path: '/business/inquiries', builder: (_, _) => const Text('INQUIRIES LIST')),
          GoRoute(path: '/business/stats', builder: (_, _) => const Text('STATS PAGE')),
          GoRoute(path: '/business/products', builder: (_, _) => const Text('PRODUCTS LIST')),
          GoRoute(path: '/business/leads', builder: (_, _) => const Text('LEADS LIST')),
          GoRoute(path: '/shop/s1', builder: (_, _) => const Text('SHOP PAGE')),
          GoRoute(path: '/masters/u1', builder: (_, _) => const Text('MASTERS PAGE')),
          GoRoute(path: '/business/portfolio', builder: (_, _) => const Text('PORTFOLIO PAGE')),
          GoRoute(path: '/profile/e5', builder: (_, _) => const Text('PROJECTS LIST')),
        ],
      ),
      GoRoute(
        path: '/business/products/new',
        parentNavigatorKey: _rootKey,
        builder: (_, _) => const Text('FURNITURE FORM'),
      ),
      GoRoute(
        path: '/business/add-wallpaper',
        parentNavigatorKey: _rootKey,
        builder: (_, _) => const Text('WALLPAPER FORM'),
      ),
    ],
  );
  final container = ProviderContainer(overrides: [
    authRepositoryProvider.overrideWithValue(repo),
    authStateProvider.overrideWith((ref) => _Auth(repo)),
    currentUserProvider.overrideWith((ref) async => const User(id: 'u1', username: 'ali')),
    serverOrdersProvider.overrideWith((ref) async => []),
    accountRolesProvider.overrideWith((ref) async => roles),
    apartmentsProvider.overrideWith((ref) async => _oneProject),
    myProductsProvider.overrideWith((ref) async => _products),
    shopWallpapersProvider.overrideWith((ref) async => _wallpapers),
    myStatsProvider.overrideWith((ref) async => _stats),
    mySellerOrdersProvider.overrideWith((ref) async => _orders),
    myLeadsProvider.overrideWith((ref) async => <UstaLead>[]),
    myPortfolioProvider.overrideWith((ref) async => <PortfolioItem>[]),
    ...extra,
  ]);
  addTearDown(container.dispose);
  await t.pumpWidget(UncontrolledProviderScope(
    container: container,
    child: MaterialApp.router(
      routerConfig: router,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('uz'),
    ),
  ));
  if (settle) {
    await t.pumpAndSettle();
  } else {
    await t.pump();
  }
  return container;
}


final _bar = find.byType(MagicNavBar);
Finder _inBar(Finder f) => find.descendant(of: _bar, matching: f);

List<String> _labels(WidgetTester t) {
  final bar = t.widget<MagicNavBar>(_bar);
  return [for (final i in bar.items) i.label];
}

const _usta = AccountRoles(
  roles: ['user', 'usta'],
  ustaStatus: ModerationStatus.approved,
  ustaName: 'Ali usta',
);

UstaLead _lead(String id, LeadStatus s) =>
    UstaLead(id: id, status: s, createdAt: DateTime(2026, 12, 1));

void main() {
  setUpAll(() async {
    l10n = await AppLocalizations.delegate.load(const Locale('uz'));
  });

  testWidgets('seller menu: Uy, Buyurtmalar, Qo\'shish, Murojaatlar, Profil + badges', (t) async {
    await _pumpApp(t, roles: _shopOwner);
    expect(_labels(t), [
      l10n.navHome, l10n.navOrders, l10n.sellerHomeAdd, l10n.navInquiries, l10n.navProfile,
    ]);
    expect(_inBar(find.text(l10n.navShop)), findsNothing);
    expect(_inBar(find.text(l10n.navMasters)), findsNothing);
    expect(_inBar(find.text('3')), findsOneWidget, reason: 'inquiriesNew');
    expect(_inBar(find.text('1')), findsOneWidget, reason: 'one accepted order');
    await t.tap(_inBar(find.text(l10n.navOrders)));
    await t.pumpAndSettle();
    expect(find.text('ORDERS LIST'), findsOneWidget);
  });

  testWidgets('usta menu: Uy, Do\'kon, Ish qo\'shish, Murojaatlar, Profil; leads badge', (t) async {
    await _pumpApp(t, roles: _usta, extra: [
      myLeadsProvider.overrideWith((ref) async => [
            _lead('a', LeadStatus.fresh),
            _lead('b', LeadStatus.fresh),
            _lead('c', LeadStatus.viewed),
          ]),
    ]);
    expect(_labels(t), [
      l10n.navHome, l10n.navShop, l10n.navAddWorkShort, l10n.navInquiries, l10n.navProfile,
    ]);
    expect(_inBar(find.text('2')), findsOneWidget);
    await t.tap(_inBar(find.text(l10n.navInquiries)));
    await t.pumpAndSettle();
    expect(find.text('LEADS LIST'), findsOneWidget);
  });

  testWidgets('usta: sheet open keeps the circle off "+" and "+" only closes it', (t) async {
    final c = await _pumpApp(t, roles: _usta);
    c.read(newProjectSheetOpenProvider.notifier).state = true;
    await t.pump(const Duration(milliseconds: 500));
    expect(t.widget<MagicNavBar>(_bar).selectedIndex, 0);
    await t.tap(_inBar(find.text(l10n.navAddWorkShort)));
    await t.pump(const Duration(milliseconds: 500));
    expect(c.read(newProjectSheetOpenProvider), isFalse);
    expect(find.text(l10n.addProductCamera), findsNothing);
  });

  testWidgets('portfolio add ignores a second call while one is in flight', (t) async {
    final c = await _pumpApp(t, roles: _usta);
    c.read(portfolioAddInFlightProvider.notifier).state = true;
    late bool result;
    await t.runAsync(() async {
      result = await addPortfolioWork(t.element(_bar), t.state<ConsumerState>(find.byType(AppShell)).ref);
    });
    await t.pump();
    expect(result, isFalse);
    expect(find.text(l10n.addProductCamera), findsNothing);
  });

  testWidgets('buyer menu is unchanged, no badges, no business request', (t) async {
    var calls = 0;
    await _pumpApp(t, roles: const AccountRoles(roles: ['user']), extra: [
      myStatsProvider.overrideWith((ref) async {
        calls++;
        return _stats;
      }),
      mySellerOrdersProvider.overrideWith((ref) async {
        calls++;
        return _orders;
      }),
      myLeadsProvider.overrideWith((ref) async {
        calls++;
        return [_lead('a', LeadStatus.fresh)];
      }),
    ]);
    expect(_labels(t), [
      l10n.navHome, l10n.navShop, l10n.navNewProjectShort, l10n.navMasters, l10n.navProfile,
    ]);
    expect(t.widget<MagicNavBar>(_bar).items.every((i) => i.badgeCount == 0), isTrue);
    expect(calls, 0);
  });

  testWidgets('roles still loading: buyer menu', (t) async {
    final never = Completer<AccountRoles>();
    await _pumpApp(t, roles: AccountRoles.plainUser, settle: false, extra: [
      accountRolesProvider.overrideWith((ref) => never.future),
    ]);
    expect(_labels(t), [
      l10n.navHome, l10n.navShop, l10n.navNewProjectShort, l10n.navMasters, l10n.navProfile,
    ]);
    await t.pump(const Duration(seconds: 10));
  });

  testWidgets('a failing badge source shows no badge and no crash', (t) async {
    await _pumpApp(t, roles: _shopOwner, extra: [
      myStatsProvider.overrideWith((ref) async => throw Exception('boom')),
    ]);
    expect(_labels(t)[3], l10n.navInquiries);
    expect(t.widget<MagicNavBar>(_bar).items[3].badgeCount, 0);
    expect(t.widget<MagicNavBar>(_bar).items[1].badgeCount, 1);
  });

  group('profile mode switcher', () {
    const both = AccountRoles(
      roles: ['user', 'shop_owner', 'usta'],
      storeStatus: ModerationStatus.approved,
      ustaStatus: ModerationStatus.approved,
    );

    testWidgets('shop + usta in seller mode: tiles to usta and to buyer', (t) async {
      await _pumpApp(t, roles: both, initial: '/profile');
      expect(find.text(l10n.ustaModeToUsta), findsOneWidget);
      expect(find.text(l10n.sellerModeToBuyer), findsOneWidget);
      expect(find.text(l10n.sellerModeToSeller), findsNothing);
    });

    testWidgets('tap «Usta rejimiga qaytish» → usta menu and Home', (t) async {
      await _pumpApp(t, roles: both, initial: '/business/orders');
      expect(find.text('ORDERS LIST'), findsOneWidget);
      final c = ProviderScope.containerOf(t.element(find.byType(AppShell)));
      GoRouter.of(t.element(find.byType(AppShell))).go('/profile');
      await t.pumpAndSettle();
      await t.tap(find.text(l10n.ustaModeToUsta));
      await t.pumpAndSettle();
      expect(c.read(appModeProvider), AppMode.usta);
      expect(find.text('ORDERS LIST'), findsNothing);
      expect(_labels(t), [
        l10n.navHome, l10n.navShop, l10n.navAddWorkShort, l10n.navInquiries, l10n.navProfile,
      ]);
      expect(find.byType(UstaPanelScreen), findsOneWidget);
    });

    testWidgets('plain user: no mode tile', (t) async {
      await _pumpApp(t, roles: const AccountRoles(roles: ['user']), initial: '/profile');
      expect(find.text(l10n.ustaModeToUsta), findsNothing);
      expect(find.text(l10n.sellerModeToBuyer), findsNothing);
      expect(find.text(l10n.sellerModeToSeller), findsNothing);
    });

    testWidgets('usta only, buyer mode: one tile back to usta', (t) async {
      await _pumpApp(t, roles: _usta, initial: '/profile', prefs: {appModePrefKey: 'buyer'});
      expect(find.text(l10n.ustaModeToUsta), findsOneWidget);
      expect(find.text(l10n.sellerModeToBuyer), findsNothing);
      expect(find.text(l10n.sellerModeToSeller), findsNothing);
    });
  });

  group('one-time mode hint', () {
    testWidgets('seller mode: shown once, flag stored, gone on the next start', (t) async {
      await _pumpApp(t, roles: _shopOwner);
      expect(find.byType(SellerPanelScreen), findsOneWidget);
      expect(find.text(l10n.appModeHintSeller), findsOneWidget);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool(modeHintShownKey), isTrue);

      // A fresh app on the same device storage: never visible, not even on
      // the first frame before the flag has been read.
      await t.pumpWidget(const SizedBox());
      await _pumpApp(t, roles: _shopOwner, prefs: {modeHintShownKey: true}, settle: false);
      expect(find.text(l10n.appModeHintSeller), findsNothing);
      await t.pumpAndSettle();
      expect(find.text(l10n.appModeHintSeller), findsNothing);
    });

    testWidgets('close button hides it', (t) async {
      await _pumpApp(t, roles: _shopOwner);
      await t.tap(find.byKey(const Key('mode-hint-close')));
      await t.pumpAndSettle();
      expect(find.text(l10n.appModeHintSeller), findsNothing);
    });

    testWidgets('usta mode: usta wording', (t) async {
      await _pumpApp(t, roles: _usta);
      expect(find.byType(UstaPanelScreen), findsOneWidget);
      expect(find.text(l10n.appModeHintUsta), findsOneWidget);
      expect(find.text(l10n.appModeHintSeller), findsNothing);
    });

    testWidgets('buyer mode of a shop owner: no hint, flag not stored', (t) async {
      await _pumpApp(t, roles: _shopOwner, prefs: {appModePrefKey: 'buyer'});
      expect(find.byType(HomeWithProjectsScreen), findsOneWidget);
      expect(find.text(l10n.appModeHintSeller), findsNothing);
      expect(find.text(l10n.appModeHintUsta), findsNothing);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool(modeHintShownKey), isNull);
    });

    testWidgets('plain user: no hint', (t) async {
      await _pumpApp(t, roles: const AccountRoles(roles: ['user']));
      expect(find.text(l10n.appModeHintSeller), findsNothing);
      expect(find.text(l10n.appModeHintUsta), findsNothing);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool(modeHintShownKey), isNull);
    });
  });

  group('home mode switcher', () {
    const both = AccountRoles(
      roles: ['user', 'shop_owner', 'usta'],
      storeStatus: ModerationStatus.approved,
      ustaStatus: ModerationStatus.approved,
    );
    final chip = find.byType(ModeSwitcherChip);

    testWidgets('plain user: no switcher on Home', (t) async {
      await _pumpApp(t, roles: const AccountRoles(roles: ['user']));
      expect(find.byType(HomeWithProjectsScreen), findsOneWidget);
      expect(chip, findsNothing);
    });

    testWidgets('roles still loading: no switcher', (t) async {
      final never = Completer<AccountRoles>();
      await _pumpApp(t, roles: AccountRoles.plainUser, settle: false, extra: [
        accountRolesProvider.overrideWith((ref) => never.future),
      ]);
      expect(chip, findsNothing);
      await t.pump(const Duration(seconds: 10));
    });

    testWidgets('seller Home shows «Sotuvchi»; sheet lists all modes; pick usta', (t) async {
      final c = await _pumpApp(t, roles: both, prefs: {modeHintShownKey: true});
      expect(find.descendant(of: chip, matching: find.text(l10n.appModeSeller)), findsOneWidget);
      await t.tap(chip);
      await t.pumpAndSettle();
      final sheet = find.byType(ModeSwitcherSheet);
      expect(sheet, findsOneWidget);
      for (final label in [l10n.appModeSeller, l10n.appModeUsta, l10n.appModeBuyer]) {
        expect(find.descendant(of: sheet, matching: find.text(label)), findsOneWidget);
      }
      await t.tap(find.descendant(of: sheet, matching: find.text(l10n.appModeUsta)));
      await t.pumpAndSettle();
      expect(c.read(appModeProvider), AppMode.usta);
      expect(find.byType(ModeSwitcherSheet), findsNothing);
      expect(find.byType(UstaPanelScreen), findsOneWidget);
      expect(_labels(t)[1], l10n.navShop);
      expect(find.descendant(of: chip, matching: find.text(l10n.appModeUsta)), findsOneWidget);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString(appModePrefKey), 'usta');
    });

    testWidgets('the chip shows the picked mode at once, with a spinner, until it lands', (t) async {
      // Simulator QA 2026-12-21: the switch waits for the sheet to slide away
      // and Home to rebuild, and the chip kept the old mode meanwhile, so the
      // tap looked lost.
      final c = await _pumpApp(t, roles: both, prefs: {modeHintShownKey: true});
      await t.tap(chip);
      await t.pumpAndSettle();
      await t.tap(find.descendant(of: find.byType(ModeSwitcherSheet), matching: find.text(l10n.appModeUsta)));
      await t.pump(); // the pop has started; the sheet is still sliding away
      await t.pump(const Duration(milliseconds: 50));
      expect(c.read(appModeProvider), AppMode.seller, reason: 'not switched yet');
      expect(find.descendant(of: chip, matching: find.text(l10n.appModeUsta)), findsOneWidget);
      expect(find.descendant(of: chip, matching: find.byType(CircularProgressIndicator)), findsOneWidget);
      await t.pumpAndSettle();
      expect(c.read(appModeProvider), AppMode.usta);
      expect(find.descendant(of: chip, matching: find.text(l10n.appModeUsta)), findsOneWidget);
      expect(find.descendant(of: chip, matching: find.byType(CircularProgressIndicator)), findsNothing);
    });

    testWidgets('shop owner picks buyer: buyer Home keeps the switcher', (t) async {
      await _pumpApp(t, roles: _shopOwner, prefs: {modeHintShownKey: true});
      await t.tap(chip);
      await t.pumpAndSettle();
      await t.tap(find.descendant(of: find.byType(ModeSwitcherSheet), matching: find.text(l10n.appModeBuyer)));
      await t.pumpAndSettle();
      expect(find.byType(HomeWithProjectsScreen), findsOneWidget);
      expect(find.descendant(of: chip, matching: find.text(l10n.appModeBuyer)), findsOneWidget,
          reason: 'buyer Home of a shop owner keeps the switcher');
      expect(_labels(t)[1], l10n.navShop);
    });

    testWidgets('usta only: switcher on the usta panel with usta and buyer', (t) async {
      await _pumpApp(t, roles: _usta, prefs: {modeHintShownKey: true});
      expect(find.descendant(of: chip, matching: find.text(l10n.appModeUsta)), findsOneWidget);
      await t.tap(chip);
      await t.pumpAndSettle();
      final sheet = find.byType(ModeSwitcherSheet);
      expect(find.descendant(of: sheet, matching: find.text(l10n.appModeSeller)), findsNothing);
      expect(find.descendant(of: sheet, matching: find.text(l10n.appModeBuyer)), findsOneWidget);
    });

    testWidgets('the new Home is built after the sheet has closed, not during its exit animation',
        (t) async {
      final c = await _pumpApp(t, roles: both, prefs: {modeHintShownKey: true});
      await t.tap(chip);
      await t.pumpAndSettle();
      await t.tap(find.descendant(
          of: find.byType(ModeSwitcherSheet), matching: find.text(l10n.appModeBuyer)));
      // Mid exit animation: the sheet is still sliding down over the old Home.
      await t.pump();
      await t.pump(const Duration(milliseconds: 100));
      expect(find.byType(ModeSwitcherSheet), findsOneWidget, reason: 'still animating out');
      expect(c.read(appModeProvider), AppMode.seller,
          reason: 'a whole-Home rebuild here drops the sheet animation frames');
      expect(find.byType(SellerPanelScreen), findsOneWidget);

      await t.pumpAndSettle();
      expect(find.byType(ModeSwitcherSheet), findsNothing);
      expect(c.read(appModeProvider), AppMode.buyer);
      expect(find.byType(HomeWithProjectsScreen), findsOneWidget);
    });

    // Prod 2026-12: estimate/preview was the most-called request — every
    // switch back to Xaridor priced every card's rooms again.
    testWidgets('switching modes twice sends no extra estimate preview', (t) async {
      final estimates = _CountingEstimates();
      await _pumpApp(t, roles: _shopOwner, prefs: {modeHintShownKey: true}, extra: [
        estimateRepositoryProvider.overrideWithValue(estimates),
      ]);
      Future<void> pick(String label) async {
        await t.tap(chip);
        await t.pumpAndSettle();
        await t.tap(find.descendant(of: find.byType(ModeSwitcherSheet), matching: find.text(label)));
        await t.pumpAndSettle();
      }

      await pick(l10n.appModeBuyer);
      expect(find.byType(HomeWithProjectsScreen), findsOneWidget);
      expect(estimates.calls, 1, reason: 'the one room, priced once');

      for (var i = 0; i < 2; i++) {
        await pick(l10n.appModeSeller);
        expect(find.byType(SellerPanelScreen), findsOneWidget);
        await pick(l10n.appModeBuyer);
        expect(find.byType(HomeWithProjectsScreen), findsOneWidget);
      }
      expect(estimates.calls, 1, reason: 'mode switches reuse the cached smeta');
      expect(find.text(l10n.homeEstimateMln('12.5')), findsOneWidget);
    });

    testWidgets('sheet covers the nav bar (root navigator)', (t) async {
      await _pumpApp(t, roles: _shopOwner, prefs: {modeHintShownKey: true});
      await t.tap(chip);
      await t.pumpAndSettle();
      final sheetCtx = t.element(find.byType(ModeSwitcherSheet));
      expect(Navigator.of(sheetCtx), same(_rootKey.currentState));
    });
  });
}
