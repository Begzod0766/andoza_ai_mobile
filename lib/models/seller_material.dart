import 'business_profile.dart';

/// What a shop adds besides furniture and wallpaper (2026-12-12): tile, parquet,
/// laminate. The wire name is the enum name (`materials.category` on the server).
enum SellerMaterialCategory {
  plitka,
  parket,
  laminat;

  static SellerMaterialCategory? parse(Object? raw) => switch (raw) {
        'plitka' => plitka,
        'parket' => parket,
        'laminat' => laminat,
        _ => null,
      };
}

/// A shop's own tile or parquet/laminate (`/seller/materials`), in any review status.
/// Tile rows carry [finish] (glossy|matte), [tileWMm]×[tileHMm] (short side first) and
/// [surface] (pol|devor|both); boards may carry [thicknessMm].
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
  });

  final String id;
  final SellerMaterialCategory category;
  final String name;
  /// So'm per m².
  final int priceUzs;
  final String? imageUrl;
  final ModerationStatus status;
  final String? moderationNote;
  final String? finish;
  final int? tileWMm;
  final int? tileHMm;
  final String? surface;
  final double? thicknessMm;
  final DateTime createdAt;

  bool get isTile => category == SellerMaterialCategory.plitka;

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
        createdAt: DateTime.parse(json['created_at'] as String),
      );
}
