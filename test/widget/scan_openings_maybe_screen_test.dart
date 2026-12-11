import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tamir_uy_mobile_flutter/geometry/room_geometry.dart';
import 'package:tamir_uy_mobile_flutter/l10n/app_localizations.dart';
import 'package:tamir_uy_mobile_flutter/l10n/app_localizations_uz.dart';
import 'package:tamir_uy_mobile_flutter/models/room_plan.dart';
import 'package:tamir_uy_mobile_flutter/screens/scanning/scan_openings_editor.dart';

final l10n = AppLocalizationsUz();
const _tv = RoomOpening(type: 'window', width: 2.4, height: 1.2, position: 0.5, sillHeight: 1.62);
const _high = RoomOpening(type: 'window', width: 2.0, height: 0.6, position: 0.3, sillHeight: 3.59);

RoomPlan _plan(RoomSource source) => withWallOpenings(
      RoomPlan.fromCorners(
        const [Vec2(0, 0), Vec2(11, 0), Vec2(11, 5.5), Vec2(0, 5.5)],
        ceilingHeightM: 4.4,
        source: source,
      ),
      1,
      const [_tv, _high],
    );

Future<List<RoomPlan>> _pump(WidgetTester tester, RoomPlan plan) async {
  final changes = <RoomPlan>[];
  await tester.pumpWidget(MaterialApp(
    locale: const Locale('uz'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: SingleChildScrollView(child: ScanOpeningsEditor(plan: plan, onChanged: changes.add)),
    ),
  ));
  await tester.pumpAndSettle();
  return changes;
}

void main() {
  testWidgets('a LiDAR window shaped like a TV is marked for the user to check', (tester) async {
    await _pump(tester, _plan(RoomSource.lidar));

    expect(find.text(l10n.scanReviewMaybeScreenNote), findsOneWidget);
    // Only the TV-shaped one, not the high window.
    expect(find.textContaining(l10n.scanReviewMaybeScreen), findsOneWidget);
    expect(
      find.descendant(of: find.byKey(const Key('scan-opening-1-0')), matching: find.textContaining(l10n.scanReviewMaybeScreen)),
      findsOneWidget,
    );
  });

  testWidgets('the user deletes it from its sheet; nothing is dropped without them', (tester) async {
    final changes = await _pump(tester, _plan(RoomSource.lidar));
    expect(changes, isEmpty);

    await tester.tap(find.byKey(const Key('scan-opening-1-0')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text(l10n.openingDelete));
    await tester.tap(find.text(l10n.openingDelete));
    await tester.pumpAndSettle();

    expect(changes.single.walls[1].openings.single.sillHeight, 3.59);
  });

  testWidgets('windows drawn by hand on Android are not second-guessed', (tester) async {
    await _pump(tester, _plan(RoomSource.arcore));
    expect(find.text(l10n.scanReviewMaybeScreenNote), findsNothing);
    expect(find.textContaining(l10n.scanReviewMaybeScreen), findsNothing);
  });
}
