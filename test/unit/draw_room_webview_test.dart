import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tamir_uy_mobile_flutter/config/router.dart';
import 'package:tamir_uy_mobile_flutter/screens/studio/haptic_bridge.dart';
import 'package:tamir_uy_mobile_flutter/screens/studio/studio_webview_screen.dart';

GoRoute? _find(List<RouteBase> routes, String path) {
  for (final r in routes) {
    if (r is GoRoute && r.path == path) return r;
    final hit = _find(r.routes, path);
    if (hit != null) return hit;
  }
  return null;
}

class _FakeContext extends Fake implements BuildContext {}

class _FakeState extends Fake implements GoRouterState {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('/setup/draw', () {
    test('opens the web drawer full-screen on the root navigator', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final router = container.read(routerProvider);
      final route = _find(router.configuration.routes, '/setup/draw');
      expect(route, isNotNull);
      expect(
        route!.parentNavigatorKey,
        same(router.configuration.navigatorKey),
      );
      final page = route.builder!(_FakeContext(), _FakeState());
      expect(page, isA<StudioWebViewScreen>());
      expect((page as StudioWebViewScreen).path, '/scan/draw');
    });

    test('the page URL carries the app flag and language', () {
      expect(
        studioPageUrl('https://andozaai.uz', drawRoomPath, language: 'uz'),
        'https://andozaai.uz/scan/draw?app=1&lang=uz',
      );
    });
  });

  group('studioHasLeft', () {
    const base = 'https://andozaai.uz';

    test('the Studio, its tabs and its smeta are always inside', () {
      for (final drawFlow in [false, true]) {
        expect(studioHasLeft('$base/studio/r1', drawFlow: drawFlow), isFalse);
        expect(
          studioHasLeft('$base/studio/r1/mebelirovka', drawFlow: drawFlow),
          isFalse,
        );
        expect(studioHasLeft('$base/smeta/r1', drawFlow: drawFlow), isFalse);
      }
    });

    test('the drawer and the wizard after it are inside the draw flow', () {
      expect(studioHasLeft('$base/scan/draw?app=1', drawFlow: true), isFalse);
      expect(studioHasLeft('$base/wizard?from=draw', drawFlow: true), isFalse);
    });

    test('a plain Studio never hosts the drawer or the wizard', () {
      expect(studioHasLeft('$base/scan/draw'), isTrue);
      expect(studioHasLeft('$base/wizard?from=draw'), isTrue);
    });

    test('the wizard without from=draw, and other pages, leave', () {
      expect(studioHasLeft('$base/wizard', drawFlow: true), isTrue);
      expect(studioHasLeft('$base/wizard?from=scan', drawFlow: true), isTrue);
      for (final page in ['/projects', '/login', '/', '/scan/lidar']) {
        expect(studioHasLeft('$base$page', drawFlow: true), isTrue, reason: page);
      }
    });

    test("the drawer's exit entry is a leave", () {
      expect(studioHasLeft('$base$drawExitPath', drawFlow: true), isTrue);
      expect(drawExitArmJs, contains("'$drawExitPath'"));
    });

    test('no URL is not a leave', () {
      expect(studioHasLeft(null, drawFlow: true), isFalse);
      expect(studioHasLeft('', drawFlow: true), isFalse);
    });
  });

  test('roomIdOfPagePath finds the room the flow ends in', () {
    expect(roomIdOfPagePath('/studio/r9'), 'r9');
    expect(roomIdOfPagePath('/studio/r9/elektr'), 'r9');
    expect(roomIdOfPagePath('/smeta/r9'), 'r9');
    expect(roomIdOfPagePath('/scan/draw'), isNull);
    expect(roomIdOfPagePath('/wizard'), isNull);
  });

  test('the draw flow goes Home once its room is saved', () {
    expect(leavesDrawFlowHome(drawRoomPath, 'r9'), isTrue);
    expect(leavesDrawFlowHome(drawRoomPath, null), isFalse);
    expect(leavesDrawFlowHome('/studio/r9', 'r9'), isFalse);
  });

  group('AndozaHaptic', () {
    late List<Object?> played;

    setUp(() {
      played = [];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, (call) async {
            if (call.method == 'HapticFeedback.vibrate') {
              played.add(call.arguments);
            }
            return null;
          });
    });

    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, null);
    });

    test('the channel name matches the web drawer', () {
      expect(hapticChannel, 'AndozaHaptic');
    });

    test('each kind plays its own buzz', () async {
      await playWebHaptic('snap');
      await playWebHaptic('wall');
      await playWebHaptic('close');
      await playWebHaptic('reject');
      expect(played, [
        'HapticFeedbackType.selectionClick',
        'HapticFeedbackType.lightImpact',
        'HapticFeedbackType.mediumImpact',
        'HapticFeedbackType.heavyImpact',
      ]);
    });

    test('unknown messages are ignored', () async {
      await playWebHaptic('');
      await playWebHaptic('boom');
      await playWebHaptic('{"kind":"snap"}');
      expect(played, isEmpty);
    });
  });
}
