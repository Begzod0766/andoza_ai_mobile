import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:tamir_uy_mobile_flutter/models/api/catalog.dart' show Furniture;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tamir_uy_mobile_flutter/l10n/app_localizations.dart';
import 'package:tamir_uy_mobile_flutter/models/shop_model.dart';
import 'package:tamir_uy_mobile_flutter/providers/apartment_provider.dart';
import 'package:tamir_uy_mobile_flutter/providers/cart_provider.dart';
import 'package:tamir_uy_mobile_flutter/providers/catalog_provider.dart';
import 'package:tamir_uy_mobile_flutter/providers/shop_provider.dart';
import 'package:tamir_uy_mobile_flutter/screens/shop/s1_shop_home_screen.dart';

// Long, two-line names next to short ones — what the real catalogue has.
const _products = [
  Product(
    id: 'm1',
    name: 'Bra',
    brand: 'Stroy Master',
    category: ShopCategory.boyoq,
    pricePerUnit: 180000,
    unit: 'dona',
    isOfficialDealer: false,
    projectQuantity: 1,
  ),
  Product(
    id: 'm2',
    name: 'Knauf gipsokarton 12.5 mm (1.2×2.5 m)',
    brand: 'Leroy Merlin Tashkent',
    category: ShopCategory.boyoq,
    pricePerUnit: 96000,
    unit: 'dona',
    isOfficialDealer: false,
    projectQuantity: 1,
  ),
  Product(
    id: 'm3',
    name: 'Polistirol plintus 2.5 m',
    brand: 'Qurilish Bozori',
    category: ShopCategory.boyoq,
    pricePerUnit: 31000,
    unit: 'dona',
    isOfficialDealer: false,
  ),
];

Future<void> _pump(
  WidgetTester tester,
  double textScale, {
  double width = 402,
  String language = 'uz',
  List<Furniture> furniture = const [],
}) async {
  tester.view.physicalSize = Size(width * 3, 1920);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final router = GoRouter(
    initialLocation: '/shop/s1',
    routes: [
      GoRoute(path: '/shop/s1', builder: (_, _) => const S1ShopHomeScreen()),
    ],
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        furnitureProvider.overrideWith((ref, category) async => furniture),
        shopCatalogProvider.overrideWithValue(_products),
        shopCatalogLoadingProvider.overrideWithValue(false),
        shopCatalogErrorProvider.overrideWithValue(null),
        cartLineCountProvider.overrideWithValue(0),
        apartmentsProvider.overrideWith((ref) async => const []),
      ],
      child: MaterialApp.router(
        routerConfig: router,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale(language),
        theme: ThemeData(fontFamily: 'Inter'),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() async {
    final inter = FontLoader('Inter');
    for (final weight in [400, 500, 600, 700, 800]) {
      inter.addFont(rootBundle.load('assets/fonts/Inter-$weight.ttf'));
    }
    await inter.load();
  });

  for (final width in [320.0, 375.0, 402.0]) {
    for (final language in ['uz', 'ru', 'en']) {
      for (final scale in [1.0, 1.35, 2.0]) {
        testWidgets('furniture price fits $width $language $scale', (
          tester,
        ) async {
          final item = Furniture.fromJson({
            'id': 'sofa',
            'category': 'divan',
            'name_uz': 'Yoysimon ko‘k baxmal divan',
            'store_name': 'Mebel do‘koni',
            'price_uzs': 6800000,
            'price_estimated': true,
          });
          await _pump(
            tester,
            scale,
            width: width,
            language: language,
            furniture: [item],
          );
          final price = find.textContaining('6 800 000');
          expect(price, findsOneWidget);
          final l10n = AppLocalizations.of(tester.element(price))!;
          expect(
            find.textContaining(l10n.shopFurnitureEstimatedPrice),
            findsOneWidget,
          );
          expect(tester.takeException(), isNull);
        });
      }
    }
  }

  for (final scale in [1.0, 1.35, 2.0]) {
    testWidgets('product cards fit their text at text scale $scale', (
      tester,
    ) async {
      await _pump(tester, scale);
      expect(tester.takeException(), isNull);
      // Every price is laid out (not clipped away by a fixed-height cell).
      for (final price in ['180 000', '96 000', '31 000']) {
        final f = find.textContaining(price);
        await tester.scrollUntilVisible(
          f,
          200,
          scrollable: find.byType(Scrollable).first,
        );
        expect(f, findsOneWidget);
        expect(tester.takeException(), isNull);
      }
    });
  }

  testWidgets('category chips are not clipped at large text', (tester) async {
    await _pump(tester, 2.0);
    final chip = find.text('Barchasi');
    final row = find
        .ancestor(of: chip, matching: find.byType(Scrollable))
        .first;
    expect(
      tester.getRect(chip).bottom,
      lessThanOrEqualTo(tester.getRect(row).bottom),
    );
    expect(
      tester.getRect(chip).top,
      greaterThanOrEqualTo(tester.getRect(row).top),
    );
  });

  testWidgets('the shop pulls to refresh', (tester) async {
    await _pump(tester, 1.0);
    expect(find.byType(RefreshIndicator), findsOneWidget);
  });
}
