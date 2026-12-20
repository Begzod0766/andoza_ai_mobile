import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tamir_uy_mobile_flutter/l10n/app_localizations.dart';
import 'package:tamir_uy_mobile_flutter/models/shop_model.dart';
import 'package:tamir_uy_mobile_flutter/providers/orders_provider.dart';
import 'package:tamir_uy_mobile_flutter/screens/shop/s7_order_confirmation_screen.dart';

// QA 2026-12-08 #10/#11: the order status screen had no back arrow, showed
// the raw UUID, and printed «19.8 m2 … so'm» in Russian.
final _order = ShopOrder(
  id: '9999cba5-74d3-4a51-9e0f-1234567890ab',
  lines: const [
    CartLine(
      product: Product(
        id: 'p1',
        name: 'Laminat',
        brand: 'Europol',
        category: ShopCategory.laminat,
        pricePerUnit: 100000,
        unit: 'm2',
        isOfficialDealer: true,
      ),
      dealer: Dealer(
        id: 'd1',
        name: 'Europol',
        isOfficial: true,
        district: '',
        deliveryDays: 1,
        pricePerUnit: 100000,
      ),
      quantity: 19.8,
    ),
  ],
  total: 1980000,
  currentStep: OrderStep.accepted,
  dealerName: 'Europol',
  createdAt: DateTime(2026, 10, 24),
);

Future<void> _pump(WidgetTester tester, [ShopOrder? order]) async {
  final shown = order ?? _order;
  final router = GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        builder: (context, _) => TextButton(
          onPressed: () => context.push('/shop/s7', extra: shown),
          child: const Text('ORDERS LIST'),
        ),
      ),
      GoRoute(
        path: '/shop/s7',
        builder: (_, state) =>
            S7OrderConfirmationScreen(order: state.extra as ShopOrder?),
      ),
    ],
  );
  await tester.pumpWidget(ProviderScope(
    overrides: [serverOrdersProvider.overrideWith((ref) async => [shown])],
    child: MaterialApp.router(
      routerConfig: router,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('ru'),
    ),
  ));
  await tester.pumpAndSettle();
  await tester.tap(find.text('ORDERS LIST'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('order status shows the short id, not the raw UUID', (tester) async {
    await _pump(tester);
    expect(find.text('#9999CBA5'), findsOneWidget);
    expect(find.textContaining('74d3'), findsNothing);
  });

  testWidgets('order status has a back arrow that returns to the list', (tester) async {
    await _pump(tester);
    await tester.tap(find.byTooltip('Назад'));
    await tester.pumpAndSettle();
    expect(find.text('ORDERS LIST'), findsOneWidget);
  });

  testWidgets('order lines read in Russian: м² and сум', (tester) async {
    await _pump(tester);
    expect(find.textContaining('19.8 м²'), findsOneWidget);
    expect(find.textContaining('m2'), findsNothing);
    expect(find.textContaining("so'm"), findsNothing);
    expect(find.text('1 980 000 сум'), findsWidgets);
  });

  // Review #10 (2026-12-20): a cancelled order showed «Qabul qilindi».
  testWidgets('a cancelled order shows cancelled with its reason, no stepper',
      (tester) async {
    await _pump(
      tester,
      ShopOrder(
        id: _order.id,
        lines: _order.lines,
        total: _order.total,
        currentStep: OrderStep.cancelled,
        dealerName: _order.dealerName,
        createdAt: _order.createdAt,
        cancelReason: 'Нет в наличии',
      ),
    );
    expect(find.text('Отменён'), findsOneWidget);
    expect(find.text('Причина: Нет в наличии'), findsOneWidget);
    expect(find.text('Принят'), findsNothing);
  });

  testWidgets('an unknown status says so instead of showing accepted',
      (tester) async {
    await _pump(
      tester,
      ShopOrder(
        id: _order.id,
        lines: _order.lines,
        total: _order.total,
        currentStep: OrderStep.unknown,
        dealerName: _order.dealerName,
        createdAt: _order.createdAt,
      ),
    );
    expect(find.text('Статус не определён'), findsOneWidget);
    expect(find.text('Принят'), findsNothing);
  });
}
