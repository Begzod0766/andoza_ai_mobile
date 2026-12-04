import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tamir_uy_mobile_flutter/l10n/app_localizations.dart';
import 'package:tamir_uy_mobile_flutter/models/api/room_out.dart';
import 'package:tamir_uy_mobile_flutter/utils/room_type_size.dart';

// Room-types QA 2026-12-03 (K4): the project's «Xonalar» list showed «Xona»
// for a bedroom and a children's room while the Studio showed the kind. The
// web's `roomShownName` (frontend/src/lib/roomList.ts) is the rule.
void main() {
  final uz = lookupAppLocalizations(const Locale('uz'));
  final ru = lookupAppLocalizations(const Locale('ru'));

  test('a room on the default name shows its kind', () {
    expect(roomShownName(uz, 'Xona', 'yotoqxona'), uz.roomYotoqxona);
    expect(roomShownName(uz, 'Xona 2', 'bolalar'), uz.roomBolalar);
    expect(roomShownName(ru, 'Комната', 'hammom'), ru.roomHammom);
    expect(roomShownName(uz, 'room', 'oshxona'), uz.roomOshxona);
    expect(roomShownName(uz, '', 'balkon'), uz.roomBalkon);
  });

  test('a typed name is never replaced', () {
    expect(roomShownName(uz, 'Aliyning xonasi', 'bolalar'), 'Aliyning xonasi');
  });

  test('without a known kind the name stays', () {
    expect(roomShownName(uz, 'Xona', null), 'Xona');
    expect(roomShownName(uz, 'Xona', 'garaj'), 'Xona');
    expect(roomShownName(uz, '  ', null), uz.roomDefaultName);
  });

  test('repeated names are numbered in list order', () {
    expect(roomShownNames(uz, [('Xona', 'yotoqxona'), ('Xona', 'yotoqxona'), ('Mehmonxona', null)]),
        ['${uz.roomYotoqxona} 1', '${uz.roomYotoqxona} 2', 'Mehmonxona']);
  });

  test('RoomOut reads room_type', () {
    final r = RoomOut.fromJson({
      'id': 'r1',
      'apartment_id': 'a1',
      'name': 'Xona',
      'room_type': 'yotoqxona',
      'updated_at': '2026-12-03T10:00:00Z',
    });
    expect(r.roomType, 'yotoqxona');
  });
}
