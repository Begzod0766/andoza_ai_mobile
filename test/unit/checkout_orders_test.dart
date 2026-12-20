import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:riverpod/riverpod.dart';
import 'package:tamir_uy_mobile_flutter/models/api/api.dart';
import 'package:tamir_uy_mobile_flutter/models/shop_model.dart';
import 'package:tamir_uy_mobile_flutter/providers/cart_provider.dart';
import 'package:tamir_uy_mobile_flutter/providers/checkout_provider.dart';
import 'package:tamir_uy_mobile_flutter/repositories/orders_repository.dart';
import 'package:tamir_uy_mobile_flutter/services/api_client.dart';

/// Review #06 (2026-12-20, andoza_ai#612): one idempotency key per dealer
/// order, reused on retry; the price the buyer saw is sent; a price change
/// is confirmed before resending; an out-of-stock line stays in the cart.
const _m1 = '11111111-1111-4111-8111-111111111111';
const _m2 = '22222222-2222-4222-8222-222222222222';

CartLine _line(String id, String dealer, int price, double qty) => CartLine(
      product: Product(
        id: id,
        name: id == _m1 ? 'Laminat' : 'Shpaklyovka',
        brand: dealer,
        category: ShopCategory.laminat,
        pricePerUnit: price,
        unit: 'm2',
        isOfficialDealer: true,
      ),
      dealer: Dealer(
        id: dealer,
        name: dealer,
        isOfficial: true,
        district: '',
        deliveryDays: 0,
        pricePerUnit: price,
      ),
      quantity: qty,
    );

class _Call {
  _Call(this.dealer, this.key, this.lines);
  final String dealer;
  final String? key;
  final List<OrderLineCreate> lines;
}

/// Answers each createOrder with the next scripted reply (an error to throw
/// or null for success).
class _Repo extends OrdersRepository {
  _Repo(this.replies) : super(ApiClient(baseUrl: 'http://x'));

  final List<Object?> replies;
  final calls = <_Call>[];

  @override
  Future<ServerOrder> createOrder({
    required String dealerName,
    required List<OrderLineCreate> lines,
    String? deliveryAddress,
    String? phone,
    String? paymentMethod,
    String? idempotencyKey,
  }) async {
    calls.add(_Call(dealerName, idempotencyKey, lines));
    final reply = replies.isEmpty ? null : replies.removeAt(0);
    if (reply != null) throw reply;
    return ServerOrder(
      id: 'order-${calls.length}',
      userId: 'u',
      dealerName: dealerName,
      totalUzs: 1,
      status: OrderStatus.accepted,
      createdAt: DateTime(2026),
    );
  }
}

ApiException _conflict(String code, Map<String, dynamic> extra) => ApiException(
      message: 'msg-$code',
      statusCode: 409,
      code: code,
      response: {
        'detail': {'code': code, 'message': 'msg-$code', ...extra},
      },
    );

void main() {
  var n = 0;
  late OrderKeys keys;
  setUp(() => keys = OrderKeys(newKey: () => 'key-${++n}'));

  Future<CheckoutResult> place(_Repo repo, List<CartLine> lines) =>
      placeDealerOrders(
        repo: repo,
        keys: keys,
        lines: lines,
        address: 'Chilonzor',
        phone: '+998901234567',
        paymentMethod: 'cash',
      );

  group('idempotency key', () {
    test('a retry after a lost answer reuses the same key', () async {
      final repo = _Repo([
        ApiException(message: 'Receive timeout'),
        null,
      ]);
      final lines = [_line(_m1, 'A', 100000, 2)];
      final first = await place(repo, lines);
      expect(first.created, isEmpty);
      final second = await place(repo, lines);
      expect(second.created, hasLength(1));
      expect(repo.calls.map((c) => c.key), ['key-1', 'key-1']);
    });

    test('each dealer order has its own key', () async {
      final repo = _Repo([]);
      await place(repo, [_line(_m1, 'A', 1, 1), _line(_m2, 'B', 1, 1)]);
      expect(repo.calls.map((c) => c.key).toSet(), hasLength(2));
    });

    test('a changed cart is a new order: a new key', () async {
      final repo = _Repo([ApiException(message: 'Receive timeout'), null]);
      await place(repo, [_line(_m1, 'A', 100000, 2)]);
      await place(repo, [_line(_m1, 'A', 100000, 3)]);
      expect(repo.calls[0].key, isNot(repo.calls[1].key));
    });

    test('a placed order spends its key', () async {
      final repo = _Repo([]);
      final lines = [_line(_m1, 'A', 100000, 2)];
      await place(repo, lines);
      await place(repo, lines);
      expect(repo.calls[0].key, isNot(repo.calls[1].key));
    });

    test('idempotency_conflict drops the key, the next try gets a new one',
        () async {
      final repo = _Repo([_conflict('idempotency_conflict', {}), null]);
      final lines = [_line(_m1, 'A', 100000, 2)];
      final r = await place(repo, lines);
      expect(r.failures.single.error, isA<ApiException>());
      await place(repo, lines);
      expect(repo.calls[0].key, isNot(repo.calls[1].key));
    });
  });

  test('the price the buyer saw is sent as expected_unit_price_uzs', () async {
    final repo = _Repo([]);
    await place(repo, [_line(_m1, 'A', 95000, 2)]);
    final line = repo.calls.single.lines.single;
    expect(line.expectedUnitPriceUzs, 95000);
    expect(line.toJson()['expected_unit_price_uzs'], 95000);
  });

  test('price_changed → confirm → resent at the new price with the same key',
      () async {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    final cart = c.read(cartProvider.notifier);
    final l = _line(_m1, 'A', 100000, 2);
    cart.add(l.product, l.dealer, quantity: 2);

    final repo = _Repo([
      _conflict('price_changed', {
        'lines': [
          {
            'material_id': _m1,
            'furniture_id': null,
            'product_name': 'Laminat',
            'expected_unit_price_uzs': 100000,
            'unit_price_uzs': 120000,
          },
        ],
      }),
      null,
    ]);
    final first = await place(repo, c.read(cartProvider));
    expect(first.created, isEmpty);
    final change = first.priceChanges.single;
    expect(change.productName, 'Laminat');
    expect(change.oldPrice, 100000);
    expect(change.newPrice, 120000);
    expect(change.dealerId, 'A');

    // The buyer confirms: the cart takes the new price, and the total shown
    // for confirmation is the new one.
    cart.applyPriceChanges(first.priceChanges);
    expect(cartMaterialsTotal(c.read(cartProvider)), 240000);

    final second = await place(repo, c.read(cartProvider));
    expect(second.created, hasLength(1));
    expect(repo.calls[1].lines.single.expectedUnitPriceUzs, 120000);
    expect(repo.calls[1].key, repo.calls[0].key);
  });

  test('out_of_stock: the failure carries the server message, nothing placed',
      () async {
    final repo = _Repo([
      _conflict('out_of_stock', {
        'items': [
          {'material_id': _m1, 'furniture_id': null, 'product_name': 'Laminat'},
        ],
      }),
    ]);
    final r = await place(repo, [_line(_m1, 'A', 100000, 2)]);
    expect(r.created, isEmpty);
    expect(r.failures.single.dealerName, 'A');
    expect(r.failures.single.outOfStock, ['Laminat']);
    expect(r.priceChanges, isEmpty);
  });

  test('a placed dealer is reported with its lines, a refused one is not',
      () async {
    final repo = _Repo([null, ApiException(message: 'Receive timeout')]);
    final r = await place(
        repo, [_line(_m1, 'A', 1, 1), _line(_m2, 'B', 1, 1)]);
    expect(r.created.single.lines.single.product.id, _m1);
    expect(r.failures.single.dealerName, 'B');
  });

  group('OrdersRepository.createOrder body', () {
    test('sends idempotency_key and expected_unit_price_uzs', () async {
      final adapter = _Capture();
      final client = ApiClient(baseUrl: 'http://test.local/api/v1');
      client.httpDioForTest.httpClientAdapter = adapter;
      await OrdersRepository(client).createOrder(
        dealerName: 'A',
        idempotencyKey: 'key-x',
        lines: const [
          OrderLineCreate(
            materialId: _m1,
            productName: 'Laminat',
            unit: 'm2',
            unitPriceUzs: 100000,
            expectedUnitPriceUzs: 100000,
            quantity: 2,
          ),
        ],
      );
      final body = adapter.body!;
      expect(body['idempotency_key'], 'key-x');
      expect((body['lines'] as List).single['expected_unit_price_uzs'], 100000);
    });
  });

  test('ServerOrder reads payment_status', () {
    final o = ServerOrder.fromJson({
      'id': 'o',
      'user_id': 'u',
      'dealer_name': 'A',
      'total_uzs': 1,
      'status': 'delivered',
      'created_at': '2026-12-20T10:00:00Z',
      'payment_status': 'paid_on_delivery',
    });
    expect(o.paymentStatus, 'paid_on_delivery');
  });
}

class _Capture implements HttpClientAdapter {
  Map<String, dynamic>? body;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    body = options.data is String
        ? jsonDecode(options.data as String) as Map<String, dynamic>
        : options.data as Map<String, dynamic>;
    return ResponseBody.fromString(
        jsonEncode({
          'id': 'o',
          'user_id': 'u',
          'dealer_name': 'A',
          'total_uzs': 1,
          'status': 'accepted',
          'created_at': '2026-12-20T10:00:00Z',
          'lines': <dynamic>[],
        }),
        201,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        });
  }

  @override
  void close({bool force = false}) {}
}
