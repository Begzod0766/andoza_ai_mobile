import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tamir_uy_mobile_flutter/features/new_project/new_project_sheet_state.dart';
import 'package:tamir_uy_mobile_flutter/features/new_project/scan_device.dart';
import 'package:tamir_uy_mobile_flutter/l10n/app_localizations.dart';
import 'package:tamir_uy_mobile_flutter/l10n/app_localizations_uz.dart';
import 'package:tamir_uy_mobile_flutter/providers/room_persistence_provider.dart';
import 'package:tamir_uy_mobile_flutter/screens/room_setup/new_project_sheet.dart';
import 'package:tamir_uy_mobile_flutter/l10n/app_localizations_en.dart';
import 'package:tamir_uy_mobile_flutter/l10n/app_localizations_ru.dart';
import 'package:tamir_uy_mobile_flutter/widgets/new_project/new_project_animations.dart';

final l10n = AppLocalizationsUz();

// flutter_test runs as Android by default; the LiDAR title is the iPhone one.
final _iOS = TargetPlatformVariant.only(TargetPlatform.iOS);

class _RecordingPersistence extends RoomPersistenceNotifier {
  _RecordingPersistence(super.ref, this.calls);
  final List<String> calls;
  @override
  void startNewProject() => calls.add('start');
  @override
  void continueCurrentProject() => calls.add('continue');
}

Future<(ProviderContainer, List<String>)> _pump(
  WidgetTester tester, {
  bool disableAnimations = true,
  Future<ScanDevice> Function()? device,
}) async {
  final calls = <String>[];
  final container = ProviderContainer(
    overrides: [
      roomPersistenceProvider.overrideWith(
        (ref) => _RecordingPersistence(ref, calls),
      ),
      scanDeviceProvider.overrideWith(
        (ref) => (device ?? () async => ScanDevice.lidar)(),
      ),
    ],
  );
  addTearDown(container.dispose);
  container.read(newProjectSheetOpenProvider.notifier).state = true;
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => const Scaffold(body: NewProjectSheet()),
      ),
      for (final p in ['/setup/quick', '/scanning/roomplan', '/setup/templates'])
        GoRoute(path: p, builder: (_, _) => Text('ROUTE $p')),
    ],
  );
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('uz'),
        routerConfig: router,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(disableAnimations: disableAnimations),
          child: child!,
        ),
      ),
    ),
  );
  if (disableAnimations) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
  }
  return (container, calls);
}

void main() {
  testWidgets('three task cards: title, caption, time, device, result', (
    tester,
  ) async {
    await _pump(tester);
    expect(find.text(l10n.newProjectTaskSubtitle), findsOneWidget);
    for (final line in [
      l10n.newProjectSelfTitle,
      l10n.newProjectSelfCaption,
      l10n.newProjectSelfTime,
      l10n.newProjectSelfResult,
      l10n.newProjectCameraTitle,
      l10n.newProjectCameraCaption,
      l10n.newProjectCameraTime,
      l10n.newProjectCameraDeviceOk,
      l10n.newProjectCameraResult,
      l10n.newProjectTemplateTitle,
      l10n.newProjectTemplateCaption,
      l10n.newProjectTemplateTime,
      l10n.newProjectTemplateResult,
    ]) {
      expect(find.text(line), findsOneWidget, reason: line);
    }
    // The self-entry and template cards work on any phone.
    expect(find.text(l10n.newProjectAnyPhone), findsNWidgets(2));
    // Technology names are gone from the sheet (testers, item 5).
    expect(find.text(l10n.newProjectWizardTitle), findsNothing);
    expect(find.text(l10n.newProjectLidarTitle), findsNothing);
  }, variant: _iOS);

  testWidgets('a card reads as one button: title and caption', (tester) async {
    final semantics = tester.ensureSemantics();
    await _pump(tester);
    expect(
      find.bySemanticsLabel(
        RegExp(
          '${RegExp.escape(l10n.newProjectSelfTitle)}.*'
          '${RegExp.escape(l10n.newProjectSelfCaption)}',
          dotAll: true,
        ),
      ),
      findsOneWidget,
    );
    semantics.dispose();
  });

  for (final (name, title, route) in [
    ('self', l10n.newProjectSelfTitle, '/setup/quick'),
    // Used to call continueCurrentProject(): a room scanned from "Yangi
    // loyiha" was filed into the user's newest, older project.
    ('camera', l10n.newProjectCameraTitle, '/scanning/roomplan'),
    ('template', l10n.newProjectTemplateTitle, '/setup/templates'),
  ]) {
    testWidgets('the $name card starts a new project and opens $route', (
      tester,
    ) async {
      final (container, calls) = await _pump(tester);
      await tester.ensureVisible(find.text(title));
      await tester.tap(find.text(title));
      await tester.pumpAndSettle();
      expect(calls, ['start']);
      expect(find.text('ROUTE $route'), findsOneWidget);
      expect(container.read(newProjectSheetOpenProvider), isFalse);
    }, variant: _iOS);
  }

  testWidgets('an iPhone without LiDAR sees it before tapping', (
    tester,
  ) async {
    await _pump(tester, device: () async => ScanDevice.noLidar);
    expect(find.text(l10n.newProjectCameraDeviceNoLidar), findsOneWidget);
    expect(find.text(l10n.newProjectCameraDeviceOk), findsNothing);
    final dim = tester.widget<Opacity>(
      find.ancestor(
        of: find.text(l10n.newProjectCameraTitle),
        matching: find.byType(Opacity),
      ),
    );
    expect(dim.opacity, lessThan(1));
    // Still tappable: the scanner screen offers drawing or photos instead.
    await tester.ensureVisible(find.text(l10n.newProjectCameraTitle));
    await tester.tap(find.text(l10n.newProjectCameraTitle));
    await tester.pumpAndSettle();
    expect(find.text('ROUTE /scanning/roomplan'), findsOneWidget);
  }, variant: _iOS);

  testWidgets('while the probe runs the card names the iPhone it needs', (
    tester,
  ) async {
    final never = Completer<ScanDevice>();
    await _pump(tester, device: () => never.future);
    expect(find.text(l10n.newProjectCameraDeviceIphone), findsOneWidget);
  }, variant: _iOS);

  testWidgets('with disableAnimations nothing keeps ticking', (tester) async {
    await _pump(tester);
    await tester.pumpAndSettle();
    expect(tester.binding.hasScheduledFrame, isFalse);
  });

  testWidgets('with animations on, the cards keep animating', (tester) async {
    await _pump(tester, disableAnimations: false);
    await tester.pump(const Duration(milliseconds: 1200));
    expect(tester.binding.hasScheduledFrame, isTrue);
    await tester.pump(const Duration(milliseconds: 1700));
    expect(tester.binding.hasScheduledFrame, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('on Android the camera card asks for ARCore', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    try {
      await _pump(tester, device: () async => ScanDevice.android);
      expect(find.text(l10n.newProjectCameraTitle), findsOneWidget);
      expect(find.text(l10n.newProjectCameraDeviceAndroid), findsOneWidget);
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });

  test('metre numbers follow the language: unit and decimal mark', () {
    expect(metresLabel(AppLocalizationsRu(), 3), '3,0 м');
    expect(metresLabel(AppLocalizationsEn(), 3), '3.0 m');
    expect(metresLabel(AppLocalizationsRu(), 4.25), '4,3 м');
  });

  testWidgets('the animations dispose what they paint text with', (
    tester,
  ) async {
    final live = <Object>{};
    void track(ObjectEvent e) {
      if (e.object is! TextPainter) return;
      if (e is ObjectCreated) live.add(e.object);
      if (e is ObjectDisposed) live.remove(e.object);
    }

    FlutterMemoryAllocations.instance.addListener(track);
    addTearDown(() => FlutterMemoryAllocations.instance.removeListener(track));
    await _pump(tester, disableAnimations: false);
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 700));
    }
    await tester.pumpWidget(const SizedBox());
    expect(live, isEmpty);
  });
}
