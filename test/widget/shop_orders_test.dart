import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tamir_uy_mobile_flutter/l10n/app_localizations.dart';
import 'package:tamir_uy_mobile_flutter/models/api/api.dart';
import 'package:tamir_uy_mobile_flutter/models/business_profile.dart';
import 'package:tamir_uy_mobile_flutter/models/shop_model.dart';
import 'package:tamir_uy_mobile_flutter/providers/business_provider.dart';
import 'package:tamir_uy_mobile_flutter/providers/cart_provider.dart';
import 'package:tamir_uy_mobile_flutter/providers/orders_provider.dart';
import 'package:tamir_uy_mobile_flutter/repositories/business_repository.dart';
import 'package:tamir_uy_mobile_flutter/repositories/orders_repository.dart';
import 'package:tamir_uy_mobile_flutter/screens/business/shop_orders_screen.dart';
import 'package:tamir_uy_mobile_flutter/screens/shop/s5_shopping_cart_screen.dart';
import 'package:tamir_uy_mobile_flutter/screens/shop/s6_checkout_screen.dart';
import 'package:tamir_uy_mobile_flutter/services/api_client.dart';
import 'package:tamir_uy_mobile_flutter/widgets/periodic_refresh.dart';

class _FakeBusiness implements BusinessRepository {
  final calls = <String>[];
  int fetches = 0;
  bool conflict = false;
  SellerOrderStage stage = SellerOrderStage.accepted;

  SellerOrder get _order => SellerOrder(
    id: 'o1',
    dealerName: 'Dealer',
    totalUzs: 345210,
    status: stage,
    createdAt: DateTime(2026, 10, 8),
    deliveryAddress: 'Toshkent, Chilonzor',
    phone: '+998901112233',
    paymentMethod: 'cash',
    lines: const [
      SellerOrderLine(
        productName: 'Boyoq',
        unit: 'litr',
        quantity: 2,
        unitPriceUzs: 100,
      ),
    ],
  );

  @override
  Future<List<SellerOrder>> fetchSellerOrders() async {
    fetches++;
    return [_order];
  }

  @override
  Future<SellerOrder> advanceSellerOrder(
    String id,
    SellerOrderStage status,
  ) async {
    calls.add('$id ${status.wire}');
    if (conflict) {
      throw ApiException(
        message: 'Conflict: x',
        statusCode: 409,
        response: {'detail': "Buyurtma holatini faqat keyingi bosqichga o'tkazish mumkin."},
      );
    }
    stage = status;
    return _order;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

class _FakeOrders implements OrdersRepository {
  _FakeOrders({this.fail = false, List<Object>? script})
    : script = script ?? [];
  final bool fail;
  /// Errors thrown by the next calls, in order, before [fail] applies.
  final List<Object> script;
  final keys = <String?>[];
  final sentLines = <List<OrderLineCreate>>[];
  int calls = 0;
  List<OrderLineCreate> lastLines = const [];
  String? lastPhone;
  String? lastPaymentMethod;
  String? lastAddress;

  @override
  Future<ServerOrder> createOrder({
    required String dealerName,
    required List<OrderLineCreate> lines,
    String? deliveryAddress,
    String? phone,
    String? paymentMethod,
    String? idempotencyKey,
  }) async {
    calls++;
    keys.add(idempotencyKey);
    sentLines.add(lines);
    lastLines = lines;
    lastPhone = phone;
    lastPaymentMethod = paymentMethod;
    lastAddress = deliveryAddress;
    if (script.isNotEmpty) throw script.removeAt(0);
    if (fail) {
      throw ApiException(
        message: 'Bad request: x',
        statusCode: 400,
        response: {'detail': 'Mahsulot topilmadi'},
      );
    }
    throw UnimplementedError();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

Widget _app(List<Override> overrides, Widget home) => ProviderScope(
  overrides: overrides,
  child: MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: const Locale('uz'),
    home: home,
  ),
);

const _uuid = '11111111-1111-4111-8111-111111111111';

CartNotifier _cart(String productId, {int dealerPrice = 100, String dealerId = 'd1'}) {
  final dealer = Dealer(
    id: dealerId,
    name: 'Dealer',
    isOfficial: true,
    district: 'Chilonzor',
    deliveryDays: 1,
    pricePerUnit: dealerPrice,
  );
  final product = Product(
    id: productId,
    name: 'Boyoq',
    brand: 'B',
    category: ShopCategory.boyoq,
    pricePerUnit: 100,
    unit: 'litr',
    isOfficialDealer: true,
  );
  return CartNotifier()..add(product, dealer, quantity: 2);
}

void main() {
  testWidgets('seller orders: shows order, advances one stage, hides at delivered', (
    tester,
  ) async {
    final repo = _FakeBusiness();
    await tester.pumpWidget(
      _app([businessRepositoryProvider.overrideWithValue(repo)], const ShopOrdersScreen()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Dealer'), findsOneWidget);
    expect(find.text('Qabul qilindi'), findsOneWidget);
    expect(find.textContaining('345 210'), findsOneWidget);
    expect(find.textContaining('Boyoq × 2 litr'), findsOneWidget);
    expect(find.textContaining('Toshkent, Chilonzor'), findsOneWidget);
    expect(find.text('+998901112233'), findsOneWidget);

    await tester.tap(find.text("Yig'ilmoqda deb belgilash"));
    await tester.pumpAndSettle();
    expect(repo.calls, ['o1 gathering']);
    expect(find.text("Yo'lda deb belgilash"), findsOneWidget);

    repo.stage = SellerOrderStage.delivered;
    await tester.drag(find.byType(ListView), const Offset(0, 400));
    await tester.pumpAndSettle();
    expect(find.textContaining('deb belgilash'), findsNothing);
  });

  testWidgets('seller orders: a 409 shows the server text and refreshes', (
    tester,
  ) async {
    final repo = _FakeBusiness()..conflict = true;
    await tester.pumpWidget(
      _app([businessRepositoryProvider.overrideWithValue(repo)], const ShopOrdersScreen()),
    );
    await tester.pumpAndSettle();
    final before = repo.fetches;
    await tester.tap(find.text("Yig'ilmoqda deb belgilash"));
    await tester.pumpAndSettle();
    expect(find.textContaining('faqat keyingi bosqichga'), findsOneWidget);
    expect(repo.fetches, greaterThan(before));
  });

  testWidgets('seller orders refresh every 30 seconds and stop on dispose', (
    tester,
  ) async {
    final repo = _FakeBusiness();
    await tester.pumpWidget(
      _app([businessRepositoryProvider.overrideWithValue(repo)], const ShopOrdersScreen()),
    );
    await tester.pumpAndSettle();
    expect(repo.fetches, 1);
    await tester.pump(const Duration(seconds: 30));
    await tester.pumpAndSettle();
    expect(repo.fetches, 2);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 90));
    expect(repo.fetches, 2);
  });

  testWidgets('PeriodicRefresh ticks on the interval and cancels on dispose', (
    tester,
  ) async {
    var ticks = 0;
    await tester.pumpWidget(
      PeriodicRefresh(onTick: () => ticks++, child: const SizedBox()),
    );
    await tester.pump(const Duration(seconds: 29));
    expect(ticks, 0);
    await tester.pump(const Duration(seconds: 1));
    expect(ticks, 1);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 60));
    expect(ticks, 1);
  });

  testWidgets('checkout: a server refusal keeps the cart and shows the detail', (
    tester,
  ) async {
    final orders = _FakeOrders(fail: true);
    await tester.pumpWidget(
      _app([
        ordersRepositoryProvider.overrideWithValue(orders),
        cartProvider.overrideWith((ref) => _cart(_uuid)),
      ], const S6CheckoutScreen()),
    );
    final container = ProviderScope.containerOf(
      tester.element(find.byType(S6CheckoutScreen)),
    );
    await _enterPhone(tester);
    await tester.tap(find.text("Buyurtma berish"));
    await tester.pumpAndSettle();

    expect(orders.calls, 1);
    expect(find.textContaining('Mahsulot topilmadi'), findsOneWidget);
    expect(container.read(cartProvider), hasLength(1));
    expect(container.read(ordersProvider), isEmpty);
    expect(find.byType(S6CheckoutScreen), findsOneWidget);
  });

  testWidgets('checkout rejects a Studio sample even with a valid catalog id', (tester) async {
    final orders = _FakeOrders();
    await tester.pumpWidget(
      _app([
        ordersRepositoryProvider.overrideWithValue(orders),
        cartProvider.overrideWith((ref) =>
            _cart(_uuid, dealerId: '5b39f95f-7c5e-48e6-82fa-2fab5ab5a8fd')),
      ], const S6CheckoutScreen()),
    );
    await tester.tap(find.text('Buyurtma berish'));
    await tester.pumpAndSettle();
    expect(orders.calls, 0);
    expect(find.textContaining('katalogiga bog'), findsOneWidget);
  });

  testWidgets('checkout: a line with no catalog id is caught before sending', (
    tester,
  ) async {
    final orders = _FakeOrders();
    await tester.pumpWidget(
      _app([
        ordersRepositoryProvider.overrideWithValue(orders),
        cartProvider.overrideWith((ref) => _cart('mock-paint-1')),
      ], const S6CheckoutScreen()),
    );
    await tester.tap(find.text("Buyurtma berish"));
    await tester.pumpAndSettle();

    expect(orders.calls, 0);
    expect(find.textContaining('katalogiga bog'), findsOneWidget);
    expect(find.textContaining('Boyoq'), findsWidgets);
  });

  testWidgets('checkout: the order is priced at what the cart showed (the dealer price)', (
    tester,
  ) async {
    // Product lists at 100, the chosen dealer sells at 90: the cart total is
    // 2 × 90, so the order must say 90 — not the catalog's 100.
    final orders = _FakeOrders(fail: true);
    await tester.pumpWidget(
      _app([
        ordersRepositoryProvider.overrideWithValue(orders),
        cartProvider.overrideWith((ref) => _cart(_uuid, dealerPrice: 90)),
      ], const S6CheckoutScreen()),
    );
    await _enterPhone(tester);
    await tester.tap(find.text("Buyurtma berish"));
    await tester.pumpAndSettle();

    expect(orders.lastLines, hasLength(1));
    expect(orders.lastLines.single.unitPriceUzs, 90);
    expect(orders.lastPhone, '+998901234567');
  });

  // Demo QA 2026-12-15 #5: cart and checkout added a made-up delivery fee
  // (15 000 / 25 000 per shop) that is never sent, so the order status and
  // the shop's order showed 25 000 less than the checkout promised.
  for (final (name, screen) in [('cart', const S5ShoppingCartScreen()), ('checkout', const S6CheckoutScreen())]) {
    testWidgets('$name: the total is what the order will say, delivery agreed with the shop', (tester) async {
      tester.view.physicalSize = const Size(800, 1800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        _app([
          ordersRepositoryProvider.overrideWithValue(_FakeOrders()),
          cartProvider.overrideWith((ref) => _cart(_uuid, dealerPrice: 90)),
        ], screen),
      );
      await tester.pumpAndSettle();
      // 2 × 90: the lines the server totals, nothing on top.
      expect(find.textContaining('15 000'), findsNothing);
      expect(find.textContaining('180'), findsWidgets);
      expect(find.textContaining('195'), findsNothing);
      expect(find.text("Do'kon bilan kelishiladi"), findsWidgets);
    });
  }

  testWidgets('checkout: a phone that is not Uzbek is refused before sending', (
    tester,
  ) async {
    final orders = _FakeOrders();
    await tester.pumpWidget(
      _app([
        ordersRepositoryProvider.overrideWithValue(orders),
        cartProvider.overrideWith((ref) => _cart(_uuid)),
      ], const S6CheckoutScreen()),
    );
    await _enterPhone(tester, '12');
    await tester.tap(find.text("Buyurtma berish"));
    await tester.pumpAndSettle();

    expect(orders.calls, 0);
    expect(find.textContaining("Telefon raqami noto'g'ri"), findsOneWidget);
  });

  // Review #06 (andoza_ai#612): the server checks the price the cart showed.
  ApiException conflict(String code, Map<String, dynamic> extra) => ApiException(
    message: 'Conflict',
    statusCode: 409,
    code: code,
    response: {
      'detail': {'code': code, 'message': 'server $code', ...extra},
    },
  );

  testWidgets('checkout: a price change is confirmed, then resent at the new price', (
    tester,
  ) async {
    final orders = _FakeOrders(
      fail: true,
      script: [
        conflict('price_changed', {
          'lines': [
            {
              'material_id': _uuid,
              'furniture_id': null,
              'product_name': 'Boyoq',
              'expected_unit_price_uzs': 90,
              'unit_price_uzs': 120,
            },
          ],
        }),
      ],
    );
    await tester.pumpWidget(
      _app([
        ordersRepositoryProvider.overrideWithValue(orders),
        cartProvider.overrideWith((ref) => _cart(_uuid, dealerPrice: 90)),
      ], const S6CheckoutScreen()),
    );
    final container = ProviderScope.containerOf(
      tester.element(find.byType(S6CheckoutScreen)),
    );
    await _enterPhone(tester);
    await tester.tap(find.text('Buyurtma berish'));
    await tester.pumpAndSettle();

    expect(orders.calls, 1);
    expect(orders.sentLines.single.single.expectedUnitPriceUzs, 90);
    expect(find.text("Narx o'zgardi"), findsOneWidget);
    // 2 × 120, not the 2 × 90 the cart had.
    expect(find.textContaining('Yangi jami: 240'), findsOneWidget);

    await tester.tap(find.text('Yangi narxda buyurtma berish'));
    await tester.pumpAndSettle();

    expect(orders.calls, 2);
    expect(orders.sentLines.last.single.expectedUnitPriceUzs, 120);
    expect(orders.keys[1], orders.keys[0]);
    expect(container.read(cartProvider).single.dealer.pricePerUnit, 120);
  });

  testWidgets('checkout: a refused price change sends nothing more', (tester) async {
    final orders = _FakeOrders(
      script: [
        conflict('price_changed', {
          'lines': [
            {'material_id': _uuid, 'product_name': 'Boyoq',
              'expected_unit_price_uzs': 100, 'unit_price_uzs': 120},
          ],
        }),
      ],
    );
    await tester.pumpWidget(
      _app([
        ordersRepositoryProvider.overrideWithValue(orders),
        cartProvider.overrideWith((ref) => _cart(_uuid)),
      ], const S6CheckoutScreen()),
    );
    await _enterPhone(tester);
    await tester.tap(find.text('Buyurtma berish'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bekor qilish'));
    await tester.pumpAndSettle();
    expect(orders.calls, 1);
  });

  testWidgets('checkout: out of stock names the product and keeps it in the cart', (
    tester,
  ) async {
    final orders = _FakeOrders(
      script: [
        conflict('out_of_stock', {
          'items': [
            {'material_id': _uuid, 'furniture_id': null, 'product_name': 'Boyoq'},
          ],
        }),
      ],
    );
    await tester.pumpWidget(
      _app([
        ordersRepositoryProvider.overrideWithValue(orders),
        cartProvider.overrideWith((ref) => _cart(_uuid)),
      ], const S6CheckoutScreen()),
    );
    final container = ProviderScope.containerOf(
      tester.element(find.byType(S6CheckoutScreen)),
    );
    await _enterPhone(tester);
    await tester.tap(find.text('Buyurtma berish'));
    await tester.pumpAndSettle();
    expect(
      find.text("Dealer: hozir do'konda yo'q — Boyoq. Ular savatda qoldi."),
      findsOneWidget,
    );
    expect(container.read(cartProvider), hasLength(1));
  });

  testWidgets('checkout: a retry after a lost answer sends the same key', (tester) async {
    final orders = _FakeOrders(fail: true, script: [ApiException(message: 'Receive timeout')]);
    await tester.pumpWidget(
      _app([
        ordersRepositoryProvider.overrideWithValue(orders),
        cartProvider.overrideWith((ref) => _cart(_uuid)),
      ], const S6CheckoutScreen()),
    );
    await _enterPhone(tester);
    await tester.tap(find.text('Buyurtma berish'));
    await tester.pumpAndSettle();
    // Let the error snackbar (over the button) go away, then retry.
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Buyurtma berish'));
    await tester.pumpAndSettle();
    expect(orders.calls, 2);
    expect(orders.keys[0], isNotNull);
    expect(orders.keys[1], orders.keys[0]);
  });

  // UX audit 2026-12-10, F2/D2 + F3: no fake payment and no prefilled address.
  group('checkout without payments', () {
    Future<_FakeOrders> pumpCheckout(WidgetTester tester) async {
      final orders = _FakeOrders(fail: true);
      await tester.pumpWidget(
        _app([
          ordersRepositoryProvider.overrideWithValue(orders),
          cartProvider.overrideWith((ref) => _cart(_uuid)),
        ], const S6CheckoutScreen()),
      );
      await tester.pumpAndSettle();
      return orders;
    }

    testWidgets('only cash / agreement is offered', (tester) async {
      await pumpCheckout(tester);
      expect(find.text('Naqd (yetkazganda)'), findsOneWidget);
      expect(find.textContaining('Ilovada pul yechilmaydi'), findsOneWidget);
      for (final gone in ['Payme', 'Click', 'Uzum Bank', 'Naqd (yetkazishda)']) {
        expect(find.text(gone), findsNothing, reason: gone);
      }
    });

    testWidgets('the button says «Buyurtma berish», never «To\'lash»', (tester) async {
      await pumpCheckout(tester);
      expect(find.widgetWithText(ElevatedButton, 'Buyurtma berish'), findsOneWidget);
      expect(find.text("To'lash"), findsNothing);
      expect(find.text("To'lanadi"), findsNothing);
      expect(find.text("To'lov"), findsNothing);
    });

    testWidgets('the address starts empty, with a hint, and no fake map', (tester) async {
      await pumpCheckout(tester);
      final field = tester.widget<TextField>(
        find.byKey(const ValueKey('checkout-address')),
      );
      expect(field.controller!.text, isEmpty);
      expect(field.decoration!.hintText, "Shahar, tuman, ko'cha, uy");
      expect(find.textContaining('Chilonzor'), findsNothing);
      expect(find.byIcon(Icons.map_outlined), findsNothing);
    });

    testWidgets('the order is sent as cash, with no address when none typed', (tester) async {
      final orders = await pumpCheckout(tester);
      await _enterPhone(tester);
      await tester.tap(find.text('Buyurtma berish'));
      await tester.pumpAndSettle();
      expect(orders.calls, 1);
      expect(orders.lastPaymentMethod, 'cash');
      expect(orders.lastAddress, isNull);
    });

    testWidgets('a typed address is sent as typed', (tester) async {
      final orders = await pumpCheckout(tester);
      await tester.enterText(
        find.byKey(const ValueKey('checkout-address')),
        '  Samarqand sh., Registon 5 ',
      );
      await _enterPhone(tester);
      await tester.tap(find.text('Buyurtma berish'));
      await tester.pumpAndSettle();
      expect(orders.lastAddress, 'Samarqand sh., Registon 5');
    });
  });
}

/// The shop calls this number about delivery; checkout needs it.
Future<void> _enterPhone(
  WidgetTester tester, [
  String phone = '+998 90 123 45 67',
]) async {
  await tester.enterText(
    find.widgetWithText(TextField, 'Telefon raqami'),
    phone,
  );
}
