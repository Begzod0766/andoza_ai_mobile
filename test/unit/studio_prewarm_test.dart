import 'package:flutter_test/flutter_test.dart';
import 'package:tamir_uy_mobile_flutter/config/app_config.dart';
import 'package:tamir_uy_mobile_flutter/screens/studio/studio_prewarm.dart';
import 'package:tamir_uy_mobile_flutter/screens/studio/studio_session.dart';
import 'package:webview_flutter_platform_interface/webview_flutter_platform_interface.dart';

final _loads = <Uri>[];

class _FakeController extends PlatformWebViewController {
  _FakeController(super.params) : super.implementation();

  @override
  Future<void> loadRequest(LoadRequestParams params) async => _loads.add(params.uri);

  @override
  Future<void> setPlatformNavigationDelegate(PlatformNavigationDelegate handler) async {}
}

class _FakeDelegate extends PlatformNavigationDelegate {
  _FakeDelegate(super.params) : super.implementation();

  @override
  Future<void> setOnPageFinished(PageEventCallback onPageFinished) async {}

  @override
  Future<void> setOnWebResourceError(WebResourceErrorCallback onWebResourceError) async {}
}

class _FakePlatform extends WebViewPlatform {
  @override
  PlatformWebViewController createPlatformWebViewController(
    PlatformWebViewControllerCreationParams params,
  ) =>
      _FakeController(params);

  @override
  PlatformNavigationDelegate createPlatformNavigationDelegate(
    PlatformNavigationDelegateCreationParams params,
  ) =>
      _FakeDelegate(params);
}

void main() {
  setUp(() {
    StudioPrewarm.reset();
    _loads.clear();
  });

  test('does nothing without a WebView platform (widget tests)', () {
    StudioPrewarm.run(delay: Duration.zero);
    expect(StudioPrewarm.started, isFalse);
  });

  test('loads the tiny bootstrap file once per app run, after the delay', () async {
    WebViewPlatform.instance = _FakePlatform();
    StudioPrewarm.run(delay: const Duration(milliseconds: 10));
    StudioPrewarm.run(delay: const Duration(milliseconds: 10));
    expect(_loads, isEmpty, reason: 'nothing before the delay');
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(_loads, [studioBootstrapUri(AppConfig.studioBaseUrl)]);
    StudioPrewarm.run(delay: Duration.zero);
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(_loads, hasLength(1));
  });
}
