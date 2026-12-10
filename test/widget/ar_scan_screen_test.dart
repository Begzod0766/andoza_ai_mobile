import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tamir_uy_mobile_flutter/features/ar_scan/ar_scan_service.dart';
import 'package:tamir_uy_mobile_flutter/features/ar_scan/arcore_plan.dart';
import 'package:tamir_uy_mobile_flutter/l10n/app_localizations.dart';
import 'package:tamir_uy_mobile_flutter/models/room_plan.dart';
import 'package:tamir_uy_mobile_flutter/screens/room_setup/new_project_sheet.dart';
import 'package:tamir_uy_mobile_flutter/screens/scanning/ar_scan_screen.dart';
import 'package:tamir_uy_mobile_flutter/screens/scanning/room_scan_review_page.dart';

import '../support/localized_pump.dart';

class _FakeArScan implements ArScanService {
  _FakeArScan({this.support = const ArScanSupport(true, 'ok'), this.raw, this.error});
  ArScanSupport support;
  int checks = 0;
  final Map<String, dynamic>? raw;
  final ArScanException? error;
  Map<String, String>? lastStrings;

  @override
  Future<ArScanSupport> checkSupport() async {
    checks++;
    return support;
  }

  @override
  Future<void> openAppSettings() async {}

  @override
  Future<ArScanRaw?> scanFloorPlan(Map<String, String> strings) async {
    lastStrings = strings;
    if (error != null) throw error!;
    return raw == null ? null : ArScanRaw.fromMap(raw!);
  }
}

Map<String, dynamic> _scan(List<List<double>> corners) => {
      'corners': corners,
      'height': 2.7,
      'heightMeasured': true,
      'closed': false,
      'trackingLossCount': 0,
      'durationSec': 60,
    };

Future<void> _pump(WidgetTester tester, _FakeArScan fake) async {
  final router = GoRouter(initialLocation: '/home', routes: [
    GoRoute(path: '/home', builder: (_, _) => const Text('home')),
    GoRoute(path: '/scan', builder: (_, _) => const ArScanScreen()),
    GoRoute(
      path: '/scanning/roomplan/review',
      builder: (_, s) => Text('review ${(s.extra! as RoomScanReviewArgs).draft.plan.source.name}'),
    ),
    GoRoute(path: '/setup/draw', builder: (_, _) => const Text('draw')),
  ]);
  await tester.pumpWidget(ProviderScope(
    overrides: [arScanServiceProvider.overrideWithValue(fake)],
    child: MaterialApp.router(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('uz'),
      routerConfig: router,
    ),
  ));
  router.push('/scan');
  await tester.pumpAndSettle();
}

void main() {
  final l10n = lookupAppLocalizations(const Locale('uz'));

  testWidgets('passes the scanner its flow copy', (tester) async {
    final fake = _FakeArScan(raw: _scan([[0, 0], [4, 0], [4, 3], [0, 3]]));
    await _pump(tester, fake);
    final s = fake.lastStrings!;
    for (final e in {
      'arScanBaseHint': l10n.arScanBaseHint, 'arScanStart': l10n.arScanStart,
      'arScanCloseRoom': l10n.arScanCloseRoom, 'arScanCreatePlan': l10n.arScanCreatePlan,
      'arScanDoneHint': l10n.arScanDoneHint, 'arScanPerimeter': l10n.arScanPerimeter,
      'arScanArea': l10n.arScanArea, 'arScanVolume': l10n.arScanVolume,
      'arScanUnitCm': l10n.arScanUnitCm, 'arScanUnitM': l10n.arScanUnitM,
      'arScanNoFloorHere': l10n.arScanNoFloorHere, 'arScanKeepMeasuring': l10n.arScanKeepMeasuring,
    }.entries) {
      expect(s[e.key], e.value, reason: e.key);
    }
    expect(s.containsKey('arScanStepFloor'), isFalse);
  });

  testWidgets('passes the scanner its doors-and-windows copy', (tester) async {
    final fake = _FakeArScan(raw: _scan([[0, 0], [4, 0], [4, 3], [0, 3]]));
    await _pump(tester, fake);
    final s = fake.lastStrings!;
    for (final e in {
      'arScanAddOpenings': l10n.arScanAddOpenings, 'arScanOpeningsDone': l10n.arScanOpeningsDone,
      'arScanDoor': l10n.arScanDoor, 'arScanWindow': l10n.arScanWindow,
      'arScanPlacePoint': l10n.arScanPlacePoint, 'arScanStretchHint': l10n.arScanStretchHint,
      'arScanDoorStartHint': l10n.arScanDoorStartHint, 'arScanWindowStartHint': l10n.arScanWindowStartHint,
      'arScanAimWall': l10n.arScanAimWall, 'arScanAimWallBase': l10n.arScanAimWallBase,
      'arScanOpeningTooNarrow': l10n.arScanOpeningTooNarrow, 'arScanOpeningTooShort': l10n.arScanOpeningTooShort,
      'arScanOpeningOverlap': l10n.arScanOpeningOverlap,
      'arScanChooseDoorType': l10n.arScanChooseDoorType, 'arScanDoorTypeTitle': l10n.arScanDoorTypeTitle,
      'arScanDoorOrientationTitle': l10n.arScanDoorOrientationTitle,
      'arScanDoorPictureHint': l10n.arScanDoorPictureHint,
      'arScanDoorKindOpening': l10n.arScanDoorKindOpening, 'arScanDoorKindHinged': l10n.arScanDoorKindHinged,
      'arScanDoorKindDoubleHinged': l10n.arScanDoorKindDoubleHinged,
      'arScanDoorKindSliding': l10n.arScanDoorKindSliding,
      'arScanDoorKindDoubleSliding': l10n.arScanDoorKindDoubleSliding,
      'arScanDoorLeftIn': l10n.arScanDoorLeftIn, 'arScanDoorRightIn': l10n.arScanDoorRightIn,
      'arScanDoorLeftOut': l10n.arScanDoorLeftOut, 'arScanDoorRightOut': l10n.arScanDoorRightOut,
      'arScanDoorRotationLeft': l10n.arScanDoorRotationLeft, 'arScanDoorRotationRight': l10n.arScanDoorRotationRight,
      'arScanDoorInside': l10n.arScanDoorInside, 'arScanDoorOutside': l10n.arScanDoorOutside,
      'arScanDoorBothWays': l10n.arScanDoorBothWays,
      'arScanDoorSlideLeft': l10n.arScanDoorSlideLeft, 'arScanDoorSlideRight': l10n.arScanDoorSlideRight,
    }.entries) {
      expect(s[e.key], e.value, reason: e.key);
      expect(e.value, isNotEmpty, reason: e.key);
    }
  });

  testWidgets('every copy key the Android scanner reads is passed in the app language', (tester) async {
    // The native screen falls back to its own Uzbek copy for a missing key, so
    // a key only Kotlin knows would show Uzbek in a Russian or English app.
    final kt = [
      'ArScanActivity.kt', 'ArScanChrome.kt', 'OpeningCapture.kt',
    ].map((f) => File('android/app/src/main/kotlin/com/tamir_uy/tamir_uy_mobile_flutter/arscan/$f').readAsStringSync()).join();
    final keys = {
      ...RegExp(r'\bs\("(arScan\w+)"\)').allMatches(kt).map((m) => m.group(1)!),
      ...RegExp(r'"(arScan\w+)"').allMatches(kt).map((m) => m.group(1)!),
    };
    expect(keys, contains('arScanDoorKindHinged'));
    final fake = _FakeArScan(raw: _scan([[0, 0], [4, 0], [4, 3], [0, 3]]));
    await _pump(tester, fake);
    final s = fake.lastStrings!;
    for (final k in keys) {
      expect(s[k], isNotNull, reason: '$k is read by Kotlin but not passed from Flutter');
    }
  });

  testWidgets('ok scan opens the review with an arcore plan', (tester) async {
    final fake = _FakeArScan(raw: _scan([[0, 0], [4, 0], [4, 3], [0, 3]]));
    await _pump(tester, fake);
    expect(find.text('review arcore'), findsOneWidget);
    expect(fake.lastStrings?['arScanAddCorner'], l10n.arScanAddCorner);
  });

  testWidgets('cancelled scan goes back', (tester) async {
    await _pump(tester, _FakeArScan());
    expect(find.text('home'), findsOneWidget);
  });

  testWidgets('rejected outline explains why and offers rescan or draw', (tester) async {
    await _pump(tester, _FakeArScan(raw: _scan([[0, 0], [4, 3], [4, 0], [0, 3]])));
    expect(find.text(l10n.arScanRejected_self_intersecting), findsOneWidget);
    expect(find.text(l10n.arScanRescan), findsOneWidget);
    await tester.tap(find.text(l10n.newProjectDrawTitle));
    await tester.pumpAndSettle();
    expect(find.text('draw'), findsOneWidget);
  });

  testWidgets('missing ARCore offers the install link', (tester) async {
    await _pump(tester, _FakeArScan(support: const ArScanSupport(false, 'arcore_not_installed')));
    expect(find.text(l10n.arScanNotInstalled), findsOneWidget);
    expect(find.text(l10n.arScanInstall), findsOneWidget);
  });

  testWidgets('unsupported device offers draw', (tester) async {
    await _pump(tester, _FakeArScan(support: const ArScanSupport(false, 'unsupported_device')));
    expect(find.text(l10n.newProjectDrawTitle), findsOneWidget);
  });

  testWidgets('camera permission refused explains and offers settings', (tester) async {
    await _pump(tester, _FakeArScan(error: const ArScanException('camera_denied', 'no')));
    expect(find.text(l10n.arScanCameraDenied), findsOneWidget);
    expect(find.text(l10n.arScanOpenSettings), findsOneWidget);
  });

  testWidgets('Android sheet shows the camera-measure entry', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    try {
      await pumpLocalized(tester, const Scaffold(body: NewProjectSheet()));
      // The cards loop, so the sheet never settles: one frame is enough.
      await tester.pump();
      expect(find.text(l10n.newProjectCameraTitle), findsOneWidget);
      expect(find.text(l10n.newProjectCameraDeviceAndroid), findsOneWidget);
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });

  test('every rejection reason has copy', () {
    for (final r in ['too_few_corners', 'self_intersecting', 'wall_too_long']) {
      expect(arScanRejectionText(l10n, r), isNot(r));
    }
    expect(RoomSource.values, contains(RoomSource.arcore));
  });

  testWidgets('an inconclusive ARCore check can be retried, not "unsupported"', (tester) async {
    await _pump(tester, _FakeArScan(support: const ArScanSupport(false, 'check_failed')));
    expect(find.text(l10n.arScanUnsupported), findsNothing);
    expect(find.text(l10n.arScanRescan), findsOneWidget);
  });

  testWidgets('coming back from installing ARCore checks again by itself', (tester) async {
    final fake = _FakeArScan(support: const ArScanSupport(false, 'arcore_not_installed'));
    await _pump(tester, fake);
    expect(fake.checks, 1);
    fake.support = const ArScanSupport(false, 'arcore_not_installed');
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(fake.checks, 2);
  });
}
