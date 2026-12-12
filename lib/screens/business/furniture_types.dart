import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../widgets/common/icon_tile_grid.dart';

/// The seller's 11 furniture types, in the order they are offered (2026-12-12).
/// Same codes as the backend's `FURNITURE_CATEGORIES`: the first seven old codes keep
/// their meaning (scan matching and the AI designer read them); only `karavot` now
/// reads «Yotoqxona mebeli» and `lampa` «Yoritish».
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

/// The 11 types as icon tiles; [onChanged] gets the tapped code.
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
