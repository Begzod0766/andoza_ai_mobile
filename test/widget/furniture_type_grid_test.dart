import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tamir_uy_mobile_flutter/l10n/app_localizations.dart';
import 'package:tamir_uy_mobile_flutter/screens/business/add_product_screen.dart';
import 'package:tamir_uy_mobile_flutter/screens/business/furniture_types.dart';

/// The seller's furniture type (2026-16-16): one 16-tile grid instead of a type
/// dropdown and a separate room dropdown.
Future<void> _pump(
  WidgetTester tester, {
  required String? value,
  required ValueChanged<String> onChanged,
  Locale locale = const Locale('uz'),
  double textScale = 1.0,
  Size size = const Size(390, 844),
}) async {
  await tester.binding.setSurfaceSize(size);
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: locale,
    home: Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
        child: Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: FurnitureTypeGrid(value: value, onChanged: onChanged),
          ),
        ),
      ),
    ),
  ));
  await tester.pumpAndSettle();
}

void main() {
  formTests();

  test('the 16 types in the order sellers see them', () {
    expect(furnitureTypes, [
      'oshxona', 'karavot', 'divan', 'stol', 'stul', 'shkaf', 'bolalar', 'ofis', 'hammom', 'lampa', 'eshik', 'gilam', 'parda', 'maishiy_texnika', 'dekor', 'boshqa',
    ]);
  });

  test('the room follows from the type, only for kitchen, bedroom and bathroom', () {
    expect(roomTypeFor('oshxona'), 'oshxona');
    expect(roomTypeFor('karavot'), 'yotoqxona');
    expect(roomTypeFor('hammom'), 'hammom');
    for (final c in ['divan', 'stol', 'stul', 'shkaf', 'bolalar', 'ofis', 'lampa', 'eshik', 'gilam', 'parda', 'maishiy_texnika', 'dekor', 'boshqa']) {
      expect(roomTypeFor(c), isNull, reason: c);
    }
  });

  testWidgets('all 16 Uzbek labels show', (tester) async {
    await _pump(tester, value: null, onChanged: (_) {});
    for (final label in [
      'Oshxona mebeli', 'Yotoqxona mebeli', 'Divan / kreslo', 'Stol', 'Stul', 'Shkaf / javon',
      'Bolalar mebeli', 'Ofis mebeli', 'Hammom mebeli', 'Lyustra va chiroqlar', '3D eshiklar', 'Gilam','Parda','Maishiy texnika','Dekor','Boshqa',
    ]) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
  });

  testWidgets('every tile fits at 320 pt, Russian, text scale 1.3', (tester) async {
    await _pump(tester, value: 'bolalar', onChanged: (_) {}, locale: const Locale('ru'),
        textScale: 1.3, size: const Size(320, 900));
    expect(tester.takeException(), isNull);
    final grid = tester.getRect(find.byType(FurnitureTypeGrid));
    for (final t in furnitureTypes) {
      final r = tester.getRect(find.byKey(ValueKey('furnitureType_$t')));
      expect(grid.contains(r.topLeft) && grid.contains(r.bottomRight - const Offset(0.01, 0.01)), isTrue,
          reason: '$t $r outside $grid');
    }
  });

  testWidgets('tapping a tile reports its code', (tester) async {
    final picked = <String>[];
    await _pump(tester, value: null, onChanged: picked.add);
    await tester.tap(find.text('Stul'));
    expect(picked, ['stul']);
  });

  testWidgets('an unknown code reads as Boshqa', (tester) async {
    await _pump(tester, value: null, onChanged: (_) {});
    final l10n = AppLocalizations.of(tester.element(find.byType(FurnitureTypeGrid)))!;
    expect(furnitureTypeLabel(l10n, 'kafel'), 'Boshqa');
  });
}

// The add-furniture form itself.
Future<void> _pumpForm(WidgetTester tester) async {
  await tester.binding.setSurfaceSize(const Size(520, 3200));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(ProviderScope(
    child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('uz'),
      home: const AddProductScreen(),
    ),
  ));
  await tester.pumpAndSettle();
}

void formTests() {
  testWidgets('the form shows the type grid and asks no room', (tester) async {
    await _pumpForm(tester);
    expect(find.byType(FurnitureTypeGrid), findsOneWidget);
    expect(find.text('Turi'), findsOneWidget);
    expect(find.text('Xona'), findsNothing);
    expect(find.text('Barcha xonalar'), findsNothing);
  });

  testWidgets('submitting with no type asks for one first', (tester) async {
    await _pumpForm(tester);
    await tester.ensureVisible(find.widgetWithText(FilledButton, '3D model yaratish va qo\'shish'));
    await tester.tap(find.widgetWithText(FilledButton, '3D model yaratish va qo\'shish'));
    await tester.pumpAndSettle();
    expect(find.text('Model turini tanlang'), findsOneWidget);
  });

  testWidgets('choosing «Lyustra va chiroqlar» sets Joylashuv to the ceiling', (tester) async {
    await _pumpForm(tester);
    expect(find.text('Polda'), findsOneWidget);
    await tester.tap(find.text('Lyustra va chiroqlar'));
    await tester.pumpAndSettle();
    expect(find.text('Shiftda'), findsOneWidget);
    expect(find.text('Polda'), findsNothing);

    // The name moves it too: a torsher stands on the floor, a bra hangs on the wall.
    await tester.enterText(find.widgetWithText(TextField, 'Nomi'), 'Torsher');
    await tester.pumpAndSettle();
    expect(find.text('Polda'), findsOneWidget);
    await tester.enterText(find.widgetWithText(TextField, 'Torsher'), 'Bra loft');
    await tester.pumpAndSettle();
    expect(find.text('Devorda'), findsOneWidget);
  });

  testWidgets('a placement picked by hand stays when the name changes', (tester) async {
    await _pumpForm(tester);
    await tester.tap(find.text('Lyustra va chiroqlar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Shiftda'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Polda').last);
    await tester.pumpAndSettle();
    expect(find.text('Polda'), findsOneWidget);

    await tester.enterText(find.widgetWithText(TextField, 'Nomi'), 'Lyustra klassik');
    await tester.pumpAndSettle();
    expect(find.text('Polda'), findsOneWidget);
    expect(find.text('Shiftda'), findsNothing);
  });

  testWidgets('a decorative mirror defaults to wall until the seller overrides it', (tester) async {
    await _pumpForm(tester);
    await tester.tap(find.text('Dekor'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Nomi'), 'Devoriy ko‘zgu');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Devorda'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Polda').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Devoriy ko‘zgu'), 'Devoriy ko‘zgu 2');
    await tester.pumpAndSettle();
    expect(find.text('Polda'), findsOneWidget);
  });

  testWidgets('switching from table to curtain clears the manual floor choice', (tester) async {
    await _pumpForm(tester);
    await tester.tap(find.text('Stol'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Polda'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Polda').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Parda'));
    await tester.pumpAndSettle();
    expect(find.text('Devorda'), findsOneWidget);
    expect(find.text('Polda'), findsNothing);
  });
}
