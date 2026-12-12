import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tamir_uy_mobile_flutter/features/room_scan/room_scan_service.dart';
import 'package:tamir_uy_mobile_flutter/l10n/app_localizations.dart';
import 'package:tamir_uy_mobile_flutter/screens/scanning/scan_mode_sheet.dart';

void main() {
  /// Opens the sheet; the returned record's `got()` is its answer so far.
  Future<ScanModeChoice? Function()> open(WidgetTester tester, {required bool multiRoom}) async {
    late BuildContext ctx;
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('uz'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(builder: (c) {
        ctx = c;
        return const Scaffold();
      }),
    ));
    ScanModeChoice? got;
    var done = false;
    showScanModeSheet(ctx, multiRoom: multiRoom).then((v) {
      got = v;
      done = true;
    });
    await tester.pumpAndSettle();
    return () {
      expect(done, isTrue, reason: 'the sheet is still open');
      return got;
    };
  }

  testWidgets('both cards explain what they give; Real is chosen by default', (tester) async {
    await open(tester, multiRoom: false);
    expect(find.text('Skaner turi'), findsOneWidget);
    expect(find.text('Oddiy'), findsOneWidget);
    expect(find.text("Xona o'lchami, deraza va eshik"), findsOneWidget);
    expect(find.text('Real'), findsOneWidget);
    expect(find.text("Xonaning haqiqiy ranglari va jihozlari, 3D'da real ko'rinish"), findsOneWidget);
    final real = tester.widget<Semantics>(find.ancestor(
        of: find.text('Real'), matching: find.byWidgetPredicate(
            (w) => w is Semantics && w.properties.selected != null)).first);
    expect(real.properties.selected, isTrue);
  });

  testWidgets('start without touching the cards → a real single-room scan', (tester) async {
    final got = await open(tester, multiRoom: false);
    await tester.tap(find.text('Skanerni boshlash'));
    await tester.pumpAndSettle();
    expect(got(), (mode: ScanMode.real, flat: false));
  });

  testWidgets('pick Oddiy, then several rooms → a simple flat scan', (tester) async {
    final got = await open(tester, multiRoom: true);
    expect(find.text('Skanerni boshlash'), findsNothing);
    await tester.tap(find.text('Oddiy'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bir nechta xona (kvartira)'));
    await tester.pumpAndSettle();
    expect(got(), (mode: ScanMode.simple, flat: true));
  });

  testWidgets('dismissed → null', (tester) async {
    final got = await open(tester, multiRoom: true);
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    expect(got(), isNull);
  });
}
