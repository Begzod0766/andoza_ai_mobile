import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tamir_uy_mobile_flutter/models/user_model.dart';
import 'package:tamir_uy_mobile_flutter/providers/auth_provider.dart';
import 'package:tamir_uy_mobile_flutter/screens/studio/studio_session.dart';
import 'package:tamir_uy_mobile_flutter/services/secure_storage.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_platform_interface/webview_flutter_platform_interface.dart';

/// Records what the app does to the WebView's cookie store.
class _FakeCookies extends PlatformWebViewCookieManager {
  _FakeCookies()
      : super.implementation(
          const PlatformWebViewCookieManagerCreationParams(),
        );

  final calls = <String>[];

  @override
  Future<bool> clearCookies() async {
    calls.add('clear');
    return true;
  }

  @override
  Future<void> setCookie(WebViewCookie cookie) async {
    calls.add('set ${cookie.name}=${cookie.value} ${cookie.path}');
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _FakeCookies fake;
  late SecureStorageService storage;

  setUp(() {
    fake = _FakeCookies();
    storage = SecureStorageService();
  });

  Future<void> seed(String stateToken) => seedStudioCookies(
        AuthAuthenticated(user: const User(id: 'u1'), token: stateToken),
        storage,
        cookies: WebViewCookieManager.fromPlatform(fake),
      );

  // QA 2026-12-03 (J2): the WebView kept HttpOnly cookies the server had set
  // on its own refresh. WebKit does not let the app's (non-HttpOnly) cookie
  // replace an HttpOnly one that is not Secure — prod sets them without
  // Secure — so the app's new session never reached the page, and once that
  // old refresh cookie died (SECRET_KEY rotation) the Studio fell to /login.
  test('clears the old cookies before handing over the session', () async {
    FlutterSecureStorage.setMockInitialValues({
      'auth_token': 'access-2',
      'refresh_token': 'refresh-2',
    });
    await seed('access-2');
    expect(fake.calls.first, 'clear');
    expect(fake.calls.skip(1), [
      'set token=access-2 /',
      'set refresh_token=refresh-2 /api/v1/auth/refresh',
    ]);
  });

  // The auth state keeps the token from sign-in; the app's own silent refresh
  // only updates secure storage. Seeding the stale one sent the Studio an
  // expired access token.
  test('the access cookie is the stored token, not the one from sign-in',
      () async {
    FlutterSecureStorage.setMockInitialValues({
      'auth_token': 'access-after-refresh',
      'refresh_token': 'refresh-2',
    });
    await seed('access-from-sign-in');
    expect(fake.calls, contains('set token=access-after-refresh /'));
    expect(fake.calls.where((c) => c.contains('access-from-sign-in')), isEmpty);
  });

  test('falls back to the state token when storage has none', () async {
    FlutterSecureStorage.setMockInitialValues({});
    await seed('access-1');
    expect(fake.calls, ['clear', 'set token=access-1 /']);
  });
}
