import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';

/// The backend's room types (`RoomType` in the web `app/schemas/room.py`), in
/// the order the web wizard shows them.
const kRoomTypes = [
  'mehmonxona',
  'yotoqxona',
  'bolalar',
  'oshxona',
  'kabinet',
  'hammom',
  'balkon',
  // Kinds RoomPlan cannot name (2026-12-12): a hallway, an office, a classroom.
  'dahliz',
  'ofis',
  'sinf',
];

/// A room's starting walls: [length] is walls A/C, [width] walls B/D (metres).
typedef RoomSize = ({double length, double width});

/// A new room's usual size by type — the same table as the web wizard
/// (`frontend/src/lib/roomTypeSize.ts`, wall A × wall B).
const Map<String, RoomSize> kRoomTypeSizeM = {
  'hammom': (length: 2.5, width: 2.0),
  'oshxona': (length: 3.0, width: 3.0),
  'yotoqxona': (length: 4.0, width: 3.5),
  'bolalar': (length: 3.5, width: 3.0),
  'mehmonxona': (length: 5.0, width: 4.0),
  'kabinet': (length: 3.0, width: 2.5),
  'balkon': (length: 3.0, width: 1.2),
  'dahliz': (length: 4.0, width: 1.5),
  'ofis': (length: 6.0, width: 5.0),
  'sinf': (length: 8.0, width: 6.0),
};

/// The app wizard's size for a room with no type (unchanged from before types).
const RoomSize kNoTypeSizeM = (length: 4.5, width: 3.2);

RoomSize _sizeOf(String? type) => kRoomTypeSizeM[type] ?? kNoTypeSizeM;

bool _same(double a, double b) => (a - b).abs() < 1e-6;

/// The walls a room should take when its type changes from [prev] to [next],
/// or null to leave them. Only an untouched room changes: no doors or windows
/// yet ([hasOpenings] false) and still at the size [prev] gave it. Walls the
/// user has set are never overwritten.
RoomSize? sizeForRoomType({
  required double length,
  required double width,
  required bool hasOpenings,
  required String? prev,
  required String? next,
}) {
  if (hasOpenings || prev == next) return null;
  final from = _sizeOf(prev);
  if (!_same(length, from.length) || !_same(width, from.width)) return null;
  final to = _sizeOf(next);
  if (_same(to.length, length) && _same(to.width, width)) return null;
  return to;
}

/// The label for room [type] in the app's language.
String roomTypeLabel(AppLocalizations l10n, String type) => switch (type) {
      'mehmonxona' => l10n.roomMehmonxona,
      'yotoqxona' => l10n.roomYotoqxona,
      'bolalar' => l10n.roomBolalar,
      'oshxona' => l10n.roomOshxona,
      'kabinet' => l10n.roomKabinet,
      'hammom' => l10n.roomHammom,
      'balkon' => l10n.roomBalkon,
      'dahliz' => l10n.roomDahliz,
      'ofis' => l10n.roomOfis,
      'sinf' => l10n.roomSinf,
      _ => type,
    };

/// The icon of room [type] on the scan review's type grid.
IconData roomTypeIcon(String type) => switch (type) {
      'mehmonxona' => Icons.weekend_outlined,
      'yotoqxona' => Icons.bed_outlined,
      'bolalar' => Icons.child_care_outlined,
      'oshxona' => Icons.kitchen_outlined,
      'kabinet' => Icons.menu_book_outlined,
      'hammom' => Icons.bathtub_outlined,
      'balkon' => Icons.balcony_outlined,
      'dahliz' => Icons.door_front_door_outlined,
      'ofis' => Icons.business_center_outlined,
      'sinf' => Icons.school_outlined,
      _ => Icons.home_outlined,
    };

/// The name the wizard gives a new room: its type's label when one is picked
/// («Ванная», «Кухня»), else the old default (mobile QA 2026-11-18: every room
/// was «Ремонт гостиной», a bathroom too).
String wizardRoomName(AppLocalizations l10n, String? roomType) =>
    roomType == null
        ? l10n.roomSetupDefaultProjectName
        : roomTypeLabel(l10n, roomType);

/// The names a room gets when made without one, in every app language (and
/// the web's). Lower-case.
const _kDefaultRoomNames = {
  'xona',
  'комната',
  'room',
  "mehmonxona ta'miri",
  'ремонт гостиной',
  'living room renovation',
};

final _numberSuffix = RegExp(r'\s+\d+$');

/// The name a room is shown by — the web's `roomShownName`
/// (frontend/src/lib/roomList.ts). A room still on a default name («Xona»,
/// maybe numbered) whose kind is known shows the kind; a name the person typed
/// is never replaced (room-types QA 2026-12-03, K4).
String roomShownName(AppLocalizations l10n, String? name, String? type) {
  final n = (name ?? '').trim();
  final base = n.replaceFirst(_numberSuffix, '').toLowerCase();
  final isDefault = n.isEmpty || _kDefaultRoomNames.contains(base);
  if (isDefault && kRoomTypes.contains(type)) return roomTypeLabel(l10n, type!);
  return n.isEmpty ? l10n.roomDefaultName : n;
}

/// [roomShownName] for a list of `(name, type)` rooms; names that repeat are
/// numbered in list order, as the web's room list does.
List<String> roomShownNames(AppLocalizations l10n, List<(String?, String?)> rooms) {
  final names = [for (final (n, t) in rooms) roomShownName(l10n, n, t)];
  final total = <String, int>{};
  for (final n in names) {
    total[n] = (total[n] ?? 0) + 1;
  }
  final seen = <String, int>{};
  return [
    for (final n in names)
      if (total[n]! > 1) '$n ${seen[n] = (seen[n] ?? 0) + 1}' else n,
  ];
}
