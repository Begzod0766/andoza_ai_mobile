/// Back over a Studio overlay closes the overlay, not the Studio.
///
/// Inside the Studio, «Рассчитать» opens the estimate as an overlay on the
/// same URL plus `?smeta=1`, and web history back closes it (andoza_ai#579).
/// Only that case goes back in the WebView: a general `canGoBack` would also
/// step back from the 3D page into the bootstrap page or the previous room.
library;

import 'package:webview_flutter/webview_flutter.dart';

/// What [closeStudioOverlayOnBack] needs of the WebView.
abstract interface class StudioHistory {
  Future<String?> currentUrl();
  Future<bool> canGoBack();
  Future<void> goBack();
}

/// [StudioHistory] over a real [WebViewController].
class WebViewStudioHistory implements StudioHistory {
  WebViewStudioHistory(this.controller);

  final WebViewController controller;

  @override
  Future<String?> currentUrl() => controller.currentUrl();

  @override
  Future<bool> canGoBack() => controller.canGoBack();

  @override
  Future<void> goBack() => controller.goBack();
}

/// True when [url] is a Studio page with the estimate overlay open.
bool studioOverlayOpen(String? url) {
  final uri = Uri.tryParse(url ?? '');
  if (uri == null || !uri.path.startsWith('/studio')) return false;
  return uri.queryParameters['smeta'] == '1';
}

/// Closes the estimate overlay with a web history back, if one is open and
/// the WebView has an entry to go back to. True when it did: the Studio stays.
Future<bool> closeStudioOverlayOnBack(StudioHistory history) async {
  if (!studioOverlayOpen(await history.currentUrl())) return false;
  if (!await history.canGoBack()) return false;
  await history.goBack();
  return true;
}
