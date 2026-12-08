import '../config/app_config.dart';

/// The catalog image to show for a material, or null when there is none worth
/// showing.
///
/// - The backend stores uploaded/demo pictures as host-less paths
///   (`/media/materials/...`); those are resolved against the backend origin
///   [baseUrl] (`API_BASE_URL`), e.g. `https://andozaai.uz/media/...`.
/// - The seed catalog points every material at `picsum.photos`, which serves
///   random stock photos (a cloud for "Laminat", a railway for tiles); until
///   real product pictures exist those are hidden and the screens fall back to
///   their neutral image placeholder.
/// - Anything else without a host (`media/x.webp`, free text) is no picture.
String? catalogImageUrl(String? raw, {String baseUrl = AppConfig.apiBaseUrl}) {
  var url = raw?.trim();
  if (url == null || url.isEmpty) return null;
  if (url.startsWith('/') && !url.startsWith('//')) {
    final origin = baseUrl.trim().replaceFirst(RegExp(r'/+$'), '');
    if (origin.isEmpty) return null;
    url = '$origin$url';
  }
  final host = Uri.tryParse(url)?.host.toLowerCase();
  if (host == null || host.isEmpty) return null;
  if (host == 'picsum.photos' || host.endsWith('.picsum.photos')) return null;
  return url;
}
