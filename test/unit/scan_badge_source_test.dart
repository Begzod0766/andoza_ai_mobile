import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:riverpod/riverpod.dart';
import 'package:tamir_uy_mobile_flutter/l10n/app_localizations.dart';
import 'package:tamir_uy_mobile_flutter/models/api/api.dart';
import 'package:tamir_uy_mobile_flutter/providers/apartment_provider.dart';
import 'package:tamir_uy_mobile_flutter/providers/projects_provider.dart';
import 'package:tamir_uy_mobile_flutter/widgets/design/room_thumbnail.dart';

// Simulator QA 2026-12-21: a room drawn with the quick form showed «SKAN» on
// its Home card. The badge now follows the server's `room_scan`.

Map<String, dynamic> _roomJson({Object? roomScan}) => {
      'id': 'r1',
      'apartment_id': 'a1',
      'name': 'Hammom',
      'updated_at': '2026-12-21T00:00:00Z',
      'room_scan': ?roomScan,
    };

Widget _app(Widget child) => MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('uz'),
      home: Scaffold(body: child),
    );

void main() {
  group('RoomOut.scanned', () {
    test('true when the server sent a room_scan', () {
      expect(RoomOut.fromJson(_roomJson(roomScan: {'walls': []})).scanned, isTrue);
    });
    test('false when room_scan is missing or null', () {
      expect(RoomOut.fromJson(_roomJson()).scanned, isFalse);
      expect(RoomOut.fromJson({..._roomJson(), 'room_scan': null}).scanned, isFalse);
    });
  });

  test('a project is scanned when the room it resumes was scanned', () async {
    RoomOut room(String id, int day, {bool scanned = false}) => RoomOut(
        id: id, apartmentId: 'a1', name: id, updatedAt: DateTime(2026, 12, day), scanned: scanned);
    final c = ProviderContainer(overrides: [
      apartmentsProvider.overrideWith((ref) async => [
            Apartment(
              id: 'a1', userId: 'u', name: 'Uy', createdAt: DateTime(2026),
              rooms: [room('old-scan', 1, scanned: true), room('new-drawn', 2)],
            ),
            Apartment(
              id: 'a2', userId: 'u', name: 'Skan', createdAt: DateTime(2026),
              rooms: [room('scan', 3, scanned: true)],
            ),
          ]),
    ]);
    addTearDown(c.dispose);
    await c.read(apartmentsProvider.future);
    final projects = c.read(projectsProvider).value!;
    expect(projects.firstWhere((p) => p.id == 'a1').scanned, isFalse,
        reason: 'the card resumes the newest room, which was drawn');
    expect(projects.firstWhere((p) => p.id == 'a2').scanned, isTrue);
  });

  group('RoomThumbnail badge', () {
    testWidgets('no «SKAN» on a drawn room', (t) async {
      await t.pumpWidget(_app(const RoomThumbnail(height: 160)));
      expect(find.text('SKAN'), findsNothing);
    });
    testWidgets('«SKAN» on a scanned room', (t) async {
      await t.pumpWidget(_app(const RoomThumbnail(height: 160, scanned: true)));
      expect(find.text('SKAN'), findsOneWidget);
    });
  });
}
