import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tamir_uy_mobile_flutter/l10n/app_localizations.dart';
import 'package:tamir_uy_mobile_flutter/models/api/api.dart';
import 'package:tamir_uy_mobile_flutter/providers/apartment_provider.dart';
import 'package:tamir_uy_mobile_flutter/providers/business_provider.dart';
import 'package:tamir_uy_mobile_flutter/providers/estimate_api_provider.dart';
import 'package:tamir_uy_mobile_flutter/providers/masters_provider.dart';
import 'package:tamir_uy_mobile_flutter/repositories/business_repository.dart';
import 'package:tamir_uy_mobile_flutter/repositories/masters_repository.dart';
import 'package:tamir_uy_mobile_flutter/screens/masters/u5_booking_confirmation_screen.dart';

/// Demo QA 2026-12-15 #1: the send-smeta sheet always showed «Mehmonxona
/// ta'miri, 18.0 m²» (a hard-coded title over the app's local placeholder
/// estimate), not the customer's own project.

class _Leads implements BusinessRepository {
  final rooms = <String?>[];

  @override
  Future<void> sendLead(String ustaId, {String? roomId, String? message, String? contactPhone}) async {
    rooms.add(roomId);
  }

  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError('${i.memberName}');
}

const _master = MockMaster(
  master: Master(id: 'usta-1', name: 'Ali Valiyev'),
  trade: Trade.elektrik,
  areaName: '',
  experienceYears: 3,
  isOnline: true,
  isVerified: true,
);

RoomOut _room(String id, String apt, String name, double area, DateTime at) =>
    RoomOut(id: id, apartmentId: apt, name: name, floorArea: area, updatedAt: at);

final _flats = [
  Apartment(
    id: 'a1',
    userId: 'u',
    name: 'Chilonzor kvartira',
    createdAt: DateTime(2026, 12),
    rooms: [_room('r-kitchen', 'a1', 'Oshxona', 9.5, DateTime(2026, 12, 2))],
  ),
  Apartment(
    id: 'a2',
    userId: 'u',
    name: 'Dacha',
    createdAt: DateTime(2026, 12),
    // The newest edit of all: picked first.
    rooms: [_room('r-hall', 'a2', 'Zal', 21.0, DateTime(2026, 12, 10))],
  ),
];

Estimate _estimate(String roomId, int total) => Estimate(
      id: 'e-$roomId',
      roomId: roomId,
      totalUzs: total,
      totalMin: total,
      totalMax: total,
      createdAt: DateTime(2026, 12),
    );

Future<void> _pump(WidgetTester tester, _Leads repo, List<Apartment> flats) async {
  tester.view.physicalSize = const Size(400, 1000);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        businessRepositoryProvider.overrideWithValue(repo),
        apartmentsProvider.overrideWith((ref) async => flats),
        roomEstimateProvider.overrideWith(
          (ref, key) async => _estimate(key.roomId, key.roomId == 'r-hall' ? 31000000 : 12500000),
        ),
      ],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('uz'),
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const U5BookingConfirmationScreen(master: _master)),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

Future<void> _send(WidgetTester tester) async {
  final l10n = await AppLocalizations.delegate.load(const Locale('uz'));
  await tester.enterText(find.byType(TextField).first, '+998 90 123-45-67');
  await tester.tap(find.text(l10n.mastersSend));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('lists the customer\'s own rooms, newest first, and sends the one picked', (tester) async {
    final repo = _Leads();
    await _pump(tester, repo, _flats);

    expect(find.textContaining("Mehmonxona ta'miri"), findsNothing);
    expect(find.text('Dacha'), findsOneWidget);
    expect(find.text('Chilonzor kvartira'), findsOneWidget);
    expect(find.textContaining('21.0 m²'), findsOneWidget);
    expect(find.textContaining('31 000 000'), findsOneWidget);

    // The most recently edited room is chosen to begin with.
    await _send(tester);
    expect(repo.rooms, ['r-hall']);
  });

  testWidgets('another room can be picked', (tester) async {
    final repo = _Leads();
    await _pump(tester, repo, _flats);
    await tester.tap(find.text('Chilonzor kvartira'));
    await tester.pumpAndSettle();
    await _send(tester);
    expect(repo.rooms, ['r-kitchen']);
  });

  testWidgets('with no projects it says so and sends without a room', (tester) async {
    final repo = _Leads();
    await _pump(tester, repo, const []);
    final l10n = await AppLocalizations.delegate.load(const Locale('uz'));
    expect(find.text(l10n.mastersNoProjects), findsOneWidget);
    expect(find.textContaining('m²'), findsNothing);
    await _send(tester);
    expect(repo.rooms, [null]);
  });
}
