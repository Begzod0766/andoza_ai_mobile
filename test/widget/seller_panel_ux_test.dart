// The seller panel's Home after the UI/UX cleanup (owner's screenshot,
// 2026-12-06): one title, every number once, equal stat tiles that open the
// matching list, one "see all", readable product cards, a primary add
// button, a warning for rejected models and room above the nav bar.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tamir_uy_mobile_flutter/l10n/app_localizations.dart';
import 'package:tamir_uy_mobile_flutter/models/business_profile.dart';
import 'package:tamir_uy_mobile_flutter/models/seller_material.dart';
import 'package:tamir_uy_mobile_flutter/providers/business_provider.dart';
import 'package:tamir_uy_mobile_flutter/screens/business/shop_products_screen.dart';
import 'package:tamir_uy_mobile_flutter/screens/home/seller_panel_screen.dart';

late AppLocalizations l10n;

const _shopOwner = AccountRoles(
  roles: ['user', 'shop_owner'],
  storeStatus: ModerationStatus.approved,
  storeName: "Mening Do'konim",
);

const _stats = SellerStats(
  productsTotal: 10,
  productsApproved: 5,
  productsPending: 5,
  visible: 5,
  inquiriesTotal: 0,
  inquiriesNew: 0,
  placementsTotal: 0,
);

const _furniture = [
  ShopProduct(
    id: 'p1',
    name: 'Moyka',
    category: 'moyka',
    priceUzs: 900000,
    status: ModerationStatus.pending,
    isActive: false,
  ),
  ShopProduct(
    id: 'p2',
    name: "Mikroto'lqinli pech Samsung",
    category: 'texnika',
    priceUzs: 2500000,
    status: ModerationStatus.pending,
    isActive: false,
  ),
  ShopProduct(
    id: 'p3',
    name: 'Muzlatgich',
    category: 'texnika',
    priceUzs: 7000000,
    status: ModerationStatus.approved,
    isActive: true,
  ),
];

Future<void> _pump(
  WidgetTester t, {
  List<ShopProduct> products = _furniture,
  List<ShopWallpaper> wallpapers = const [],
  List<SellerMaterial> materials = const [],
  Widget home = const SellerPanelScreen(),
}) async {
  t.view.physicalSize = const Size(402, 874);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  final router = GoRouter(
    routes: [
      GoRoute(path: '/', builder: (_, _) => home),
      GoRoute(
        path: '/business/products',
        builder: (_, s) => Text('PRODUCTS ${s.uri.queryParameters['status'] ?? 'all'}'),
      ),
      GoRoute(path: '/business/inquiries', builder: (_, _) => const Text('INQUIRIES')),
      GoRoute(path: '/business/stats', builder: (_, _) => const Text('STATS')),
      GoRoute(path: '/business/orders', builder: (_, _) => const Text('ORDERS')),
      GoRoute(path: '/business/products/new', builder: (_, _) => const Text('FURNITURE FORM')),
      GoRoute(path: '/business/add-wallpaper', builder: (_, _) => const Text('WALLPAPER FORM')),
      GoRoute(
        path: '/demo-video/:role',
        builder: (_, s) => Text('VIDEO ${s.pathParameters['role']}'),
      ),
    ],
  );
  await t.pumpWidget(
    ProviderScope(
      overrides: [
        accountRolesProvider.overrideWith((ref) async => _shopOwner),
        myStatsProvider.overrideWith((ref) async => _stats),
        myProductsProvider.overrideWith((ref) async => products),
        shopWallpapersProvider.overrideWith((ref) async => wallpapers),
        shopMaterialsProvider.overrideWith((ref) async => materials),
        mySellerOrdersProvider.overrideWith((ref) async => const <SellerOrder>[]),
      ],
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

void main() {
  setUpAll(() async {
    l10n = await AppLocalizations.delegate.load(const Locale('uz'));
  });

  testWidgets('the shop is named once, at the top, with its status', (t) async {
    await _pump(t, products: _furniture.take(2).toList());
    expect(find.text("Mening Do'konim"), findsOneWidget);
    expect(
      find.text(l10n.sellerHomeTitle),
      findsNothing,
      reason: 'the products block has no second shop title',
    );
    expect(find.text(l10n.businessStatusApproved), findsOneWidget);
  });

  testWidgets('the header play button opens the seller guide video', (t) async {
    await _pump(t);
    await t.tap(find.byTooltip(l10n.demoVideoPanelTooltip));
    await t.pumpAndSettle();
    expect(find.text('VIDEO seller'), findsOneWidget);
  });

  testWidgets('each number is shown once: no counts line under the stats', (t) async {
    await _pump(t);
    expect(find.textContaining('tekshiruvda ·'), findsNothing);
    expect(find.textContaining('mahsulot ·'), findsNothing);
  });

  testWidgets('four short stat labels in equal-height tiles', (t) async {
    await _pump(t);
    final labels = [
      l10n.sellerStatCatalog,
      l10n.sellerStatReview,
      l10n.sellerStatInquiries,
      l10n.sellerStatPlacements,
    ];
    final heights = <double>{};
    for (final label in labels) {
      final tile = find.ancestor(of: find.text(label), matching: find.byType(InkWell)).first;
      heights.add(t.getSize(tile).height);
    }
    expect(heights, hasLength(1), reason: 'every stat tile is as tall as the others');
  });

  for (final (label, route) in [
    ('catalog', 'PRODUCTS approved'),
    ('review', 'PRODUCTS pending'),
    ('inquiries', 'INQUIRIES'),
    ('placements', 'STATS'),
  ]) {
    testWidgets('the "$label" stat opens its list', (t) async {
      await _pump(t);
      final text = switch (label) {
        'catalog' => l10n.sellerStatCatalog,
        'review' => l10n.sellerStatReview,
        'inquiries' => l10n.sellerStatInquiries,
        _ => l10n.sellerStatPlacements,
      };
      await t.tap(find.text(text).first);
      await t.pumpAndSettle();
      expect(find.text(route), findsOneWidget);
    });
  }

  testWidgets('there is one "see all", and it opens Mahsulotlarim', (t) async {
    await _pump(t);
    expect(find.textContaining(l10n.sellerHomeSeeAll), findsOneWidget);
    await t.tap(find.textContaining(l10n.sellerHomeSeeAll));
    await t.pumpAndSettle();
    expect(find.text('PRODUCTS all'), findsOneWidget);
  });

  testWidgets('a product card: two-line name, price and a status chip', (t) async {
    await _pump(t);
    final name = t.widget<Text>(find.text("Mikroto'lqinli pech Samsung"));
    expect(name.maxLines, 2);
    expect(find.text("2 500 000 so'm"), findsOneWidget, reason: 'price even while in review');
    expect(
      find.text(l10n.sellerStatReview),
      findsNWidgets(3),
      reason: 'the stat tile and a chip on each of the two pending cards',
    );
    expect(
      find.text(l10n.businessStatusApproved),
      findsNWidgets(2),
      reason: 'the shop badge and the approved card',
    );
  });

  testWidgets('the primary add button asks what to add', (t) async {
    await _pump(t);
    final button = find.widgetWithText(FilledButton, l10n.navAddProduct);
    expect(button, findsOneWidget);
    await t.tap(button);
    await t.pumpAndSettle();
    expect(find.text("Nima qo'shasiz?"), findsOneWidget);
  });

  testWidgets('no warning while nothing is rejected', (t) async {
    await _pump(t);
    expect(find.text(l10n.sellerAttentionRejected(1)), findsNothing);
  });

  testWidgets('a rejected model raises a warning that opens the rejected list', (t) async {
    await _pump(
      t,
      wallpapers: [
        ShopWallpaper(
          id: 'w1',
          name: 'Tulqin',
          url: '',
          status: 'rejected',
          priceUzs: 150000,
          createdAt: DateTime(2026),
        ),
      ],
    );
    expect(find.text(l10n.sellerAttentionRejected(1)), findsOneWidget);
    await t.tap(find.text(l10n.sellerAttentionRejected(1)));
    await t.pumpAndSettle();
    expect(find.text('PRODUCTS rejected'), findsOneWidget);
  });

  testWidgets('tile and parquet count in «Katalogda», «Tekshiruvda» and the rejected warning', (t) async {
    SellerMaterial m(String id, ModerationStatus s) => SellerMaterial(
          id: id,
          category: SellerMaterialCategory.plitka,
          name: 'Kafel $id',
          priceUzs: 150000,
          status: s,
          createdAt: DateTime(2026, 12, 12),
        );
    await _pump(t, materials: [
      m('a', ModerationStatus.approved),
      m('b', ModerationStatus.pending),
      m('c', ModerationStatus.pending),
      m('d', ModerationStatus.rejected),
    ]);
    // The server's stats count furniture only: 5 visible, 5 pending.
    final catalog = find.ancestor(of: find.text(l10n.sellerStatCatalog), matching: find.byType(InkWell));
    final review = find.ancestor(of: find.text(l10n.sellerStatReview), matching: find.byType(InkWell));
    expect(find.descendant(of: catalog.first, matching: find.text('6')), findsOneWidget);
    expect(find.descendant(of: review.first, matching: find.text('7')), findsOneWidget);
    expect(find.text(l10n.sellerAttentionRejected(1)), findsOneWidget);
  });

  testWidgets('the list ends well above the nav bar', (t) async {
    await _pump(t);
    final list = t.widget<ListView>(find.byType(ListView).first);
    final padding = list.padding!.resolve(TextDirection.ltr);
    expect(padding.bottom, greaterThanOrEqualTo(96));
  });

  group('Mahsulotlarim filtered by status', () {
    testWidgets('shows only the models in that status', (t) async {
      await _pump(t, home: const ShopProductsScreen(status: ModerationStatus.pending));
      expect(find.text('Moyka'), findsOneWidget);
      expect(find.text("Mikroto'lqinli pech Samsung"), findsOneWidget);
      expect(find.text('Muzlatgich'), findsNothing);
    });

    testWidgets('"Hammasi" clears the filter', (t) async {
      await _pump(t, home: const ShopProductsScreen(status: ModerationStatus.pending));
      await t.tap(find.text(l10n.sellerProductsFilterAll));
      await t.pumpAndSettle();
      expect(find.text('Muzlatgich'), findsOneWidget);
    });

    testWidgets('an empty filter says so', (t) async {
      await _pump(t, home: const ShopProductsScreen(status: ModerationStatus.rejected));
      expect(find.text(l10n.sellerProductsFilterEmpty), findsOneWidget);
    });
  });
}
