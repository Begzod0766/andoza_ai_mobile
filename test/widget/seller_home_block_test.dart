import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tamir_uy_mobile_flutter/l10n/app_localizations.dart';
import 'package:tamir_uy_mobile_flutter/models/business_profile.dart';
import 'package:tamir_uy_mobile_flutter/providers/business_provider.dart';
import 'package:tamir_uy_mobile_flutter/screens/business/add_product_type_sheet.dart';
import 'package:tamir_uy_mobile_flutter/models/api/api.dart';
import 'package:tamir_uy_mobile_flutter/providers/apartment_provider.dart';
import 'package:tamir_uy_mobile_flutter/screens/home/home_with_projects_screen.dart';
import 'package:tamir_uy_mobile_flutter/screens/home/seller_home_block.dart';

const _shopOwner = AccountRoles(
  roles: ['user', 'shop_owner'],
  storeStatus: ModerationStatus.approved,
  storeName: 'Mebel Markaz',
);

final _products = [
  const ShopProduct(
      id: 'p1', name: 'Divan Milano', category: 'divan', priceUzs: 1200000,
      status: ModerationStatus.approved, isActive: true),
  const ShopProduct(
      id: 'p2', name: 'Stol', category: 'stol',
      status: ModerationStatus.pending, isActive: false),
];

final _wallpapers = [
  ShopWallpaper(
      id: 'w1', name: 'Tulqin', url: '', status: 'rejected', priceUzs: 150000,
      createdAt: DateTime(2026)),
];

Future<void> _pump(
  WidgetTester t, {
  required AccountRoles roles,
  Widget home = const Scaffold(body: SellerHomeBlock()),
  List<Override> extra = const [],
  bool settle = true,
}) async {
  t.view.physicalSize = const Size(800, 1600);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  final router = GoRouter(routes: [
    GoRoute(path: '/', builder: (_, _) => home),
    GoRoute(path: '/business/products', builder: (_, _) => const Text('PRODUCTS LIST')),
    GoRoute(path: '/business/products/new', builder: (_, _) => const Text('FURNITURE FORM')),
    GoRoute(
        path: '/business/add-wallpaper',
        builder: (_, s) => Text('WALLPAPER FORM ${(s.extra as ShopWallpaper?)?.id ?? 'new'}')),
  ]);
  await t.pumpWidget(ProviderScope(
    overrides: [
      accountRolesProvider.overrideWith((ref) async => roles),
      myProductsProvider.overrideWith((ref) async => _products),
      shopWallpapersProvider.overrideWith((ref) async => _wallpapers),
      ...extra,
    ],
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
    // The empty Home animates forever; just let the futures resolve.
    for (var i = 0; i < 5; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
  }
}

void main() {
  group('SellerHomeBlock', () {
    testWidgets('is empty for an ordinary user', (t) async {
      await _pump(t, roles: AccountRoles.plainUser);
      expect(find.text('Mahsulotlarim'), findsNothing);
      expect(find.text('Divan Milano'), findsNothing);
    });

    testWidgets('is empty for an usta without a shop', (t) async {
      await _pump(t, roles: const AccountRoles(roles: ['user', 'usta']));
      expect(find.text('Mahsulotlarim'), findsNothing);
    });

    testWidgets('a shop owner sees every model with its price and status', (t) async {
      await _pump(t, roles: _shopOwner);
      expect(find.text('Mahsulotlarim'), findsOneWidget);
      // The shop's name, status and counts are the panel's header and stat
      // tiles; the block does not repeat them.
      expect(find.text('Mebel Markaz'), findsNothing);
      expect(find.textContaining('mahsulot ·'), findsNothing);
      expect(find.text('Divan Milano'), findsOneWidget);
      expect(find.text('Stol'), findsOneWidget);
      expect(find.text('Tulqin'), findsOneWidget);
      expect(find.text("1 200 000 so'm"), findsOneWidget);
      expect(find.text("150 000 so'm"), findsOneWidget, reason: 'price shown even when rejected');
      expect(find.text('Tasdiqlangan'), findsOneWidget);
      expect(find.text('Tekshiruvda'), findsOneWidget);
      expect(find.text('Rad etilgan'), findsOneWidget);
    });

    testWidgets('"see all" opens Mahsulotlarim', (t) async {
      await _pump(t, roles: _shopOwner);
      await t.tap(find.textContaining("Hammasini ko'rish"));
      await t.pumpAndSettle();
      expect(find.text('PRODUCTS LIST'), findsOneWidget);
    });

    testWidgets('a wallpaper card opens that wallpaper for editing', (t) async {
      await _pump(t, roles: _shopOwner);
      await t.ensureVisible(find.text('Tulqin'));
      await t.tap(find.text('Tulqin'));
      await t.pumpAndSettle();
      expect(find.text('WALLPAPER FORM w1'), findsOneWidget);
    });

    testWidgets('a furniture card opens the edit sheet', (t) async {
      await _pump(t, roles: _shopOwner);
      await t.tap(find.text('Divan Milano'));
      await t.pumpAndSettle();
      expect(find.text('Tahrirlash'), findsOneWidget);
      expect(find.widgetWithText(TextField, 'Divan Milano'), findsOneWidget);
    });
  });

  group('Home screen', () {
    final oneProject = [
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

    testWidgets('an ordinary user with projects sees no shop block', (t) async {
      await _pump(t,
          roles: AccountRoles.plainUser,
          home: const Scaffold(body: HomeWithProjectsScreen()),
          extra: [apartmentsProvider.overrideWith((ref) async => oneProject)]);
      expect(find.text('Mahsulotlarim'), findsNothing);
      expect(find.text('Mening uyim'), findsWidgets);
    });

    // Since «Sotuvchi rejimi» the block lives in the seller panel; the
    // projects Home (a shop owner's buyer mode) does not show it again.
    testWidgets('a shop owner with projects (buyer mode) sees no shop block', (t) async {
      await _pump(t,
          roles: _shopOwner,
          home: const Scaffold(body: HomeWithProjectsScreen()),
          extra: [apartmentsProvider.overrideWith((ref) async => oneProject)]);
      expect(find.text('Mahsulotlarim'), findsNothing);
      expect(find.text('Mening uyim'), findsWidgets);
    });

    testWidgets('a shop owner without projects (buyer mode) sees no shop block', (t) async {
      await _pump(t,
          roles: _shopOwner,
          home: const Scaffold(body: HomeWithProjectsScreen()),
          extra: [apartmentsProvider.overrideWith((ref) async => <Apartment>[])],
          settle: false);
      expect(find.text('Mahsulotlarim'), findsNothing);
    });

    testWidgets('an ordinary user without projects sees no shop block', (t) async {
      await _pump(t,
          roles: AccountRoles.plainUser,
          home: const Scaffold(body: HomeWithProjectsScreen()),
          extra: [apartmentsProvider.overrideWith((ref) async => <Apartment>[])],
          settle: false);
      expect(find.text('Mahsulotlarim'), findsNothing);
    });
  });

  testWidgets('the type sheet sends "Mebel" to the furniture form', (t) async {
    await _pump(t,
        roles: AccountRoles.plainUser,
        home: Scaffold(
          body: Builder(
            builder: (c) => TextButton(
                onPressed: () => showAddProductTypeSheet(c), child: const Text('OPEN')),
          ),
        ));
    await t.tap(find.text('OPEN'));
    await t.pumpAndSettle();
    expect(find.text('Mebel rasmini yoki 3D eshik faylini yuklang'), findsOneWidget);
    await t.tap(find.text('Mebel'));
    await t.pumpAndSettle();
    expect(find.text('FURNITURE FORM'), findsOneWidget);
  });
}
