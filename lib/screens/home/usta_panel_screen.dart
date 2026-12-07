import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../config/design_tokens.dart';
import '../../l10n/app_localizations.dart';
import '../../models/business_profile.dart';
import '../../providers/apartment_provider.dart';
import '../../providers/business_provider.dart';
import 'seller_home_block.dart' show SellerStatusChip;
import 'usta_panel_sections.dart';

/// Device flag: the usta closed the one-time intro card on the panel.
const ustaIntroSeenKey = 'app_mode.usta_intro_seen';

/// Whether the intro card was dismissed. `null` until the device flag has
/// been read, so the card never flashes for someone who closed it before.
final ustaIntroSeenProvider = NotifierProvider<UstaIntroSeen, bool?>(
  UstaIntroSeen.new,
);

class UstaIntroSeen extends Notifier<bool?> {
  @override
  bool? build() {
    _load();
    return null;
  }

  Future<void> _load() async {
    final prefs = await _prefs();
    if (state == true) return;
    state = prefs?.getBool(ustaIntroSeenKey) ?? false;
  }

  Future<void> dismiss() async {
    state = true;
    final prefs = await _prefs();
    await prefs?.setBool(ustaIntroSeenKey, true);
  }

  Future<SharedPreferences?> _prefs() async {
    try {
      return await SharedPreferences.getInstance();
    } catch (_) {
      return null; // No storage (e.g. a plain Dart test).
    }
  }
}

/// Home in usta mode: who the usta is and how the profile was moderated, the
/// request numbers (each opens its list), the latest requests, the portfolio
/// strip with «Ish qo'shish», and the usta's own Studio projects. A one-time
/// intro card sits on top until it is closed. Nothing here repeats a header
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
    final intro = ref.watch(ustaIntroSeenProvider);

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
              if (intro == false) ...[
                _IntroCard(
                  onClose: () =>
                      ref.read(ustaIntroSeenProvider.notifier).dismiss(),
                ),
                const SizedBox(height: DesignTokens.spacingMd),
              ],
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

class _IntroCard extends StatelessWidget {
  const _IntroCard({required this.onClose});

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.fromLTRB(
        DesignTokens.spacingMd,
        4,
        4,
        DesignTokens.spacingSm,
      ),
      decoration: BoxDecoration(
        color: DesignTokens.primaryTint,
        borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: DesignTokens.spacingSm),
              child: Text(l10n.ustaPanelIntro, style: DesignTokens.body2),
            ),
          ),
          IconButton(
            tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
            icon: const Icon(Icons.close, size: 20),
            onPressed: onClose,
          ),
        ],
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
