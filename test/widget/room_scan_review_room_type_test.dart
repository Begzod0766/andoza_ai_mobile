import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tamir_uy_mobile_flutter/features/room_scan/room_scan_converter.dart';
import 'package:tamir_uy_mobile_flutter/features/room_scan/room_scan_service.dart';
import 'package:tamir_uy_mobile_flutter/geometry/room_geometry.dart';
import 'package:tamir_uy_mobile_flutter/l10n/app_localizations.dart';
import 'package:tamir_uy_mobile_flutter/l10n/app_localizations_uz.dart';
import 'package:tamir_uy_mobile_flutter/models/api/api.dart';
import 'package:tamir_uy_mobile_flutter/models/room_plan.dart';
import 'package:tamir_uy_mobile_flutter/providers/room_persistence_provider.dart';
import 'package:tamir_uy_mobile_flutter/providers/room_provider.dart';
import 'package:tamir_uy_mobile_flutter/screens/scanning/room_scan_review_page.dart';

/// A LiDAR scan of a computer classroom came back `unidentified` and the room
/// was saved with no type (prod, 2026-12-12). The review now asks.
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

class _NoScanService implements RoomScanService {
  @override
  dynamic noSuchMethod(Invocation i) => Future<Map<String, dynamic>>.value(<String, dynamic>{});
}

RoomPlan _plan({String? roomType}) {
  final p = RoomPlan.fromCorners(
    const [Vec2(0, 0), Vec2(8, 0), Vec2(8, 6), Vec2(0, 6)],
    ceilingHeightM: 3.0,
    source: RoomSource.lidar,
  );
  return RoomPlan(
    corners: p.corners, walls: p.walls, ceilingHeightM: p.ceilingHeightM,
    source: p.source, roomType: roomType,
  );
}

Future<ProviderContainer> _pump(WidgetTester tester, RoomPlan plan) async {
  final router = GoRouter(
    initialLocation: '/review',
    routes: [
      GoRoute(
        path: '/review',
        builder: (_, _) => RoomScanReviewPage(
          args: RoomScanReviewArgs(draft: RoomScanDraft(plan: plan, objects: const []), scan: null),
        ),
      ),
      GoRoute(path: '/studio/:roomId', builder: (_, s) => Text('studio ${s.pathParameters['roomId']}')),
    ],
  );
  await tester.pumpWidget(ProviderScope(
    overrides: [
      roomPersistenceProvider.overrideWith((r) => _FakePersistence(r)),
      roomScanServiceProvider.overrideWithValue(_NoScanService()),
    ],
    child: MaterialApp.router(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('uz'),
      routerConfig: router,
    ),
  ));
  await tester.pumpAndSettle();
  return ProviderScope.containerOf(tester.element(find.byType(RoomScanReviewPage)));
}

Future<void> _continue(WidgetTester tester) async {
  await tester.runAsync(() async {
    await tester.tap(find.text('Davom etish'));
    await Future<void>.delayed(const Duration(milliseconds: 500));
  });
  await tester.pumpAndSettle();
}

Future<void> _tapChip(WidgetTester tester, String type) async {
  final chip = find.byKey(ValueKey('roomType_$type'));
  await tester.scrollUntilVisible(chip, 200, scrollable: find.byType(Scrollable).first);
  await tester.ensureVisible(chip);
  await tester.pumpAndSettle();
  await tester.tap(chip);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('an unidentified room asks for its type first, above the plan', (tester) async {
    await _pump(tester, _plan());
    final ask = find.byKey(const Key('scan-room-type-ask'));
    expect(ask, findsOneWidget);
    expect(find.text(l10n.scanReviewRoomTypeUnknown), findsOneWidget);
    expect(tester.getTopLeft(ask).dy, lessThan(tester.getTopLeft(find.byKey(const Key('scan-plan'))).dy));
  });

  testWidgets('continue without a type does not save and says to pick one', (tester) async {
    final container = await _pump(tester, _plan());
    await _continue(tester);
    expect(find.text('studio room-9'), findsNothing);
    expect(container.read(activeRoomPlanProvider), isNull);
    expect(find.text(l10n.scanReviewRoomTypeRequired), findsOneWidget);
  });

  testWidgets('the picked type is saved with the room', (tester) async {
    final container = await _pump(tester, _plan());
    await _tapChip(tester, 'sinf');
    await _continue(tester);
    expect(container.read(activeRoomPlanProvider)!.roomType, 'sinf');
    expect(find.text('studio room-9'), findsOneWidget);
  });

  testWidgets('the picker offers the office, the classroom and the hallway', (tester) async {
    await _pump(tester, _plan());
    for (final t in ['ofis', 'sinf', 'dahliz']) {
      final chip = find.byKey(ValueKey('roomType_$t'));
      await tester.scrollUntilVisible(chip, 200, scrollable: find.byType(Scrollable).last);
      expect(chip, findsOneWidget);
    }
  });

  testWidgets('a type RoomPlan knew is prefilled and nothing is asked', (tester) async {
    final container = await _pump(tester, _plan(roomType: 'yotoqxona'));
    expect(find.text(l10n.scanReviewRoomTypeUnknown), findsNothing);
    final cont = find.text('Davom etish');
    await _continue(tester);
    expect(cont, findsNothing);
    expect(container.read(activeRoomPlanProvider)!.roomType, 'yotoqxona');
  });
}
