import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tamir_uy_mobile_flutter/features/room_scan/screen_window.dart';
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

Future<List<SetAsideScreen>> _pump(WidgetTester tester, RoomPlan plan, List<SetAsideScreen> screens) async {
  final kept = <SetAsideScreen>[];
  await tester.pumpWidget(MaterialApp(
    locale: const Locale('uz'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: SingleChildScrollView(
        child: ScanOpeningsEditor(plan: plan, onChanged: (_) {}, screens: screens, onKeepScreen: kept.add),
      ),
    ),
  ));
  await tester.pumpAndSettle();
  return kept;
}

void main() {
  // Office re-scan 2026-12-11: flagging alone still saved the TVs as windows.
  testWidgets('a set-aside TV shows struck through with «Bu deraza»; the real windows stay', (tester) async {
    final r = setAsideScreens(_plan(RoomSource.lidar));
    await _pump(tester, r.plan, r.screens);

    expect(find.text(l10n.scanReviewScreensNote(1)), findsOneWidget);
    final row = find.byKey(const Key('scan-screen-0'));
    expect(find.descendant(of: row, matching: find.text(l10n.scanReviewScreenSetAside)), findsOneWidget);
    final title = tester.widget<Text>(find.descendant(of: row, matching: find.textContaining('2.40 × 1.20 m')));
    expect(title.style!.decoration, TextDecoration.lineThrough);
    // The high window is a window: listed normally, not flagged.
    expect(find.byKey(const Key('scan-opening-1-0')), findsOneWidget);
    expect(find.byKey(const Key('scan-opening-1-1')), findsNothing);
  });

  testWidgets('«Bu deraza» hands the window back', (tester) async {
    final r = setAsideScreens(_plan(RoomSource.lidar));
    final kept = await _pump(tester, r.plan, r.screens);
    await tester.tap(find.text(l10n.scanReviewKeepWindow));
    expect(kept.single.opening, _tv);
  });

  testWidgets('with nothing set aside there is no note', (tester) async {
    await _pump(tester, _plan(RoomSource.arcore), const []);
    expect(find.text(l10n.scanReviewScreensNote(1)), findsNothing);
    expect(find.byKey(const Key('scan-opening-1-0')), findsOneWidget);
    expect(find.byKey(const Key('scan-opening-1-1')), findsOneWidget);
  });
}
