import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tamir_uy_mobile_flutter/repositories/orders_repository.dart';
import 'package:tamir_uy_mobile_flutter/services/api_client.dart';

/// Serves `GET /orders` from [orders] the way the backend pages it:
/// `page` from 1, `per_page` (default 50, max 100), a plain list.
class _PagedOrders implements HttpClientAdapter {
  _PagedOrders(this.orders);

  final List<Map<String, dynamic>> orders;
  final requests = <Map<String, dynamic>>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(Map.of(options.queryParameters));
    final page = int.parse('${options.queryParameters['page'] ?? 1}');
    final perPage = int.parse('${options.queryParameters['per_page'] ?? 50}');
    final start = (page - 1) * perPage;
    final slice = orders.skip(start).take(perPage).toList();
    return ResponseBody.fromString(jsonEncode(slice), 200, headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    });
  }

  @override
  void close({bool force = false}) {}
}

Map<String, dynamic> _order(int i) => {
      'id': 'o$i',
      'user_id': 'u1',
      'dealer_name': 'D',
      'total_uzs': i,
      'status': 'accepted',
      'created_at': '2026-12-20T10:00:00Z',
      'lines': <dynamic>[],
    };

void main() {
  OrdersRepository repoFor(_PagedOrders adapter) {
    final client = ApiClient(baseUrl: 'http://test.local/api/v1');
    client.httpDioForTest.httpClientAdapter = adapter;
    return OrdersRepository(client);
  }

  test('loads every page, not only the first 50 orders', () async {
    final adapter = _PagedOrders([for (var i = 0; i < 230; i++) _order(i)]);
    final orders = await repoFor(adapter).listOrders();
    expect(orders, hasLength(230));
    expect(orders.first.id, 'o0');
    expect(orders.last.id, 'o229');
    expect(adapter.requests.map((q) => '${q['page']}/${q['per_page']}'),
        ['1/100', '2/100', '3/100']);
  });

  test('a full last page costs one more (empty) request, then stops',
      () async {
    final adapter = _PagedOrders([for (var i = 0; i < 200; i++) _order(i)]);
    final orders = await repoFor(adapter).listOrders();
    expect(orders, hasLength(200));
    expect(adapter.requests, hasLength(3));
  });

  test('stops at the page limit even if the server never runs dry', () async {
    final adapter = _PagedOrders(
        [for (var i = 0; i < OrdersRepository.maxPages * 100 + 500; i++) _order(i)]);
    final orders = await repoFor(adapter).listOrders();
    expect(adapter.requests, hasLength(OrdersRepository.maxPages));
    expect(orders, hasLength(OrdersRepository.maxPages * 100));
  });

  test('an order seen on two pages (list shifted) is kept once', () async {
    // 150 orders, then the same o99 again at the start of page 2.
    final list = [for (var i = 0; i < 100; i++) _order(i), _order(99),
      for (var i = 100; i < 150; i++) _order(i)];
    final adapter = _PagedOrders(list);
    final orders = await repoFor(adapter).listOrders();
    expect(orders.map((o) => o.id).toSet(), hasLength(150));
    expect(orders, hasLength(150));
  });
}
