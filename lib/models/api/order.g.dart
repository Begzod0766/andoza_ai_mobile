// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_OrderLineCreate _$OrderLineCreateFromJson(Map<String, dynamic> json) =>
    _OrderLineCreate(
      materialId: json['material_id'] as String?,
      productName: json['product_name'] as String,
      unit: json['unit'] as String,
      unitPriceUzs: (json['unit_price_uzs'] as num).toInt(),
      expectedUnitPriceUzs: (json['expected_unit_price_uzs'] as num?)?.toInt(),
      quantity: json['quantity'] as num,
    );

Map<String, dynamic> _$OrderLineCreateToJson(_OrderLineCreate instance) =>
    <String, dynamic>{
      'material_id': instance.materialId,
      'product_name': instance.productName,
      'unit': instance.unit,
      'unit_price_uzs': instance.unitPriceUzs,
      'expected_unit_price_uzs': ?instance.expectedUnitPriceUzs,
      'quantity': instance.quantity,
    };

_ServerOrderLine _$ServerOrderLineFromJson(Map<String, dynamic> json) =>
    _ServerOrderLine(
      id: json['id'] as String,
      materialId: json['material_id'] as String?,
      productName: json['product_name'] as String,
      unit: json['unit'] as String,
      unitPriceUzs: (json['unit_price_uzs'] as num).toInt(),
      quantity: json['quantity'] as num,
    );

Map<String, dynamic> _$ServerOrderLineToJson(_ServerOrderLine instance) =>
    <String, dynamic>{
      'id': instance.id,
      'material_id': instance.materialId,
      'product_name': instance.productName,
      'unit': instance.unit,
      'unit_price_uzs': instance.unitPriceUzs,
      'quantity': instance.quantity,
    };

_ServerOrder _$ServerOrderFromJson(Map<String, dynamic> json) => _ServerOrder(
  id: json['id'] as String,
  userId: json['user_id'] as String,
  dealerName: json['dealer_name'] as String,
  totalUzs: (json['total_uzs'] as num).toInt(),
  status: $enumDecode(
    _$OrderStatusEnumMap,
    json['status'],
    unknownValue: OrderStatus.unknown,
  ),
  createdAt: DateTime.parse(json['created_at'] as String),
  lines:
      (json['lines'] as List<dynamic>?)
          ?.map((e) => ServerOrderLine.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <ServerOrderLine>[],
  deliveryAddress: json['delivery_address'] as String?,
  phone: json['phone'] as String?,
  paymentMethod: json['payment_method'] as String?,
  cancelledBy: json['cancelled_by'] as String?,
  cancelReason: json['cancel_reason'] as String?,
  paymentStatus: json['payment_status'] as String?,
);

Map<String, dynamic> _$ServerOrderToJson(_ServerOrder instance) =>
    <String, dynamic>{
      'id': instance.id,
      'user_id': instance.userId,
      'dealer_name': instance.dealerName,
      'total_uzs': instance.totalUzs,
      'status': _$OrderStatusEnumMap[instance.status]!,
      'created_at': instance.createdAt.toIso8601String(),
      'lines': instance.lines,
      'delivery_address': instance.deliveryAddress,
      'phone': instance.phone,
      'payment_method': instance.paymentMethod,
      'cancelled_by': instance.cancelledBy,
      'cancel_reason': instance.cancelReason,
      'payment_status': instance.paymentStatus,
    };

const _$OrderStatusEnumMap = {
  OrderStatus.accepted: 'accepted',
  OrderStatus.gathering: 'gathering',
  OrderStatus.onTheWay: 'on_the_way',
  OrderStatus.delivered: 'delivered',
  OrderStatus.cancelled: 'cancelled',
  OrderStatus.unknown: 'unknown',
};
