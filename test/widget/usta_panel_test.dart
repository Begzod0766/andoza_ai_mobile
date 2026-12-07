import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tamir_uy_mobile_flutter/features/new_project/new_project_sheet_state.dart';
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
import 'package:tamir_uy_mobile_flutter/screens/home/home_with_projects_screen.dart';
import 'package:tamir_uy_mobile_flutter/screens/home/seller_panel_screen.dart';
import 'package:tamir_uy_mobile_flutter/screens/home/usta_panel_screen.dart';
import 'package:tamir_uy_mobile_flutter/widgets/nav/magic_nav_bar.dart';

const _usta = AccountRoles(
  roles: ['user', 'usta'],
  ustaStatus: ModerationStatus.approved,
  ustaName: 'Ali usta',
);
const _rejected = AccountRoles(
  roles: ['user', 'usta'],
  ustaStatus: ModerationStatus.rejected,
  ustaName: 'Ali usta',
);
const _shopOwner = AccountRoles(
  roles: ['user', 'shop_owner'],
  storeStatus: ModerationStatus.approved,
  storeName: 'Mebel Markaz',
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
      RoomOut(
        id: 'room-1',
        apartmentId: 'srv-1',
        name: 'Xona',
        updatedAt: DateTime(2026, 1, 1),
      ),
    ],
  ),
];

UstaLead _lead(String id, LeadStatus s, [String? name]) => UstaLead(
  id: id,
  status: s,
  createdAt: DateTime(2026, 12, 1),
  clientName: name ?? 'Mijoz $id',
  message: 'Xabar $id',
);

final _leads = [
  _lead('1', LeadStatus.fresh),
  _lead('2', LeadStatus.fresh),
  _lead('3', LeadStatus.viewed),
];

final _portfolio = [
  for (var i = 0; i < 4; i++)
    PortfolioItem(id: 'w$i', imageUrl: '', caption: 'Ish $i'),
];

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
final _rootKey = GlobalKey<NavigatorState>();

Future<ProviderContainer> _pumpApp(
  WidgetTester t, {
  AccountRoles roles = _usta,
  List<UstaLead>? leads,
  List<PortfolioItem>? portfolio,
  List<Apartment>? apartments,
  Map<String, Object> prefs = const {},
  Size size = const Size(800, 1800),
  bool resetPrefs = true,
  bool settle = true,
}) async {
  if (resetPrefs) {
    SharedPreferences.setMockInitialValues({homeTourDoneKey: true, ...prefs});
  }
  t.view.physicalSize = size;
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  final repo = _Repo();
  final router = GoRouter(
    navigatorKey: _rootKey,
    initialLocation: '/',
    routes: [
      ShellRoute(
        builder: (context, state, child) => AppShell(child: child),
        routes: [
          GoRoute(path: '/', builder: (_, _) => const HomeRoute()),
          GoRoute(
            path: '/business/leads',
            builder: (_, _) => const Text('LEADS LIST'),
          ),
          GoRoute(
            path: '/business/portfolio',
            builder: (_, _) => const Text('PORTFOLIO PAGE'),
          ),
          GoRoute(
            path: '/profile/e5',
            builder: (_, _) => const Text('PROJECTS LIST'),
          ),
          GoRoute(
            path: '/business/usta/edit',
            builder: (_, _) => const Text('USTA EDIT'),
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
      apartmentsProvider.overrideWith((ref) async => apartments ?? _oneProject),
      myLeadsProvider.overrideWith((ref) async => leads ?? _leads),
      myPortfolioProvider.overrideWith((ref) async => portfolio ?? _portfolio),
      myUstaProvider.overrideWith(
        (ref) async => UstaProfile(
          id: 'u1',
          name: 'Ali usta',
          status: roles.ustaStatus ?? ModerationStatus.pending,
        ),
      ),
      myStatsProvider.overrideWith(
        (ref) async => const SellerStats(
          productsTotal: 0,
          productsApproved: 0,
          productsPending: 0,
          visible: 0,
          inquiriesTotal: 0,
          inquiriesNew: 0,
          placementsTotal: 0,
        ),
      ),
      myProductsProvider.overrideWith((ref) async => <ShopProduct>[]),
      shopWallpapersProvider.overrideWith((ref) async => <ShopWallpaper>[]),
      mySellerOrdersProvider.overrideWith((ref) async => <SellerOrder>[]),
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
  if (settle) {
    await t.pumpAndSettle();
  } else {
    await t.pump();
  }
  return container;
}

Finder _stat(String label) =>
    find.ancestor(of: find.text(label), matching: find.byType(InkWell)).first;

void main() {
  setUpAll(() async {
    l10n = await AppLocalizations.delegate.load(const Locale('uz'));
  });

  testWidgets('approved usta: name, chip, stats, recent leads, projects', (
    t,
  ) async {
    await _pumpApp(t);
    expect(find.byType(UstaPanelScreen), findsOneWidget);
    expect(find.text('Ali usta'), findsOneWidget);
    expect(find.text(l10n.businessStatusApproved), findsOneWidget);
    for (final (label, v) in [
      (l10n.ustaPanelStatNew, '2'),
      (l10n.ustaPanelStatTotal, '3'),
      (l10n.ustaPanelStatPortfolio, '4'),
    ]) {
      expect(
        find.descendant(of: _stat(label), matching: find.text(v)),
        findsOneWidget,
        reason: 'stat $label',
      );
    }
    final sizes = [
      t.getSize(_stat(l10n.ustaPanelStatNew)),
      t.getSize(_stat(l10n.ustaPanelStatTotal)),
      t.getSize(_stat(l10n.ustaPanelStatPortfolio)),
    ];
    expect(sizes[0].height, sizes[1].height);
    expect(sizes[1].height, sizes[2].height);
    expect(find.text(l10n.ustaPanelRecent), findsOneWidget);
    for (final n in ['1', '2', '3']) {
      expect(find.text('Mijoz $n'), findsOneWidget);
    }
    await t.scrollUntilVisible(
      find.text(l10n.ustaPanelProjects),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text(l10n.ustaPanelProjects), findsOneWidget);
    expect(find.text('Mening uyim'), findsOneWidget);
  });

  testWidgets('shows at most 3 recent leads', (t) async {
    await _pumpApp(
      t,
      leads: [for (var i = 1; i <= 5; i++) _lead('$i', LeadStatus.fresh)],
    );
    expect(find.textContaining('Mijoz '), findsNWidgets(3));
  });

  testWidgets('tap stat «Yangi» opens the leads tab', (t) async {
    await _pumpApp(t);
    await t.tap(find.text(l10n.ustaPanelStatNew));
    await t.pumpAndSettle();
    expect(find.text('LEADS LIST'), findsOneWidget);
  });

  testWidgets('tap a recent lead opens the leads tab', (t) async {
    await _pumpApp(t);
    await t.tap(find.text('Mijoz 1'));
    await t.pumpAndSettle();
    expect(find.text('LEADS LIST'), findsOneWidget);
  });

  testWidgets('tap stat «Portfolio» pushes the portfolio page', (t) async {
    await _pumpApp(t);
    await t.tap(find.text(l10n.ustaPanelStatPortfolio));
    await t.pumpAndSettle();
    expect(find.text('PORTFOLIO PAGE'), findsOneWidget);
  });

  testWidgets('«Hammasini ko\'rish» under projects opens the projects list', (
    t,
  ) async {
    await _pumpApp(t);
    final seeAll = find.text(l10n.sellerHomeSeeAll);
    await t.scrollUntilVisible(
      seeAll,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await t.tap(seeAll);
    await t.pumpAndSettle();
    expect(find.text('PROJECTS LIST'), findsOneWidget);
  });

  testWidgets('«Yangi loyiha» opens the new-project sheet', (t) async {
    t.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(t.platformDispatcher.clearAccessibilityFeaturesTestValue);
    final c = await _pumpApp(t);
    final inPanel = find.descendant(
      of: find.byType(UstaPanelScreen),
      matching: find.text(l10n.newProjectTitle),
    );
    await t.scrollUntilVisible(
      inPanel,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await t.tap(inPanel);
    await t.pump(const Duration(seconds: 1));
    await t.pump(const Duration(seconds: 1));
    expect(c.read(newProjectSheetOpenProvider), isTrue);
    expect(find.text(l10n.newProjectSelfTitle), findsOneWidget);
  });

  testWidgets('empty usta: empty states, no crash', (t) async {
    await _pumpApp(t, leads: [], portfolio: [], apartments: []);
    expect(find.text(l10n.ustaPanelNoLeads), findsOneWidget);
    expect(find.text(l10n.ustaPanelNoLeadsHint), findsOneWidget);
    await t.scrollUntilVisible(
      find.text(l10n.ustaPanelPortfolioEmpty),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text(l10n.ustaPanelPortfolioEmpty), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('rejected usta: fix button opens the edit form', (t) async {
    await _pumpApp(t, roles: _rejected);
    expect(find.text(l10n.businessStatusRejected), findsOneWidget);
    await t.tap(find.text(l10n.ustaPanelRejectedFix));
    await t.pumpAndSettle();
    expect(find.text('USTA EDIT'), findsOneWidget);
  });

  testWidgets('approved usta has no fix button', (t) async {
    await _pumpApp(t);
    expect(find.text(l10n.ustaPanelRejectedFix), findsNothing);
  });

  testWidgets('intro card: shown, dismissed, stays gone after re-pump', (
    t,
  ) async {
    await _pumpApp(t);
    expect(find.text(l10n.ustaPanelIntro), findsOneWidget);
    await t.tap(
      find.byTooltip(
        MaterialLocalizations.of(t.element(find.byType(UstaPanelScreen)))
            .closeButtonTooltip,
      ),
    );
    await t.pumpAndSettle();
    expect(find.text(l10n.ustaPanelIntro), findsNothing);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool(ustaIntroSeenKey), isTrue);

    // A fresh app on the same device storage: never visible, not even on the
    // first frame, before the stored flag has been read.
    await t.pumpWidget(const SizedBox());
    await _pumpApp(t, resetPrefs: false, settle: false);
    expect(find.text(l10n.ustaPanelIntro), findsNothing);
    await t.pumpAndSettle();
    expect(find.text(l10n.ustaPanelIntro), findsNothing);
  });

  testWidgets('intro card hidden when the flag is already stored', (t) async {
    await _pumpApp(t, prefs: {ustaIntroSeenKey: true}, settle: false);
    expect(find.text(l10n.ustaPanelIntro), findsNothing);
    await t.pumpAndSettle();
    expect(find.text(l10n.ustaPanelIntro), findsNothing);
  });

  group('HomeRoute', () {
    testWidgets('usta mode → UstaPanelScreen', (t) async {
      await _pumpApp(t);
      expect(find.byType(UstaPanelScreen), findsOneWidget);
      expect(find.byType(SellerPanelScreen), findsNothing);
    });
    testWidgets('seller → SellerPanelScreen', (t) async {
      await _pumpApp(t, roles: _shopOwner);
      expect(find.byType(SellerPanelScreen), findsOneWidget);
      expect(find.byType(UstaPanelScreen), findsNothing);
    });
    testWidgets('buyer → HomeWithProjectsScreen', (t) async {
      await _pumpApp(t, roles: const AccountRoles(roles: ['user']));
      expect(find.byType(HomeWithProjectsScreen), findsOneWidget);
      expect(find.byType(UstaPanelScreen), findsNothing);
    });
  });

  testWidgets('last item scrolls clear of the nav bar', (t) async {
    await _pumpApp(t, size: const Size(800, 1000));
    final list = find.byType(Scrollable).first;
    await t.drag(list, const Offset(0, -3000));
    await t.pumpAndSettle();
    final navTop = t.getTopLeft(find.byType(MagicNavBar)).dy;
    final last = find.descendant(
      of: find.byType(UstaPanelScreen),
      matching: find.text(l10n.newProjectTitle),
    );
    expect(t.getRect(last).bottom, lessThanOrEqualTo(navTop));
  });
}
