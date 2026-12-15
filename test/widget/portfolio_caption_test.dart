import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tamir_uy_mobile_flutter/l10n/app_localizations.dart';
import 'package:tamir_uy_mobile_flutter/screens/business/portfolio_add_flow.dart';

/// Demo QA 2026-12-15 #4: the caption step disposed its text controller as
/// soon as the dialog's future completed, while the dialog's TextField was
/// still on screen for the closing animation — a red error screen.
void main() {
  Widget app(void Function(BuildContext) onTap) => MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('uz'),
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(onPressed: () => onTap(context), child: const Text('open')),
          ),
        ),
      );

  for (final (button, expected) in [('Yuklash', 'Oshxona, 2025'), ('Bekor qilish', null)]) {
    testWidgets('closing the caption dialog with «$button» throws nothing', (tester) async {
      Future<String?>? result;
      await tester.pumpWidget(app((context) => result = askPortfolioCaption(context)));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'Oshxona, 2025');
      await tester.tap(find.text(button));
      // Frame by frame through the closing animation, where the dialog's
      // TextField still builds.
      for (var i = 0; i < 30; i++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byType(AlertDialog), findsNothing);
      expect(await result, expected);
    });
  }
}
