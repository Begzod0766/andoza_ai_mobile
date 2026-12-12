import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tamir_uy_mobile_flutter/features/room_scan/models/captured_room.dart';
import 'package:tamir_uy_mobile_flutter/features/room_scan/room_scan_service.dart';
import 'package:tamir_uy_mobile_flutter/l10n/app_localizations.dart';
import 'package:tamir_uy_mobile_flutter/l10n/app_localizations_uz.dart';
import 'package:tamir_uy_mobile_flutter/models/api/api.dart';
import 'package:tamir_uy_mobile_flutter/providers/apartment_provider.dart';
import 'package:tamir_uy_mobile_flutter/providers/room_persistence_provider.dart';
import 'package:tamir_uy_mobile_flutter/repositories/apartment_repository.dart';
import 'package:tamir_uy_mobile_flutter/screens/scanning/flat_scan_review_page.dart';
import 'package:tamir_uy_mobile_flutter/services/api_client.dart';

import 'package:tamir_uy_mobile_flutter/features/room_scan/room_scan_converter.dart';
import 'package:tamir_uy_mobile_flutter/models/room_plan.dart';

import '../features/room_scan/flat_layout_test.dart' show box;
import 'package:tamir_uy_mobile_flutter/screens/scanning/scan_openings_editor.dart' show withWallOpenings;

RoomScanDraft _typed(RoomScanDraft d, String type) => RoomScanDraft(
      plan: RoomPlan(
        corners: d.plan.corners,
        walls: d.plan.walls,
        ceilingHeightM: d.plan.ceilingHeightM,
        source: d.plan.source,
        roomType: type,
      ),
      objects: d.objects,
      worldOrigin: d.worldOrigin,
    );

RoomOut _room(String id) =>
    RoomOut(id: id, apartmentId: 'a1', name: 'x', updatedAt: DateTime(2026));

class _FakePersistence extends RoomPersistenceNotifier {
  _FakePersistence(super.ref);
  @override
  Future<void> ensurePersisted({RoomCreate? override}) async {
    state = AsyncValue.data(PersistedRoom(clientRoomId: 'c', room: _room('r1')));
  }
}

/// Geometry write-backs and wall photos, in the order they reached the server.
final order = <String>[];

class _FakeRepo extends ApartmentRepository {
  _FakeRepo({this.failCreate = false}) : super(ApiClient(baseUrl: 'http://test'));
  final bool failCreate;
  final names = <String, String>{};
  final types = <String?>[];
  final geometries = <String, Map<String, dynamic>>{};
  var _n = 1;
  @override
  Future<RoomOut> createRoom(String apartmentId, RoomCreate body) async {
    if (failCreate) throw Exception('HTTP 500');
    types.add(body.roomType);
    return _room('r${++_n}');
  }

  @override
  Future<List<RoomOut>> listRooms(String apartmentId) async => const [];
  @override
  Future<RoomOut> updateRoom(String roomId,
      {String? name,
      double? ceilingH,
      Map<String, dynamic>? geometry,
      Map<String, dynamic>? surfaces,
      List<dynamic>? furnitureLayout,
      Map<String, dynamic>? state}) async {
    if (name != null) names[roomId] = name;
    if (geometry != null) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
      geometries[roomId] = geometry;
      order.add('patch $roomId');
    }
    return _room(roomId);
  }
}

class _RecordingScan implements RoomScanService {
  final groups = <String, String?>{};
  final thumbnails = <String>[];
  @override
  Future<Map<String, dynamic>> upload(String roomId, ScanResult scan, {String? scanGroup}) async {
    groups[roomId] = scanGroup;
    return {};
  }

  @override
  Future<Map<String, dynamic>> uploadThumbnail(String roomId, Uint8List png) async {
    thumbnails.add(roomId);
    return {};
  }

  /// Room id → the scan whose wall photos were sent for it.
  final frames = <String, ScanResult>{};
  final discarded = <ScanResult>[];

  @override
  Future<bool> uploadWallFrames(String roomId, ScanResult scan) async {
    frames[roomId] = scan;
    order.add('frames $roomId');
    return true;
  }

  @override
  Future<void> discardWallFrames(ScanResult scan) async => discarded.add(scan);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

const _scan = ScanResult(
    room: CapturedRoom(), rawJson: '{}', usdzPath: '/tmp/x.usdz', version: 'roomplan-1');

Uri? _lastStudio;

Future<(_RecordingScan scan, _FakeRepo repo)> _pump(
    WidgetTester tester, FlatScanReviewArgs args, {_FakeRepo? repo}) async {
  _lastStudio = null;
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final scan = _RecordingScan();
  repo ??= _FakeRepo();
  final router = GoRouter(initialLocation: '/review', routes: [
    GoRoute(path: '/review', builder: (_, _) => FlatScanReviewPage(args: args)),
    GoRoute(
      path: '/studio/:roomId',
      builder: (_, state) {
        _lastStudio = state.uri;
        return Scaffold(body: Text('studio ${state.pathParameters['roomId']}'));
      },
    ),
  ]);
  await tester.pumpWidget(ProviderScope(
    overrides: [
      roomPersistenceProvider.overrideWith((r) => _FakePersistence(r)),
      apartmentRepositoryProvider.overrideWithValue(repo),
      roomScanServiceProvider.overrideWithValue(scan),
    ],
    child: MaterialApp.router(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('uz'),
      routerConfig: router,
    ),
  ));
  await tester.pumpAndSettle();
  return (scan, repo);
}

void main() {
  testWidgets('flat review lists every room and opens the studio on the first',
      (tester) async {
    final args = FlatScanReviewArgs(
        drafts: [box(4, 3), box(3, 3, ox: 4.1)], scans: const [_scan, _scan]);
    final (scan, repo) = await _pump(tester, args);
    expect(find.byType(TextField), findsNWidgets(2));
    expect(find.text('1-xona'), findsOneWidget);
    expect(find.text('2-xona'), findsOneWidget);

    final go = find.text('Studiyada ochish');
    await tester.runAsync(() async {
      await tester.tap(go);
      await Future<void>.delayed(const Duration(milliseconds: 500));
    });
    await tester.pumpAndSettle();

    expect(find.text('studio r1'), findsOneWidget);
    expect(_lastStudio!.queryParameters.containsKey('focus'), isFalse);
    expect(scan.groups.keys, ['r1', 'r2']);
    expect(scan.groups['r1'], isNotNull);
    expect(scan.groups['r1'], scan.groups['r2']);
    expect(repo.names, {'r1': '1-xona', 'r2': '2-xona'});
    // Each room's wall photos go after its scan, against its own walls.
    expect(scan.frames.keys, ['r1', 'r2']);
    expect(scan.discarded, isEmpty);
  });

  testWidgets('a room RoomPlan recognised is named and typed by its kind',
      (tester) async {
    final args = FlatScanReviewArgs(drafts: [
      box(4, 3),
      _typed(box(3, 3, ox: 4.1), 'oshxona'),
      _typed(box(3, 3, ox: 7.2), 'hammom'),
    ], scans: const [_scan, _scan, _scan]);
    final (_, repo) = await _pump(tester, args);
    expect(find.text('1-xona'), findsOneWidget);
    expect(find.text('Oshxona'), findsOneWidget);
    expect(find.text('Hammom'), findsOneWidget);

    // Renamed by the owner: RoomPlan's guess at the kind is not sent.
    await tester.enterText(find.widgetWithText(TextField, 'Hammom'), 'Kiyim xona');
    await tester.runAsync(() async {
      await tester.tap(find.text('Studiyada ochish'));
      await Future<void>.delayed(const Duration(milliseconds: 500));
    });
    await tester.pumpAndSettle();
    expect(repo.names, {'r1': '1-xona', 'r2': 'Oshxona', 'r3': 'Kiyim xona'});
    expect(repo.types, ['oshxona', null]);
  });

  testWidgets('flat review shows the partial and dropped notices', (tester) async {
    await _pump(
        tester,
        FlatScanReviewArgs(
            drafts: [box(4, 3)], scans: const [_scan], partial: true, dropped: 2));
    expect(find.text("Skaner to'xtadi — 1 ta xona saqlandi"), findsOneWidget);
    expect(find.text("2 ta xona o'qilmadi va qo'shilmadi"), findsOneWidget);
  });

  testWidgets('rooms that could not be saved are reported', (tester) async {
    final args = FlatScanReviewArgs(
        drafts: [box(4, 3), box(3, 3, ox: 4.1), box(3, 3, ox: 7.2)],
        scans: const [_scan, _scan, _scan]);
    final (scan, _) = await _pump(tester, args, repo: _FakeRepo(failCreate: true));
    await tester.runAsync(() async {
      await tester.tap(find.text('Studiyada ochish'));
      await Future<void>.delayed(const Duration(milliseconds: 500));
    });
    await tester.pumpAndSettle();
    expect(find.text('studio r1'), findsOneWidget);
    expect(find.text('3 ta xonadan 1 tasi saqlandi — qolganlarini qayta skanerlang'),
        findsOneWidget);
    // The photos of the two rooms that were not created are deleted.
    expect(scan.frames.keys, ['r1']);
    expect(scan.discarded, hasLength(2));
  });

  testWidgets('a door added to one room of the flat is written back after its upload',
      (tester) async {
    final l10n = AppLocalizationsUz();
    final args = FlatScanReviewArgs(
        drafts: [box(4, 3), box(3, 3, ox: 4.1)], scans: const [_scan, _scan]);
    order.clear();
    final (_, repo) = await _pump(tester, args);
    expect(find.text(l10n.scanReviewMissedOpeningTitle), findsOneWidget);

    // Room 2's openings: none yet.
    final room2 = find.byKey(const Key('flat-room-openings-1'));
    expect(find.descendant(of: room2, matching: find.text(l10n.flatReviewRoomOpenings(0))),
        findsOneWidget);
    await tester.tap(room2);
    await tester.pumpAndSettle();
    expect(find.textContaining(l10n.scanReviewMissedOpeningTap, findRichText: true), findsOneWidget);

    await tester.tap(find.text(l10n.scanReviewOpeningAdd));
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(
        of: find.byType(BottomSheet).last, matching: find.text(l10n.scanReviewWall(1))));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text(l10n.openingAddToWall));
    await tester.tap(find.text(l10n.openingAddToWall));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.flatReviewRoomOpeningsDone));
    await tester.pumpAndSettle();
    expect(find.descendant(of: room2, matching: find.text(l10n.flatReviewRoomOpenings(1))),
        findsOneWidget);

    await tester.runAsync(() async {
      await tester.tap(find.text('Studiyada ochish'));
      await Future<void>.delayed(const Duration(milliseconds: 500));
    });
    await tester.pumpAndSettle();

    // Only the edited room is written back.
    expect(repo.geometries.keys, ['r2']);
    final walls = (repo.geometries['r2']!['walls'] as List).cast<Map<String, dynamic>>();
    expect((walls[0]['elements'] as List).single['type'], 'eshik');
    // Its photos go after the write-back, so the server ties them to the final walls.
    expect(order.where((e) => e.endsWith('r2')), ['patch r2', 'frames r2']);
  });

  // Office re-scan 2026-12-11: a TV RoomPlan took for a window starts out of the room.
  testWidgets('a TV-shaped window is left out of a flat room and written back without it',
      (tester) async {
    final tv = box(4, 3);
    final withTv = RoomScanDraft(
      plan: withWallOpenings(tv.plan, 0, const [
        RoomOpening(type: 'window', width: 2.24, height: 1.18, position: 0.5, sillHeight: 1.62),
      ]),
      objects: tv.objects,
      worldOrigin: tv.worldOrigin,
    );
    final args = FlatScanReviewArgs(drafts: [withTv, box(3, 3, ox: 4.1)], scans: const [_scan, _scan]);
    order.clear();
    final (_, repo) = await _pump(tester, args);
    await tester.runAsync(() async {
      await tester.tap(find.text('Studiyada ochish'));
      await Future<void>.delayed(const Duration(milliseconds: 500));
    });
    await tester.pumpAndSettle();
    expect(repo.geometries.keys, ['r1']);
    final walls = (repo.geometries['r1']!['walls'] as List).cast<Map<String, dynamic>>();
    expect(walls[0]['elements'] as List, isEmpty);
  });
}
