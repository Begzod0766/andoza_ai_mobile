import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tamir_uy_mobile_flutter/features/app_mode/app_mode.dart';
import 'package:tamir_uy_mobile_flutter/features/tour/home_tour_store.dart';
import 'package:tamir_uy_mobile_flutter/l10n/app_localizations.dart';
import 'package:tamir_uy_mobile_flutter/models/api/api.dart';
import 'package:tamir_uy_mobile_flutter/models/business_profile.dart';
import 'package:tamir_uy_mobile_flutter/models/user_model.dart';
import 'package:tamir_uy_mobile_flutter/providers/apartment_provider.dart';
import 'package:tamir_uy_mobile_flutter/providers/auth_provider.dart';
import 'package:tamir_uy_mobile_flutter/providers/business_provider.dart';
import 'package:tamir_uy_mobile_flutter/providers/orders_provider.dart';
import 'package:tamir_uy_mobile_flutter/repositories/auth_repository.dart';
import 'package:tamir_uy_mobile_flutter/screens/app_shell.dart';
import 'package:tamir_uy_mobile_flutter/screens/home/home_route.dart';
import 'package:tamir_uy_mobile_flutter/screens/home/usta_panel_screen.dart';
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

late AppLocalizations l10n;

final _rootKey = GlobalKey<NavigatorState>();

Future<ProviderContainer> _pumpApp(
  WidgetTester t, {
  required AccountRoles roles,
  String initial = '/',
  Map<String, Object> prefs = const {},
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
  await t.pumpAndSettle();
  return container;
}

/// The bottom bar's «Mahsulot qo'shish» slot (the panel has its own button
/// with the same label).
Finder _navAddProduct() => find.descendant(
      of: find.byWidgetPredicate((w) => w.runtimeType.toString() == '_ShellNavBar'),
      matching: find.bySemanticsLabel(l10n.navAddProduct),
    );

Future<void> _goProfile(WidgetTester t) async {
  await t.tap(find.bySemanticsLabel('Profil'));
  await t.pumpAndSettle();
}

void main() {
  setUpAll(() async {
    l10n = await AppLocalizations.delegate.load(const Locale('uz'));
  });

  group('default mode by role', () {
    testWidgets('a shop owner opens on the seller panel', (t) async {
      final c = await _pumpApp(t, roles: _shopOwner);
      expect(c.read(appModeProvider) == AppMode.seller, isTrue);
      expect(find.text('Mebel Markaz'), findsOneWidget);
      expect(find.text(l10n.shopProductsTitle), findsOneWidget, reason: 'products block, once');
      expect(find.text('Divan Milano'), findsWidgets);
      expect(find.text('Tulqin'), findsOneWidget);
      // Stats from GET /seller/stats.
      expect(find.text('17'), findsOneWidget);
      expect(find.text(l10n.sellerStatPlacements), findsOneWidget);
      expect(find.text(l10n.sellerStatInquiries), findsNWidgets(2), reason: 'stat tile + the menu tab');
      // Orders from GET /seller/orders.
      expect(find.text(l10n.shopOrdersTitle), findsNWidgets(2), reason: 'panel title + the menu tab');
      expect(find.text("2 400 000 so'm"), findsOneWidget);
      // No projects, no Studio entry.
      expect(find.text('Mening uyim'), findsNothing);
      expect(find.bySemanticsLabel(l10n.navAddProject), findsNothing);
      expect(_navAddProduct(), findsOneWidget);
    });

    testWidgets('an ordinary user keeps the projects Home and new-project "+"', (t) async {
      final c = await _pumpApp(t, roles: AccountRoles.plainUser);
      expect(c.read(appModeProvider) == AppMode.seller, isFalse);
      expect(find.text('Mening uyim'), findsWidgets);
      expect(find.text(l10n.shopProductsTitle), findsNothing);
      expect(find.bySemanticsLabel(l10n.navAddProject), findsOneWidget);
      expect(find.bySemanticsLabel(l10n.navAddProduct), findsNothing);
    });

    testWidgets('an usta without a shop is not in seller mode; Home is the usta panel', (t) async {
      final c = await _pumpApp(t, roles: const AccountRoles(roles: ['user', 'usta']));
      expect(c.read(appModeProvider) == AppMode.seller, isFalse);
      expect(find.byType(UstaPanelScreen), findsOneWidget);
    });

    testWidgets('an ordinary user sees no mode switch in Profil', (t) async {
      await _pumpApp(t, roles: AccountRoles.plainUser);
      await _goProfile(t);
      expect(find.text(l10n.sellerModeToBuyer), findsNothing);
      expect(find.text(l10n.sellerModeToSeller), findsNothing);
      expect(find.text(l10n.profileMenuProjects), findsOneWidget);
    });
  });

  group('"+" in seller mode', () {
    testWidgets('asks what to add and opens that form', (t) async {
      await _pumpApp(t, roles: _shopOwner);
      await t.tap(_navAddProduct());
      await t.pumpAndSettle();
      expect(find.text(l10n.addTypeTitle), findsOneWidget);
      await t.tap(find.text('Mebel'));
      await t.pumpAndSettle();
      expect(find.text('FURNITURE FORM'), findsOneWidget);
    });
  });

  group('switching', () {
    testWidgets('Profil → buyer mode shows projects; back returns to the panel', (t) async {
      final c = await _pumpApp(t, roles: _shopOwner);
      await _goProfile(t);
      expect(find.text(l10n.profileMenuProjects), findsNothing,
          reason: 'no project entry in seller mode');
      await t.tap(find.text(l10n.sellerModeToBuyer));
      await t.pumpAndSettle();
      expect(c.read(appModeProvider) == AppMode.seller, isFalse);
      // Lands on Home: the seller's own projects are there.
      expect(find.text('Mening uyim'), findsWidgets);
      expect(find.text(l10n.shopProductsTitle), findsNothing, reason: 'shop block not shown twice');
      expect(find.bySemanticsLabel(l10n.navAddProject), findsOneWidget);

      await _goProfile(t);
      expect(find.text(l10n.profileMenuProjects), findsOneWidget);
      expect(find.text(l10n.sellerModeToBuyer), findsNothing);
      await t.tap(find.text(l10n.sellerModeToSeller));
      await t.pumpAndSettle();
      expect(c.read(appModeProvider) == AppMode.seller, isTrue);
      expect(find.text('Mebel Markaz'), findsOneWidget);
      expect(find.text('Mening uyim'), findsNothing);
    });

    testWidgets('the choice is stored on the device', (t) async {
      await _pumpApp(t, roles: _shopOwner);
      await _goProfile(t);
      await t.tap(find.text(l10n.sellerModeToBuyer));
      await t.pumpAndSettle();
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString(appModePrefKey), 'buyer');
    });

    testWidgets('a stored buyer choice survives a restart', (t) async {
      final c = await _pumpApp(t, roles: _shopOwner, prefs: {appModePrefKey: 'buyer'});
      expect(c.read(appModeProvider) == AppMode.seller, isFalse);
      expect(find.text('Mening uyim'), findsWidgets);
      expect(find.bySemanticsLabel(l10n.navAddProject), findsOneWidget);
    });

    testWidgets('a stored buyer choice changes nothing for an ordinary user', (t) async {
      await _pumpApp(t, roles: AccountRoles.plainUser, prefs: {appModePrefKey: 'buyer'});
      await _goProfile(t);
      expect(find.text(l10n.sellerModeToSeller), findsNothing);
    });
  });

  testWidgets('a panel order row opens the orders list', (t) async {
    await _pumpApp(t, roles: _shopOwner);
    await t.ensureVisible(find.text("2 400 000 so'm"));
    await t.tap(find.text("2 400 000 so'm"));
    await t.pumpAndSettle();
    expect(find.text('ORDERS LIST'), findsOneWidget);
  });
}
