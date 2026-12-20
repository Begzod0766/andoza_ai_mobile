import 'package:riverpod/riverpod.dart';

import '../models/api/api.dart';
import '../models/shop_model.dart';
import '../repositories/orders_repository.dart';
import '../services/api_client.dart';
import '../utils/uuid_v4.dart';

/// One idempotency key per dealer order (`POST /orders` `idempotency_key`),
/// kept while that order is the same, so a retry after a lost answer gets
/// back the order already made instead of a second one (review #06).
///
/// "The same order" mirrors the server's fingerprint: dealer, items and
/// quantities, address, phone and payment method — not prices, so a resend
/// after confirming a new price keeps its key. Anything else changed is a
/// new order and gets a new key.
class OrderKeys {
  OrderKeys({String Function()? newKey}) : _newKey = newKey ?? uuidV4;

  final String Function() _newKey;
  final _keys = <String, ({String fingerprint, String key})>{};

  String keyFor(String dealerId, String fingerprint) {
    final kept = _keys[dealerId];
    if (kept != null && kept.fingerprint == fingerprint) return kept.key;
    final key = _newKey();
    _keys[dealerId] = (fingerprint: fingerprint, key: key);
    return key;
  }

  /// The order was placed (its key is spent) or the server refused the key.
  void forget(String dealerId) => _keys.remove(dealerId);
}

/// Kept for the app session, so leaving checkout and coming back to retry
/// still reuses the keys.
final orderKeysProvider = Provider<OrderKeys>((ref) => OrderKeys());

String orderFingerprint({
  required String dealerName,
  required List<CartLine> lines,
  String? address,
  String? phone,
  String? paymentMethod,
}) {
  final items = [
    for (final l in lines) '${l.product.id}:${l.quantity.toStringAsFixed(2)}',
  ]..sort();
  return [dealerName.trim(), address ?? '', phone ?? '', paymentMethod ?? '',
    ...items].join('|');
}

/// A dealer order the server accepted, with the cart lines it covered.
class PlacedOrder {
  const PlacedOrder(this.order, this.lines);

  final ServerOrder order;
  final List<CartLine> lines;
}

/// A dealer order the server refused. [outOfStock] names the products a 409
/// `out_of_stock` listed (their lines stay in the cart).
class DealerFailure {
  const DealerFailure({
    required this.dealerName,
    required this.error,
    this.outOfStock = const [],
  });

  final String dealerName;
  final Object error;
  final List<String> outOfStock;
}

class CheckoutResult {
  const CheckoutResult({
    required this.created,
    required this.failures,
    required this.priceChanges,
  });

  final List<PlacedOrder> created;
  final List<DealerFailure> failures;

  /// Lines whose price changed (409 `price_changed`): the buyer confirms the
  /// new prices before the order is sent again.
  final List<PriceChange> priceChanges;
}

/// Places one order per dealer in [lines] (the server refuses an order that
/// mixes shops), each with its [OrderKeys] key and the unit price the buyer
/// saw as `expected_unit_price_uzs`.
Future<CheckoutResult> placeDealerOrders({
  required OrdersRepository repo,
  required OrderKeys keys,
  required List<CartLine> lines,
  String? address,
  String? phone,
  String? paymentMethod,
}) async {
  final byDealer = <String, List<CartLine>>{};
  for (final line in lines) {
    byDealer.putIfAbsent(line.dealer.id, () => []).add(line);
  }

  final created = <PlacedOrder>[];
  final failures = <DealerFailure>[];
  final priceChanges = <PriceChange>[];
  for (final MapEntry(key: dealerId, value: dealerLines) in byDealer.entries) {
    final dealerName = dealerLines.first.dealer.name;
    final key = keys.keyFor(
      dealerId,
      orderFingerprint(
        dealerName: dealerName,
        lines: dealerLines,
        address: address,
        phone: phone,
        paymentMethod: paymentMethod,
      ),
    );
    try {
      final order = await repo.createOrder(
        dealerName: dealerName,
        deliveryAddress: address,
        phone: phone,
        paymentMethod: paymentMethod,
        idempotencyKey: key,
        lines: [
          for (final line in dealerLines)
            OrderLineCreate(
              materialId: line.product.id,
              productName: line.product.name,
              unit: line.product.unit,
              unitPriceUzs: line.dealer.pricePerUnit,
              expectedUnitPriceUzs: line.dealer.pricePerUnit,
              quantity: line.quantity,
            ),
        ],
      );
      keys.forget(dealerId);
      created.add(PlacedOrder(order, dealerLines));
    } catch (e) {
      final code = e is ApiException ? e.code : null;
      final detail = e is ApiException ? _detail(e) : null;
      if (code == 'idempotency_conflict') keys.forget(dealerId);
      if (code == 'price_changed' && detail != null) {
        priceChanges.addAll(_priceChanges(detail, dealerId, dealerLines));
      }
      failures.add(DealerFailure(
        dealerName: dealerName,
        error: e,
        outOfStock: code == 'out_of_stock' && detail != null
            ? [
                for (final item in (detail['items'] as List? ?? const []))
                  if (item is Map && item['product_name'] is String)
                    item['product_name'] as String,
              ]
            : const [],
      ));
    }
  }
  return CheckoutResult(
    created: created,
    failures: failures,
    priceChanges: priceChanges,
  );
}

Map<String, dynamic>? _detail(ApiException e) {
  final body = e.response;
  final detail = body is Map ? body['detail'] : null;
  return detail is Map<String, dynamic> ? detail : null;
}

List<PriceChange> _priceChanges(
  Map<String, dynamic> detail,
  String dealerId,
  List<CartLine> dealerLines,
) => [
  for (final raw in (detail['lines'] as List? ?? const []))
    if (raw is Map &&
        raw['unit_price_uzs'] is int &&
        (raw['material_id'] ?? raw['furniture_id']) is String)
      PriceChange(
        productId: (raw['material_id'] ?? raw['furniture_id']) as String,
        dealerId: dealerId,
        productName: raw['product_name'] as String? ?? '',
        oldPrice: raw['expected_unit_price_uzs'] as int? ??
            dealerLines
                .where((l) => l.product.id ==
                    (raw['material_id'] ?? raw['furniture_id']))
                .map((l) => l.dealer.pricePerUnit)
                .firstOrNull ??
            0,
        newPrice: raw['unit_price_uzs'] as int,
      ),
];
