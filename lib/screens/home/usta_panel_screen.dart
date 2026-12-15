import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../config/design_tokens.dart';
import '../../features/demo_videos/demo_videos.dart';
import '../../l10n/app_localizations.dart';
import '../../models/business_profile.dart';
import '../../providers/apartment_provider.dart';
import '../../providers/business_provider.dart';
import '../onboarding/demo_video_player_screen.dart';
import 'seller_home_block.dart' show SellerStatusChip;
import 'usta_panel_sections.dart';

/// Home in usta mode: who the usta is and how the profile was moderated, the
/// request numbers (each opens its list), the latest requests, the portfolio
/// strip with «Ish qo'shish», and the usta's own Studio projects. (The
/// one-time «how to get back to the buyer mode» hint is drawn by `HomeRoute`
/// above every business Home.) Nothing here repeats a header
/// or card that the screens it links to already show.
class UstaPanelScreen extends ConsumerWidget {
  const UstaPanelScreen({super.key});

  /// Room under the last section so it scrolls clear of the bottom bar and
  /// its raised Home button (same gap as the seller panel).
  static const double bottomGap = 112;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final roles =
        ref.watch(accountRolesProvider).valueOrNull ?? AccountRoles.plainUser;

    Future<void> refresh() async {
      ref.invalidate(accountRolesProvider);
      ref.invalidate(myUstaProvider);
      ref.invalidate(myLeadsProvider);
      ref.invalidate(myPortfolioProvider);
      await ref.refresh(apartmentsProvider.future).catchError((_) => <Never>[]);
    }

    return Scaffold(
      backgroundColor: DesignTokens.backgroundLight,
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: refresh,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(
              DesignTokens.screenPaddingHorizontal,
              DesignTokens.spacingLg,
              DesignTokens.screenPaddingHorizontal,
              bottomGap,
            ),
            children: [
              _Header(roles: roles),
              const SizedBox(height: DesignTokens.spacingLg),
              const UstaStatsRow(),
              const SizedBox(height: DesignTokens.spacingLg),
              const UstaRecentLeads(),
              const SizedBox(height: DesignTokens.spacingLg),
              const UstaPortfolioSection(),
              const SizedBox(height: DesignTokens.spacingLg),
              const UstaProjectsSection(),
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends ConsumerWidget {
  const _Header({required this.roles});

  final AccountRoles roles;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final status = roles.ustaStatus;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: const BoxDecoration(
                color: DesignTokens.primaryTint,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.handyman_outlined,
                color: DesignTokens.primaryBlue,
              ),
            ),
            const SizedBox(width: DesignTokens.spacingMd),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    roles.ustaName ?? ref.watch(myUstaProvider).valueOrNull?.name ?? '',
                    style: DesignTokens.heading3,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (status != null) ...[
                    const SizedBox(height: 4),
                    SellerStatusChip(status: status),
                  ],
                ],
              ),
            ),
            const DemoVideoPanelButton(role: DemoVideoRole.usta),
          ],
        ),
        if (status == ModerationStatus.rejected) ...[
          const SizedBox(height: DesignTokens.spacingMd),
          SizedBox(
            height: 48,
            child: FilledButton(
              onPressed: () => context.push('/business/usta/edit'),
              child: Text(l10n.ustaPanelRejectedFix),
            ),
          ),
        ],
      ],
    );
  }
}
