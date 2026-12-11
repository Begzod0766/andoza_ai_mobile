import 'package:flutter/material.dart';

import '../../config/design_tokens.dart';
import '../../l10n/app_localizations.dart';
import '../../utils/room_type_size.dart';

/// The room types as chips. Tapping the picked chip again clears the pick
/// ([onChanged] gets null), so "no type" stays reachable.
///
/// [compact]: one line of small chips that scrolls sideways (the scan review,
/// where seven wrapped chips read as a wall of buttons).
class RoomTypePicker extends StatelessWidget {
  const RoomTypePicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.compact = false,
  });

  final String? value;
  final ValueChanged<String?> onChanged;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final chips = [
      for (final type in kRoomTypes)
        compact
            ? CompactChoiceChip(
                key: ValueKey('roomType_$type'),
                label: roomTypeLabel(l10n, type),
                selected: value == type,
                onTap: () => onChanged(value == type ? null : type),
              )
            : ChoiceChip(
                key: ValueKey('roomType_$type'),
                label: Text(roomTypeLabel(l10n, type)),
                selected: value == type,
                onSelected: (_) => onChanged(value == type ? null : type),
                selectedColor: DesignTokens.primaryBlue,
                labelStyle: TextStyle(
                  color: value == type ? DesignTokens.white : DesignTokens.textDark,
                  fontWeight: FontWeight.w600,
                ),
              ),
    ];
    if (!compact) {
      return Wrap(
        spacing: DesignTokens.spacingSm,
        runSpacing: DesignTokens.spacingXs,
        children: chips,
      );
    }
    return CompactChipRow(children: chips);
  }
}

/// A small single-choice chip: filled blue when picked, a hairline outline
/// otherwise, no check mark.
class CompactChoiceChip extends StatelessWidget {
  const CompactChoiceChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      showCheckmark: false,
      visualDensity: VisualDensity.compact,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      labelPadding: const EdgeInsets.symmetric(horizontal: 4),
      shape: const StadiumBorder(),
      side: BorderSide(color: selected ? DesignTokens.primaryBlue : DesignTokens.borderGray),
      backgroundColor: DesignTokens.white,
      selectedColor: DesignTokens.primaryBlue,
      labelStyle: DesignTokens.body2.copyWith(
        color: selected ? DesignTokens.white : DesignTokens.textDark,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}

/// One line of chips that scrolls sideways, flush with the screen padding.
class CompactChipRow extends StatelessWidget {
  const CompactChipRow({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      clipBehavior: Clip.none,
      child: Row(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const SizedBox(width: DesignTokens.spacingSm),
            children[i],
          ],
        ],
      ),
    );
  }
}
