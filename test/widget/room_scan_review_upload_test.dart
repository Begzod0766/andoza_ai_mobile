import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tamir_uy_mobile_flutter/features/room_scan/models/captured_room.dart';
import 'package:tamir_uy_mobile_flutter/features/room_scan/room_scan_converter.dart';
import 'package:tamir_uy_mobile_flutter/features/room_scan/room_scan_service.dart';
import 'package:tamir_uy_mobile_flutter/geometry/room_geometry.dart';
import 'package:tamir_uy_mobile_flutter/l10n/app_localizations.dart';
import 'package:tamir_uy_mobile_flutter/models/api/api.dart';
import 'package:tamir_uy_mobile_flutter/models/room_plan.dart';
import 'package:tamir_uy_mobile_flutter/providers/room_persistence_provider.dart';
import 'package:tamir_uy_mobile_flutter/providers/room_provider.dart';
import 'package:tamir_uy_mobile_flutter/screens/scanning/room_scan_review_page.dart';
import 'package:tamir_uy_mobile_flutter/utils/error_mapper.dart';
import '../fixtures/typed_plan.dart';

/// Persists nothing but reports a server room id, so the review page's handoff
/// succeeds and the flow reaches the artifact upload.
class _FakePersistence extends RoomPersistenceNotifier {
  _FakePersistence(super.ref);

  @override
  Future<void> ensurePersisted({RoomCreate? override}) async {
    state = AsyncValue.data(
      PersistedRoom(
        clientRoomId: 'client-1',
        room: RoomOut(
          id: 'room-9',
          apartmentId: 'apt-1',
          name: 'Xona',
          updatedAt: DateTime(2026, 1, 1),
        ),
      ),
    );
  }
}

/// Fails the save itself with an internal error the user must not see.
class _ThrowingPersistence extends RoomPersistenceNotifier {
  _ThrowingPersistence(super.ref);

  @override
  Future<void> ensurePersisted({RoomCreate? override}) async =>
      throw StateError('internal detail');
}

/// Reproduces the backend bug this guard exists for: every artifact upload
/// fails, while the room itself is already created.
class _FailingScanService implements RoomScanService {
  @override
  Future<ScanSupport> checkSupport() async => const ScanSupport(true, null);

  @override
  Future<ScanResult?> scan({required Map<String, String> labels, ScanMode mode = ScanMode.real}) async => null;

  @override
  Future<String?> scanObject() async => null;

  @override
  Future<Map<String, dynamic>> uploadObject(
          String roomId, int objectIndex, String usdzPath) async =>
      throw const RoomScanException('upload_failed', 'boom');

  @override
  Future<MultiScanResult?> scanRooms({required Map<String, String> labels, ScanMode mode = ScanMode.real}) async => null;

  @override
  Future<Map<String, dynamic>> upload(String roomId, ScanResult scan, {String? scanGroup}) async =>
      throw const RoomScanException('upload_failed', 'HTTP 500');

  @override
  Future<Map<String, dynamic>> uploadThumbnail(String roomId, Uint8List png) async =>
      throw const RoomScanException('upload_failed', 'HTTP 500');

  int framesSent = 0;
  int framesDiscarded = 0;

  @override
  Future<bool> uploadWallFrames(String roomId, ScanResult scan) async {
    framesSent++;
    return false;
  }

  @override
  Future<void> discardWallFrames(ScanResult scan) async => framesDiscarded++;
}

RoomScanReviewArgs _args() {
  final plan = RoomPlan.fromCorners(
    const [Vec2(0, 0), Vec2(4, 0), Vec2(4, 3), Vec2(0, 3)],
    ceilingHeightM: 2.8,
    source: RoomSource.lidar,
  );
  return RoomScanReviewArgs(
    draft: RoomScanDraft(plan: typedPlan(plan), objects: const []),
    scan: const ScanResult(
      room: CapturedRoom(),
      rawJson: '{}',
      usdzPath: '/tmp/scan.usdz',
      version: 'roomplan-1',
    ),
  );
}

void main() {
  testWidgets(
    'a failed artifact upload still opens the studio but warns the user',
    (tester) async {
      final service = _FailingScanService();
      final router = GoRouter(
        initialLocation: '/review',
        routes: [
          GoRoute(
            path: '/review',
            builder: (_, _) => RoomScanReviewPage(args: _args()),
          ),
          GoRoute(
            path: '/studio/:roomId',
            builder: (_, state) => Scaffold(
              body: Text('studio ${state.pathParameters['roomId']}'),
            ),
          ),
        ],
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            roomPersistenceProvider.overrideWith((r) => _FakePersistence(r)),
            roomScanServiceProvider.overrideWithValue(service),
          ],
          child: MaterialApp.router(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('uz'),
            routerConfig: router,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final continueButton = find.text('Davom etish');
      await tester.scrollUntilVisible(continueButton, 300);
      await tester.pumpAndSettle();
      // runAsync: the thumbnail step rasterises off-screen via
      // `Picture.toImage`, which only completes on the real event loop.
      await tester.runAsync(() async {
        await tester.tap(continueButton);
        await Future<void>.delayed(const Duration(milliseconds: 500));
      });
      await tester.pumpAndSettle();

      // Non-blocking: the room is valid, so the studio still opens…
      expect(find.text('studio room-9'), findsOneWidget);
      // …but the lost mesh is no longer silent.
      expect(
        find.textContaining('Skan fayllari yuklanmadi'),
        findsOneWidget,
      );
      expect(find.textContaining(errorGeneric), findsOneWidget);
      // The room scan was not stored: its wall photos are dropped, not sent.
      expect(service.framesSent, 0);
      expect(service.framesDiscarded, 1);
    },
  );

  testWidgets('a scan saved from a Russian app is named in Russian, not «Mening xonam»',
      (tester) async {
    final router = GoRouter(
      initialLocation: '/review',
      routes: [
        GoRoute(path: '/review', builder: (_, _) => RoomScanReviewPage(args: _args())),
        GoRoute(path: '/studio/:roomId', builder: (_, _) => const Scaffold()),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          roomPersistenceProvider.overrideWith((r) => _FakePersistence(r)),
          roomScanServiceProvider.overrideWithValue(_FailingScanService()),
        ],
        child: MaterialApp.router(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('ru'),
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();
    final container = ProviderScope.containerOf(tester.element(find.byType(RoomScanReviewPage)));

    final continueButton = find.text('Продолжить');
    await tester.scrollUntilVisible(continueButton, 300);
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      await tester.tap(continueButton);
      await Future<void>.delayed(const Duration(milliseconds: 500));
    });
    await tester.pumpAndSettle();

    expect(container.read(activeRoomProvider)?.name, 'Моя комната');
  });

  testWidgets('a failed save shows a plain message, not the exception', (tester) async {
    final router = GoRouter(
      initialLocation: '/review',
      routes: [GoRoute(path: '/review', builder: (_, _) => RoomScanReviewPage(args: _args()))],
    );
    await tester.pumpWidget(ProviderScope(
      overrides: [
        roomPersistenceProvider.overrideWith((r) => _ThrowingPersistence(r)),
        roomScanServiceProvider.overrideWithValue(_FailingScanService()),
      ],
      child: MaterialApp.router(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('uz'),
        routerConfig: router,
      ),
    ));
    await tester.pumpAndSettle();
    final continueButton = find.text('Davom etish');
    await tester.scrollUntilVisible(continueButton, 300);
    await tester.pumpAndSettle();
    await tester.tap(continueButton);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.textContaining('internal detail'), findsNothing);
    expect(find.textContaining('StateError'), findsNothing);
    expect(find.text(errorGeneric), findsOneWidget);
  });

  testWidgets('the estimate lives in the Studio: no smeta button on the review', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('uz'),
          home: RoomScanReviewPage(args: _args()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text("Smetani ko'rish"), findsNothing);
    expect(find.text('Davom etish'), findsOneWidget);
    expect(find.text('Qayta skanerlash'), findsOneWidget);
  });
}
