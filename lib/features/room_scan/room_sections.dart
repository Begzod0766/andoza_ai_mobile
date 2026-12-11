import '../../geometry/room_geometry.dart';
import '../../l10n/app_localizations.dart';
import '../../utils/room_type_size.dart';
import 'models/captured_room.dart';

/// RoomPlan's section label (iOS 17+) → the app's room type ([kRoomTypes]).
/// A dining room goes to the living room: in a flat here the table stands
/// there, and «oshxona» would bring a kitchen's sink and tiles into the
/// estimate. `unidentified` and anything unknown → null (no guess).
String? roomTypeForSectionLabel(String label) => switch (label) {
      'livingRoom' || 'diningRoom' => 'mehmonxona',
      'bedroom' => 'yotoqxona',
      'kitchen' => 'oshxona',
      'bathroom' => 'hammom',
      _ => null,
    };

/// The room type of the room whose walls trace [worldCorners] (world XZ, as
/// `Vec2(x, z)`), from the scan's [sections].
///
/// A section whose centre lies inside the walls is this room's (a multi-room
/// scan reports the neighbours' sections too). With none inside, a lone
/// section is taken: in a one-room scan it can only be this room's, even
/// when its centre falls just past a wall. Otherwise null.
String? roomTypeForSections(List<ScanSection> sections, List<Vec2> worldCorners) {
  final typed = [
    for (final s in sections)
      if (roomTypeForSectionLabel(s.label) case final type?)
        (type: type, at: Vec2(s.center.x, s.center.z)),
  ];
  if (typed.isEmpty) return null;
  if (worldCorners.length >= 3) {
    for (final t in typed) {
      if (_inside(t.at, worldCorners)) return t.type;
    }
  }
  return sections.length == 1 ? typed.single.type : null;
}

bool _inside(Vec2 p, List<Vec2> poly) {
  var inside = false;
  for (var i = 0, j = poly.length - 1; i < poly.length; j = i++) {
    final a = poly[i], b = poly[j];
    if ((a.y > p.y) != (b.y > p.y) &&
        p.x < (b.x - a.x) * (p.y - a.y) / (b.y - a.y) + a.x) {
      inside = !inside;
    }
  }
  return inside;
}

/// The names a multi-room scan's rooms start with: a typed room is called by
/// its type («Oshxona»; repeated types numbered «Yotoqxona 1», «Yotoqxona 2»),
/// an untyped one keeps the old «N-xona».
List<String> scannedRoomNames(AppLocalizations l10n, List<String?> types) {
  final total = <String, int>{};
  for (final t in types) {
    if (t != null) total[t] = (total[t] ?? 0) + 1;
  }
  final seen = <String, int>{};
  return [
    for (var i = 0; i < types.length; i++)
      switch (types[i]) {
        null => l10n.scanRoomN(i + 1),
        final t when total[t]! > 1 =>
          '${roomTypeLabel(l10n, t)} ${seen[t] = (seen[t] ?? 0) + 1}',
        final t => roomTypeLabel(l10n, t),
      },
  ];
}
