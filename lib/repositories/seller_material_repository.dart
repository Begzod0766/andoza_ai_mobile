import '../models/seller_material.dart';
import '../services/api_client.dart';

/// A shop's own tile and parquet/laminate (`/seller/materials`, 2026-12-12), paint, doors and windows (2026-12-14). Kept out
/// of BusinessRepository on purpose: the wallpaper-cleanup PR edits that file.
class SellerMaterialRepository {
  SellerMaterialRepository(this._client);

  final ApiClient _client;

  static const _path = '/seller/materials';

  Future<List<SellerMaterial>> list() => _client.get<List<SellerMaterial>>(
        _path,
        fromJson: (j) => [
          for (final i in j as List<dynamic>) SellerMaterial.fromJson(i as Map<String, dynamic>),
        ],
      );

  Future<SellerMaterial> add({
    required List<int> bytes,
    required String filename,
    required String contentType,
    required SellerMaterialCategory category,
    required String name,
    required int priceUzs,
    String? finish,
    int? tileWMm,
    int? tileHMm,
    String? surface,
    double? thicknessMm,
    int? faceWMm,
    int? faceHMm,
  }) =>
      _client.uploadFiles<SellerMaterial>(
        _path,
        files: [('file', bytes, filename, contentType)],
        fields: _fields(
          category: category,
          name: name,
          priceUzs: priceUzs,
          finish: finish,
          tileWMm: tileWMm,
          tileHMm: tileHMm,
          surface: surface,
          thicknessMm: thicknessMm,
          faceWMm: faceWMm,
          faceHMm: faceHMm,
        ),
        fromJson: (j) => SellerMaterial.fromJson(j as Map<String, dynamic>),
      );

  /// Changes only what is passed; the photo only when [bytes] is given (the server
  /// refuses that on an approved row). A price or property change on an approved
  /// row sends it back to review.
  Future<SellerMaterial> update(
    String id, {
    List<int>? bytes,
    String? filename,
    String? contentType,
    SellerMaterialCategory? category,
    String? name,
    int? priceUzs,
    String? finish,
    int? tileWMm,
    int? tileHMm,
    String? surface,
    double? thicknessMm,
    int? faceWMm,
    int? faceHMm,
  }) =>
      _client.uploadFiles<SellerMaterial>(
        '$_path/$id',
        method: 'PATCH',
        files: [
          if (bytes != null) ('file', bytes, filename ?? 'photo.jpg', contentType ?? 'image/jpeg'),
        ],
        fields: _fields(
          category: category,
          name: name,
          priceUzs: priceUzs,
          finish: finish,
          tileWMm: tileWMm,
          tileHMm: tileHMm,
          surface: surface,
          thicknessMm: thicknessMm,
          faceWMm: faceWMm,
          faceHMm: faceHMm,
        ),
        fromJson: (j) => SellerMaterial.fromJson(j as Map<String, dynamic>),
      );

  /// A shop's wall paint (2026-12-14), sold by the can; the photo is optional.
  Future<SellerMaterial> addPaint({
    required String name,
    required int priceUzs,
    required String colorHex,
    required String finish,
    required double packQty,
    required String packUnit,
    double? coverageM2,
    String? brand,
    List<int>? bytes,
    String? filename,
    String? contentType,
  }) =>
      _client.uploadFiles<SellerMaterial>(
        _path,
        files: [
          if (bytes != null) ('file', bytes, filename ?? 'paint.jpg', contentType ?? 'image/jpeg'),
        ],
        fields: {
          'category': SellerMaterialCategory.boyoq.name,
          'name': name,
          'price_uzs': priceUzs.toString(),
          ..._paintFields(colorHex, finish, packQty, packUnit, coverageM2, brand),
        },
        fromJson: (j) => SellerMaterial.fromJson(j as Map<String, dynamic>),
      );

  /// Changes only what is passed. An empty [brand] or [clearCoverage] clears that field;
  /// a colour, finish, can or coverage change on an approved paint sends it back to review.
  Future<SellerMaterial> updatePaint(
    String id, {
    String? name,
    int? priceUzs,
    String? colorHex,
    String? finish,
    double? packQty,
    String? packUnit,
    double? coverageM2,
    bool clearCoverage = false,
    String? brand,
    List<int>? bytes,
    String? filename,
    String? contentType,
  }) =>
      _client.uploadFiles<SellerMaterial>(
        '$_path/$id',
        method: 'PATCH',
        files: [
          if (bytes != null) ('file', bytes, filename ?? 'paint.jpg', contentType ?? 'image/jpeg'),
        ],
        fields: {
          'name': ?name,
          'price_uzs': ?priceUzs?.toString(),
          ..._paintFields(colorHex, finish, packQty, packUnit, coverageM2, brand),
          if (clearCoverage) 'coverage_m2': '',
        },
        fromJson: (j) => SellerMaterial.fromJson(j as Map<String, dynamic>),
      );

  static Map<String, String> _paintFields(String? colorHex, String? finish, double? packQty,
          String? packUnit, double? coverageM2, String? brand) =>
      {
        'color_hex': ?colorHex,
        'finish': ?finish,
        'pack_qty': ?_num(packQty),
        'pack_unit': ?packUnit,
        'coverage_m2': ?_num(coverageM2),
        'brand': ?brand,
      };

  /// A shop's door or window (2026-12-14), sold by the piece; the photo is required.
  /// [fields] are the kind's own form fields (width_mm, height_mm, door_kind, …).
  Future<SellerMaterial> addOpening({
    required SellerMaterialCategory category,
    required String name,
    required int priceUzs,
    required List<int> bytes,
    required String filename,
    required String contentType,
    Map<String, String> fields = const {},
  }) =>
      _client.uploadFiles<SellerMaterial>(
        _path,
        files: [('file', bytes, filename, contentType)],
        fields: {'category': category.apiName, 'name': name, 'price_uzs': priceUzs.toString(), ...fields},
        fromJson: (j) => SellerMaterial.fromJson(j as Map<String, dynamic>),
      );

  /// Changes only what is passed; an empty `brand` or `color_hex` in [fields] clears it.
  /// A price, size, kind or scheme change on an approved row sends it back to review.
  Future<SellerMaterial> updateOpening(
    String id, {
    String? name,
    int? priceUzs,
    Map<String, String> fields = const {},
    List<int>? bytes,
    String? filename,
    String? contentType,
  }) =>
      _client.uploadFiles<SellerMaterial>(
        '$_path/$id',
        method: 'PATCH',
        files: [
          if (bytes != null) ('file', bytes, filename ?? 'photo.jpg', contentType ?? 'image/jpeg'),
        ],
        fields: {'name': ?name, 'price_uzs': ?priceUzs?.toString(), ...fields},
        fromJson: (j) => SellerMaterial.fromJson(j as Map<String, dynamic>),
      );

  /// A shop's ceiling material (2026-12-14): film, board, profile, LED strip or cornice; the
  /// photo is optional. [fields] are the kind's own form fields (finish, width_mm, pack_qty, …).
  Future<SellerMaterial> addCeiling({
    required SellerMaterialCategory category,
    required String name,
    required int priceUzs,
    Map<String, String> fields = const {},
    List<int>? bytes,
    String? filename,
    String? contentType,
  }) =>
      _client.uploadFiles<SellerMaterial>(
        _path,
        files: [
          if (bytes != null) ('file', bytes, filename ?? 'photo.jpg', contentType ?? 'image/jpeg'),
        ],
        fields: {'category': category.apiName, 'name': name, 'price_uzs': priceUzs.toString(), ...fields},
        fromJson: (j) => SellerMaterial.fromJson(j as Map<String, dynamic>),
      );

  /// Changes only what is passed; an empty `brand` or `color_hex` in [fields] clears it.
  Future<SellerMaterial> updateCeiling(
    String id, {
    String? name,
    int? priceUzs,
    Map<String, String> fields = const {},
    List<int>? bytes,
    String? filename,
    String? contentType,
  }) =>
      updateOpening(id, name: name, priceUzs: priceUzs, fields: fields, bytes: bytes, filename: filename,
          contentType: contentType);

  /// A shop's electrical product (2026-12-14): socket, switch, cable, panel or light fixture;
  /// the photo is optional. [fields] are the kind's own form fields (smeta_key, color_hex,
  /// cable_mm2, panel_modules, brand). Same request as a ceiling material.
  Future<SellerMaterial> addElectrical({
    required SellerMaterialCategory category,
    required String name,
    required int priceUzs,
    Map<String, String> fields = const {},
    List<int>? bytes,
    String? filename,
    String? contentType,
  }) =>
      addCeiling(category: category, name: name, priceUzs: priceUzs, fields: fields, bytes: bytes,
          filename: filename, contentType: contentType);

  /// Changes only what is passed; an empty `brand` or `color_hex` in [fields] clears it.
  Future<SellerMaterial> updateElectrical(
    String id, {
    String? name,
    int? priceUzs,
    Map<String, String> fields = const {},
    List<int>? bytes,
    String? filename,
    String? contentType,
  }) =>
      updateOpening(id, name: name, priceUzs: priceUzs, fields: fields, bytes: bytes, filename: filename,
          contentType: contentType);

  /// A shop's plumbing part (2026-12-14): mixer, trap, towel rail, water heater, WC frame, tap or
  /// other part; the photo is optional. [fields] are the kind's own form fields (smeta_key,
  /// color_hex, width_mm, height_mm, volume_l, brand). Same request as a ceiling material.
  Future<SellerMaterial> addPlumbing({
    required SellerMaterialCategory category,
    required String name,
    required int priceUzs,
    Map<String, String> fields = const {},
    List<int>? bytes,
    String? filename,
    String? contentType,
  }) =>
      addCeiling(category: category, name: name, priceUzs: priceUzs, fields: fields, bytes: bytes,
          filename: filename, contentType: contentType);

  /// Changes only what is passed; an empty `brand` or `color_hex` in [fields] clears it.
  Future<SellerMaterial> updatePlumbing(
    String id, {
    String? name,
    int? priceUzs,
    Map<String, String> fields = const {},
    List<int>? bytes,
    String? filename,
    String? contentType,
  }) =>
      updateOpening(id, name: name, priceUzs: priceUzs, fields: fields, bytes: bytes, filename: filename,
          contentType: contentType);

  /// A shop's skirting board or radiator (2026-12-14); the photo is optional. [fields] are the kind's
  /// own form fields (body_material, height_mm, width_mm, pack_qty, pack_unit, sections, heat_w,
  /// color_hex, brand). Same request as a ceiling material.
  Future<SellerMaterial> addPlinthRadiator({
    required SellerMaterialCategory category,
    required String name,
    required int priceUzs,
    Map<String, String> fields = const {},
    List<int>? bytes,
    String? filename,
    String? contentType,
  }) =>
      addCeiling(category: category, name: name, priceUzs: priceUzs, fields: fields, bytes: bytes,
          filename: filename, contentType: contentType);

  /// Changes only what is passed; an empty `brand`, `color_hex` or `heat_w` in [fields] clears it, and
  /// empty `sections` / `width_mm` / `height_mm` clear a radiator's sections or size when it changes type.
  Future<SellerMaterial> updatePlinthRadiator(
    String id, {
    String? name,
    int? priceUzs,
    Map<String, String> fields = const {},
    List<int>? bytes,
    String? filename,
    String? contentType,
  }) =>
      updateOpening(id, name: name, priceUzs: priceUzs, fields: fields, bytes: bytes, filename: filename,
          contentType: contentType);

  /// A shop's building material (2026-12-14): plaster, putty, primer, tile adhesive, grout, waterproofing
  /// mastic or tape, skinali, screed mix, silicone; the photo is optional. [fields] are the kind's own form
  /// fields (pack_qty, pack_unit, consumption_m2, color_hex, brand). Same request as a ceiling material.
  Future<SellerMaterial> addBuilding({
    required SellerMaterialCategory category,
    required String name,
    required int priceUzs,
    Map<String, String> fields = const {},
    List<int>? bytes,
    String? filename,
    String? contentType,
  }) =>
      addCeiling(category: category, name: name, priceUzs: priceUzs, fields: fields, bytes: bytes,
          filename: filename, contentType: contentType);

  /// Changes only what is passed; an empty `brand`, `color_hex` or `consumption_m2` in [fields] clears it.
  Future<SellerMaterial> updateBuilding(
    String id, {
    String? name,
    int? priceUzs,
    Map<String, String> fields = const {},
    List<int>? bytes,
    String? filename,
    String? contentType,
  }) =>
      updateOpening(id, name: name, priceUzs: priceUzs, fields: fields, bytes: bytes, filename: filename,
          contentType: contentType);

  Future<void> delete(String id) => _client.delete('$_path/$id');

  static Map<String, String> _fields({
    SellerMaterialCategory? category,
    String? name,
    int? priceUzs,
    String? finish,
    int? tileWMm,
    int? tileHMm,
    String? surface,
    double? thicknessMm,
    int? faceWMm,
    int? faceHMm,
  }) =>
      {
        'category': ?category?.apiName,
        'name': ?name,
        'price_uzs': ?priceUzs?.toString(),
        'finish': ?finish,
        'tile_w_mm': ?tileWMm?.toString(),
        'tile_h_mm': ?tileHMm?.toString(),
        'surface': ?surface,
        'thickness_mm': ?_num(thicknessMm),
        'face_w_mm': ?faceWMm?.toString(),
        'face_h_mm': ?faceHMm?.toString(),
      };

  static String? _num(double? v) =>
      v == null ? null : (v == v.roundToDouble() ? v.toInt().toString() : v.toString());
}
