import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tamir_uy_mobile_flutter/l10n/app_localizations.dart';
import 'package:tamir_uy_mobile_flutter/models/shop_model.dart';
import 'package:tamir_uy_mobile_flutter/providers/cart_provider.dart';
import 'package:tamir_uy_mobile_flutter/providers/shop_provider.dart';
import 'package:tamir_uy_mobile_flutter/screens/shop/s3_product_detail_screen.dart';
import 'package:tamir_uy_mobile_flutter/screens/shop/s5_shopping_cart_screen.dart';

const _laminat = Product(
  id: 'p1',
  name: 'Laminat Kronospan',
  brand: '',
  category: ShopCategory.laminat,
  pricePerUnit: 85000,
  unit: 'm2',
  isOfficialDealer: false,
);

Widget _app(Widget home, {ProviderContainer? container}) {
  final app = MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: const Locale('uz'),
    home: home,
  );
  return container == null
      ? ProviderScope(child: app)
      : UncontrolledProviderScope(container: container, child: app);
}

void _tall(WidgetTester tester) {
  tester.view.physicalSize = const Size(800, 1800);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

void main() {
  testWidgets('product page: 48 pt buttons, m² and a total that follows the number', (tester) async {
    _tall(tester);
    await tester.pumpWidget(_app(const S3ProductDetailScreen(product: _laminat)));
    await tester.pumpAndSettle();

    expect(tester.getSize(find.byKey(const ValueKey('qty-minus'))), const Size(48, 48));
    expect(tester.getSize(find.byKey(const ValueKey('qty-plus'))), const Size(48, 48));
    expect(find.text('1 m²'), findsOneWidget);
    expect(find.textContaining('/ m²'), findsOneWidget);
    expect(find.textContaining('m2'), findsNothing);

    await tester.tap(find.text('1 m²'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '24');
    await tester.tap(find.text('Tayyor'));
    await tester.pumpAndSettle();

    expect(find.text('24 m²'), findsOneWidget);
    // 24 × 85 000 = 2 040 000, under the stepper.
    expect(find.byKey(const ValueKey('qty-total')), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const ValueKey('qty-total'))).data,
      contains('2 040 000'),
    );
  });

  testWidgets('cart row: 44 pt buttons, m², typed number reaches the cart', (tester) async {
    _tall(tester);
    final container = ProviderContainer();
    addTearDown(container.dispose);
    container.read(cartProvider.notifier).add(
          _laminat,
          ownStoreDealer(_laminat),
          quantity: 3,
        );
    await tester.pumpWidget(_app(const S5ShoppingCartScreen(), container: container));
    await tester.pumpAndSettle();

    expect(tester.getSize(find.byKey(const ValueKey('qty-minus'))), const Size(44, 44));
    expect(tester.getSize(find.byKey(const ValueKey('qty-plus'))), const Size(44, 44));
    expect(find.text('3 m²'), findsOneWidget);

    await tester.tap(find.text('3 m²'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '150000');
    await tester.tap(find.text('Tayyor'));
    await tester.pumpAndSettle();
    // Capped at the cart's own limit.
    expect(container.read(cartProvider).single.quantity, maxLineQuantity);
  });

  testWidgets('cart remove button sits apart from the stepper and is 44 pt', (tester) async {
    _tall(tester);
    final container = ProviderContainer();
    addTearDown(container.dispose);
    container.read(cartProvider.notifier).add(_laminat, ownStoreDealer(_laminat), quantity: 2);
    await tester.pumpWidget(_app(const S5ShoppingCartScreen(), container: container));
    await tester.pumpAndSettle();

    final remove = find.byTooltip("Savatdan olib tashlash");
    expect(remove, findsOneWidget);
    final removeRect = tester.getRect(remove);
    final plusRect = tester.getRect(find.byKey(const ValueKey('qty-plus')));
    expect(removeRect.width, greaterThanOrEqualTo(44));
    // Top corner, above the stepper row — not right next to "+".
    expect(removeRect.bottom, lessThanOrEqualTo(plusRect.top));

    await tester.tap(remove);
    await tester.pumpAndSettle();
    expect(container.read(cartProvider), isEmpty);
  });
}
