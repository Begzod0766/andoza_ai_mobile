import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:tamir_uy_mobile_flutter/features/room_scan/models/captured_room.dart';
import 'package:tamir_uy_mobile_flutter/features/room_scan/room_scan_converter.dart';
import 'package:tamir_uy_mobile_flutter/features/room_scan/room_sections.dart';
import 'package:tamir_uy_mobile_flutter/l10n/app_localizations.dart';

/// A 4 m × 3 m room of four walls centred on world ([cx], [cz]).
List<Map<String, dynamic>> _wallsJson({double cx = 0, double cz = 0}) {
  Map<String, dynamic> wall(double x, double z, double angDeg, double len) {
    final a = angDeg * math.pi / 180;
    final c = math.cos(a), s = math.sin(a);
    return {
      'dimensions': [len, 2.7, 0.1],
      'transform': [c, 0, s, 0, 0, 1, 0, 0, -s, 0, c, 0, x, 0, z, 1],
      'confidence': 'high',
    };
  }

  return [
    wall(cx, cz - 1.5, 0, 4),
    wall(cx + 2, cz, 90, 3),
    wall(cx, cz + 1.5, 0, 4),
    wall(cx - 2, cz, 90, 3),
  ];
}

Map<String, dynamic> _section(String label, double x, double z, {int story = 0}) =>
    {'label': label, 'center': [x, -0.4, z], 'story': story};

CapturedRoom _room({
  double cx = 0,
  double cz = 0,
  List<Map<String, dynamic>> sections = const [],
}) =>
    parseCapturedRoom({
      'walls': _wallsJson(cx: cx, cz: cz),
      'roomSections': sections,
    });

void main() {
  group('parseCapturedRoom — sections', () {
    test('reads label, centre and story from roomSections', () {
      final room = parseCapturedRoom({
        'roomSections': [_section('kitchen', 1, 2, story: 1)],
      });
      expect(room.sections, hasLength(1));
      expect(room.sections.single.label, 'kitchen');
      expect(room.sections.single.center, const Vec3(1, -0.4, 2));
      expect(room.sections.single.story, 1);
    });

    test("falls back to Apple's own `sections` key", () {
      final room = parseCapturedRoom({
        'sections': [_section('bedroom', 0, 0)],
      });
      expect(room.sections.single.label, 'bedroom');
    });

    test('old scans and malformed entries give no sections', () {
      expect(parseCapturedRoom({}).sections, isEmpty);
      final room = parseCapturedRoom({
        'roomSections': [
          'x',
          {'label': 3, 'center': [0, 0, 0]},
          {'label': 'kitchen'},
          {'label': 'kitchen', 'center': [0, 0]},
        ],
      });
      expect(room.sections, isEmpty);
    });

    test('a missing story is 0', () {
      final room = parseCapturedRoom({
        'roomSections': [
          {'label': 'kitchen', 'center': [0, 0, 0]},
        ],
      });
      expect(room.sections.single.story, 0);
    });
  });

  group('roomTypeForSectionLabel', () {
    test('maps every RoomPlan label onto an app room type', () {
      expect(roomTypeForSectionLabel('livingRoom'), 'mehmonxona');
      expect(roomTypeForSectionLabel('bedroom'), 'yotoqxona');
      expect(roomTypeForSectionLabel('kitchen'), 'oshxona');
      expect(roomTypeForSectionLabel('bathroom'), 'hammom');
      expect(roomTypeForSectionLabel('diningRoom'), 'mehmonxona');
    });

    test('unidentified and unknown labels give no type', () {
      expect(roomTypeForSectionLabel('unidentified'), isNull);
      expect(roomTypeForSectionLabel('garage'), isNull);
    });
  });

  group('RoomScanConverter — room type from sections', () {
    test('no sections keeps the room untyped (old builds, iOS 15–16)', () {
      final draft = RoomScanConverter.toRoomDraft(_room());
      expect(draft.plan.roomType, isNull);
    });

    test('a single section types the room', () {
      final draft = RoomScanConverter.toRoomDraft(
          _room(sections: [_section('kitchen', 0.3, -0.2)]));
      expect(draft.plan.roomType, 'oshxona');
    });

    test('a single section a little outside the walls still counts', () {
      final draft = RoomScanConverter.toRoomDraft(
          _room(sections: [_section('bathroom', 2.4, 0)]));
      expect(draft.plan.roomType, 'hammom');
    });

    test('unidentified gives no type', () {
      final draft = RoomScanConverter.toRoomDraft(
          _room(sections: [_section('unidentified', 0, 0)]));
      expect(draft.plan.roomType, isNull);
    });

    test('of several sections, the one inside this room wins (multi-room)', () {
      final draft = RoomScanConverter.toRoomDraft(_room(cx: 10, cz: 0, sections: [
        _section('kitchen', 0, 0),
        _section('bedroom', 10.5, 0.4),
        _section('bathroom', 20, 0),
      ]));
      expect(draft.plan.roomType, 'yotoqxona');
    });

    test('several sections and none inside: no guess', () {
      final draft = RoomScanConverter.toRoomDraft(_room(sections: [
        _section('kitchen', 10, 0),
        _section('bedroom', 20, 0),
      ]));
      expect(draft.plan.roomType, isNull);
    });

    test('an unidentified section inside does not hide a labelled one', () {
      final draft = RoomScanConverter.toRoomDraft(_room(sections: [
        _section('unidentified', 0, 0),
        _section('livingRoom', 0.5, 0.5),
      ]));
      expect(draft.plan.roomType, 'mehmonxona');
    });

    test('the walls are untouched by the type', () {
      final typed = RoomScanConverter.toRoomDraft(
          _room(sections: [_section('kitchen', 0, 0)]));
      final plain = RoomScanConverter.toRoomDraft(_room());
      expect(typed.plan.corners, plain.plan.corners);
      expect(typed.plan.ceilingHeightM, plain.plan.ceilingHeightM);
    });
  });

  group('scannedRoomNames', () {
    final uz = lookupAppLocalizations(const Locale('uz'));
    final ru = lookupAppLocalizations(const Locale('ru'));

    test('a typed room is named by its type, an untyped one keeps «N-xona»', () {
      expect(scannedRoomNames(uz, ['oshxona', null, 'hammom']),
          ['Oshxona', '2-xona', 'Hammom']);
    });

    test('repeated types are numbered', () {
      expect(scannedRoomNames(uz, ['yotoqxona', 'oshxona', 'yotoqxona']),
          ['Yotoqxona 1', 'Oshxona', 'Yotoqxona 2']);
    });

    test('in the app language', () {
      expect(scannedRoomNames(ru, ['oshxona']), [ru.roomOshxona]);
    });
  });
}
