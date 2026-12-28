import 'package:latlong2/latlong.dart';

/// Where an application stands with the admins. Anything the server sends that
/// we do not know is treated as pending — the safe reading (not live, not
/// rejected) for a state the app cannot explain.
enum ModerationStatus {
  pending,
  approved,
  rejected;

  static ModerationStatus parse(Object? raw) => switch (raw) {
        'approved' => ModerationStatus.approved,
        'rejected' => ModerationStatus.rejected,
        _ => ModerationStatus.pending,
      };
}

/// What the signed-in account is, from `GET /account/roles`. There is no role
/// column on the server: a person is always a user, a shop owner when they own
/// a shop and an usta when they own a craftsman profile (in any status, so an
/// applicant already sees their own business area). Someone can be all three.
class AccountRoles {
  const AccountRoles({
    this.roles = const ['user'],
    this.storeStatus,
    this.storeName,
    this.ustaStatus,
    this.ustaName,
  });

  /// Before the first answer arrives, and when it cannot be fetched: an
  /// ordinary user, which is what everyone is at the least.
  static const plainUser = AccountRoles();

  final List<String> roles;
  final ModerationStatus? storeStatus;
  final String? storeName;
  final ModerationStatus? ustaStatus;
  final String? ustaName;

  bool get isShopOwner => roles.contains('shop_owner');
  bool get isUsta => roles.contains('usta');
  bool get hasBusiness => isShopOwner || isUsta;

  factory AccountRoles.fromJson(Map<String, dynamic> json) {
    ModerationStatus? status(String key) =>
        json[key] == null ? null : ModerationStatus.parse(json[key]);
    return AccountRoles(
      roles: [for (final r in (json['roles'] as List<dynamic>? ?? const ['user'])) r as String],
      storeStatus: status('store_status'),
      storeName: json['store_name'] as String?,
      ustaStatus: status('usta_status'),
      ustaName: json['usta_name'] as String?,
    );
  }
}

/// The caller's own shop (`/seller/store`).
class ShopProfile {
  const ShopProfile({
    required this.id,
    required this.name,
    required this.status,
    this.district,
    this.phone,
    this.telegram,
    this.address,
    this.landmark,
    this.point,
    this.moderationNote,
  });

  final String id;
  final String name;
  final String? district;
  final String? phone;
  final String? telegram;

  /// Street address and a nearby landmark ("metro yonida"); null for shops
  /// that applied before the form asked for them.
  final String? address;
  final String? landmark;

  /// Where the shop is on the map, or null when the owner has not marked it.
  final LatLng? point;
  final ModerationStatus status;
  final String? moderationNote;

  factory ShopProfile.fromJson(Map<String, dynamic> json) => ShopProfile(
        id: json['id'] as String,
        name: json['name'] as String,
        district: json['district'] as String?,
        phone: json['phone'] as String?,
        telegram: json['telegram'] as String?,
        address: json['address'] as String?,
        landmark: json['landmark'] as String?,
        point: json['lat'] is num && json['lng'] is num
            ? LatLng((json['lat'] as num).toDouble(), (json['lng'] as num).toDouble())
            : null,
        status: ModerationStatus.parse(json['status']),
        moderationNote: json['moderation_note'] as String?,
      );
}

/// The trades an usta can be listed under; `wire` is the backend's value.
enum UstaTrade {
  elektrik('elektrik'),
  elektrikLoyihachi('elektrik_loyihachi'),
  santexnik('santexnik'),
  malyar('malyar'),
  oboy('oboy'),
  laminat('laminat'),
  brigada('brigada'),
  plitkachi('plitkachi'),
  shtukatur('shtukatur'),
  gipsokartonchi('gipsokartonchi'),
  eshikOyna('eshik_oyna'),
  isitishKonditsioner('isitish_konditsioner'),
  demontaj('demontaj');

  const UstaTrade(this.wire);
  final String wire;

  static UstaTrade? parse(Object? raw) {
    for (final t in values) {
      if (t.wire == raw) return t;
    }
    return null;
  }
}

/// The caller's own usta profile (`/usta/profile`).
class UstaProfile {
  const UstaProfile({
    required this.id,
    required this.name,
    required this.status,
    this.trade,
    this.district,
    this.phone,
    this.telegram,
    this.priceMin,
    this.priceMax,
    this.rating = 0,
    this.jobsCount = 0,
    this.verified = false,
    this.moderationNote,
    this.lat,
    this.lng,
  });

  final String id;
  final String name;
  final UstaTrade? trade;
  /// The usta's point on the Ustalar map; null until they pick one.
  final double? lat;
  final double? lng;
  final String? district;
  final String? phone;
  final String? telegram;
  final int? priceMin;
  final int? priceMax;
  final double rating;
  final int jobsCount;
  final bool verified;
  final ModerationStatus status;
  final String? moderationNote;

  factory UstaProfile.fromJson(Map<String, dynamic> json) => UstaProfile(
        id: json['id'] as String,
        name: json['name'] as String,
        trade: UstaTrade.parse(json['category']),
        district: json['district'] as String?,
        phone: json['phone'] as String?,
        telegram: json['telegram'] as String?,
        priceMin: (json['price_min'] as num?)?.toInt(),
        priceMax: (json['price_max'] as num?)?.toInt(),
        rating: (json['rating'] as num?)?.toDouble() ?? 0,
        jobsCount: (json['jobs_count'] as num?)?.toInt() ?? 0,
        verified: json['verified'] as bool? ?? false,
        status: ModerationStatus.parse(json['status']),
        moderationNote: json['moderation_note'] as String?,
        lat: (json['lat'] as num?)?.toDouble(),
        lng: (json['lng'] as num?)?.toDouble(),
      );
}

/// One of the shop's own 3D models (`/seller/furniture`), in any moderation status.
class ShopProduct {
  const ShopProduct({
    required this.id,
    required this.name,
    required this.category,
    required this.status,
    required this.isActive,
    this.priceUzs,
    this.thumbnailUrl,
    this.moderationNote,
    this.styles = const [],
    this.footprintW, this.footprintD, this.heightCm,
  });

  final double? footprintW, footprintD, heightCm;
  final String id;
  final String name;
  final String category;
  /// The design styles the model suits ([furnitureStyles] ids); empty means
  /// every style. A ready-made style in the Studio picks its own first.
  final List<String> styles;
  final int? priceUzs;
  final String? thumbnailUrl;
  final ModerationStatus status;
  final bool isActive;
  final String? moderationNote;

  factory ShopProduct.fromJson(Map<String, dynamic> json) => ShopProduct(
        footprintW: (json['footprint_w'] as num?)?.toDouble(),
        footprintD: (json['footprint_d'] as num?)?.toDouble(),
        heightCm: (json['height_cm'] as num?)?.toDouble(),
        id: json['id'] as String,
        name: json['name_uz'] as String,
        category: json['category'] as String,
        priceUzs: (json['price_uzs'] as num?)?.toInt(),
        thumbnailUrl: json['thumbnail_url'] as String?,
        status: ModerationStatus.parse(json['status']),
        isActive: json['is_active'] as bool? ?? false,
        moderationNote: json['moderation_note'] as String?,
        styles: [
          for (final s in json['styles'] as List<dynamic>? ?? const []) s as String,
        ],
      );
}

/// A wallpaper (oboy) a shop added to the Studio library (`/seller/wallpapers`).
class ShopWallpaper {
  const ShopWallpaper({
    required this.id,
    required this.name,
    required this.url,
    required this.status,
    required this.createdAt,
    this.priceUzs,
    this.widthCm,
    this.rapportCm,
    this.totalLengthM,
    this.moderationNote,
    this.brightness = 1.0,
    this.brightnessBaseUrl,
    this.brightnessAuto,
    this.brightnessIsAuto = false,
  });

  /// The note the backend sets when the shop removes an approved wallpaper:
  /// the row stays (old rooms keep their price) as `rejected`.
  static const removedByShopNote = "Do'kon olib tashladi";

  final String id;
  final String name;
  final String url;
  final int? priceUzs;
  final double? widthCm;
  final double? rapportCm;
  final double? totalLengthM;

  /// `pending`, `approved` or `rejected`.
  final String status;
  final String? moderationNote;
  final DateTime createdAt;

  /// The seller's «Yorqinlik» (1.0 = the photo as taken, 0.6–1.8).
  final double brightness;

  /// The picture before [brightness] was applied (null at 1.0): the base of
  /// the slider's live preview.
  final String? brightnessBaseUrl;

  /// The server's suggested brightness for the picture (1.0–1.8, never
  /// darker); null on wallpapers saved before the suggestion existed.
  final double? brightnessAuto;

  /// Whether [brightness] is the server's suggestion rather than the seller's.
  final bool brightnessIsAuto;

  bool get isRemovedByShop => status == 'rejected' && moderationNote == removedByShopNote;

  factory ShopWallpaper.fromJson(Map<String, dynamic> json) => ShopWallpaper(
        id: json['id'] as String,
        name: json['name'] as String,
        url: json['url'] as String,
        priceUzs: (json['price_uzs'] as num?)?.toInt(),
        widthCm: (json['width_cm'] as num?)?.toDouble(),
        rapportCm: (json['rapport_cm'] as num?)?.toDouble(),
        totalLengthM: (json['total_length_m'] as num?)?.toDouble(),
        status: json['status'] as String,
        moderationNote: json['moderation_note'] as String?,
        createdAt: DateTime.parse(json['created_at'] as String),
        brightness: (json['brightness'] as num?)?.toDouble() ?? 1.0,
        brightnessBaseUrl: json['brightness_base_url'] as String?,
        brightnessAuto: (json['brightness_auto'] as num?)?.toDouble(),
        brightnessIsAuto: json['brightness_is_auto'] as bool? ?? false,
      );
}

/// The furniture styles the API accepts, in its own order
/// (`FURNITURE_STYLES` in the backend's `app/schemas/admin_catalog.py`).
const furnitureStyles = [
  'neoklassika',
  'klassik',
  'zamonaviy',
  'hitech',
  'minimalist',
  'skandinav',
  'loft',
  'milliy',
];

/// A "3D model from a photo" background job (`GET /jobs/{id}`).
class ModelJob {
  const ModelJob({this.key, this.error});

  /// Storage key of the finished GLB.
  final String? key;
  final String? error;

  bool get isDone => key != null;
  bool get isFailed => error != null;

  factory ModelJob.fromJson(Map<String, dynamic> json) {
    final state = json['status'] as String?;
    final result = json['result'];
    if (state == 'SUCCESS' && result is Map<String, dynamic>) {
      if (result['status'] == 'ok' && result['key'] is String) {
        return ModelJob(key: result['key'] as String);
      }
      return ModelJob(error: (result['error'] as String?) ?? 'failed');
    }
    if (state == 'FAILURE' || state == 'REVOKED') return const ModelJob(error: 'failed');
    return const ModelJob();
  }
}

enum LeadStatus {
  fresh('new'),
  viewed('viewed'),
  contacted('contacted'),
  closed('closed');

  const LeadStatus(this.wire);
  final String wire;

  static LeadStatus parse(Object? raw) => values.firstWhere((s) => s.wire == raw, orElse: () => LeadStatus.fresh);
}

/// A customer request in the usta's inbox (`GET /usta/leads`).
class UstaLead {
  const UstaLead({
    required this.id,
    required this.status,
    required this.createdAt,
    this.clientName,
    this.clientPhone,
    this.roomName,
    this.totalUzs,
    this.linesCount = 0,
    this.message,
  });

  final String id;
  final LeadStatus status;
  final DateTime createdAt;
  final String? clientName;
  final String? clientPhone;
  final String? roomName;
  final int? totalUzs;
  final int linesCount;
  final String? message;

  factory UstaLead.fromJson(Map<String, dynamic> json) => UstaLead(
        id: json['id'] as String,
        status: LeadStatus.parse(json['status']),
        createdAt: DateTime.parse(json['created_at'] as String),
        clientName: json['client_name'] as String?,
        clientPhone: json['client_phone'] as String?,
        roomName: json['room_name'] as String?,
        totalUzs: (json['total_uzs'] as num?)?.toInt(),
        linesCount: (json['lines_count'] as num?)?.toInt() ?? 0,
        message: json['message'] as String?,
      );
}

/// One photo of an usta's finished work (`/usta/portfolio`).
class PortfolioItem {
  const PortfolioItem({required this.id, required this.imageUrl, this.caption});

  final String id;
  final String imageUrl;
  final String? caption;

  factory PortfolioItem.fromJson(Map<String, dynamic> json) => PortfolioItem(
        id: json['id'].toString(),
        imageUrl: json['image_url'] as String,
        caption: json['caption'] as String?,
      );
}

/// A customer inquiry about a shop's product (`GET /seller/inquiries`).
class ShopInquiry {
  const ShopInquiry({
    required this.id,
    required this.status,
    required this.createdAt,
    this.clientName,
    this.clientPhone,
    this.message,
    this.productName,
    this.roomName,
  });

  final String id;
  final LeadStatus status;
  final DateTime createdAt;
  final String? clientName;
  final String? clientPhone;
  final String? message;
  final String? productName;
  final String? roomName;

  factory ShopInquiry.fromJson(Map<String, dynamic> json) => ShopInquiry(
    id: json['id'].toString(),
    status: LeadStatus.parse(json['status']),
    createdAt: DateTime.parse(json['created_at'] as String),
    clientName: json['client_name'] as String?,
    clientPhone: json['client_phone'] as String?,
    message: json['message'] as String?,
    productName: json['product_name'] as String?,
    roomName: json['room_name'] as String?,
  );
}

class TopProduct {
  const TopProduct({
    required this.id,
    required this.name,
    required this.placements,
  });

  final String id;
  final String name;
  final int placements;

  factory TopProduct.fromJson(Map<String, dynamic> json) => TopProduct(
    id: json['id'].toString(),
    name: (json['name_uz'] as String?) ?? '',
    placements: (json['placements'] as num?)?.toInt() ?? 0,
  );
}

/// Shop dashboard numbers (`GET /seller/stats`).
class SellerStats {
  const SellerStats({
    this.productsTotal = 0,
    this.productsApproved = 0,
    this.productsPending = 0,
    this.productsRejected = 0,
    this.visible = 0,
    this.inquiriesTotal = 0,
    this.inquiriesNew = 0,
    this.placementsTotal = 0,
    this.topProducts = const [],
  });

  final int productsTotal;
  final int productsApproved;
  final int productsPending;
  final int productsRejected;
  final int visible;
  final int inquiriesTotal;
  final int inquiriesNew;
  final int placementsTotal;
  final List<TopProduct> topProducts;

  factory SellerStats.fromJson(Map<String, dynamic> json) {
    int n(Object? v) => (v as num?)?.toInt() ?? 0;
    final p = (json['products'] as Map<String, dynamic>?) ?? const {};
    final q = (json['inquiries'] as Map<String, dynamic>?) ?? const {};
    return SellerStats(
      productsTotal: n(p['total']),
      productsApproved: n(p['approved']),
      productsPending: n(p['pending']),
      productsRejected: n(p['rejected']),
      visible: n(json['visible']),
      inquiriesTotal: n(q['total']),
      inquiriesNew: n(q['new']),
      placementsTotal: n(json['placements_total']),
      topProducts: [
        for (final t in (json['top_products'] as List<dynamic>? ?? const []))
          TopProduct.fromJson(t as Map<String, dynamic>),
      ],
    );
  }
}

/// An order's stage as the shop moves it. The server only allows the next
/// stage, one at a time; [next] is null once delivered (or unknown).
enum SellerOrderStage {
  accepted('accepted'),
  gathering('gathering'),
  onTheWay('on_the_way'),
  delivered('delivered'),
  unknown('');

  const SellerOrderStage(this.wire);
  final String wire;

  static SellerOrderStage parse(Object? raw) => SellerOrderStage.values
      .firstWhere((s) => s.wire == raw && s != unknown, orElse: () => unknown);

  SellerOrderStage? get next => switch (this) {
    accepted => gathering,
    gathering => onTheWay,
    onTheWay => delivered,
    _ => null,
  };
}

/// One line of an order as the shop sees it.
class SellerOrderLine {
  const SellerOrderLine({
    required this.productName,
    required this.unit,
    required this.quantity,
    required this.unitPriceUzs,
  });

  final String productName;
  final String unit;
  final num quantity;
  final int unitPriceUzs;

  factory SellerOrderLine.fromJson(Map<String, dynamic> json) =>
      SellerOrderLine(
        productName: json['product_name'] as String? ?? '',
        unit: json['unit'] as String? ?? '',
        quantity: json['quantity'] as num? ?? 0,
        unitPriceUzs: (json['unit_price_uzs'] as num? ?? 0).toInt(),
      );
}

/// An order placed with the caller's shop (`GET /seller/orders`).
class SellerOrder {
  const SellerOrder({
    required this.id,
    required this.dealerName,
    required this.totalUzs,
    required this.status,
    required this.createdAt,
    this.deliveryAddress,
    this.phone,
    this.paymentMethod,
    this.lines = const [],
  });

  final String id;
  final String dealerName;
  final int totalUzs;
  final SellerOrderStage status;
  final DateTime createdAt;
  final String? deliveryAddress;
  final String? phone;
  final String? paymentMethod;
  final List<SellerOrderLine> lines;

  factory SellerOrder.fromJson(Map<String, dynamic> json) => SellerOrder(
    id: json['id'].toString(),
    dealerName: json['dealer_name'] as String? ?? '',
    totalUzs: (json['total_uzs'] as num? ?? 0).toInt(),
    status: SellerOrderStage.parse(json['status']),
    createdAt: DateTime.parse(json['created_at'] as String),
    deliveryAddress: json['delivery_address'] as String?,
    phone: json['phone'] as String?,
    paymentMethod: json['payment_method'] as String?,
    lines: [
      for (final l in (json['lines'] as List<dynamic>? ?? const []))
        SellerOrderLine.fromJson(l as Map<String, dynamic>),
    ],
  );
}
