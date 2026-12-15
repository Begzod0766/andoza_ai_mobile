import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../config/design_tokens.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/empty_state_pattern.dart';
import '../room_setup/new_project_sheet.dart';
import 'home_guide_buttons.dart';

// The home-screen state provider + merge logic and the ProjectItem/HomeState
// data classes were relocated to lib/providers/projects_provider.dart and
// lib/models/project_item.dart. Re-exported here so existing imports of this
// screen file keep resolving those symbols.
export '../../models/project_item.dart';
export '../../providers/projects_provider.dart';

/// Empty-state body content (A1), used by [HomeWithProjectsScreen], which
/// supplies its own AppBar/nav and swaps this in when the project list is empty.
class HomeEmptyBody extends StatelessWidget {
  const HomeEmptyBody({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SafeArea(
      child: SingleChildScrollView(
        // Always scrollable so the home's pull-to-refresh works when it fits.
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(
          horizontal: DesignTokens.screenPaddingHorizontal,
          vertical: DesignTokens.spacingLg,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Align(alignment: Alignment.centerRight, child: HomeGuideButtons()),
            const SizedBox(height: DesignTokens.spacingMd),
            EmptyStatePattern(
              icon: Icons.home_outlined,
              title: l10n.homeEmptyTitle,
              message: l10n.homeEmptyMessage,
              actionLabel: l10n.homeEmptyAction,
              onAction: () => showNewProjectSheet(context),
            ),
            const SizedBox(height: DesignTokens.spacingXl),
            // Tezkor amallar — 2x2 quick-action grid.
            Text(l10n.homeQuickActions, style: DesignTokens.subtitle1),
            const SizedBox(height: DesignTokens.spacingMd),
            Row(
              children: [
                Expanded(
                  child: _QuickAction(
                    icon: Icons.camera_alt_outlined,
                    label: l10n.homeQuickScan,
                    onTap: () => showNewProjectSheet(context),
                  ),
                ),
                const SizedBox(width: DesignTokens.spacingMd),
                Expanded(
                  child: _QuickAction(
                    icon: Icons.receipt_long_outlined,
                    label: l10n.homeQuickEstimate,
                    onTap: () => context.go('/estimation/e1'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: DesignTokens.spacingMd),
            Row(
              children: [
                Expanded(
                  child: _QuickAction(
                    icon: Icons.storefront_outlined,
                    label: l10n.homeQuickDealers,
                    onTap: () => context.go('/shop/s1'),
                  ),
                ),
                const SizedBox(width: DesignTokens.spacingMd),
                Expanded(
                  child: _QuickAction(
                    icon: Icons.groups_outlined,
                    label: l10n.navMasters,
                    onTap: () => context.go('/masters/u1'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(DesignTokens.radiusLg),
      child: Container(
        padding: const EdgeInsets.all(DesignTokens.spacingMd),
        decoration: BoxDecoration(
          color: DesignTokens.white,
          borderRadius: BorderRadius.circular(DesignTokens.radiusLg),
          border: Border.all(color: DesignTokens.borderGray),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: DesignTokens.borderGrayAlt,
                borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
              ),
              child: Icon(
                icon,
                color: DesignTokens.primaryBlue,
                size: DesignTokens.iconMd,
              ),
            ),
            const SizedBox(height: DesignTokens.spacingSm),
            Text(
              label,
              style: DesignTokens.body2.copyWith(
                fontWeight: FontWeight.w600,
                color: DesignTokens.textDark,
              ),
            ),
          ],
        ),
      ),
    ),
    );
  }
}
