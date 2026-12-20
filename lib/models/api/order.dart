import 'package:freezed_annotation/freezed_annotation.dart';

part 'order.freezed.dart';
part 'order.g.dart';

/// Backend order status (`app/schemas/order.py::OrderStatus`).
enum OrderStatus {
  @JsonValue('accepted')
  accepted,

  @JsonValue('gathering')
  gathering,

  @JsonValue('on_the_way')
  onTheWay,

  @JsonValue('delivered')
  delivered,

  /// Cancelled by the buyer, the shop or an administrator (final). The order
  /// then carries `cancelled_by` and `cancel_reason`.
  @JsonValue('cancelled')
  cancelled,

  /// Fallback for any status the backend adds that this client build predates.
  /// Deserialization maps unknown strings here instead of throwing.
  unknown,
}

/// One line in a `POST /orders` request body. `materialId` is the backend
/// catalog material UUID when known, else null (free-text / synthetic item).
/// The server computes the order total from these lines.
@freezed
abstract class OrderLineCreate with _$OrderLineCreate {
  const factory OrderLineCreate({
    @JsonKey(name: 'material_id') String? materialId,
    @JsonKey(name: 'product_name') required String productName,
    required String unit,
    @JsonKey(name: 'unit_price_uzs') required int unitPriceUzs,
    /// The unit price the buyer saw in the cart. When the catalog's differs
    /// the server refuses the order with 409 `price_changed`.
    @JsonKey(name: 'expected_unit_price_uzs', includeIfNull: false)
    int? expectedUnitPriceUzs,
    required num quantity,
  }) = _OrderLineCreate;

  factory OrderLineCreate.fromJson(Map<String, dynamic> json) =>
      _$OrderLineCreateFromJson(json);
}

/// A persisted order line (`OrderLineOut`).
@freezed
abstract class ServerOrderLine with _$ServerOrderLine {
  const factory ServerOrderLine({
    required String id,
    @JsonKey(name: 'material_id') String? materialId,
    @JsonKey(name: 'product_name') required String productName,
    required String unit,
    @JsonKey(name: 'unit_price_uzs') required int unitPriceUzs,
    required num quantity,
  }) = _ServerOrderLine;

  factory ServerOrderLine.fromJson(Map<String, dynamic> json) =>
      _$ServerOrderLineFromJson(json);
}

/// A persisted order (`GET /orders` element / `OrderOut`). Newest first from
/// the list endpoint. `totalUzs` is server-computed.
@freezed
abstract class ServerOrder with _$ServerOrder {
  const factory ServerOrder({
    required String id,
    @JsonKey(name: 'user_id') required String userId,
    @JsonKey(name: 'dealer_name') required String dealerName,
    @JsonKey(name: 'total_uzs') required int totalUzs,
    @JsonKey(unknownEnumValue: OrderStatus.unknown) required OrderStatus status,
    @JsonKey(name: 'created_at') required DateTime createdAt,
    @Default(<ServerOrderLine>[]) List<ServerOrderLine> lines,
    @JsonKey(name: 'delivery_address') String? deliveryAddress,
    String? phone,
    @JsonKey(name: 'payment_method') String? paymentMethod,
    /// Who cancelled it: `buyer`, `seller` or `admin`; null unless cancelled.
    @JsonKey(name: 'cancelled_by') String? cancelledBy,
    /// Why it was cancelled, written by whoever cancelled it.
    @JsonKey(name: 'cancel_reason') String? cancelReason,
    /// `unpaid` or `paid_on_delivery` (cash or card to the courier; there
    /// is no online payment).
    @JsonKey(name: 'payment_status') String? paymentStatus,
  }) = _ServerOrder;

  factory ServerOrder.fromJson(Map<String, dynamic> json) =>
      _$ServerOrderFromJson(json);
}
