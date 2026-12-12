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
import 'package:tamir_uy_mobile_flutter/l10n/app_localizations_uz.dart';
import 'package:tamir_uy_mobile_flutter/models/api/api.dart';
import 'package:tamir_uy_mobile_flutter/models/room_plan.dart';
import 'package:tamir_uy_mobile_flutter/providers/apartment_provider.dart';
import 'package:tamir_uy_mobile_flutter/providers/room_persistence_provider.dart';
import 'package:tamir_uy_mobile_flutter/repositories/apartment_repository.dart';
import 'package:tamir_uy_mobile_flutter/screens/scanning/room_scan_review_page.dart';
import 'package:tamir_uy_mobile_flutter/screens/scanning/scan_openings_editor.dart';
import 'package:tamir_uy_mobile_flutter/services/api_client.dart';
import '../fixtures/typed_plan.dart';

/// The server re-converts the uploaded RoomPlan JSON and overwrites the room's
/// geometry; these tests pin that the review's edits are written back after.

final l10n = AppLocalizationsUz();

class _FakePersistence extends RoomPersistenceNotifier {
  _FakePersistence(super.ref);

  @override
  Future<void> ensurePersisted({RoomCreate? override}) async {
    state = AsyncValue.data(PersistedRoom(
      clientRoomId: 'client-1',
      room: RoomOut(id: 'room-9', apartmentId: 'apt-1', name: 'Xona', updatedAt: DateTime(2026, 1, 1)),
    ));
  }
}

/// What reached the server, in order (the write-back and the wall photos).
final events = <String>[];

class _RecordingRepo extends ApartmentRepository {
  _RecordingRepo({this.fail = false}) : super(ApiClient(baseUrl: 'http://test'));
  final bool fail;
  final patches = <String, Map<String, dynamic>>{};
  final ceilings = <String, double?>{};

  @override
  Future<RoomOut> updateRoom(String roomId,
      {String? name,
      double? ceilingH,
      Map<String, dynamic>? geometry,
      Map<String, dynamic>? surfaces,
      List<dynamic>? furnitureLayout,
      Map<String, dynamic>? state}) async {
    await Future<void>.delayed(const Duration(milliseconds: 20));
    if (fail) throw Exception('HTTP 500');
    events.add('patch $roomId');
    patches[roomId] = geometry!;
    ceilings[roomId] = ceilingH;
    return RoomOut(id: roomId, apartmentId: 'apt-1', name: 'Xona', updatedAt: DateTime(2026));
  }
}

class _OkScanService implements RoomScanService {
  final uploaded = <String>[];
  @override
  Future<Map<String, dynamic>> upload(String roomId, ScanResult scan, {String? scanGroup}) async {
    uploaded.add(roomId);
    return {};
  }

  @override
  Future<Map<String, dynamic>> uploadThumbnail(String roomId, Uint8List png) async => {};
  @override
  Future<bool> uploadWallFrames(String roomId, ScanResult scan) async {
    events.add('frames $roomId');
    return true;
  }

  @override
  Future<void> discardWallFrames(ScanResult scan) async {}
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

RoomPlan _room() => typedPlan(RoomPlan.fromCorners(
      const [Vec2(0, 0), Vec2(4, 0), Vec2(4, 3), Vec2(0, 3)],
      ceilingHeightM: 2.8,
      source: RoomSource.lidar,
    ));

/// [_room] with a TV on wall 1 that RoomPlan reported as a window (office re-scan 2026-12-11).
RoomPlan _roomWithTv() => withWallOpenings(_room(), 0, const [
      RoomOpening(type: 'window', width: 2.24, height: 1.18, position: 0.5, sillHeight: 1.62),
    ]);

RoomScanReviewArgs _args([RoomPlan? plan]) => RoomScanReviewArgs(
      draft: RoomScanDraft(
        plan: plan ?? _room(),
        objects: const [],
      ),
      scan: const ScanResult(
        room: CapturedRoom(),
        rawJson: '{}',
        usdzPath: '/tmp/scan.usdz',
        version: 'roomplan-1',
      ),
    );

Future<(_OkScanService, _RecordingRepo)> _pump(WidgetTester tester,
    {_RecordingRepo? repo, RoomPlan? plan}) async {
  events.clear();
  tester.view.physicalSize = const Size(800, 3000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final service = _OkScanService();
  repo ??= _RecordingRepo();
  final router = GoRouter(initialLocation: '/review', routes: [
    GoRoute(path: '/review', builder: (_, _) => RoomScanReviewPage(args: _args(plan))),
    GoRoute(path: '/studio/:roomId', builder: (_, s) => Scaffold(body: Text('studio ${s.pathParameters['roomId']}'))),
  ]);
  await tester.pumpWidget(ProviderScope(
    overrides: [
      roomPersistenceProvider.overrideWith((r) => _FakePersistence(r)),
      roomScanServiceProvider.overrideWithValue(service),
      apartmentRepositoryProvider.overrideWithValue(repo),
    ],
    child: MaterialApp.router(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('uz'),
      routerConfig: router,
    ),
  ));
  await tester.pumpAndSettle();
  return (service, repo);
}

Future<void> _addDoorOnWall2(WidgetTester tester) async {
  await tester.ensureVisible(find.text(l10n.scanReviewOpeningAdd));
  await tester.tap(find.text(l10n.scanReviewOpeningAdd));
  await tester.pumpAndSettle();
  await tester.tap(find.descendant(of: find.byType(BottomSheet), matching: find.text(l10n.scanReviewWall(2))));
  await tester.pumpAndSettle();
  await tester.ensureVisible(find.text(l10n.openingAddToWall));
  await tester.tap(find.text(l10n.openingAddToWall));
  await tester.pumpAndSettle();
}

Future<void> _continue(WidgetTester tester) async {
  final go = find.text('Davom etish');
  await tester.ensureVisible(go);
  await tester.pumpAndSettle();
  await tester.runAsync(() async {
    await tester.tap(go);
    await Future<void>.delayed(const Duration(milliseconds: 500));
  });
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a door added on review is written back after the scan upload', (tester) async {
    final (service, repo) = await _pump(tester);
    await _addDoorOnWall2(tester);
    await _continue(tester);

    expect(service.uploaded, ['room-9']);
    final walls = (repo.patches['room-9']!['walls'] as List).cast<Map<String, dynamic>>();
    expect((walls[1]['elements'] as List).single['type'], 'eshik');
    expect(repo.ceilings['room-9'], closeTo(2.8, 1e-9));
    expect(find.text('studio room-9'), findsOneWidget);
  });

  testWidgets('an untouched scan keeps the server conversion', (tester) async {
    final (service, repo) = await _pump(tester);
    await _continue(tester);
    expect(service.uploaded, ['room-9']);
    expect(repo.patches, isEmpty);
  });

  testWidgets('a failed write-back still opens the studio and says so', (tester) async {
    await _pump(tester, repo: _RecordingRepo(fail: true));
    await _addDoorOnWall2(tester);
    await _continue(tester);
    expect(find.text('studio room-9'), findsOneWidget);
    expect(find.text(l10n.scanReviewEditsNotSaved), findsOneWidget);
  });

  testWidgets('the wall photos go after the write-back, so they are tied to the final walls', (tester) async {
    // The server maps each photo to a wall id of the room's geometry at the
    // moment it reads them. Sent alongside the PATCH, they could be mapped on
    // the server's own conversion and then shown on the reviewed walls
    // (office scan d92686db, 2026-12-11: the dark back wall got the long
    // walls' light grey).
    await _pump(tester);
    await _addDoorOnWall2(tester);
    await _continue(tester);
    expect(events, ['patch room-9', 'frames room-9']);
  });

  testWidgets('a failed write-back still sends the photos', (tester) async {
    await _pump(tester, repo: _RecordingRepo(fail: true));
    await _addDoorOnWall2(tester);
    await _continue(tester);
    expect(events, ['frames room-9']);
  });

  testWidgets('a TV-shaped window is left out unless the user keeps it', (tester) async {
    final (_, repo) = await _pump(tester, plan: _roomWithTv());
    await _continue(tester);
    // The server's conversion has the TV as a window: the write-back drops it.
    final walls = (repo.patches['room-9']!['walls'] as List).cast<Map<String, dynamic>>();
    expect(walls[0]['elements'] as List, isEmpty);
  });

  testWidgets('«Bu deraza» keeps it: nothing to write back', (tester) async {
    final (_, repo) = await _pump(tester, plan: _roomWithTv());
    await tester.ensureVisible(find.text(l10n.scanReviewKeepWindow));
    await tester.tap(find.text(l10n.scanReviewKeepWindow));
    await tester.pumpAndSettle();
    await _continue(tester);
    expect(repo.patches, isEmpty);
  });
}
