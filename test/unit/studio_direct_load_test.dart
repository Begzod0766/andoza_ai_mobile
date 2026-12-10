import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tamir_uy_mobile_flutter/models/user_model.dart';
import 'package:tamir_uy_mobile_flutter/screens/studio/studio_direct_load.dart';
import 'package:tamir_uy_mobile_flutter/screens/studio/studio_session.dart';

const _user = User(id: 'u1', phone: '+998901234567', name: 'Ali');
const _guest = User(id: 'g1', isGuest: true);
const _base = 'https://andozaai.uz';
const _target = 'https://andozaai.uz/studio/r1?app=1&lang=uz';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('studioAuthSeedUserScript', () {
    test('writes the same auth flag as the bootstrap seed', () {
      final js = studioAuthSeedUserScript(_user, _base);
      expect(js, contains("localStorage.setItem('uy-tamir-auth'"));
      expect(js, contains(r'\"id\":\"u1\"'));
      expect(js, contains(r'\"isAuthenticated\":true'));
    });

    test('keeps guest mode: the flag says is_guest', () {
      expect(studioAuthSeedUserScript(_guest, _base), contains(r'\"is_guest\":true'));
    });

    test('runs on the studio host only', () {
      expect(
        studioAuthSeedUserScript(_user, 'http://127.0.0.1:5173'),
        contains('location.hostname!=="127.0.0.1"'),
      );
      expect(studioAuthSeedUserScript(_user, _base), contains('location.hostname!=="andozaai.uz"'));
    });

    // A reload, or the guest sign-up re-seed (studio_auth_gate.dart), must
    // not be overwritten by the first user's flag.
    test('writes once per WebView tab', () {
      final js = studioAuthSeedUserScript(_user, _base);
      final guard = js.indexOf('sessionStorage.getItem');
      final write = js.indexOf('localStorage.setItem');
      expect(guard, greaterThan(-1));
      expect(guard, lessThan(write));
      expect(js, contains('sessionStorage.setItem'));
    });

    test('never throws into the page and carries no token', () {
      final js = studioAuthSeedUserScript(_user, _base);
      expect(js, startsWith('(function(){try{'));
      expect(js, endsWith('}catch(e){}})();'));
      expect(js.toLowerCase(), isNot(contains('token')));
    });
  });

  test('studioOrigin drops the path and the default port', () {
    expect(studioOrigin('https://andozaai.uz'), 'https://andozaai.uz');
    expect(studioOrigin('https://andozaai.uz/'), 'https://andozaai.uz');
    expect(studioOrigin('http://10.0.2.2:5173'), 'http://10.0.2.2:5173');
  });

  group('addStudioDocumentStartScript', () {
    const channel = MethodChannel('test/studio_webview');
    final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

    tearDown(() => messenger.setMockMethodCallHandler(channel, null));

    test('sends the WebView id, script and origin to the native side', () async {
      MethodCall? call;
      messenger.setMockMethodCallHandler(channel, (c) async {
        call = c;
        return true;
      });
      final added = await addStudioDocumentStartScript(
        7,
        'js',
        origin: _base,
        channel: channel,
      );
      expect(added, isTrue);
      expect(call?.method, 'addDocumentStartScript');
      expect(call?.arguments, {'webViewId': 7, 'source': 'js', 'origin': _base});
    });

    test('false without a WebView id (no native WebView)', () async {
      expect(
        await addStudioDocumentStartScript(null, 'js', origin: _base, channel: channel),
        isFalse,
      );
    });

    test('false when the native side refuses or is missing', () async {
      messenger.setMockMethodCallHandler(channel, (c) async => false);
      expect(
        await addStudioDocumentStartScript(1, 'js', origin: _base, channel: channel),
        isFalse,
      );
      messenger.setMockMethodCallHandler(
        channel,
        (c) async => throw PlatformException(code: 'x'),
      );
      expect(
        await addStudioDocumentStartScript(1, 'js', origin: _base, channel: channel),
        isFalse,
      );
      messenger.setMockMethodCallHandler(channel, null);
      expect(
        await addStudioDocumentStartScript(1, 'js', origin: _base, channel: channel),
        isFalse,
      );
    });
  });

  group('prepareStudioFirstLoad', () {
    test('loads the studio straight away once the script is in', () async {
      final calls = <String>[];
      final first = await prepareStudioFirstLoad(
        webViewId: 3,
        user: _user,
        seedCookies: () async => calls.add('cookies'),
        targetUrl: _target,
        baseUrl: _base,
        addScript: (id, source, {required origin}) async {
          calls.add('script $id $origin');
          return true;
        },
      );
      expect(first, Uri.parse(_target));
      expect(calls, containsAll(['cookies', 'script 3 $_base']));
    });

    test('falls back to the bootstrap page when it is not', () async {
      var cookies = false;
      final first = await prepareStudioFirstLoad(
        webViewId: null,
        user: _guest,
        seedCookies: () async => cookies = true,
        targetUrl: _target,
        baseUrl: _base,
        addScript: (id, source, {required origin}) async => false,
      );
      expect(first, studioBootstrapUri(_base));
      expect(cookies, isTrue);
    });

    test('waits for the cookies before the first load', () async {
      var cookiesDone = false;
      final first = prepareStudioFirstLoad(
        webViewId: 1,
        user: _user,
        seedCookies: () async {
          await Future<void>.delayed(const Duration(milliseconds: 20));
          cookiesDone = true;
        },
        targetUrl: _target,
        baseUrl: _base,
        addScript: (id, source, {required origin}) async => true,
      );
      await first;
      expect(cookiesDone, isTrue);
    });
  });
}
