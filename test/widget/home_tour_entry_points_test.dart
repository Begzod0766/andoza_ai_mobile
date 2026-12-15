import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tamir_uy_mobile_flutter/features/tour/home_tour_launcher.dart';
import 'package:tamir_uy_mobile_flutter/l10n/app_localizations.dart';
import 'package:tamir_uy_mobile_flutter/models/business_profile.dart';
import 'package:tamir_uy_mobile_flutter/providers/auth_provider.dart';
import 'package:tamir_uy_mobile_flutter/providers/business_provider.dart';
import 'package:tamir_uy_mobile_flutter/providers/orders_provider.dart';
import 'package:tamir_uy_mobile_flutter/screens/home/home_empty_screen.dart';
import 'package:tamir_uy_mobile_flutter/screens/home/home_with_projects_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tamir_uy_mobile_flutter/features/tour/home_tour_store.dart';
import 'package:tamir_uy_mobile_flutter/screens/profile/e4_profile_settings_screen.dart';

late ProviderContainer _container;
late GoRouter _router;

Future<void> _pump(WidgetTester t, String initial, Map<String, Widget> pages,
    {List<ProjectItem> projects = const []}) async {
  t.view.physicalSize = const Size(800, 1600);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  _router = GoRouter(
    initialLocation: initial,
    routes: [
      for (final e in pages.entries) GoRoute(path: e.key, builder: (_, _) => e.value),
    ],
  );
  _container = ProviderContainer(overrides: [
    projectsProvider.overrideWithValue(AsyncData(projects)),
    currentUserProvider.overrideWith((ref) async => null),
    serverOrdersProvider.overrideWith((ref) async => []),
    accountRolesProvider.overrideWith((ref) async => const AccountRoles()),
  ]);
  addTearDown(_container.dispose);
  await t.pumpWidget(
    UncontrolledProviderScope(
      container: _container,
      child: MaterialApp.router(
        routerConfig: _router,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('uz'),
      ),
    ),
  );
  await t.pump();
}

AppLocalizations _l(WidgetTester t) => AppLocalizations.of(t.element(find.byType(Scaffold).first))!;

void main() {
  testWidgets('profile help row goes home and requests the tour', (t) async {
    await _pump(t, '/profile', {
      '/': const Scaffold(body: Text('HOME')),
      '/profile': const E4ProfileSettingsScreen(),
      '/onboarding/e8': const Scaffold(body: Text('E8')),
    });
    final help = find.text(_l(t).profileMenuHelp);
    await t.ensureVisible(help);
    await t.tap(help);
    await t.pump();
    await t.pump();
    expect(find.text('HOME'), findsOneWidget);
    expect(find.text('E8'), findsNothing);
    expect(_container.read(homeTourRequestProvider), 1);
  });

  // Owner 2026-12-15: the three story circles («Qanday ishlaydi?», «Demo
  // qo'llanma», «Demo») went; a video button next to «?» opens the guide
  // videos, with and without projects. «?» still starts the tour.
  for (final withProjects in [false, true]) {
    final state = withProjects ? 'with projects' : 'empty';
    testWidgets('$state home: video button next to «?» opens the guide videos', (t) async {
      SharedPreferences.setMockInitialValues({homeTourDoneKey: true});
      await _pump(
        t,
        '/',
        {
          '/': const Scaffold(body: HomeWithProjectsScreen()),
          '/onboarding/e8': const Scaffold(body: Text('E8')),
        },
        projects: [
          if (withProjects)
            ProjectItem(
              id: 'p-1',
              name: 'Mening loyiham',
              location: 'Chilonzor',
              roomCount: 1,
              createdAt: DateTime(2026, 1, 1),
            ),
        ],
      );
      final l = _l(t);
      for (final story in ['Qanday ishlaydi?', "Demo qo'llanma", 'Demo']) {
        expect(find.text(story), findsNothing, reason: story);
      }

      final help = find.byTooltip(l.tourHelpTooltip);
      final video = find.byTooltip(l.demoVideoSectionTitle);
      expect(help, findsOneWidget);
      expect(video, findsOneWidget);
      // Side by side on one line.
      expect(t.getCenter(video).dy, closeTo(t.getCenter(help).dy, 1));
      expect((t.getCenter(video).dx - t.getCenter(help).dx).abs(), lessThan(80));

      await t.tap(help);
      await t.pump();
      expect(_container.read(homeTourRequestProvider), 1);

      await t.tap(video);
      for (var i = 0; i < 4; i++) {
        await t.pump(const Duration(milliseconds: 300));
      }
      expect(find.text('E8'), findsOneWidget);
    });
  }

  testWidgets('help row: the freshly mounted home launcher replays the tour', (t) async {
    SharedPreferences.setMockInitialValues({homeTourDoneKey: true});
    await _pump(t, '/profile', {
      '/': const Scaffold(body: HomeWithProjectsScreen()),
      '/profile': const E4ProfileSettingsScreen(),
    });
    final help = find.text(_l(t).profileMenuHelp);
    await t.ensureVisible(help);
    await t.tap(help);
    for (var i = 0; i < 6; i++) {
      await t.pump(const Duration(milliseconds: 500));
    }
    expect(find.text(_l(t).tourSkip), findsOneWidget);
  });
}
