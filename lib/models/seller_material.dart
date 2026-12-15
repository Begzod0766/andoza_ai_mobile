import 'business_profile.dart';

/// What a shop adds besides furniture and wallpaper: tile, parquet, laminate
/// (2026-12-12), wall paint, doors and windows (2026-12-14). The wire name is the
/// enum name (`materials.category` on the server).
enum SellerMaterialCategory {
  plitka,
  parket,
  laminat,
  boyoq,
  eshik,
  deraza,
  // Ceiling materials (seller catalogue step 3, 2026-12-14).
  natyajnoy,
  gipsokarton,
  profil,
  ledLenta,
  galtel,
  // Electrical products (seller catalogue step 4, 2026-12-14).
  rozetka,
  vyklyuchatel,
  kabel,
  shchit,
  chiroq,
  // Plumbing parts (seller catalogue step 5, 2026-12-14).
  smesitel,
  sifon,
  sochiqQuritgich,
  boyler,
  installyatsiya,
  santexQism,
  // Skirting boards and radiators (seller catalogue step 6, 2026-12-14).
  plintus,
  radiator,
  // Building materials (seller catalogue step 7, 2026-12-14): each named as the estimate key it prices.
  suvoq,
  shpatlyovka,
  grunt,
  plitkaYelimi,
  zatirka,
  gidroMastika,
  gidroLenta,
  skinali,
  styajka,
  silikon;

  /// The category as the server names it.
  String get apiName => switch (this) {
        ledLenta => 'led_lenta',
        sochiqQuritgich => 'sochiq_quritgich',
        santexQism => 'santex_qism',
        plitkaYelimi => 'plitka_yelimi',
        gidroMastika => 'gidro_mastika',
        gidroLenta => 'gidro_lenta',
        _ => name,
      };

  bool get isCeiling => ceilingKinds.contains(this);
  bool get isElectrical => electricalKinds.contains(this);
  bool get isPlumbing => plumbingKinds.contains(this);
  bool get isPlinthRadiator => this == plintus || this == radiator;
  bool get isBuilding => buildingKinds.contains(this);

  /// The building materials, in the order the «Qurilish materiallari» sheet offers them.
  static const buildingKinds = [suvoq, shpatlyovka, grunt, plitkaYelimi, zatirka, gidroMastika, gidroLenta, skinali, styajka, silikon];

  /// The plumbing parts, in the order the «Santexnika» sheet offers them.
  static const plumbingKinds = [smesitel, sifon, sochiqQuritgich, boyler, installyatsiya, santexQism];

  /// What one [SellerMaterial.priceUzs] buys, as the server sells the kind (`seller_kinds.py`):
  /// `m2` (tile, boards, stretch film, skinali), `m` (cable), `list` (a gypsum board's sheet), `qop` (a
  /// bag of plaster, putty, tile adhesive), `rulon` (waterproofing tape), `dona` else.
  String get saleUnit => switch (this) {
        plitka || parket || laminat || natyajnoy || skinali => 'm2',
        suvoq || shpatlyovka || plitkaYelimi => 'qop',
        gidroLenta => 'rulon',
        kabel => 'm',
        gipsokarton => 'list',
        _ => 'dona',
      };

  /// The electrical products, in the order the «Elektr» sheet offers them.
  static const electricalKinds = [rozetka, vyklyuchatel, kabel, shchit, chiroq];

  /// The ceiling materials, in the order the «Shift» sheet offers them.
  static const ceilingKinds = [natyajnoy, gipsokarton, profil, ledLenta, galtel];

  static SellerMaterialCategory? parse(Object? raw) => switch (raw) {
        'plitka' => plitka,
        'parket' => parket,
        'laminat' => laminat,
        'boyoq' => boyoq,
        'eshik' => eshik,
        'deraza' => deraza,
        'natyajnoy' => natyajnoy,
        'gipsokarton' => gipsokarton,
        'profil' => profil,
        'led_lenta' => ledLenta,
        'galtel' => galtel,
        'rozetka' => rozetka,
        'vyklyuchatel' => vyklyuchatel,
        'kabel' => kabel,
        'shchit' => shchit,
        'chiroq' => chiroq,
        'smesitel' => smesitel,
        'sifon' => sifon,
        'sochiq_quritgich' => sochiqQuritgich,
        'boyler' => boyler,
        'installyatsiya' => installyatsiya,
        'santex_qism' => santexQism,
        'plintus' => plintus,
        'radiator' => radiator,
        'suvoq' => suvoq,
        'shpatlyovka' => shpatlyovka,
        'grunt' => grunt,
        'plitka_yelimi' => plitkaYelimi,
        'zatirka' => zatirka,
        'gidro_mastika' => gidroMastika,
        'gidro_lenta' => gidroLenta,
        'skinali' => skinali,
        'styajka' => styajka,
        'silikon' => silikon,
        _ => null,
      };
}

/// The form that edits [m].
String sellerMaterialRoute(SellerMaterial m) => switch (m.category) {
      SellerMaterialCategory.plitka => '/business/add-tile',
      SellerMaterialCategory.boyoq => '/business/add-paint',
      SellerMaterialCategory.eshik => '/business/add-door',
      SellerMaterialCategory.deraza => '/business/add-window',
      final c when c.isCeiling => '/business/add-ceiling/${c.apiName}',
      final c when c.isElectrical => '/business/add-electrical/${c.apiName}',
      final c when c.isPlumbing => '/business/add-plumbing/${c.apiName}',
      final c when c.isPlinthRadiator => '/business/add-plinth-radiator/${c.apiName}',
      final c when c.isBuilding => '/business/add-building/${c.apiName}',
      _ => '/business/add-board',
    };

/// A shop's own tile or parquet/laminate (`/seller/materials`), in any review status.
/// Tile rows carry [finish] (glossy|matte), [tileWMm]×[tileHMm] (short side first) and
/// [surface] (pol|devor|both); boards may carry [thicknessMm]. A paint is sold by the
/// can: [priceUzs] is the can's price, the can holds [packQty] [packUnit] (litr|kg);
/// it has a [colorHex], a [finish] (matte|satin|glossy) and maybe [coverageM2] (m² one
/// litre/kg covers in one coat) and a [brand]. A door or window is sold by the piece
/// and has its size ([widthMm]×[heightMm]); a door its [doorKind] (hinged |
/// double_hinged | sliding | double_sliding) and [doorUse] (ichki | kirish), a window
/// its [windowOpening] (fixed | casement | tilt_turn | sliding), [frameMaterial] (pvc |
/// aluminum | wood) and [glazing] (1–3 panes); both may have a [colorHex] and [brand].
/// Ceiling materials (2026-12-14): a stretch film per m² with its [finish] (matte|glossy)
/// and [colorHex]; a gypsum board by the sheet, [widthMm]×[heightMm] and maybe
/// [thicknessMm]; a profile, LED strip or cornice by the piece, [packQty] metres long (a
/// cornice may have a [colorHex]).
/// Electrical products (2026-12-14): [smetaKey] is the estimate line it prices — the variant
/// the seller chose (`rozetka_2`, `vyklyuchatel`, `light:pendant`, …) or, for a cable, the one
/// its [cableMm2] section gives; a panel has its [panelModules]. Socket, switch and light may
/// have a [colorHex]; a cable is priced per metre.
/// Plumbing parts (2026-12-14), by the piece: [smetaKey] is the variant (a kitchen mixer, a bath
/// trap, a reducer…); a mixer or towel rail may have a [colorHex]; a rail has its size
/// ([widthMm]×[heightMm]), a water heater its tank ([volumeL], litres).
/// Skirting boards and radiators (2026-12-14), by the piece, with their [bodyMaterial]: a plinth
/// has its height × thickness ([heightMm]×[widthMm]) and a piece's length ([packQty] m); a
/// radiator either its [sections] as sold (aluminium, bimetal) or its size (a steel panel), and
/// maybe its [heatW] (W). Both may have a [colorHex] and [brand].
/// Building materials (2026-12-14): a mix sold by the pack ([packQty] [packUnit]: kg, a primer also
/// litr) with maybe its [consumptionM2] (how much of the pack unit one m² takes; plaster for a 10 mm
/// layer); tape by the roll ([packQty] m); skinali per m², silicone per tube. Grout, skinali and
/// silicone may have a [colorHex].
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
    this.faceWMm,
    this.faceHMm,
    this.colorHex,
    this.packQty,
    this.packUnit,
    this.coverageM2,
    this.consumptionM2,
    this.brand,
    this.widthMm,
    this.heightMm,
    this.doorKind,
    this.doorUse,
    this.windowOpening,
    this.frameMaterial,
    this.glazing,
    this.smetaKey,
    this.cableMm2,
    this.panelModules,
    this.volumeL,
    this.bodyMaterial,
    this.sections,
    this.heatW,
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

  /// A board's photo: the real floor area it shows, mm (both or neither), so
  /// the Studio lays the photo at its size.
  final int? faceWMm;
  final int? faceHMm;
  final String? colorHex;
  final double? packQty;
  final String? packUnit;
  final double? coverageM2;
  final double? consumptionM2;
  final String? brand;
  final int? widthMm;
  final int? heightMm;
  final String? doorKind;
  final String? doorUse;
  final String? windowOpening;
  final String? frameMaterial;
  final int? glazing;
  final String? smetaKey;
  final double? cableMm2;
  final int? panelModules;
  final int? volumeL;
  final String? bodyMaterial;
  final int? sections;
  final int? heatW;
  final DateTime createdAt;

  bool get isTile => category == SellerMaterialCategory.plitka;
  bool get isPaint => category == SellerMaterialCategory.boyoq;
  bool get isCeiling => category.isCeiling;
  bool get isElectrical => category.isElectrical;
  bool get isPlumbing => category.isPlumbing;
  bool get isPlinthRadiator => category.isPlinthRadiator;
  bool get isBuilding => category.isBuilding;
  bool get isOpening => category == SellerMaterialCategory.eshik || category == SellerMaterialCategory.deraza;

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
        faceWMm: (json['face_w_mm'] as num?)?.toInt(),
        faceHMm: (json['face_h_mm'] as num?)?.toInt(),
        colorHex: json['color_hex'] as String?,
        packQty: (json['pack_qty'] as num?)?.toDouble(),
        packUnit: json['pack_unit'] as String?,
        coverageM2: (json['coverage_m2'] as num?)?.toDouble(),
        consumptionM2: (json['consumption_m2'] as num?)?.toDouble(),
        brand: json['brand'] as String?,
        widthMm: (json['width_mm'] as num?)?.toInt(),
        heightMm: (json['height_mm'] as num?)?.toInt(),
        doorKind: json['door_kind'] as String?,
        doorUse: json['door_use'] as String?,
        windowOpening: json['window_opening'] as String?,
        frameMaterial: json['frame_material'] as String?,
        glazing: (json['glazing'] as num?)?.toInt(),
        smetaKey: json['smeta_key'] as String?,
        cableMm2: (json['cable_mm2'] as num?)?.toDouble(),
        panelModules: (json['panel_modules'] as num?)?.toInt(),
        volumeL: (json['volume_l'] as num?)?.toInt(),
        bodyMaterial: json['body_material'] as String?,
        sections: (json['sections'] as num?)?.toInt(),
        heatW: (json['heat_w'] as num?)?.toInt(),
        createdAt: DateTime.parse(json['created_at'] as String),
      );
}
