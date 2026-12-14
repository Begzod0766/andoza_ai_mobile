import 'business_profile.dart';

/// What a shop adds besides furniture and wallpaper: tile, parquet, laminate
/// (2026-12-12) and wall paint (2026-12-14). The wire name is the enum name
/// (`materials.category` on the server).
enum SellerMaterialCategory {
  plitka,
  parket,
  laminat,
  boyoq;

  static SellerMaterialCategory? parse(Object? raw) => switch (raw) {
        'plitka' => plitka,
        'parket' => parket,
        'laminat' => laminat,
        'boyoq' => boyoq,
        _ => null,
      };
}

/// The form that edits [m].
String sellerMaterialRoute(SellerMaterial m) => switch (m.category) {
      SellerMaterialCategory.plitka => '/business/add-tile',
      SellerMaterialCategory.boyoq => '/business/add-paint',
      _ => '/business/add-board',
    };

/// A shop's own tile or parquet/laminate (`/seller/materials`), in any review status.
/// Tile rows carry [finish] (glossy|matte), [tileWMm]×[tileHMm] (short side first) and
/// [surface] (pol|devor|both); boards may carry [thicknessMm]. A paint is sold by the
/// can: [priceUzs] is the can's price, the can holds [packQty] [packUnit] (litr|kg);
/// it has a [colorHex], a [finish] (matte|satin|glossy) and maybe [coverageM2] (m² one
/// litre/kg covers in one coat) and a [brand].
class SellerMaterial {
  const SellerMaterial({
    required this.id,
    required this.category,
    required this.name,
    required this.priceUzs,
    required this.status,
    required this.createdAt,
    this.imageUrl,
    this.moderationNote,
    this.finish,
    this.tileWMm,
    this.tileHMm,
    this.surface,
    this.thicknessMm,
    this.colorHex,
    this.packQty,
    this.packUnit,
    this.coverageM2,
    this.brand,
  });

  final String id;
  final SellerMaterialCategory category;
  final String name;
  /// So'm per m² (tile, board) or per can (paint).
  final int priceUzs;
  final String? imageUrl;
  final ModerationStatus status;
  final String? moderationNote;
  final String? finish;
  final int? tileWMm;
  final int? tileHMm;
  final String? surface;
  final double? thicknessMm;
  final String? colorHex;
  final double? packQty;
  final String? packUnit;
  final double? coverageM2;
  final String? brand;
  final DateTime createdAt;

  bool get isTile => category == SellerMaterialCategory.plitka;
  bool get isPaint => category == SellerMaterialCategory.boyoq;

  factory SellerMaterial.fromJson(Map<String, dynamic> json) => SellerMaterial(
        id: json['id'] as String,
        category: SellerMaterialCategory.parse(json['category']) ?? SellerMaterialCategory.plitka,
        name: json['name'] as String,
        priceUzs: (json['price_uzs'] as num).toInt(),
        imageUrl: json['image_url'] as String?,
        status: ModerationStatus.parse(json['status']),
        moderationNote: json['moderation_note'] as String?,
        finish: json['finish'] as String?,
        tileWMm: (json['tile_w_mm'] as num?)?.toInt(),
        tileHMm: (json['tile_h_mm'] as num?)?.toInt(),
        surface: json['surface'] as String?,
        thicknessMm: (json['thickness_mm'] as num?)?.toDouble(),
        colorHex: json['color_hex'] as String?,
        packQty: (json['pack_qty'] as num?)?.toDouble(),
        packUnit: json['pack_unit'] as String?,
        coverageM2: (json['coverage_m2'] as num?)?.toDouble(),
        brand: json['brand'] as String?,
        createdAt: DateTime.parse(json['created_at'] as String),
      );
}
