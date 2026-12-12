import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../config/app_config.dart';
import 'studio_session.dart';

/// Warms the WebView engine and the studio connection once per app run.
///
/// The first Studio open after launch paid for starting WebKit's processes
/// (cookie store included: the seed waited ~1.2 s for it), DNS and TLS before
/// the page could even be asked for (2026-12-10). Home calls [run]: a hidden
/// WebView loads the 722-byte bootstrap file, so all of that is done by the
/// time the user taps a room, and is dropped right after (no page is kept in
/// memory). It carries no cookies and runs no app script.
class StudioPrewarm {
  StudioPrewarm._();

  static bool _started = false;
  static WebViewController? _warm;

  /// Whether [run] has started a warm-up in this app run.
  static bool get started => _started;

  @visibleForTesting
  static void reset() {
    _started = false;
    _warm = null;
  }

  /// Starts the warm-up after [delay], once per app run. Does nothing where
  /// no WebView platform is set (widget tests).
  static void run({
    Duration delay = const Duration(seconds: 1),
    WebViewController Function()? create,
  }) {
    if (_started) return;
    if (create == null && WebViewPlatform.instance == null) return;
    _started = true;
    Timer(delay, () {
      try {
        final controller = (create ?? WebViewController.new)();
        _warm = controller;
        controller
          ..setNavigationDelegate(NavigationDelegate(
            onPageFinished: (_) => _release(controller),
            onWebResourceError: (_) => _release(controller),
          ))
          ..loadRequest(studioBootstrapUri(AppConfig.studioBaseUrl))
              .catchError((_) => _release(controller));
        // Never hold it for long, whatever the network does.
        Timer(const Duration(seconds: 20), () => _release(controller));
        if (kDebugMode) debugPrint('StudioWebView: prewarm');
      } catch (_) {
        _warm = null;
      }
    });
  }

  static void _release(WebViewController controller) {
    if (identical(_warm, controller)) _warm = null;
  }
}
