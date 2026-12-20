import '../models/api/api.dart';
import '../services/api_client.dart';

/// Backend-aligned access to shop orders. Paths are relative to the
/// `/api/v1` base. Mirrors [ApartmentRepository]'s construction/style.
class OrdersRepository {
  OrdersRepository(this._client);

  final ApiClient _client;

  /// Creates an order for the current user. The server prices [lines] from
  /// the catalog and returns the persisted [ServerOrder] (201). With
  /// [idempotencyKey] a retry of the same order returns that order (200)
  /// instead of making a second one; the same key for a different order is a
  /// 409 `idempotency_conflict`.
  Future<ServerOrder> createOrder({
    required String dealerName,
    required List<OrderLineCreate> lines,
    String? deliveryAddress,
    String? phone,
    String? paymentMethod,
    String? idempotencyKey,
  }) {
    return _client.post<ServerOrder>(
      '/orders',
      data: {
        'dealer_name': dealerName,
        'lines': lines.map((l) => l.toJson()).toList(),
        'delivery_address': ?deliveryAddress,
        'phone': ?phone,
        'payment_method': ?paymentMethod,
        'idempotency_key': ?idempotencyKey,
      },
      fromJson: (json) => ServerOrder.fromJson(json as Map<String, dynamic>),
    );
  }

  /// Orders asked for per page: the backend's maximum (`per_page` ≤ 100).
  static const pageSize = 100;

  /// Pages read at most (2 000 orders), so a server that never returns a
  /// short page cannot keep the app fetching forever.
  static const maxPages = 20;

  /// The current user's orders, newest first. `GET /orders` is paged (`page`
  /// from 1, a plain list each time); this reads pages until one comes back
  /// shorter than [pageSize] or [maxPages] is reached. An order that shows up
  /// on two pages (a new order shifted the list between reads) is kept once.
  Future<List<ServerOrder>> listOrders() async {
    final orders = <ServerOrder>[];
    final seen = <String>{};
    for (var page = 1; page <= maxPages; page++) {
      final batch = await _client.get<List<ServerOrder>>(
        '/orders',
        queryParameters: {'page': page, 'per_page': pageSize},
        fromJson: (json) => (json as List<dynamic>)
            .map((e) => ServerOrder.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
      for (final o in batch) {
        if (seen.add(o.id)) orders.add(o);
      }
      if (batch.length < pageSize) break;
    }
    return orders;
  }
}
