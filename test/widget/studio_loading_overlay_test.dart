import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tamir_uy_mobile_flutter/l10n/app_localizations.dart';
import 'package:tamir_uy_mobile_flutter/screens/studio/studio_loading_overlay.dart';

Widget _app(Locale locale) => MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const Scaffold(
        body: Stack(children: [
          // Stands in for the WebView (e.g. the bootstrap favicon page).
          Positioned.fill(child: ColoredBox(color: Colors.blue, child: Text('raw page'))),
          Positioned.fill(child: StudioLoadingOverlay()),
        ]),
      ),
    );

void main() {
  // Owner report 2026-12-10: the bootstrap SVG showed stretched across the
  // screen with the spinner drawn on its logo.
  testWidgets('covers the page with a small logo, the spinner under it and one line',
      (tester) async {
    await tester.pumpWidget(_app(const Locale('uz')));

    final box = tester.widget<ColoredBox>(find.descendant(
      of: find.byType(StudioLoadingOverlay),
      matching: find.byType(ColoredBox),
    ).first);
    expect(box.color.a, 1.0, reason: 'opaque: nothing under it shows');

    final logo = tester.getRect(find.byType(Image));
    expect(logo.width, StudioLoadingOverlay.logoSize);
    final spinner = tester.getRect(find.byType(CircularProgressIndicator));
    expect(spinner.top, greaterThan(logo.bottom), reason: 'spinner below the logo');
    expect(find.text('Studio yuklanmoqda…'), findsOneWidget);
  });

  testWidgets('speaks the app language', (tester) async {
    await tester.pumpWidget(_app(const Locale('ru')));
    expect(find.text('Студия загружается…'), findsOneWidget);
    await tester.pumpWidget(_app(const Locale('en')));
    await tester.pump();
    expect(find.text('Loading the Studio…'), findsOneWidget);
  });
}
