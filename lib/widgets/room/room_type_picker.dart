import 'package:flutter/material.dart';

import '../../config/design_tokens.dart';
import '../../l10n/app_localizations.dart';
import '../../utils/room_type_size.dart';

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

  static const _perRow = 3;
  static const _maxLines = 2;
  static const _tilePadX = DesignTokens.spacingXs;
  static const _minFactor = 0.5;

  static bool _fits(String s, TextStyle st, TextScaler scaler, double maxWidth, {int? maxLines}) {
    final p = TextPainter(
      text: TextSpan(text: s, style: st),
      textDirection: TextDirection.ltr,
      textScaler: scaler,
      maxLines: maxLines,
    )..layout(maxWidth: maxLines == null ? double.infinity : maxWidth);
    final ok = maxLines == null ? p.width <= maxWidth : !p.didExceedMaxLines;
    p.dispose();
    return ok;
  }

  /// The label style every tile shares: the caption, shrunk on a narrow phone
  /// or at a large text size until each name fits two lines with no word split
  /// («Домашний кабинет» at 320 pt) — never cut off.
  static TextStyle _labelStyle(TextStyle base, List<String> labels, TextScaler scaler, double maxWidth) {
    var st = base;
    for (var f = 1.0; f >= _minFactor - 1e-9; f -= 0.05) {
      st = base.copyWith(fontSize: (base.fontSize ?? 14) * f);
      final fits = labels.every((l) =>
          l.split(RegExp(r'\s+')).every((w) => _fits(w, st, scaler, maxWidth)) &&
          _fits(l, st, scaler, maxWidth, maxLines: _maxLines));
      if (fits) break;
    }
    return st;
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: _build);

  Widget _build(BuildContext context, BoxConstraints constraints) {
    final l10n = AppLocalizations.of(context)!;
    final tileWidth = (constraints.maxWidth - (_perRow - 1) * DesignTokens.spacingSm) / _perRow;
    final labelStyle = _labelStyle(
      DefaultTextStyle.of(context).style.merge(
            DesignTokens.caption.copyWith(fontWeight: FontWeight.w600),
          ),
      [for (final t in kRoomTypes) roomTypeLabel(l10n, t)],
      MediaQuery.textScalerOf(context),
      tileWidth - 2 * _tilePadX - 2, // the 1 px outline on each side
    );
    final rows = <Widget>[];
    for (var i = 0; i < kRoomTypes.length; i += _perRow) {
      final types = kRoomTypes.skip(i).take(_perRow).toList();
      if (rows.isNotEmpty) rows.add(const SizedBox(height: DesignTokens.spacingSm));
      // Rows of Expanded tiles, not a fixed-height GridView, so a tile grows
      // with a two-line name instead of cutting it off.
      rows.add(IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var j = 0; j < _perRow; j++) ...[
              if (j > 0) const SizedBox(width: DesignTokens.spacingSm),
              Expanded(
                child: j < types.length
                    ? _RoomTypeTile(
                        key: ValueKey('roomType_${types[j]}'),
                        icon: roomTypeIcon(types[j]),
                        label: roomTypeLabel(l10n, types[j]),
                        selected: value == types[j],
                        labelStyle: labelStyle,
                        onTap: () => onPicked(types[j]),
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ],
        ),
      ));
    }
    return Column(mainAxisSize: MainAxisSize.min, children: rows);
  }
}

class _RoomTypeTile extends StatelessWidget {
  const _RoomTypeTile({
    super.key,
    required this.icon,
    required this.label,
    required this.selected,
    required this.labelStyle,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final TextStyle labelStyle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fg = selected ? DesignTokens.white : DesignTokens.textDark;
    final radius = BorderRadius.circular(DesignTokens.radiusMd);
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? DesignTokens.primaryBlue : DesignTokens.white,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: selected ? DesignTokens.primaryBlue : DesignTokens.borderGray),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: RoomTypeGrid._tilePadX,
                vertical: DesignTokens.spacingSm,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, size: 24, color: selected ? DesignTokens.white : DesignTokens.primaryBlue),
                  const SizedBox(height: DesignTokens.spacingXs),
                  Text(
                    label,
                    maxLines: RoomTypeGrid._maxLines,
                    textAlign: TextAlign.center,
                    style: labelStyle.copyWith(color: fg),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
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
