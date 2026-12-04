import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tamir_uy_mobile_flutter/l10n/app_localizations.dart';
import 'package:tamir_uy_mobile_flutter/widgets/shop/quantity_stepper.dart';

Widget _host(Widget child) => MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('uz'),
      home: Scaffold(body: Center(child: child)),
    );

class _Holder extends StatefulWidget {
  const _Holder({this.max = 9999, this.start = 12});
  final double max;
  final double start;
  @override
  State<_Holder> createState() => _HolderState();
}

class _HolderState extends State<_Holder> {
  late double value = widget.start;
  @override
  Widget build(BuildContext context) => QuantityStepper(
        value: value,
        unitLabel: 'rulon',
        max: widget.max,
        buttonSize: 48,
        onChanged: (v) => setState(() => value = v),
      );
}

void main() {
  testWidgets('the buttons are the size asked for, at least 44 pt', (tester) async {
    await tester.pumpWidget(_host(const _Holder()));
    final minus = tester.getSize(find.byKey(const ValueKey('qty-minus')));
    final plus = tester.getSize(find.byKey(const ValueKey('qty-plus')));
    expect(minus, const Size(48, 48));
    expect(plus, const Size(48, 48));
    expect(find.text('12 rulon'), findsOneWidget);
  });

  testWidgets('plus and minus step by one and stop at 1', (tester) async {
    await tester.pumpWidget(_host(const _Holder(start: 2)));
    await tester.tap(find.byKey(const ValueKey('qty-plus')));
    await tester.pump();
    expect(find.text('3 rulon'), findsOneWidget);
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.byKey(const ValueKey('qty-minus')));
      await tester.pump();
    }
    expect(find.text('1 rulon'), findsOneWidget);
  });

  testWidgets('tapping the number lets you type it', (tester) async {
    await tester.pumpWidget(_host(const _Holder()));
    await tester.tap(find.text('12 rulon'));
    await tester.pumpAndSettle();
    final field = find.byType(TextField);
    expect(field, findsOneWidget);
    expect(tester.widget<TextField>(field).keyboardType, const TextInputType.numberWithOptions(decimal: true));
    await tester.enterText(field, '120');
    await tester.tap(find.text('Tayyor'));
    await tester.pumpAndSettle();
    expect(find.text('120 rulon'), findsOneWidget);
  });

  testWidgets('a typed number is kept within 1 and the limit', (tester) async {
    await tester.pumpWidget(_host(const _Holder(max: 9999)));
    await tester.tap(find.text('12 rulon'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '50000');
    await tester.tap(find.text('Tayyor'));
    await tester.pumpAndSettle();
    expect(find.text('9999 rulon'), findsOneWidget);

    await tester.tap(find.text('9999 rulon'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '0');
    await tester.tap(find.text('Tayyor'));
    await tester.pumpAndSettle();
    expect(find.text('1 rulon'), findsOneWidget);
  });

  testWidgets('a decimal typed with a comma is understood', (tester) async {
    await tester.pumpWidget(_host(const _Holder()));
    await tester.tap(find.text('12 rulon'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '24,5');
    await tester.tap(find.text('Tayyor'));
    await tester.pumpAndSettle();
    expect(find.text('24.5 rulon'), findsOneWidget);
  });

  testWidgets('cancelling the dialog keeps the number', (tester) async {
    await tester.pumpWidget(_host(const _Holder()));
    await tester.tap(find.text('12 rulon'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '77');
    await tester.tap(find.text('Bekor qilish'));
    await tester.pumpAndSettle();
    expect(find.text('12 rulon'), findsOneWidget);
  });
}
