import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tamir_uy_mobile_flutter/features/search/recent_searches.dart';
import 'package:tamir_uy_mobile_flutter/l10n/app_localizations.dart';
import 'package:tamir_uy_mobile_flutter/models/shop_model.dart';
import 'package:tamir_uy_mobile_flutter/providers/apartment_provider.dart';
import 'package:tamir_uy_mobile_flutter/providers/cart_provider.dart';
import 'package:tamir_uy_mobile_flutter/providers/catalog_provider.dart';
import 'package:tamir_uy_mobile_flutter/providers/shop_provider.dart';
import 'package:tamir_uy_mobile_flutter/screens/shop/e10_search_results_screen.dart';
import 'package:tamir_uy_mobile_flutter/screens/shop/s1_shop_home_screen.dart';

const _paint = Product(
  id: 'm1',
  name: 'Oq bo\'yoq 10 l',
  brand: 'Stroy Master',
  category: ShopCategory.boyoq,
  pricePerUnit: 180000,
  unit: 'dona',
  isOfficialDealer: false,
  projectQuantity: 1,
);
const _laminate = Product(
  id: 'm2',
  name: 'Laminat 33 sinf',
  brand: 'Qurilish Bozori',
  category: ShopCategory.laminat,
  pricePerUnit: 96000,
  unit: 'm²',
  isOfficialDealer: false,
);

final _searched = <String>[];

Future<void> _pump(WidgetTester tester, {String initial = '/shop/s1'}) async {
  tester.view.physicalSize = const Size(1206, 2622);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final router = GoRouter(
    initialLocation: initial,
    routes: [
      GoRoute(path: '/shop/s1', builder: (_, _) => const S1ShopHomeScreen()),
      GoRoute(
        path: '/shop/search',
        builder: (_, state) =>
            E10SearchResultsScreen(initialQuery: state.extra as String? ?? ''),
      ),
      GoRoute(
        path: '/shop/s3',
        builder: (_, state) => Text('detail ${(state.extra as Product).id}'),
      ),
    ],
  );
  await tester.pumpWidget(ProviderScope(
    overrides: [
      furnitureProvider.overrideWith((ref, category) async => const []),
      furnitureSearchProvider.overrideWith((ref, q) async => const []),
      shopCatalogProvider.overrideWithValue(const [_paint, _laminate]),
      shopCatalogLoadingProvider.overrideWithValue(false),
      shopCatalogErrorProvider.overrideWithValue(null),
      shopSearchProvider.overrideWith((ref, q) {
        _searched.add(q);
        return AsyncValue.data(
          [_paint, _laminate]
              .where((p) => p.name.toLowerCase().contains(q.toLowerCase()))
              .toList(),
        );
      }),
      cartLineCountProvider.overrideWithValue(0),
      apartmentsProvider.overrideWith((ref) async => const []),
    ],
    child: MaterialApp.router(
      routerConfig: router,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('uz'),
    ),
  ));
  await tester.pumpAndSettle();
}

void main() {
  setUp(() {
    _searched.clear();
    SharedPreferences.setMockInitialValues({
      recentSearchesPrefsKey: ['kafel 60', 'oboy oq'],
    });
  });

  testWidgets('tapping the shop search box opens the search page',
      (tester) async {
    await _pump(tester);
    expect(find.byType(E10SearchResultsScreen), findsNothing);
    await tester.tap(find.text('Material qidirish...'));
    await tester.pumpAndSettle();
    expect(find.byType(E10SearchResultsScreen), findsOneWidget);
  });

  testWidgets('the empty search page offers recent searches and categories',
      (tester) async {
    await _pump(tester, initial: '/shop/search');
    expect(find.text('Oxirgi qidiruvlar'), findsOneWidget);
    expect(find.text('kafel 60'), findsOneWidget);
    expect(find.text('oboy oq'), findsOneWidget);
    // The project needs paint only.
    expect(find.text('Loyihangiz uchun'), findsOneWidget);
    expect(find.text('Kategoriyalar'), findsOneWidget);
    // No product list and no rating chip (there is no rating data).
    expect(find.text('Laminat 33 sinf'), findsNothing);
    expect(find.text('Reyting'), findsNothing);
  });

  testWidgets('a recent search runs again when tapped', (tester) async {
    await _pump(tester, initial: '/shop/search');
    await tester.tap(find.text('oboy oq'));
    await tester.pumpAndSettle();
    expect(_searched, contains('oboy oq'));
    expect(find.text('Oxirgi qidiruvlar'), findsNothing);
  });

  testWidgets('a submitted search is remembered on the device',
      (tester) async {
    await _pump(tester, initial: '/shop/search');
    await tester.enterText(find.byType(TextField), 'laminat');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    expect(find.text('Laminat 33 sinf'), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getStringList(recentSearchesPrefsKey)!.first, 'laminat');
  });

  testWidgets('clear forgets the recent searches', (tester) async {
    await _pump(tester, initial: '/shop/search');
    await tester.tap(find.text('Tozalash'));
    await tester.pumpAndSettle();
    expect(find.text('kafel 60'), findsNothing);
    expect(find.text('Oxirgi qidiruvlar'), findsNothing);
  });

  testWidgets('a category lists that category\'s products', (tester) async {
    await _pump(tester, initial: '/shop/search');
    await tester.tap(find.text('Laminat').last);
    await tester.pumpAndSettle();
    expect(find.text('Laminat 33 sinf'), findsOneWidget);
    expect(find.text('Oq bo\'yoq 10 l'), findsNothing);
  });
}
