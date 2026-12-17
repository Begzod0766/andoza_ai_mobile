import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tamir_uy_mobile_flutter/features/app_update/app_update.dart';
import 'package:tamir_uy_mobile_flutter/features/app_update/app_update_widgets.dart';
import 'package:tamir_uy_mobile_flutter/features/tour/startup_dialogs.dart';

import '../support/localized_pump.dart';

class _FakePlay implements PlayUpdater {
  _FakePlay(this.info, {this.flexibleOk = true});

  PlayUpdateInfo info;
  final bool flexibleOk;
  int immediateCalls = 0;
  int flexibleCalls = 0;
  int completeCalls = 0;
  bool throwOnCheck = false;

  @override
  Future<PlayUpdateInfo> check() async {
    if (throwOnCheck) throw Exception('not installed from Play');
    return info;
  }

  @override
  Future<bool> performImmediate() async {
    immediateCalls++;
    return false; // the user backed out of Play's screen
  }

  @override
  Future<bool> startFlexible() async {
    flexibleCalls++;
    return flexibleOk;
  }

  @override
  Future<void> completeFlexible() async => completeCalls++;
}

class _Harness {
  final opened = <UpdatePlatform>[];
}

void main() {
  Future<(ProviderContainer, _Harness)> pump(
    WidgetTester tester, {
    required UpdatePlatform platform,
    String installed = '1.0.9',
    Future<UpdatePolicy?> Function()? policy,
    Future<String?> Function()? appStore,
    PlayUpdater? play,
    Widget? child,
  }) async {
    final h = _Harness();
    final container = ProviderContainer(
      overrides: [
        updatePlatformProvider.overrideWithValue(platform),
        installedVersionProvider.overrideWith((ref) async => installed),
        updatePolicyFetcherProvider.overrideWithValue(
          (_) => policy != null ? policy() : Future.value(const UpdatePolicy()),
        ),
        appStoreVersionFetcherProvider.overrideWithValue(
          appStore ?? () async => null,
        ),
        playUpdaterProvider.overrideWithValue(
          play ?? _FakePlay(const PlayUpdateInfo()),
        ),
        storeOpenerProvider.overrideWithValue((p) async => h.opened.add(p)),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: wrapLocalized(
          child ??
              const ForcedUpdateGate(
                child: SoftUpdatePrompt(child: Scaffold(body: Text('home'))),
              ),
          withProviderScope: false,
        ),
      ),
    );
    await tester.pumpAndSettle();
    return (container, h);
  }

  group('forced update', () {
    testWidgets('below the minimum: blocking screen, only «Yangilash»', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      final (_, h) = await pump(
        tester,
        platform: UpdatePlatform.ios,
        policy: () async => const UpdatePolicy(minVersion: '1.0.10'),
      );
      expect(find.text("Yangi versiyani o'rnating"), findsOneWidget);
      expect(find.text('Keyinroq'), findsNothing);
      await tester.tap(find.text('Yangilash'));
      await tester.pump();
      expect(h.opened, [UpdatePlatform.ios]);
    });

    testWidgets('at or above the minimum: app as usual', (tester) async {
      SharedPreferences.setMockInitialValues({});
      await pump(
        tester,
        platform: UpdatePlatform.ios,
        installed: '1.0.10',
        policy: () async => const UpdatePolicy(minVersion: '1.0.10'),
      );
      expect(find.text("Yangi versiyani o'rnating"), findsNothing);
      expect(find.text('home'), findsOneWidget);
    });

    testWidgets('offline: the check fails silently, app as usual', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      await pump(
        tester,
        platform: UpdatePlatform.ios,
        policy: () async => throw Exception('no network'),
        appStore: () async => throw Exception('no network'),
      );
      expect(find.text("Yangi versiyani o'rnating"), findsNothing);
      expect(find.text('Yangi versiya bor'), findsNothing);
      expect(find.text('home'), findsOneWidget);
    });

    testWidgets('Android: opens Play immediate update, then the screen', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      final play = _FakePlay(
        const PlayUpdateInfo(
          available: true,
          immediateAllowed: true,
          flexibleAllowed: true,
          versionCode: 45,
        ),
      );
      final (_, h) = await pump(
        tester,
        platform: UpdatePlatform.android,
        policy: () async => const UpdatePolicy(minVersion: '1.0.10'),
        play: play,
      );
      expect(play.immediateCalls, 1);
      // No soft flexible flow on top of a forced update.
      expect(play.flexibleCalls, 0);
      expect(find.text("Yangi versiyani o'rnating"), findsOneWidget);
      await tester.tap(find.text('Yangilash'));
      await tester.pump();
      expect(play.immediateCalls, 2);
      expect(h.opened, isEmpty);
    });

    testWidgets('Android without Play update: button opens the store page', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      final play = _FakePlay(const PlayUpdateInfo())..throwOnCheck = true;
      final (_, h) = await pump(
        tester,
        platform: UpdatePlatform.android,
        policy: () async => const UpdatePolicy(minVersion: '1.0.10'),
        play: play,
      );
      await tester.tap(find.text('Yangilash'));
      await tester.pump();
      expect(h.opened, [UpdatePlatform.android]);
    });
  });

  group('iPhone soft prompt', () {
    testWidgets('newer App Store version: dialog once, remembered', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      final (c, h) = await pump(
        tester,
        platform: UpdatePlatform.ios,
        appStore: () async => '1.0.10',
      );
      expect(find.text('Yangi versiya bor'), findsOneWidget);
      expect(c.read(startupDialogShownProvider), isTrue);
      await tester.tap(find.text('Yangilash'));
      await tester.pumpAndSettle();
      expect(h.opened, [UpdatePlatform.ios]);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString(promptedVersionKey), '1.0.10');
    });

    testWidgets('«Keyinroq» also remembers the version', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final (_, h) = await pump(
        tester,
        platform: UpdatePlatform.ios,
        appStore: () async => '1.0.10',
      );
      await tester.tap(find.text('Keyinroq'));
      await tester.pumpAndSettle();
      expect(find.text('Yangi versiya bor'), findsNothing);
      expect(h.opened, isEmpty);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString(promptedVersionKey), '1.0.10');
    });

    testWidgets('already offered version: no dialog', (tester) async {
      SharedPreferences.setMockInitialValues({promptedVersionKey: '1.0.10'});
      await pump(
        tester,
        platform: UpdatePlatform.ios,
        appStore: () async => '1.0.10',
      );
      expect(find.text('Yangi versiya bor'), findsNothing);
    });

    testWidgets('server latest_version wins over the App Store lookup', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      var lookedUp = false;
      await pump(
        tester,
        platform: UpdatePlatform.ios,
        policy: () async => const UpdatePolicy(latestVersion: '1.0.9'),
        appStore: () async {
          lookedUp = true;
          return '1.0.10';
        },
      );
      expect(lookedUp, isFalse);
      expect(find.text('Yangi versiya bor'), findsNothing);
    });

    testWidgets('waits while the home tour runs', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final h = _Harness();
      final container = ProviderContainer(
        overrides: [
          updatePlatformProvider.overrideWithValue(UpdatePlatform.ios),
          installedVersionProvider.overrideWith((ref) async => '1.0.9'),
          updatePolicyFetcherProvider.overrideWithValue(
            (_) async => const UpdatePolicy(),
          ),
          appStoreVersionFetcherProvider.overrideWithValue(
            () async => '1.0.10',
          ),
          playUpdaterProvider.overrideWithValue(
            _FakePlay(const PlayUpdateInfo()),
          ),
          storeOpenerProvider.overrideWithValue((p) async => h.opened.add(p)),
        ],
      );
      addTearDown(container.dispose);
      container.read(homeTourRunningProvider.notifier).state = true;
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: wrapLocalized(
            const SoftUpdatePrompt(child: Scaffold(body: Text('home'))),
            withProviderScope: false,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Yangi versiya bor'), findsNothing);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString(promptedVersionKey), isNull);
    });
  });

  group('Android soft (flexible) update', () {
    testWidgets('downloads, then offers «Qayta ishga tushirish»', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      final play = _FakePlay(
        const PlayUpdateInfo(
          available: true,
          flexibleAllowed: true,
          versionCode: 45,
        ),
      );
      await pump(tester, platform: UpdatePlatform.android, play: play);
      expect(play.flexibleCalls, 1);
      expect(find.text('Yangilanish yuklandi'), findsOneWidget);
      await tester.tap(find.text('Qayta ishga tushirish'));
      await tester.pump();
      expect(play.completeCalls, 1);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getInt(promptedCodeKey), 45);
    });

    testWidgets('same version code declined before: not started again', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({promptedCodeKey: 45});
      final play = _FakePlay(
        const PlayUpdateInfo(
          available: true,
          flexibleAllowed: true,
          versionCode: 45,
        ),
      );
      await pump(tester, platform: UpdatePlatform.android, play: play);
      expect(play.flexibleCalls, 0);
      expect(find.text('Yangilanish yuklandi'), findsNothing);
    });

    testWidgets('downloaded in an earlier run: offers the restart', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({promptedCodeKey: 45});
      final play = _FakePlay(const PlayUpdateInfo(downloaded: true));
      await pump(tester, platform: UpdatePlatform.android, play: play);
      expect(find.text('Yangilanish yuklandi'), findsOneWidget);
    });

    testWidgets('declined in Play: no snackbar', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final play = _FakePlay(
        const PlayUpdateInfo(
          available: true,
          flexibleAllowed: true,
          versionCode: 45,
        ),
        flexibleOk: false,
      );
      await pump(tester, platform: UpdatePlatform.android, play: play);
      expect(play.flexibleCalls, 1);
      expect(find.text('Yangilanish yuklandi'), findsNothing);
    });

    testWidgets('not installed from Play: silent', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final play = _FakePlay(const PlayUpdateInfo())..throwOnCheck = true;
      await pump(tester, platform: UpdatePlatform.android, play: play);
      expect(find.text('home'), findsOneWidget);
      expect(find.byType(SnackBar), findsNothing);
    });
  });
}
