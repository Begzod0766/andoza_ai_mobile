import 'package:flutter/material.dart';

import '../../config/design_tokens.dart';
import '../../features/room_scan/room_scan_service.dart';
import '../../l10n/app_localizations.dart';

/// The user's answer to [showScanModeSheet]: the scan type and, on iPhones
/// that can merge rooms ([ScanSupport.multiRoom]), whether to scan several.
typedef ScanModeChoice = ({ScanMode mode, bool flat});

/// «Skaner turi»: asked before every LiDAR scan (owner, 2026-12-12). Two
/// cards, «Oddiy» (size, windows, doors; no photos, no AI) and «Real» (the
/// room's real colours and equipment), Real chosen. Below them the start
/// button, or on iOS 17+ «Bitta xona» / «Bir nechta xona», which used to be a
/// sheet of their own. Null when dismissed.
///
/// No limit or price here yet: a later subscription would mark the Real card
/// (first real scan free) without changing the answer's shape.
Future<ScanModeChoice?> showScanModeSheet(BuildContext context, {required bool multiRoom}) {
  return showModalBottomSheet<ScanModeChoice>(
    context: context,
    isScrollControlled: true,
    backgroundColor: DesignTokens.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(DesignTokens.radiusSheet)),
    ),
    builder: (_) => _ScanModeSheet(multiRoom: multiRoom),
  );
}

class _ScanModeSheet extends StatefulWidget {
  const _ScanModeSheet({required this.multiRoom});

  final bool multiRoom;

  @override
  State<_ScanModeSheet> createState() => _ScanModeSheetState();
}

class _ScanModeSheetState extends State<_ScanModeSheet> {
  ScanMode _mode = ScanMode.real;

  void _go(bool flat) => Navigator.of(context).pop<ScanModeChoice>((mode: _mode, flat: flat));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          DesignTokens.screenPaddingHorizontal,
          DesignTokens.spacingLg,
          DesignTokens.screenPaddingHorizontal,
          DesignTokens.spacingLg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.scanModeTitle, style: DesignTokens.heading3),
            const SizedBox(height: DesignTokens.spacingMd),
            _ModeCard(
              icon: Icons.straighten,
              title: l10n.scanModeSimpleTitle,
              body: l10n.scanModeSimpleBody,
              note: l10n.scanModeSimpleNote,
              selected: _mode == ScanMode.simple,
              onTap: () => setState(() => _mode = ScanMode.simple),
            ),
            const SizedBox(height: 12),
            _ModeCard(
              icon: Icons.view_in_ar_outlined,
              title: l10n.scanModeRealTitle,
              body: l10n.scanModeRealBody,
              note: l10n.scanModeRealNote,
              selected: _mode == ScanMode.real,
              onTap: () => setState(() => _mode = ScanMode.real),
            ),
            const SizedBox(height: DesignTokens.spacingLg),
            if (!widget.multiRoom)
              FilledButton(onPressed: () => _go(false), child: Text(l10n.scanModeStart))
            else ...[
              FilledButton.icon(
                onPressed: () => _go(false),
                icon: const Icon(Icons.crop_square),
                label: Text(l10n.scanChoiceOneRoom),
              ),
              const SizedBox(height: DesignTokens.spacingSm),
              OutlinedButton.icon(
                onPressed: () => _go(true),
                icon: const Icon(Icons.dashboard_outlined),
                label: Text(l10n.scanChoiceFlat),
              ),
              const SizedBox(height: DesignTokens.spacingXs),
              Text(
                l10n.scanChoiceFlatHint,
                textAlign: TextAlign.center,
                style: DesignTokens.caption.copyWith(color: DesignTokens.textMuted),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ModeCard extends StatelessWidget {
  const _ModeCard({
    required this.icon,
    required this.title,
    required this.body,
    required this.note,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String body;
  final String note;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? DesignTokens.primaryBlue : DesignTokens.textGray;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? DesignTokens.primaryTint : DesignTokens.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(DesignTokens.radiusLg),
          side: BorderSide(
            color: selected ? DesignTokens.primaryBlue : DesignTokens.borderGray,
            width: selected ? 2 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(DesignTokens.spacingMd),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, color: color, size: 28),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: DesignTokens.subtitle2.copyWith(color: DesignTokens.textDark)),
                      const SizedBox(height: DesignTokens.spacingXs),
                      Text(body, style: DesignTokens.body2),
                      const SizedBox(height: DesignTokens.spacingXs),
                      Text(note, style: DesignTokens.caption.copyWith(color: DesignTokens.textMuted)),
                    ],
                  ),
                ),
                const SizedBox(width: DesignTokens.spacingSm),
                Icon(
                  selected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                  color: color,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
