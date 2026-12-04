import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../config/design_tokens.dart';
import '../../l10n/app_localizations.dart';

/// Which kind of product a shop is about to add.
enum AddProductType { furniture, wallpaper }

/// "Nima qo'shasiz?": asks whether the new product is furniture or wallpaper,
/// then opens that form. Furniture and wallpaper are different forms (a 3D
/// model from a photo vs. a flat texture with a roll size), so the choice is
/// made before either opens instead of linking one form from the other.
///
/// Returns the type chosen (null: the sheet was dismissed) once the opened
/// form is closed, so a caller can refresh the list it shows.
Future<AddProductType?> showAddProductTypeSheet(BuildContext context) async {
  final type = await showModalBottomSheet<AddProductType>(
    context: context,
    showDragHandle: true,
    builder: (ctx) => const _AddProductTypeSheet(),
  );
  if (type == null || !context.mounted) return type;
  await context.push(switch (type) {
    AddProductType.furniture => '/business/products/new',
    AddProductType.wallpaper => '/business/add-wallpaper',
  });
  return type;
}

class _AddProductTypeSheet extends StatelessWidget {
  const _AddProductTypeSheet();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(DesignTokens.screenPaddingHorizontal, 0,
            DesignTokens.screenPaddingHorizontal, DesignTokens.spacingLg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.addTypeTitle, style: DesignTokens.heading3),
            const SizedBox(height: DesignTokens.spacingMd),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: _TypeCard(
                      icon: Icons.chair_alt_outlined,
                      title: l10n.addTypeFurniture,
                      hint: l10n.addTypeFurnitureHint,
                      onTap: () => Navigator.of(context).pop(AddProductType.furniture),
                    ),
                  ),
                  const SizedBox(width: DesignTokens.spacingSm),
                  Expanded(
                    child: _TypeCard(
                      icon: Icons.wallpaper_outlined,
                      title: l10n.addTypeWallpaper,
                      hint: l10n.addTypeWallpaperHint,
                      onTap: () => Navigator.of(context).pop(AddProductType.wallpaper),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TypeCard extends StatelessWidget {
  const _TypeCard({
    required this.icon,
    required this.title,
    required this.hint,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String hint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: DesignTokens.backgroundLight,
      borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
      child: InkWell(
        borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(DesignTokens.spacingMd),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 32, color: DesignTokens.primaryBlue),
              const SizedBox(height: DesignTokens.spacingSm),
              Text(title, style: DesignTokens.subtitle2),
              const SizedBox(height: 2),
              Text(hint, style: DesignTokens.caption.copyWith(color: DesignTokens.textGray)),
            ],
          ),
        ),
      ),
    );
  }
}
