import 'package:flutter/material.dart';

import '../../config/design_tokens.dart';
import '../../l10n/app_localizations.dart';
import '../../utils/room_type_size.dart';
import '../common/icon_tile_grid.dart';

/// The room types as wrapped chips (the room wizard and the quick room form).
/// Tapping the picked chip again clears the pick ([onChanged] gets null), so
/// "no type" stays reachable.
class RoomTypePicker extends StatelessWidget {
  const RoomTypePicker({super.key, required this.value, required this.onChanged});

  final String? value;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Wrap(
      spacing: DesignTokens.spacingSm,
      runSpacing: DesignTokens.spacingXs,
      children: [
        for (final type in kRoomTypes)
          ChoiceChip(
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
      ],
    );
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

/// Every room type at once as icon tiles, three to a row (the scan review,
/// 2026-12-12: the sideways chip row spilled out of its card and hid most
/// types). Unlike [RoomTypePicker], a tap never clears the pick: [onPicked]
/// gets the tapped type, the already-picked one included.
class RoomTypeGrid extends StatelessWidget {
  const RoomTypeGrid({super.key, required this.value, required this.onPicked});

  final String? value;
  final ValueChanged<String> onPicked;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return IconTileGrid(
      keyPrefix: 'roomType_',
      value: value,
      onPicked: onPicked,
      tiles: [
        for (final t in kRoomTypes) IconTile(id: t, icon: roomTypeIcon(t), label: roomTypeLabel(l10n, t)),
      ],
    );
  }
}

/// The scan review's room-type question (2026-12-12). Unfolded it shows
/// [RoomTypeGrid]; a pick folds it into one line, «✓ type · O'zgartirish», and
/// «O'zgartirish» opens the grid again. A known type starts folded.
///
/// [askedBecauseUnknown]: the scan could not tell the type, so the open grid
/// sits in a framed card saying so — red, with [missing], once «Davom etish»
/// was tapped with no pick.
class ScanRoomTypeSection extends StatefulWidget {
  const ScanRoomTypeSection({
    super.key,
    required this.value,
    required this.onPicked,
    required this.askedBecauseUnknown,
    required this.missing,
  });

  final String? value;
  final ValueChanged<String> onPicked;
  final bool askedBecauseUnknown;
  final bool missing;

  @override
  State<ScanRoomTypeSection> createState() => _ScanRoomTypeSectionState();
}

class _ScanRoomTypeSectionState extends State<ScanRoomTypeSection> {
  late bool _open = widget.value == null;

  void _pick(String type) {
    widget.onPicked(type);
    setState(() => _open = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final value = widget.value;
    // Folding needs a type; with none the grid stays open whatever happened.
    final open = _open || value == null;
    return AnimatedSize(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
      alignment: Alignment.topCenter,
      child: open ? _grid(l10n) : _folded(l10n, value),
    );
  }

  Widget _folded(AppLocalizations l10n, String value) {
    return Container(
      key: const Key('scan-room-type-folded'),
      padding: const EdgeInsets.only(left: DesignTokens.spacingMd),
      decoration: BoxDecoration(
        color: DesignTokens.white,
        borderRadius: BorderRadius.circular(DesignTokens.radiusLg),
        border: Border.all(color: DesignTokens.borderGray),
      ),
      child: Row(
        children: [
          const Icon(Icons.check_circle, color: DesignTokens.primaryBlue, size: 20),
          const SizedBox(width: DesignTokens.spacingSm),
          Icon(roomTypeIcon(value), color: DesignTokens.textDark, size: 20),
          const SizedBox(width: DesignTokens.spacingXs),
          Expanded(
            child: Text(
              roomTypeLabel(l10n, value),
              style: DesignTokens.subtitle2,
            ),
          ),
          TextButton(
            key: const Key('scan-room-type-change'),
            onPressed: () => setState(() => _open = true),
            child: Text(l10n.scanReviewRoomTypeChange),
          ),
        ],
      ),
    );
  }

  Widget _grid(AppLocalizations l10n) {
    final grid = RoomTypeGrid(value: widget.value, onPicked: _pick);
    // Once a type is picked the card no longer says the scan could not tell.
    if (!widget.askedBecauseUnknown || widget.value != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.scanReviewRoomType, style: DesignTokens.subtitle2),
          const SizedBox(height: DesignTokens.spacingSm),
          grid,
        ],
      );
    }
    final missing = widget.missing;
    return Container(
      key: const Key('scan-room-type-ask'),
      padding: const EdgeInsets.all(DesignTokens.spacingMd),
      decoration: BoxDecoration(
        color: DesignTokens.white,
        borderRadius: BorderRadius.circular(DesignTokens.radiusLg),
        border: Border.all(
          color: missing ? DesignTokens.errorRed : DesignTokens.primaryBlue,
          width: missing ? 1.5 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.wizardRoomTypeQuestion, style: DesignTokens.subtitle2),
          const SizedBox(height: DesignTokens.spacingXs),
          Text(
            missing ? l10n.scanReviewRoomTypeRequired : l10n.scanReviewRoomTypeUnknown,
            style: DesignTokens.body2.copyWith(
              color: missing ? DesignTokens.errorText : DesignTokens.textGray,
            ),
          ),
          const SizedBox(height: DesignTokens.spacingSm),
          grid,
        ],
      ),
    );
  }
}
