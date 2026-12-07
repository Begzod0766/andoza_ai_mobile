import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tamir_uy_mobile_flutter/widgets/nav/magic_nav_bar.dart';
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
import 'package:tamir_uy_mobile_flutter/repositories/business_repository.dart';
import 'package:tamir_uy_mobile_flutter/screens/home/seller_panel_screen.dart';
import 'package:tamir_uy_mobile_flutter/screens/app_shell.dart';
import 'package:tamir_uy_mobile_flutter/screens/home/home_route.dart';
import 'package:tamir_uy_mobile_flutter/screens/business/shop_inquiries_screen.dart';
import 'package:tamir_uy_mobile_flutter/screens/business/shop_orders_screen.dart';
import 'package:tamir_uy_mobile_flutter/screens/business/usta_leads_screen.dart';
import 'package:tamir_uy_mobile_flutter/screens/profile/e4_profile_settings_screen.dart';

const _shopOwner = AccountRoles(
  roles: ['user', 'shop_owner'],
  storeStatus: ModerationStatus.approved,
  storeName: 'Mebel Markaz',
);

final _orders = [
  SellerOrder(
    id: 'o1',
    dealerName: 'Mebel Markaz',
    totalUzs: 2400000,
    status: SellerOrderStage.accepted,
    createdAt: DateTime(2026, 12, 1),
    lines: const [
      SellerOrderLine(
        productName: 'Divan Milano',
        unit: 'dona',
        quantity: 2,
        unitPriceUzs: 1200000,
      ),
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

class _Repo implements AuthRepository {
  @override
  Future<void> clearSession() async {}

  @override
  dynamic noSuchMethod(Invocation i) => null;
}

class _Auth extends AuthNotifier {
  _Auth(super.repo) {
    state = const AuthAuthenticated(
      user: User(id: 'u1', username: 'ali'),
      token: 'u',
    );
  }
}

late AppLocalizations l10n;

Future<void> _pump(
  WidgetTester t, {
  required AccountRoles roles,
  required String initial,
  bool stubOrders = false,
  Map<String, Object> prefs = const {},
  List<Override> extra = const [],
  List<ShopInquiry> inquiries = const [],
}) async {
  SharedPreferences.setMockInitialValues({homeTourDoneKey: true, ...prefs});
  t.view.physicalSize = const Size(800, 1800);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  final repo = _Repo();
  final router = GoRouter(
    initialLocation: initial,
    routes: [
      ShellRoute(
        builder: (context, state, child) => AppShell(child: child),
        routes: [
          GoRoute(path: '/', builder: (_, _) => const HomeRoute()),
          GoRoute(
            path: '/profile',
            builder: (_, _) => const E4ProfileSettingsScreen(),
          ),
          GoRoute(
            path: '/business',
            builder: (context, _) => Scaffold(
              body: Column(
                children: [
                  const Text('BUSINESS HOME'),
                  TextButton(
                    onPressed: () => context.push('/business/orders'),
                    child: const Text('OPEN ORDERS'),
                  ),
                ],
              ),
            ),
          ),
          GoRoute(
            path: '/business/orders',
            builder: (_, _) => stubOrders
                ? const Text('ORDERS LIST')
                : const ShopOrdersScreen(),
          ),
          GoRoute(
            path: '/business/inquiries',
            builder: (_, _) => const ShopInquiriesScreen(),
          ),
          GoRoute(
            path: '/business/leads',
            builder: (_, _) => const UstaLeadsScreen(),
          ),
          GoRoute(path: '/shop/s1', builder: (_, _) => const Text('SHOP PAGE')),
          GoRoute(
            path: '/masters/u1',
            builder: (_, _) => const Text('MASTERS PAGE'),
          ),
        ],
      ),
    ],
  );
  final container = ProviderContainer(
    overrides: [
      authRepositoryProvider.overrideWithValue(repo),
      authStateProvider.overrideWith((ref) => _Auth(repo)),
      currentUserProvider.overrideWith(
        (ref) async => const User(id: 'u1', username: 'ali'),
      ),
      serverOrdersProvider.overrideWith((ref) async => []),
      accountRolesProvider.overrideWith((ref) async => roles),
      apartmentsProvider.overrideWith((ref) async => <Apartment>[]),
      myProductsProvider.overrideWith((ref) async => <ShopProduct>[]),
      shopWallpapersProvider.overrideWith((ref) async => <ShopWallpaper>[]),
      myStatsProvider.overrideWith((ref) async => _stats),
      mySellerOrdersProvider.overrideWith((ref) async => _orders),
      myInquiriesProvider.overrideWith((ref) async => inquiries),
      myLeadsProvider.overrideWith((ref) async => <UstaLead>[]),
      ...extra,
    ],
  );
  addTearDown(container.dispose);
  await t.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(
        routerConfig: router,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('uz'),
      ),
    ),
  );
  await t.pumpAndSettle();
}

const _usta = AccountRoles(
  roles: ['user', 'usta'],
  ustaStatus: ModerationStatus.approved,
  ustaName: 'Ali usta',
);

void main() {
  setUpAll(() async {
    l10n = await AppLocalizations.delegate.load(const Locale('uz'));
  });

  final back = find.byIcon(Icons.arrow_back);

  testWidgets('seller at /business/orders: no back arrow', (t) async {
    await _pump(t, roles: _shopOwner, initial: '/business/orders');
    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.text(l10n.shopOrdersTitle),
      ),
      findsOneWidget,
    );
    expect(back, findsNothing);
  });

  testWidgets('seller at /business/inquiries: no back arrow', (t) async {
    await _pump(t, roles: _shopOwner, initial: '/business/inquiries');
    expect(find.text(l10n.shopInquiriesTitle), findsOneWidget);
    expect(back, findsNothing);
  });

  testWidgets(
    'buyer deep link /business/orders: back kept, lands on /business',
    (t) async {
      await _pump(
        t,
        roles: const AccountRoles(roles: ['user']),
        initial: '/business/orders',
      );
      expect(back, findsOneWidget);
      await t.tap(back);
      await t.pumpAndSettle();
      expect(find.text('BUSINESS HOME'), findsOneWidget);
      expect(find.text(l10n.shopOrdersTitle), findsNothing);
    },
  );

  testWidgets('usta at /business/leads: no back arrow', (t) async {
    await _pump(t, roles: _usta, initial: '/business/leads');
    expect(find.text(l10n.ustaLeadsTitle), findsOneWidget);
    expect(back, findsNothing);
  });

  testWidgets('seller panel: orders entry then Uy tab leaves no orders page', (
    t,
  ) async {
    await _pump(t, roles: _shopOwner, initial: '/', stubOrders: true);
    // The panel's own entry, not the nav slot that shares the label.
    final entry = find.descendant(
      of: find.byType(SellerPanelScreen),
      matching: find.text(l10n.shopOrdersTitle),
    );
    await t.tap(entry.first);
    await t.pumpAndSettle();
    expect(find.text('ORDERS LIST'), findsOneWidget);
    final router = GoRouter.of(t.element(find.text('ORDERS LIST')));
    expect(router.canPop(), isFalse);
    expect(back, findsNothing);
    await t.tap(
      find.descendant(
        of: find.byType(MagicNavBar),
        matching: find.text(l10n.navHome),
      ),
    );
    await t.pumpAndSettle();
    expect(find.text('ORDERS LIST'), findsNothing);
    expect(
      find.text(l10n.shopOrdersTitle),
      findsWidgets,
      reason: 'panel orders section is back',
    );
  });

  testWidgets('tab page pushed from Biznes keeps its back arrow', (t) async {
    await _pump(t, roles: _shopOwner, initial: '/business');
    await t.tap(find.text('OPEN ORDERS'));
    await t.pumpAndSettle();
    expect(find.text(l10n.shopOrdersTitle), findsWidgets);
    expect(back, findsOneWidget);
    await t.tap(back);
    await t.pumpAndSettle();
    expect(find.text('BUSINESS HOME'), findsOneWidget);
  });

  testWidgets('usta profile has no Help tile; buyer has', (t) async {
    await _pump(t, roles: _usta, initial: '/profile');
    expect(find.text(l10n.profileMenuHelp), findsNothing);
  });

  testWidgets('buyer profile keeps the Help tile', (t) async {
    await _pump(
      t,
      roles: const AccountRoles(roles: ['user']),
      initial: '/profile',
    );
    final help = find.text(l10n.profileMenuHelp);
    await t.scrollUntilVisible(
      help,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(help, findsOneWidget);
  });

  testWidgets('handling an inquiry refreshes the Murojaatlar badge source', (
    t,
  ) async {
    var statsLoads = 0;
    await _pump(
      t,
      roles: _shopOwner,
      initial: '/business/inquiries',
      inquiries: [
        ShopInquiry(
          id: 'q1',
          status: LeadStatus.fresh,
          createdAt: DateTime(2026, 12, 1),
          clientName: 'Vali',
        ),
      ],
      extra: [
        businessRepositoryProvider.overrideWithValue(_InquiryRepo()),
        myStatsProvider.overrideWith((ref) async {
          statsLoads++;
          return _stats;
        }),
      ],
    );
    final before = statsLoads;
    await t.tap(find.text(l10n.ustaLeadMarkClosed));
    await t.pumpAndSettle();
    expect(statsLoads, greaterThan(before));
  });
}

class _InquiryRepo implements BusinessRepository {
  @override
  Future<ShopInquiry> setInquiryStatus(String id, LeadStatus status) async =>
      ShopInquiry(id: id, status: status, createdAt: DateTime(2026, 12, 1));

  @override
  dynamic noSuchMethod(Invocation i) => null;
}
