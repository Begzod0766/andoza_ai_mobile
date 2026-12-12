import 'package:flutter/material.dart';

import '../../config/design_tokens.dart';

/// One choice in an [IconTileGrid].
class IconTile {
  const IconTile({required this.id, required this.icon, required this.label});

  final String id;
  final IconData icon;
  final String label;
}

/// Every choice on screen at once, as icon tiles in rows of three, the picked one
/// filled blue. Labels shrink together on a narrow phone or at a large text size until
/// each fits two lines with no word split — never cut off. Rows of Expanded tiles, not a
/// fixed-height GridView, so a tile grows with a two-line name.
///
/// Shared by the scan review's room types and the seller's furniture types. Each tile
/// is keyed `ValueKey('$keyPrefix${tile.id}')`.
class IconTileGrid extends StatelessWidget {
  const IconTileGrid({
    super.key,
    required this.tiles,
    required this.value,
    required this.onPicked,
    required this.keyPrefix,
    this.enabled = true,
  });

  final List<IconTile> tiles;
  final String? value;
  final ValueChanged<String> onPicked;
  final String keyPrefix;
  final bool enabled;

  static const perRow = 3;
  static const maxLines = 2;
  static const tilePadX = DesignTokens.spacingXs;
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

  static TextStyle _labelStyle(TextStyle base, List<String> labels, TextScaler scaler, double maxWidth) {
    var st = base;
    for (var f = 1.0; f >= _minFactor - 1e-9; f -= 0.05) {
      st = base.copyWith(fontSize: (base.fontSize ?? 14) * f);
      final fits = labels.every((l) =>
          l.split(RegExp(r'\s+')).every((w) => _fits(w, st, scaler, maxWidth)) &&
          _fits(l, st, scaler, maxWidth, maxLines: maxLines));
      if (fits) break;
    }
    return st;
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: _build);

  Widget _build(BuildContext context, BoxConstraints constraints) {
    final tileWidth = (constraints.maxWidth - (perRow - 1) * DesignTokens.spacingSm) / perRow;
    final labelStyle = _labelStyle(
      DefaultTextStyle.of(context).style.merge(
            DesignTokens.caption.copyWith(fontWeight: FontWeight.w600),
          ),
      [for (final t in tiles) t.label],
      MediaQuery.textScalerOf(context),
      tileWidth - 2 * tilePadX - 2, // the 1 px outline on each side
    );
    final rows = <Widget>[];
    for (var i = 0; i < tiles.length; i += perRow) {
      final row = tiles.skip(i).take(perRow).toList();
      if (rows.isNotEmpty) rows.add(const SizedBox(height: DesignTokens.spacingSm));
      rows.add(IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var j = 0; j < perRow; j++) ...[
              if (j > 0) const SizedBox(width: DesignTokens.spacingSm),
              Expanded(
                child: j < row.length
                    ? _Tile(
                        key: ValueKey('$keyPrefix${row[j].id}'),
                        icon: row[j].icon,
                        label: row[j].label,
                        selected: value == row[j].id,
                        labelStyle: labelStyle,
                        onTap: enabled ? () => onPicked(row[j].id) : null,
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

class _Tile extends StatelessWidget {
  const _Tile({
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
  final VoidCallback? onTap;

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
                horizontal: IconTileGrid.tilePadX,
                vertical: DesignTokens.spacingSm,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, size: 24, color: selected ? DesignTokens.white : DesignTokens.primaryBlue),
                  const SizedBox(height: DesignTokens.spacingXs),
                  Text(
                    label,
                    maxLines: IconTileGrid.maxLines,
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
