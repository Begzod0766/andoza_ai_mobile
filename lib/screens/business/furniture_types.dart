import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../widgets/common/icon_tile_grid.dart';

/// The seller's 12 model types, in the order they are offered (2026-12-12).
/// Same codes as the backend's `FURNITURE_CATEGORIES`: the first seven old codes keep
/// their meaning (scan matching and the AI designer read them); only `karavot` now
/// reads «Yotoqxona mebeli» and `lampa` «Lyustra va chiroqlar» (2026-12-13: sellers looked
/// for «Lyustra» and did not find «Yoritish»).
const furnitureTypes = [
  'oshxona',
  'karavot',
  'divan',
  'stol',
  'stul',
  'shkaf',
  'bolalar',
  'ofis',
  'hammom',
  'lampa',
  'eshik',
  'boshqa',
];

/// The type's name; an unknown code reads as «Boshqa».
String furnitureTypeLabel(AppLocalizations l, String code) => switch (code) {
      'oshxona' => l.furnitureTypeOshxona,
      'karavot' => l.furnitureTypeKaravot,
      'divan' => l.furnitureTypeDivan,
      'stol' => l.furnitureTypeStol,
      'stul' => l.furnitureTypeStul,
      'shkaf' => l.furnitureTypeShkaf,
      'bolalar' => l.furnitureTypeBolalar,
      'ofis' => l.furnitureTypeOfis,
      'hammom' => l.furnitureTypeHammom,
      'lampa' => l.furnitureTypeLampa,
      'eshik' => l.doorModelType,
      _ => l.furnitureTypeBoshqa,
    };

IconData furnitureTypeIcon(String code) => switch (code) {
      'oshxona' => Icons.kitchen_outlined,
      'karavot' => Icons.bed_outlined,
      'divan' => Icons.weekend_outlined,
      'stol' => Icons.table_restaurant_outlined,
      'stul' => Icons.chair_alt_outlined,
      'shkaf' => Icons.door_sliding_outlined,
      'bolalar' => Icons.child_care_outlined,
      'ofis' => Icons.desk_outlined,
      'hammom' => Icons.bathtub_outlined,
      'lampa' => Icons.light_outlined,
      'eshik' => Icons.door_front_door_outlined,
      _ => Icons.category_outlined,
    };

/// The room a new model is filed under, now that the form asks no room: kitchen,
/// bedroom and bathroom furniture belong there; anything else suits every room
/// (null). Only on create — an edit never sends a room.
String? roomTypeFor(String code) => switch (code) {
      'oshxona' => 'oshxona',
      'karavot' => 'yotoqxona',
      'hammom' => 'hammom',
      _ => null,
    };

RegExp _re(String source) => RegExp(source, caseSensitive: false, unicode: true);

// The website's rules (andoza_ai frontend/src/lib/furnitureTypes.ts, andoza_ai#555), word for word.
/// A mirror or a mirror cabinet, by name: "ko'zgu" is a looking-glass, "ko'zguli shkaf" a bathroom's mirror cabinet.
final _mirrorName = _re(r'ko.?zgu|зеркал|mirror');
/// "Oyna" names a mirror in a shop's list, but "oynali shkaf" is a wardrobe with mirror doors.
final _oynaName = _re(r'oyna');
/// A cupboard or another standing piece: with "oyna" in its name it still stands on the floor.
final _cupboardName = _re(r'shkaf|шкаф|cabinet|tumb|тумб|wardrobe');
/// Hung on a wall by name: a wall shelf or cabinet, a sconce. Latin, Uzbek and Russian.
final _hungName = _re(r'devorga|devor\s+(?:javon|shkaf|tokcha)|tokcha|osma|osiladigan|навесн|настенн|devoriy|'
    r'wall[\s\-]?(?:mount|shelf|cabinet|hung)|\bpolka\b|(?<![а-яё])полк|javoncha|\bbra\b|(?<![а-яё])бра(?![а-яё])|sconce');
/// Stands on the floor whatever else its name says: a wardrobe with mirror doors, a dressing table.
final _floorName = _re(r'kupe|купе|garderob|гардероб|kiyim\s+shkaf|trelyaj|трельяж|tryumo|трюмо|komod|комод|'
    r'stellaj|стеллаж|напольн|\bfloor\b');
/// A lamp that stands on the floor or a table.
final _floorLampName = _re(r'torsh[ei]r|торшер|floor\s*lamp|stol\s+chiro|настольн|table\s*lamp|напольн');
/// A lamp on a wall.
final _wallLampName = _re(r'\bbra\b|(?<![а-яё])бра(?![а-яё])|sconce|devor|настенн|wall');
/// A chandelier or a pendant, whatever type it was filed under.
final _chandelierName = _re(r'qandil|lyustra|люстр|chandelier|pendant|shiftga|потолоч|ceiling');

/// Where a seller's new model goes in the Studio (`pol`, `devor` or `shift`), from its
/// type and name: a lamp hangs from the ceiling unless it is named a floor (table) lamp or
/// a sconce; a mirror, a mirror cabinet or a hung shelf goes on a wall; the rest stand on
/// the floor. The add form fills its «Joylashuv» with this until the seller picks one
/// (2026-12-13: every seller model was «pol», so a chandelier stood on the floor).
String placementFor(String? code, String name) {
  if (code == 'eshik') return 'devor';
  if (code == 'lampa') {
    if (_floorLampName.hasMatch(name)) return 'pol';
    if (_wallLampName.hasMatch(name)) return 'devor';
    return 'shift';
  }
  if (_chandelierName.hasMatch(name)) return 'shift';
  if (_floorName.hasMatch(name)) return 'pol';
  if (_hungName.hasMatch(name) || _mirrorName.hasMatch(name)) return 'devor';
  // An "oynali shkaf" stands on the floor, except a bathroom's: that is the cabinet over the basin.
  if (_oynaName.hasMatch(name) && (code == 'hammom' || !_cupboardName.hasMatch(name))) return 'devor';
  return 'pol';
}

/// The 12 types as icon tiles; [onChanged] gets the tapped code.
class FurnitureTypeGrid extends StatelessWidget {
  const FurnitureTypeGrid({super.key, required this.value, required this.onChanged, this.enabled = true});

  final String? value;
  final ValueChanged<String> onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return IconTileGrid(
      keyPrefix: 'furnitureType_',
      value: value,
      onPicked: onChanged,
      enabled: enabled,
      tiles: [
        for (final t in furnitureTypes) IconTile(id: t, icon: furnitureTypeIcon(t), label: furnitureTypeLabel(l10n, t)),
      ],
    );
  }
}
