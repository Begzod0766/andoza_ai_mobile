import 'package:latlong2/latlong.dart';

import '../models/business_profile.dart';
import '../utils/seller_model.dart';
import '../utils/model_photo.dart';
import '../services/api_client.dart';
import '../utils/wallpaper_brightness.dart';

/// The signed-in account's businesses: which roles it has, and its own shop and
/// usta profile. Every call acts on the caller — the server finds the shop and
/// the profile from the token, there is no id to pass.
class BusinessRepository {
  BusinessRepository(this._client);

  final ApiClient _client;

  Future<AccountRoles> fetchRoles() => _client.get<AccountRoles>(
        '/account/roles',
        fromJson: (j) => AccountRoles.fromJson(j as Map<String, dynamic>),
      );

  // --- Shop ---------------------------------------------------------------

  /// The caller's shop, or null when they have none ("not a seller yet").
  Future<ShopProfile?> fetchShop() => _client.get<ShopProfile?>(
        '/seller/store',
        fromJson: (j) => j == null ? null : ShopProfile.fromJson(j as Map<String, dynamic>),
      );

  Future<ShopProfile> applyShop({
    required String name,
    String? district,
    String? phone,
    String? telegram,
    String? address,
    String? landmark,
    LatLng? point,
  }) =>
      _client.post<ShopProfile>(
        '/seller/store',
        data: {
          'name': name,
          'district': ?_blankToNull(district),
          'phone': ?_blankToNull(phone),
          'telegram': ?_blankToNull(telegram),
          'address': ?_blankToNull(address),
          'landmark': ?_blankToNull(landmark),
          if (point != null) ...{'lat': _round6(point.latitude), 'lng': _round6(point.longitude)},
        },
        fromJson: (j) => ShopProfile.fromJson(j as Map<String, dynamic>),
      );

  /// Changes only what is passed; blank name/phone are left alone, a blank
  /// district/telegram/address/landmark clears the field. [point] moves the
  /// map pin; [clearPoint] takes it off the map (both sent as null).
  Future<ShopProfile> updateShop({
    String? name,
    String? district,
    String? phone,
    String? telegram,
    String? address,
    String? landmark,
    LatLng? point,
    bool clearPoint = false,
  }) =>
      _client.patch<ShopProfile>(
        '/seller/store',
        data: {
          'name': ?_blankToNull(name),
          'district': ?district,
          'phone': ?_blankToNull(phone),
          'telegram': ?telegram,
          'address': ?address,
          'landmark': ?landmark,
          if (point != null) ...{'lat': _round6(point.latitude), 'lng': _round6(point.longitude)}
          else if (clearPoint) ...{'lat': null, 'lng': null},
        },
        fromJson: (j) => ShopProfile.fromJson(j as Map<String, dynamic>),
      );

  Future<ShopProfile> resubmitShop() => _client.post<ShopProfile>(
        '/seller/store/resubmit',
        data: const <String, dynamic>{},
        fromJson: (j) => ShopProfile.fromJson(j as Map<String, dynamic>),
      );

  // --- Shop products -------------------------------------------------------

  Future<List<ShopProduct>> fetchProducts() => _client.get<List<ShopProduct>>(
        '/seller/furniture',
        queryParameters: {'per_page': 100},
        fromJson: (j) => [
          for (final i in (j as Map<String, dynamic>)['items'] as List<dynamic>)
            ShopProduct.fromJson(i as Map<String, dynamic>),
        ],
      );

  /// Changes only what is passed; [priceUzs] of null leaves the price alone.
  /// [styles] of null leaves the styles alone, `[]` clears them.
  Future<ShopProduct> updateProduct(
    String id, {
    String? name,
    int? priceUzs,
    bool? isActive,
    List<String>? styles,
    ModelSize? size,
  }) =>
      _client.patch<ShopProduct>(
        '/seller/furniture/$id',
        data: {
          'name_uz': ?name,
          'price_uzs': ?priceUzs,
          'is_active': ?isActive,
          if (size != null) ...{
            'footprint_w': size.width,
            'footprint_d': size.depth,
            'height_cm': size.height,
          },
          'styles': ?styles,
        },
        fromJson: (j) => ShopProduct.fromJson(j as Map<String, dynamic>),
      );

  /// Starts building a 3D model from a photo (Tripo, 1–2 minutes); returns the job id.
  /// [extraViews] maps `left` / `back` / `right` to an extra photo
  /// `(bytes, filename, contentType)`; with extras Tripo builds from all views.
  Future<String> startModelFromPhoto(
    List<int> bytes,
    String filename,
    String contentType, {
    Map<String, (List<int>, String, String)> extraViews = const {},
  }) {
    String parse(dynamic j) => (j as Map<String, dynamic>)['job_id'] as String;
    if (extraViews.isEmpty) {
      return _client.uploadFile<String>(
        '/models/from-photo',
        bytes: bytes,
        filename: filename,
        contentType: contentType,
        fromJson: parse,
      );
    }
    return _client.uploadFiles<String>(
      '/models/from-photo',
      files: [
        ('file', bytes, filename, contentType),
        for (final e in extraViews.entries) (e.key, e.value.$1, e.value.$2, e.value.$3),
      ],
      fromJson: parse,
    );
  }

  /// The job's state: a finished one carries the built model's storage `key`,
  /// a failed one an `error`. `null` key and null error mean still working.
  Future<ModelJob> fetchModelJob(String jobId) => _client.get<ModelJob>(
        '/jobs/$jobId',
        fromJson: (j) => ModelJob.fromJson(j as Map<String, dynamic>),
      );

  Future<List<int>> fetchBuiltModel(String key) =>
      _client.getBytes('/models/from-photo/glb', queryParameters: {'key': key});

  // The four new codes and exact_size ship in the same catalog API revision.
  // Inspect raw JSON: deserializing would make an absent marker look like false.
  // Explicit category lists take precedence if provided by a newer server.
  final _confirmedCategories = <String>{};
  Future<void> requireModelCategory(String category) async {
    if (!furnitureTypes.contains(category)) throw const UnsupportedModelCategory();
    if (!extraFurnitureTypes.contains(category) || _confirmedCategories.contains(category)) return;
    final supported = await _client.get<bool>(
      '/furniture',
      queryParameters: {'per_page': 1},
      fromJson: (j) {
        final codes = (j as Map)['furniture_categories'];
        if (codes is List) return codes.contains(category);
        final rows = j['items'];
        return rows is List && rows.isNotEmpty && rows.first is Map && rows.first['exact_size'] is bool;
      },
    );
    if (!supported) throw const UnsupportedModelCategory();
    _confirmedCategories.add(category);
  }

  /// Adds the built model to the shop; it waits for an admin like any upload.
  Future<ShopProduct> createProduct({
    required List<int> glb,
    List<int>? thumbnail,
    required ModelSize size,
    int? yaw,
    String thumbnailType = 'image/jpeg',
    required String name,
    required String category,
    required String placement,
    String? roomType,
    int? priceUzs,
    List<String> styles = const [],
  }) async {
    if (glb.length > maxModelBytes) throw const ModelTooLarge();
    if (thumbnail != null && (thumbnail.isEmpty || thumbnail.length > maxThumbnailBytes ||
        modelPhotoMime(thumbnail) != thumbnailType)) {
      throw const FormatException('Invalid model thumbnail');
    }
    await requireModelCategory(category);
    return _client.uploadFiles<ShopProduct>(
      '/seller/furniture',
      files: [
        ('file', glb, 'model.glb', 'model/gltf-binary'),
        if (thumbnail != null) ('thumbnail', thumbnail, 'photo.${modelPhotoExtension(thumbnailType)}', thumbnailType),
      ],
      fields: {
        'name_uz': name,
        'category': category,
        'placement': category == 'eshik' ? 'devor' : placement,
        if (category != 'eshik') 'room_type': ?roomType,
        'model_yaw': ?yaw?.toString(),
        'footprint_w': size.width.toString(),
        'footprint_d': size.depth.toString(),
        'height_cm': size.height.toString(),
        'price_uzs': ?priceUzs?.toString(),
        // Comma-separated in the multipart form; none = suits every style.
        if (styles.isNotEmpty) 'styles': styles.join(','),
      },
      fromJson: (j) => ShopProduct.fromJson(j as Map<String, dynamic>),
    );
  }

  Future<void> deleteProduct(String id) => _client.delete('/seller/furniture/$id');

  // --- Shop wallpapers -----------------------------------------------------

  Future<List<ShopWallpaper>> fetchWallpapers() => _client.get<List<ShopWallpaper>>(
        '/seller/wallpapers',
        fromJson: (j) => [
          for (final i in j as List<dynamic>) ShopWallpaper.fromJson(i as Map<String, dynamic>),
        ],
      );

  /// The free server-side cleanup of a (already straightened) photo: even
  /// light, less glare, edges that meet when tiled. Stores nothing; answers a
  /// JPEG. No paid AI is involved.
  Future<List<int>> cleanWallpaperPhoto(List<int> bytes) => _client.postFileForBytes(
        '/seller/wallpapers/clean',
        field: 'file',
        bytes: bytes,
        filename: 'wallpaper.jpg',
        contentType: 'image/jpeg',
      );

  /// The server's suggested «Yorqinlik» for [bytes], the picture exactly as
  /// the upload will send it (1.0–1.6, never darker). Nothing is stored.
  /// [wallpaperId]: the wallpaper a new photo is for, when editing.
  Future<double> autoWallpaperBrightness(List<int> bytes,
      {String contentType = 'image/jpeg', String? wallpaperId}) async {
    final j = await _client.uploadFiles<Map<String, dynamic>>(
      '/seller/wallpapers/auto-brightness',
      files: [('image', bytes, contentType == 'image/png' ? 'wallpaper.png' : 'wallpaper.jpg', contentType)],
      fields: {'wallpaper_id': ?wallpaperId},
      fromJson: (j) => j as Map<String, dynamic>,
    );
    return (j['brightness'] as num).toDouble();
  }

  /// [originalBytes] is the photo a cleaned [bytes] was made from; the server
  /// keeps it beside the wallpaper.
  Future<ShopWallpaper> addWallpaper({
    required List<int> bytes,
    required String filename,
    required String contentType,
    required String name,
    required int priceUzs,
    required double widthCm,
    required double totalLengthM,
    double? rapportCm,
    List<int>? originalBytes,
    String originalContentType = 'image/jpeg',
    double? brightness,
    WallpaperBrightnessMode? brightnessMode,
  }) =>
      _client.uploadFiles<ShopWallpaper>(
        '/seller/wallpapers',
        files: [
          ('file', bytes, filename, contentType),
          if (originalBytes != null) ('original', originalBytes, originalContentType == 'image/png' ? 'original.png' : 'original.jpg', originalContentType),
        ],
        fields: {
          'name': name,
          'price_uzs': priceUzs.toString(),
          'width_cm': widthCm.toString(),
          'total_length_m': totalLengthM.toString(),
          'rapport_cm': ?rapportCm?.toString(),
          if (brightness != null) 'brightness': brightnessField(brightness),
          'brightness_mode': ?brightnessMode?.wire,
        },
        fromJson: (j) => ShopWallpaper.fromJson(j as Map<String, dynamic>),
      );

  /// Changes only what is passed; the image is replaced only when [bytes] is
  /// given (the server refuses that on an approved wallpaper).
  Future<ShopWallpaper> updateWallpaper(
    String id, {
    List<int>? bytes,
    String? filename,
    String? contentType,
    String? name,
    int? priceUzs,
    double? widthCm,
    double? totalLengthM,
    double? rapportCm,
    List<int>? originalBytes,
    String originalContentType = 'image/jpeg',
    double? brightness,
    WallpaperBrightnessMode? brightnessMode,
  }) =>
      _client.uploadFiles<ShopWallpaper>(
        '/seller/wallpapers/$id',
        method: 'PATCH',
        files: [
          if (bytes != null) ('file', bytes, filename ?? 'wallpaper.jpg', contentType ?? 'image/jpeg'),
          if (bytes != null && originalBytes != null) ('original', originalBytes, originalContentType == 'image/png' ? 'original.png' : 'original.jpg', originalContentType),
        ],
        fields: {
          'name': ?name,
          'price_uzs': ?priceUzs?.toString(),
          'width_cm': ?widthCm?.toString(),
          'total_length_m': ?totalLengthM?.toString(),
          'rapport_cm': ?rapportCm?.toString(),
          // «auto» goes back to the server's suggestion (never with brightness);
          // «manual» alone marks the current value manual without a rewrite.
          if (brightness != null && brightnessMode != WallpaperBrightnessMode.auto)
            'brightness': brightnessField(brightness),
          'brightness_mode': ?brightnessMode?.wire,
        },
        fromJson: (j) => ShopWallpaper.fromJson(j as Map<String, dynamic>),
      );

  Future<void> deleteWallpaper(String id) => _client.delete('/seller/wallpapers/$id');

  // --- Usta ---------------------------------------------------------------

  Future<UstaProfile?> fetchUsta() => _client.get<UstaProfile?>(
        '/usta/profile',
        fromJson: (j) => j == null ? null : UstaProfile.fromJson(j as Map<String, dynamic>),
      );

  Future<UstaProfile> applyUsta({
    required String name,
    required UstaTrade trade,
    required String phone,
    String? district,
    String? telegram,
    int? priceMin,
    int? priceMax,
  }) =>
      _client.post<UstaProfile>(
        '/usta/profile',
        data: {
          'name': name,
          'category': trade.wire,
          'phone': phone,
          'district': ?_blankToNull(district),
          'telegram': ?_blankToNull(telegram),
          'price_min': ?priceMin,
          'price_max': ?priceMax,
        },
        fromJson: (j) => UstaProfile.fromJson(j as Map<String, dynamic>),
      );

  /// Changes only what is passed. [point] is the usta's place on the map; the
  /// API takes its latitude and longitude only together.
  Future<UstaProfile> updateUsta({
    String? name,
    UstaTrade? trade,
    String? district,
    String? phone,
    String? telegram,
    int? priceMin,
    int? priceMax,
    LatLng? point,
  }) =>
      _client.patch<UstaProfile>(
        '/usta/profile',
        data: {
          'name': ?_blankToNull(name),
          'category': ?trade?.wire,
          'district': ?district,
          'phone': ?_blankToNull(phone),
          'telegram': ?telegram,
          'price_min': ?priceMin,
          'price_max': ?priceMax,
          'lat': ?point?.latitude,
          'lng': ?point?.longitude,
        },
        fromJson: (j) => UstaProfile.fromJson(j as Map<String, dynamic>),
      );

  /// A customer's request to an usta (`POST /leads`). The server attaches the
  /// room's latest estimate as the request's snapshot, so [roomId] is only sent
  /// when it is a saved room's id. [contactPhone] is the number the usta calls
  /// back; their inbox shows it ahead of the account's own phone.
  Future<void> sendLead(
    String ustaId, {
    String? roomId,
    String? message,
    String? contactPhone,
  }) => _client.post<void>(
        '/leads',
        data: {
          'usta_id': ustaId,
          'room_id': ?roomId,
          'message': ?_blankToNull(message),
          'contact_phone': ?_blankToNull(contactPhone),
        },
        fromJson: (_) {},
      );

  // --- Usta portfolio ------------------------------------------------------

  Future<List<PortfolioItem>> fetchPortfolio() => _client.get<List<PortfolioItem>>(
        '/usta/portfolio',
        fromJson: (j) => [for (final i in j as List<dynamic>) PortfolioItem.fromJson(i as Map<String, dynamic>)],
      );

  /// Public portfolio of any usta, for the customer-facing profile.
  Future<List<PortfolioItem>> fetchUstaPortfolio(String ustaId) => _client.get<List<PortfolioItem>>(
        '/ustalar/$ustaId/portfolio',
        fromJson: (j) => [for (final i in j as List<dynamic>) PortfolioItem.fromJson(i as Map<String, dynamic>)],
      );

  Future<PortfolioItem> addPortfolioItem(
    List<int> bytes,
    String filename,
    String contentType, {
    String? caption,
  }) =>
      _client.uploadFile<PortfolioItem>(
        '/usta/portfolio',
        bytes: bytes,
        filename: filename,
        contentType: contentType,
        fields: {'caption': ?_blankToNull(caption)},
        fromJson: (j) => PortfolioItem.fromJson(j as Map<String, dynamic>),
      );

  Future<void> deletePortfolioItem(String id) => _client.delete('/usta/portfolio/$id');

  Future<List<UstaLead>> fetchLeads() => _client.get<List<UstaLead>>(
        '/usta/leads',
        fromJson: (j) => [for (final i in j as List<dynamic>) UstaLead.fromJson(i as Map<String, dynamic>)],
      );

  Future<UstaLead> setLeadStatus(String id, LeadStatus status) => _client.patch<UstaLead>(
        '/usta/leads/$id',
        data: {'status': status.wire},
        fromJson: (j) => UstaLead.fromJson(j as Map<String, dynamic>),
      );

  Future<List<ShopInquiry>> fetchInquiries() => _client.get<List<ShopInquiry>>(
        '/seller/inquiries',
        fromJson: (j) => [for (final i in j as List<dynamic>) ShopInquiry.fromJson(i as Map<String, dynamic>)],
      );

  Future<ShopInquiry> setInquiryStatus(String id, LeadStatus status) => _client.patch<ShopInquiry>(
        '/seller/inquiries/$id',
        data: {'status': status.wire},
        fromJson: (j) => ShopInquiry.fromJson(j as Map<String, dynamic>),
      );

  Future<List<SellerOrder>> fetchSellerOrders() => _client.get<List<SellerOrder>>(
        '/seller/orders',
        fromJson: (j) => [for (final o in j as List<dynamic>) SellerOrder.fromJson(o as Map<String, dynamic>)],
      );

  /// Moves an order to [status]; the server accepts only the next stage.
  Future<SellerOrder> advanceSellerOrder(String id, SellerOrderStage status) => _client.patch<SellerOrder>(
        '/seller/orders/$id/status',
        data: {'status': status.wire},
        fromJson: (j) => SellerOrder.fromJson(j as Map<String, dynamic>),
      );

  Future<SellerStats> fetchStats() => _client.get<SellerStats>(
        '/seller/stats',
        fromJson: (j) => SellerStats.fromJson(j as Map<String, dynamic>),
      );

  Future<UstaProfile> resubmitUsta() => _client.post<UstaProfile>(
        '/usta/profile/resubmit',
        data: const <String, dynamic>{},
        fromJson: (j) => UstaProfile.fromJson(j as Map<String, dynamic>),
      );
}

String? _blankToNull(String? s) {
  final t = s?.trim();
  return (t == null || t.isEmpty) ? null : t;
}

/// The server keeps six decimals (about 10 cm); sending more only adds noise.
double _round6(double v) => double.parse(v.toStringAsFixed(6));
