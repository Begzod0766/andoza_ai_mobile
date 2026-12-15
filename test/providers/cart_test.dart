import 'package:flutter_test/flutter_test.dart';
import 'package:riverpod/riverpod.dart';
import 'package:tamir_uy_mobile_flutter/models/shop_model.dart';
import 'package:tamir_uy_mobile_flutter/providers/cart_provider.dart';

/// Cart is money-critical: it drives the S5 cart-total math and S6 checkout.
/// These tests lock in the delivery-fee tiers, the materials/grand-total sums,
/// per-dealer grouping, and the add/updateQuantity/remove aggregation rules
/// with real numbers so a regression in the pricing math can't slip through.

Product _product({
  required String id,
  String name = 'Mahsulot',
  ShopCategory category = ShopCategory.boyoq,
  int pricePerUnit = 10000,
  bool official = true,
}) =>
    Product(
      id: id,
      name: name,
      brand: 'Brand',
      category: category,
      pricePerUnit: pricePerUnit,
      unit: 'kg',
      isOfficialDealer: official,
    );

Dealer _dealer({
  required String id,
  String name = 'Dealer',
  bool official = true,
  int pricePerUnit = 10000,
  int deliveryDays = 2,
}) =>
    Dealer(
      id: id,
      name: name,
      isOfficial: official,
      district: 'Chilonzor',
      deliveryDays: deliveryDays,
      pricePerUnit: pricePerUnit,
    );

void main() {
  // Demo QA 2026-12-15 #5: no made-up delivery fee on top — the cart's total
  // is the server's sum of the order lines.
  group('grand total — the lines only', () {
    test('two dealers: the total is the sum of every line', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final notifier = container.read(cartProvider.notifier);

      final official = _dealer(id: 'd1', official: true, pricePerUnit: 10000);
      final nonOfficial =
          _dealer(id: 'd2', official: false, pricePerUnit: 20000);
      notifier.add(_product(id: 'p1'), official, quantity: 2); // 20000
      notifier.add(_product(id: 'p2'), nonOfficial, quantity: 1); // 20000

      expect(container.read(cartByDealerProvider).length, 2);
      expect(cartMaterialsTotal(container.read(cartProvider)), 40000);
    });
  });

  group('cartByDealerProvider — grouping by dealer', () {
    test('lines from the same dealer land in one group', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final notifier = container.read(cartProvider.notifier);

      final dealer = _dealer(id: 'd1');
      notifier.add(_product(id: 'p1'), dealer);
      notifier.add(_product(id: 'p2'), dealer);

      final grouped = container.read(cartByDealerProvider);
      expect(grouped.length, 1);
      expect(grouped[dealer]!.length, 2);
    });
  });

  group('CartNotifier — add / updateQuantity / remove', () {
    test('adding the same product+dealer aggregates quantity, not lines', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final notifier = container.read(cartProvider.notifier);

      final dealer = _dealer(id: 'd1', pricePerUnit: 5000);
      notifier.add(_product(id: 'p1'), dealer, quantity: 2);
      notifier.add(_product(id: 'p1'), dealer, quantity: 3);

      final lines = container.read(cartProvider);
      expect(lines.length, 1);
      expect(lines.single.quantity, 5);
      // Total recomputes: 5000 * 5 = 25000
      expect(cartMaterialsTotal(lines), 25000);
    });

    test('same product from a different dealer is a distinct line', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final notifier = container.read(cartProvider.notifier);

      notifier.add(_product(id: 'p1'), _dealer(id: 'd1'));
      notifier.add(_product(id: 'p1'), _dealer(id: 'd2'));

      expect(container.read(cartProvider).length, 2);
    });

    test('updateQuantity sets the exact quantity and recomputes total', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final notifier = container.read(cartProvider.notifier);

      final dealer = _dealer(id: 'd1', pricePerUnit: 7000);
      notifier.add(_product(id: 'p1'), dealer, quantity: 1);
      notifier.updateQuantity('p1', 'd1', 4);

      final lines = container.read(cartProvider);
      expect(lines.single.quantity, 4);
      expect(cartMaterialsTotal(lines), 28000);
    });

    test('updateQuantity to zero removes the line', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final notifier = container.read(cartProvider.notifier);

      notifier.add(_product(id: 'p1'), _dealer(id: 'd1'));
      notifier.updateQuantity('p1', 'd1', 0);

      expect(container.read(cartProvider), isEmpty);
    });

    test('remove drops the matching line and empties the group', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final notifier = container.read(cartProvider.notifier);

      final dealer = _dealer(id: 'd1');
      notifier.add(_product(id: 'p1'), dealer);
      expect(container.read(cartLineCountProvider), 1);

      notifier.remove('p1', 'd1');

      expect(container.read(cartProvider), isEmpty);
      expect(container.read(cartLineCountProvider), 0);
      expect(container.read(cartByDealerProvider), isEmpty);
    });

    test('cartLineCountProvider counts distinct lines, not units', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final notifier = container.read(cartProvider.notifier);

      final dealer = _dealer(id: 'd1');
      notifier.add(_product(id: 'p1'), dealer, quantity: 10);
      notifier.add(_product(id: 'p2'), dealer, quantity: 1);

      expect(container.read(cartLineCountProvider), 2);
    });
  });
}
