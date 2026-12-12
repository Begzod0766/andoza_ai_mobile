import '../models/seller_material.dart';
import '../services/api_client.dart';

/// A shop's own tile and parquet/laminate (`/seller/materials`, 2026-12-12). Kept out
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
        ),
        fromJson: (j) => SellerMaterial.fromJson(j as Map<String, dynamic>),
      );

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
  }) =>
      {
        'category': ?category?.name,
        'name': ?name,
        'price_uzs': ?priceUzs?.toString(),
        'finish': ?finish,
        'tile_w_mm': ?tileWMm?.toString(),
        'tile_h_mm': ?tileHMm?.toString(),
        'surface': ?surface,
        'thickness_mm': ?_num(thicknessMm),
      };

  static String? _num(double? v) =>
      v == null ? null : (v == v.roundToDouble() ? v.toInt().toString() : v.toString());
}
