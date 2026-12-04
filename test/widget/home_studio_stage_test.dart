import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tamir_uy_mobile_flutter/models/api/api.dart';
import 'package:tamir_uy_mobile_flutter/providers/apartment_provider.dart';
import 'package:tamir_uy_mobile_flutter/repositories/apartment_repository.dart';
import 'package:tamir_uy_mobile_flutter/screens/home/home_with_projects_screen.dart';

import '../support/localized_pump.dart';

/// QA K3: the Home card and its stage picker show the web Studio's stage
/// list (7, or 9 for a bathroom/kitchen), not the app's 8-stage enum.

class _FakeRepo implements ApartmentRepository {
  _FakeRepo({this.fail = false, this.gate});
  final bool fail;
  final stages = <int?>[];

  /// When set, a save waits for it — a slow network.
  final Completer<void>? gate;

  @override
  Future<Apartment> updateApartment(String id,
      {int? renovationStage, String? name, String? address}) async {
    if (gate != null) await gate!.future;
    // Prod rejects 9 with a 422 until andoza_ai raises le=8 → le=9.
    if (fail) throw Exception('422');
    stages.add(renovationStage);
    return _flat(id, renovationStage ?? 1, null);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Apartment _flat(String id, int stage, String? roomType) => Apartment(
      id: id,
      userId: 'u1',
      name: 'Uyim',
      createdAt: DateTime(2026),
      renovationStage: stage,
      rooms: [
        RoomOut(
          id: 'r1',
          apartmentId: id,
          name: 'Xona',
          roomType: roomType,
          updatedAt: DateTime(2026),
        ),
      ],
    );

Future<_FakeRepo> _pump(WidgetTester tester,
    {required int stage,
    String? roomType,
    bool fail = false,
    Completer<void>? gate}) async {
  final repo = _FakeRepo(fail: fail, gate: gate);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        apartmentsProvider
            .overrideWith((ref) async => [_flat('a1', stage, roomType)]),
        apartmentRepositoryProvider.overrideWithValue(repo),
      ],
      child: wrapLocalized(
        const Scaffold(body: HomeWithProjectsScreen()),
        withProviderScope: false,
      ),
    ),
  );
  await tester.pumpAndSettle();
  return repo;
}

Future<void> _openPicker(WidgetTester tester) async {
  await tester.ensureVisible(find.byIcon(Icons.edit_outlined));
  await tester.tap(find.byIcon(Icons.edit_outlined));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('an ordinary room: «Bosqich 3/7» and a 7-segment bar', (tester) async {
    await _pump(tester, stage: 3, roomType: 'yotoqxona');
    expect(find.textContaining('Bosqich 3/7'), findsWidgets);
    expect(find.textContaining('/8'), findsNothing);
  });

  testWidgets('an old stage 8 on an ordinary room clamps to 7/7', (tester) async {
    await _pump(tester, stage: 8);
    expect(find.textContaining('Bosqich 7/7'), findsWidgets);
  });

  testWidgets('a bathroom: «Bosqich 1/9», the picker lists the 9 Studio stages',
      (tester) async {
    await _pump(tester, stage: 1, roomType: 'hammom');
    expect(find.textContaining('Bosqich 1/9'), findsWidgets);
    await _openPicker(tester);
    expect(find.text('Bosqich 1/9 · Quvurlar'), findsOneWidget);
    expect(find.text('Bosqich 7/9 · Jihozlar'), findsOneWidget);
    expect(find.text('Bosqich 9/9 · Mebel'), findsOneWidget);
  });

  testWidgets('picking a stage saves its 1-based position', (tester) async {
    final repo = await _pump(tester, stage: 1, roomType: 'oshxona');
    await _openPicker(tester);
    await tester.ensureVisible(find.text('Bosqich 9/9 · Mebel'));
    await tester.tap(find.text('Bosqich 9/9 · Mebel'));
    await tester.pumpAndSettle();
    expect(repo.stages, [9]);
  });

  testWidgets('the picker of an ordinary room has no plumbing stages', (tester) async {
    await _pump(tester, stage: 1, roomType: 'mehmonxona');
    await _openPicker(tester);
    expect(find.text('Bosqich 5/7 · Montaj'), findsOneWidget);
    expect(find.textContaining('Quvurlar'), findsNothing);
    expect(find.textContaining('Jihozlar'), findsNothing);
  });

  testWidgets('a rejected save (backend still le=8) shows the error snackbar',
      (tester) async {
    await _pump(tester, stage: 1, roomType: 'hammom', fail: true);
    await _openPicker(tester);
    await tester.ensureVisible(find.text('Bosqich 9/9 · Mebel'));
    await tester.tap(find.text('Bosqich 9/9 · Mebel'));
    await tester.pumpAndSettle();
    expect(find.text("Bosqichni saqlab bo'lmadi"), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  // Simulator 2026-12-04: picking a stage and swiping the sheet down before the
  // save returned popped Home too (navigator '!_debugLocked', black screen).
  testWidgets('dismissing the sheet while a save is in flight keeps Home',
      (tester) async {
    final gate = Completer<void>();
    final repo = await _pump(tester, stage: 1, roomType: 'yotoqxona', gate: gate);
    await _openPicker(tester);
    await tester.tap(find.text('Bosqich 2/7 · Shpaklovka'));
    await tester.pump(const Duration(milliseconds: 50));
    // The user swipes the sheet away (a barrier tap here) before the PATCH
    // returns, while the sheet is still on its way out.
    await tester.tapAt(const Offset(200, 40));
    await tester.pump(const Duration(milliseconds: 50));
    gate.complete();
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byType(HomeWithProjectsScreen), findsOneWidget);
    expect(find.text('Bosqich 2/7 · Shpaklovka'), findsNothing);
    expect(repo.stages, [2]);
  });

  testWidgets('a double tap on a stage saves once and keeps Home', (tester) async {
    final repo = await _pump(tester, stage: 1, roomType: 'yotoqxona');
    await _openPicker(tester);
    await tester.tap(find.text('Bosqich 3/7 · Bo\'yoq/Oboi'));
    await tester.pump();
    await tester.tap(find.text('Bosqich 3/7 · Bo\'yoq/Oboi'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byType(HomeWithProjectsScreen), findsOneWidget);
    expect(repo.stages, [3]);
  });
}
