import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tamir_uy_mobile_flutter/features/app_mode/app_mode.dart';
import 'package:tamir_uy_mobile_flutter/features/demo_videos/demo_videos.dart';
import 'package:tamir_uy_mobile_flutter/l10n/app_localizations.dart';
import 'package:tamir_uy_mobile_flutter/screens/onboarding/demo_video_player_screen.dart';
import 'package:tamir_uy_mobile_flutter/screens/onboarding/e8_tutorial_tour_screen.dart';
import 'package:video_player/video_player.dart';

/// Fails to load, like a phone with no internet.
class _FailingController extends VideoPlayerController {
  _FailingController(String url) : super.networkUrl(Uri.parse(url));

  @override
  Future<void> initialize() async => throw Exception('offline');

}

void main() {
  group('demoVideoUrl', () {
    test('follows the app language: uz, ru, and en falls back to ru', () {
      expect(
        demoVideoUrl(DemoVideoRole.user, const Locale('uz')),
        'https://andozaai.uz/media/demo-videos/light/user-uz-light.mp4',
      );
      expect(
        demoVideoUrl(DemoVideoRole.seller, const Locale('ru')),
        'https://andozaai.uz/media/demo-videos/light/seller-ru-light.mp4',
      );
      expect(
        demoVideoUrl(DemoVideoRole.usta, const Locale('en')),
        'https://andozaai.uz/media/demo-videos/light/usta-ru-light.mp4',
      );
    });

    test('full copy has no light suffix', () {
      expect(
        demoVideoUrl(DemoVideoRole.usta, const Locale('uz'), light: false),
        'https://andozaai.uz/media/demo-videos/usta-uz.mp4',
      );
    });
  });

  group('demoVideoOrder', () {
    test('the panel the user sees comes first', () {
      expect(demoVideoOrder(AppMode.buyer), [
        DemoVideoRole.user,
        DemoVideoRole.seller,
        DemoVideoRole.usta,
      ]);
      expect(demoVideoOrder(AppMode.seller), [
        DemoVideoRole.seller,
        DemoVideoRole.user,
        DemoVideoRole.usta,
      ]);
      expect(demoVideoOrder(AppMode.usta), [
        DemoVideoRole.usta,
        DemoVideoRole.user,
        DemoVideoRole.seller,
      ]);
    });
  });

  group('demo screen', () {
    late List<String> pushed;

    Future<void> pump(WidgetTester t, AppMode mode, Locale locale) async {
      t.view.physicalSize = const Size(800, 2400);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      pushed = [];
      final router = GoRouter(
        routes: [
          GoRoute(path: '/', builder: (_, _) => const E8TutorialTourScreen()),
          GoRoute(
            path: '/demo-video/:role',
            builder: (_, s) {
              pushed.add(s.pathParameters['role']!);
              return const Scaffold(body: Text('player'));
            },
          ),
        ],
      );
      await t.pumpWidget(
        ProviderScope(
          overrides: [appModeProvider.overrideWithValue(mode)],
          child: MaterialApp.router(
            routerConfig: router,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: locale,
          ),
        ),
      );
      await t.pumpAndSettle();
    }

    testWidgets('shows three role cards, seller first in seller mode', (
      t,
    ) async {
      await pump(t, AppMode.seller, const Locale('uz'));
      final cards = find.byType(DemoVideoCard);
      expect(cards, findsNWidgets(3));
      final roles = t
          .widgetList<DemoVideoCard>(cards)
          .map((c) => c.role)
          .toList();
      expect(roles, [
        DemoVideoRole.seller,
        DemoVideoRole.user,
        DemoVideoRole.usta,
      ]);
      final l10n = await AppLocalizations.delegate.load(const Locale('uz'));
      expect(find.text(l10n.demoVideoRoleUser), findsOneWidget);
      expect(find.text(l10n.demoVideoRoleSeller), findsOneWidget);
      expect(find.text(l10n.demoVideoRoleUsta), findsOneWidget);
    });

    testWidgets('tapping a card opens that role\'s player', (t) async {
      await pump(t, AppMode.buyer, const Locale('ru'));
      await t.tap(find.byKey(const ValueKey('demo-video-usta')));
      await t.pumpAndSettle();
      expect(pushed, ['usta']);
      expect(find.text('player'), findsOneWidget);
    });
  });

  group('player screen', () {
    testWidgets('plays the light copy in the app language; error has retry', (
      t,
    ) async {
      final urls = <String>[];
      VideoPlayerController factory(String url) {
        urls.add(url);
        return _FailingController(url);
      }

      await t.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('ru'),
          home: DemoVideoPlayerScreen(
            role: DemoVideoRole.seller,
            controllerFactory: factory,
          ),
        ),
      );
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await t.pumpAndSettle();
      expect(urls, [
        'https://andozaai.uz/media/demo-videos/light/seller-ru-light.mp4',
      ]);
      final l10n = await AppLocalizations.delegate.load(const Locale('ru'));
      expect(find.text(l10n.demoVideoError), findsOneWidget);
      await t.tap(find.text(l10n.actionRetry));
      await t.pumpAndSettle();
      expect(urls, hasLength(2));
      expect(find.byKey(const ValueKey('demo-video-close')), findsOneWidget);
    });

    test('role parses from the route parameter', () {
      expect(DemoVideoRole.fromName('seller'), DemoVideoRole.seller);
      expect(DemoVideoRole.fromName('nope'), isNull);
    });
  });
}
