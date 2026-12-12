import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tamir_uy_mobile_flutter/features/room_scan/room_scan_service.dart';
import 'package:tamir_uy_mobile_flutter/l10n/app_localizations.dart';
import 'package:tamir_uy_mobile_flutter/screens/scanning/room_scan_screen.dart';

class _FakeScan implements RoomScanService {
  _FakeScan(this.support);
  final ScanSupport support;
  int scans = 0;
  Map<String, String>? flatLabels;
  ScanMode? mode;

  @override
  Future<ScanSupport> checkSupport() async => support;
  @override
  Future<ScanResult?> scan({required Map<String, String> labels, ScanMode mode = ScanMode.real}) async {
    scans++;
    this.mode = mode;
    return null; // cancelled
  }

  @override
  Future<MultiScanResult?> scanRooms({required Map<String, String> labels, ScanMode mode = ScanMode.real}) async {
    flatLabels = labels;
    this.mode = mode;
    return null; // cancelled
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<void> _open(WidgetTester tester, _FakeScan fake) async {
  final router = GoRouter(initialLocation: '/', routes: [
    GoRoute(path: '/', builder: (_, _) => const Scaffold(body: Text('home'))),
    GoRoute(path: '/scan', builder: (_, _) => const RoomScanScreen()),
    GoRoute(path: '/setup/quick', builder: (_, _) => const Scaffold(body: Text('quick room'))),
    GoRoute(path: '/setup/draw', builder: (_, _) => const Scaffold(body: Text('draw room'))),
  ]);
  await tester.pumpWidget(ProviderScope(
    overrides: [roomScanServiceProvider.overrideWithValue(fake)],
    child: MaterialApp.router(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('uz'),
      routerConfig: router,
    ),
  ));
  router.push('/scan');
  // A spinner runs behind the choice sheet, so settle by time, not by idle.
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 200));
  }
}

/// The scanner path only runs on iOS (Android goes to ARCore).
void testIos(String name, Future<void> Function(WidgetTester) body) {
  testWidgets(name, (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    try {
      await body(tester);
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });
}

void main() {
  // «Skaner turi» (owner, 2026-12-12): asked before every LiDAR scan.
  testIos('single-room iPhone: the scan type is asked, Real by default', (tester) async {
    final fake = _FakeScan(const ScanSupport(true, null));
    await _open(tester, fake);
    expect(find.text('Skaner turi'), findsOneWidget);
    expect(find.text('Bitta xona'), findsNothing);
    expect(fake.scans, 0);
    await tester.tap(find.text('Skanerni boshlash'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(fake.scans, 1);
    expect(fake.mode, ScanMode.real);
    expect(find.text('home'), findsOneWidget); // the fake scan was cancelled
  });

  testIos('Oddiy starts a simple scan', (tester) async {
    final fake = _FakeScan(const ScanSupport(true, null));
    await _open(tester, fake);
    await tester.tap(find.text('Oddiy'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('Skanerni boshlash'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(fake.mode, ScanMode.simple);
  });

  testIos('closing the scan type sheet scans nothing', (tester) async {
    final fake = _FakeScan(const ScanSupport(true, null));
    await _open(tester, fake);
    await tester.tapAt(const Offset(10, 10));
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    expect(fake.scans, 0);
    expect(find.text('home'), findsOneWidget);
  });

  testIos('choice shown when multiRoom is true: one room', (tester) async {
    final fake = _FakeScan(const ScanSupport(true, null, multiRoom: true));
    await _open(tester, fake);
    expect(find.text('Skaner turi'), findsOneWidget);
    await tester.tap(find.text('Bitta xona'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(fake.scans, 1);
    expect(fake.flatLabels, isNull);
    expect(fake.mode, ScanMode.real);
  });

  testIos('choice shown when multiRoom is true: several rooms', (tester) async {
    final fake = _FakeScan(const ScanSupport(true, null, multiRoom: true));
    await _open(tester, fake);
    await tester.tap(find.text('Bir nechta xona (kvartira)'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(fake.scans, 0);
    expect(fake.flatLabels, containsPair('nextRoom', 'Keyingi xona'));
    expect(fake.flatLabels, containsPair('finish', 'Tugatish'));
    expect(fake.flatLabels, containsPair('cancel', 'Bekor qilish'));
    expect(fake.flatLabels, containsPair('roomN', '{n}-xona'));
    expect(fake.flatLabels, containsPair('good', "Zo'r ketyapti — xonani shu tezlikda aylanib chiqing"));
    expect(fake.mode, ScanMode.real);
  });

  testIos('several rooms, Oddiy → a simple flat scan', (tester) async {
    final fake = _FakeScan(const ScanSupport(true, null, multiRoom: true));
    await _open(tester, fake);
    await tester.tap(find.text('Oddiy'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('Bir nechta xona (kvartira)'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(fake.flatLabels, isNotNull);
    expect(fake.mode, ScanMode.simple);
  });

  // UX audit 2026-12-10, F1/D1: no LiDAR → no fake «360° Foto skan». The sheet
  // offers only ways that ask the user for real sizes.
  group('no LiDAR', () {
    testIos('sheet offers quick room and draw, never the photo scan', (tester) async {
      final fake = _FakeScan(const ScanSupport(false, 'no_lidar'));
      await _open(tester, fake);
      expect(find.text('LiDAR mavjud emas'), findsWidgets);
      expect(find.text("Xonamni o'zim chizaman"), findsOneWidget);
      expect(find.text("O'zingiz chizing"), findsOneWidget);
      expect(find.textContaining('360°'), findsNothing);
      expect(find.textContaining('Foto'), findsNothing);
      // Nothing is being scanned behind the sheet.
      expect(find.text('Xona skanerlanmoqda…'), findsNothing);
      expect(fake.scans, 0);
    });

    testIos('quick room opens the size form', (tester) async {
      await _open(tester, _FakeScan(const ScanSupport(false, 'no_lidar')));
      await tester.tap(find.text("Xonamni o'zim chizaman"));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('quick room'), findsOneWidget);
    });

    testIos('draw opens the drawing screen', (tester) async {
      await _open(tester, _FakeScan(const ScanSupport(false, 'no_lidar')));
      await tester.tap(find.text("O'zingiz chizing"));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('draw room'), findsOneWidget);
    });
  });
}
