import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';
import 'package:webview_flutter_wkwebview/webview_flutter_wkwebview.dart';

import '../../models/user_model.dart';
import 'studio_session.dart';

/// Opening a studio WebView in one navigation.
///
/// The web app's route guard reads the `uy-tamir-auth` localStorage flag as
/// the page starts. The app used to own the origin first with a static
/// bootstrap page, write the flag with `runJavaScript`, and only then load
/// the studio: a whole extra navigation on the way in (cold: ~5.5 s to the
/// bootstrap page and 1 s more before the studio request, 2026-12-10). Now a
/// document-start script ([studioAuthSeedUserScript]) writes the flag before
/// the page's own scripts run, and the studio URL loads straight away. The
/// cookies already go through the native cookie store.

/// The native side (`AppDelegate.swift`, `StudioWebViewScriptChannel.kt`).
const studioWebViewChannel = MethodChannel('andoza/studio_webview');

/// Once per WebView tab, so a reload or a later re-seed (the guest sign-up
/// in studio_auth_gate.dart writes a new user) is not overwritten.
const _seededKey = 'andoza-app-auth-seeded';

/// A document-start script that writes the auth flag on [studioBaseUrl]'s
/// host only, once per tab (sessionStorage), and never throws into the page.
String studioAuthSeedUserScript(User user, String studioBaseUrl) {
  final host = Uri.parse(studioBaseUrl).host;
  return '(function(){try{'
      'if(location.hostname!==${jsonEncode(host)})return;'
      "if(sessionStorage.getItem('$_seededKey'))return;"
      '${studioAuthSeedJs(user)}'
      "sessionStorage.setItem('$_seededKey','1');"
      '}catch(e){}})();';
}

/// `scheme://host[:port]` of [baseUrl] (default port left out): the origin
/// rule Android's document-start scripts take.
String studioOrigin(String baseUrl) => Uri.parse(baseUrl).origin;

/// The native id of [controller]'s WebView, or null off iOS/Android.
int? studioWebViewId(WebViewController controller) {
  final platform = controller.platform;
  if (platform is WebKitWebViewController) return platform.webViewIdentifier;
  if (platform is AndroidWebViewController) return platform.webViewIdentifier;
  return null;
}

/// Adds [source] as a document-start script to the WebView [webViewId] for
/// [origin]. False when it could not (no id, an old Android WebView, no
/// native side): the caller then opens through the bootstrap page.
Future<bool> addStudioDocumentStartScript(
  int? webViewId,
  String source, {
  required String origin,
  MethodChannel channel = studioWebViewChannel,
}) async {
  if (webViewId == null) return false;
  try {
    final added = await channel.invokeMethod<bool>('addDocumentStartScript', {
      'webViewId': webViewId,
      'source': source,
      'origin': origin,
    });
    return added ?? false;
  } on PlatformException {
    return false;
  } on MissingPluginException {
    return false;
  }
}

/// Seeds the studio session for a new WebView and returns the first URL to
/// load: [targetUrl] itself when the auth flag went in as a document-start
/// script, else the bootstrap page (the caller then writes the flag on its
/// `onPageFinished` and loads [targetUrl], as before). The cookies and the
/// script go in at the same time.
Future<Uri> prepareStudioFirstLoad({
  required int? webViewId,
  required User user,
  required Future<void> Function() seedCookies,
  required String targetUrl,
  required String baseUrl,
  Future<bool> Function(int? webViewId, String source, {required String origin})
      addScript = addStudioDocumentStartScript,
}) async {
  final added = await Future.wait([
    seedCookies().then((_) => true),
    addScript(
      webViewId,
      studioAuthSeedUserScript(user, baseUrl),
      origin: studioOrigin(baseUrl),
    ),
  ]);
  final direct = added[1];
  if (kDebugMode) {
    debugPrint('StudioWebView: first load ${direct ? 'direct' : 'via bootstrap'}');
  }
  return direct ? Uri.parse(targetUrl) : studioBootstrapUri(baseUrl);
}
