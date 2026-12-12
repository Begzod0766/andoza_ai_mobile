import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tamir_uy_mobile_flutter/l10n/app_localizations.dart';
import 'package:tamir_uy_mobile_flutter/utils/room_type_size.dart';
import 'package:tamir_uy_mobile_flutter/widgets/room/room_type_picker.dart';

/// The scan review's room-type grid (2026-12-12): every type on screen at once,
/// as icon tiles, instead of a sideways row of chips that spilled out of the card.
Future<void> _pump(
  WidgetTester tester, {
  required String? value,
  required ValueChanged<String> onPicked,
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
          body: Padding(
            // The review page's screen padding (20), the card's padding (16) and
            // its red border (1.5): the grid's real width in the ask card.
            padding: const EdgeInsets.symmetric(horizontal: 37.5, vertical: 32),
            child: Column(children: [RoomTypeGrid(value: value, onPicked: onPicked)]),
          ),
        ),
      ),
    ),
  ));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('all ten tiles fit at 320pt and text scale 1.3', (tester) async {
    await _pump(
      tester,
      value: 'kabinet',
      onPicked: (_) {},
      locale: const Locale('ru'),
      textScale: 1.3,
      size: const Size(320, 700),
    );
    expect(tester.takeException(), isNull);
    final grid = tester.getRect(find.byType(RoomTypeGrid));
    final screen = Offset.zero & const Size(320, 700);
    for (final type in kRoomTypes) {
      final tile = find.byKey(ValueKey('roomType_$type'));
      expect(tile, findsOneWidget, reason: type);
      final r = tester.getRect(tile);
      expect(grid.contains(r.topLeft) && grid.contains(r.bottomRight - const Offset(0.01, 0.01)), isTrue,
          reason: '$type $r outside $grid');
      expect(screen.contains(r.bottomRight - const Offset(0.01, 0.01)), isTrue, reason: '$type off screen');
      expect(r.height, greaterThanOrEqualTo(48), reason: type);
    }
  });

  testWidgets('the longest Russian labels wrap instead of overflowing', (tester) async {
    await _pump(tester, value: null, onPicked: (_) {}, locale: const Locale('ru'),
        textScale: 1.3, size: const Size(320, 700));
    expect(tester.takeException(), isNull);
    for (final name in ['Домашний кабинет', 'Учебный класс', 'Прихожая']) {
      final label = tester.renderObject<RenderParagraph>(find.text(name));
      expect(label.didExceedMaxLines, isFalse, reason: name);
      // No word is split: as many lines as words at most, and no line wider than the tile.
      final lines = label.getBoxesForSelection(
        TextSelection(baseOffset: 0, extentOffset: name.length),
      ).map((b) => b.top).toSet().length;
      expect(lines, lessThanOrEqualTo(name.split(' ').length), reason: name);
    }
  });

  testWidgets('tapping a tile reports it, picked tile included', (tester) async {
    final picked = <String>[];
    await _pump(tester, value: 'ofis', onPicked: picked.add);
    await tester.tap(find.byKey(const ValueKey('roomType_ofis')));
    await tester.tap(find.byKey(const ValueKey('roomType_sinf')));
    expect(picked, ['ofis', 'sinf']);
  });

  testWidgets('picked tile is marked selected', (tester) async {
    final handle = tester.ensureSemantics();
    await _pump(tester, value: 'ofis', onPicked: (_) {});
    expect(
      tester.getSemantics(find.byKey(const ValueKey('roomType_ofis'))),
      isSemantics(isSelected: true, isButton: true, label: 'Ofis'),
    );
    expect(
      tester.getSemantics(find.byKey(const ValueKey('roomType_sinf'))),
      isSemantics(isSelected: false, isButton: true, label: "O'quv xonasi"),
    );
    handle.dispose();
  });

  testWidgets('kabinet is labelled Uy kabineti', (tester) async {
    await _pump(tester, value: null, onPicked: (_) {});
    expect(find.text('Uy kabineti'), findsOneWidget);
  });

  test('every type has its own icon', () {
    final icons = {for (final t in kRoomTypes) roomTypeIcon(t)};
    expect(icons.length, kRoomTypes.length);
    expect(roomTypeIcon('nope'), Icons.home_outlined);
  });
}
