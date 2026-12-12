import 'package:flutter/material.dart';

import '../../config/design_tokens.dart';
import '../../l10n/app_localizations.dart';

/// What the Studio screen shows until the studio page first paints: an opaque
/// cover with a small logo, the spinner under it and one line of text.
///
/// Opaque on purpose: the WebView loads underneath, and whatever it draws
/// before the studio (a blank page, or the bootstrap `favicon.svg` on the
/// fallback path, which WebKit stretched edge to edge with the spinner on
/// its orange rung — owner report 2026-12-10) must never show through.
class StudioLoadingOverlay extends StatelessWidget {
  const StudioLoadingOverlay({super.key});

  /// The logo's side, in logical pixels.
  static const logoSize = 80.0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ColoredBox(
      color: DesignTokens.white,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(logoSize * 0.22),
              child: Image.asset(
                'assets/images/andozaai-mark.png',
                width: logoSize,
                height: logoSize,
                excludeFromSemantics: true,
              ),
            ),
            const SizedBox(height: DesignTokens.spacingLg),
            const SizedBox(
              width: 28,
              height: 28,
              child: CircularProgressIndicator(strokeWidth: 3),
            ),
            const SizedBox(height: DesignTokens.spacingMd),
            Text(
              l10n.studioLoading,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: DesignTokens.textSecondary,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
