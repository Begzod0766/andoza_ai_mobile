import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../config/design_tokens.dart';
import '../../l10n/app_localizations.dart';
import '../../models/business_profile.dart';
import '../../providers/business_provider.dart';
import '../../utils/currency.dart';
import '../business/business_labels.dart';
import 'seller_home_block.dart';

/// Home in «Sotuvchi rejimi» (tester item 11, variant A): the shop owner's
/// panel instead of the projects list — the shop and its status, the numbers
/// from `GET /seller/stats`, the shop's models with photos and moderation
/// status ([SellerHomeBlock]) and the latest orders (`GET /seller/orders`).
/// No Studio and no new-project entry here; those are in the buyer mode,
/// reached from Profil.
class SellerPanelScreen extends ConsumerWidget {
  const SellerPanelScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final roles =
        ref.watch(accountRolesProvider).valueOrNull ?? AccountRoles.plainUser;

    Future<void> refresh() async {
      ref.invalidate(accountRolesProvider);
      ref.invalidate(myStatsProvider);
      ref.invalidate(myProductsProvider);
      ref.invalidate(shopWallpapersProvider);
      ref.invalidate(mySellerOrdersProvider);
    }

    return Scaffold(
      backgroundColor: DesignTokens.backgroundLight,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: refresh,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(
              horizontal: DesignTokens.screenPaddingHorizontal,
              vertical: DesignTokens.spacingLg,
            ),
            children: [
              _ShopHeader(roles: roles),
              const SizedBox(height: DesignTokens.spacingLg),
              const _StatsSection(),
              const SizedBox(height: DesignTokens.spacingLg),
              const SellerHomeBlock(),
              _OrdersSection(title: l10n.shopOrdersTitle),
            ],
          ),
        ),
      ),
    );
  }
}

class _ShopHeader extends StatelessWidget {
  const _ShopHeader({required this.roles});

  final AccountRoles roles;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Row(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: const BoxDecoration(
            color: DesignTokens.primaryTint,
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.storefront, color: DesignTokens.primaryBlue),
        ),
        const SizedBox(width: DesignTokens.spacingMd),
        Expanded(
          child: Text(
            roles.storeName ?? l10n.businessShopSection,
            style: DesignTokens.heading3,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

class _StatsSection extends ConsumerWidget {
  const _StatsSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final stats = ref.watch(myStatsProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionTitle(
          title: l10n.sellerPanelStats,
          onSeeAll: () => context.push('/business/stats'),
        ),
        const SizedBox(height: DesignTokens.spacingSm),
        stats.when(
          loading: () => const SizedBox(
            height: 72,
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (_, _) => Text(
            l10n.businessLoadFailed,
            style: DesignTokens.body2.copyWith(color: DesignTokens.textGray),
          ),
          data: (s) => Column(
            children: [
              Row(
                children: [
                  _StatTile(value: s.visible, label: l10n.shopStatsVisible),
                  const SizedBox(width: DesignTokens.spacingSm),
                  _StatTile(
                    value: s.productsPending,
                    label: l10n.shopStatsPending,
                  ),
                ],
              ),
              const SizedBox(height: DesignTokens.spacingSm),
              Row(
                children: [
                  _StatTile(
                    value: s.inquiriesNew,
                    label: l10n.shopStatsNewInquiries,
                    onTap: () => context.push('/business/inquiries'),
                  ),
                  const SizedBox(width: DesignTokens.spacingSm),
                  _StatTile(
                    value: s.placementsTotal,
                    label: l10n.shopStatsPlacements,
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.value, required this.label, this.onTap});

  final int value;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Material(
        color: DesignTokens.white,
        borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
        child: InkWell(
          borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(DesignTokens.spacingMd),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
              border: Border.all(color: DesignTokens.borderGrayAlt),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('$value', style: DesignTokens.heading3),
                const SizedBox(height: 2),
                Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: DesignTokens.caption.copyWith(
                    color: DesignTokens.textGray,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _OrdersSection extends ConsumerWidget {
  const _OrdersSection({required this.title});

  /// How many of the newest orders the panel lists; the rest are one tap
  /// away on the full orders screen.
  static const _shown = 3;

  final String title;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final orders = ref.watch(mySellerOrdersProvider);
    void openAll() => context.push('/business/orders');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionTitle(title: title, onSeeAll: openAll),
        const SizedBox(height: DesignTokens.spacingSm),
        orders.when(
          loading: () => const SizedBox(
            height: 56,
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (_, _) => Text(
            l10n.businessLoadFailed,
            style: DesignTokens.body2.copyWith(color: DesignTokens.textGray),
          ),
          data: (list) {
            if (list.isEmpty) {
              return Text(
                l10n.sellerPanelOrdersEmpty,
                style: DesignTokens.body2.copyWith(
                  color: DesignTokens.textGray,
                ),
              );
            }
            final newest = [...list]
              ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
            return Column(
              children: [
                for (final o in newest.take(_shown))
                  _OrderRow(order: o, onTap: openAll),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _OrderRow extends StatelessWidget {
  const _OrderRow({required this.order, required this.onTap});

  final SellerOrder order;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final d = order.createdAt.toLocal();
    final date =
        '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}.${d.year}';
    return Padding(
      padding: const EdgeInsets.only(bottom: DesignTokens.spacingSm),
      child: Material(
        color: DesignTokens.white,
        borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
        child: InkWell(
          borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(DesignTokens.spacingMd),
            child: Row(
              children: [
                const Icon(
                  Icons.receipt_long_outlined,
                  color: DesignTokens.primaryBlue,
                ),
                const SizedBox(width: DesignTokens.spacingMd),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        formatSom(order.totalUzs),
                        style: DesignTokens.subtitle2,
                      ),
                      Text(
                        '$date · ${l10n.sellerPanelOrderItems(order.lines.length)}',
                        style: DesignTokens.caption.copyWith(
                          color: DesignTokens.textGray,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  sellerOrderStageLabel(l10n, order.status),
                  style: DesignTokens.caption.copyWith(
                    color: DesignTokens.primaryBlue,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, required this.onSeeAll});

  final String title;
  final VoidCallback onSeeAll;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Row(
      children: [
        Expanded(child: Text(title, style: DesignTokens.subtitle1)),
        TextButton(
          onPressed: onSeeAll,
          child: Text('${l10n.sellerHomeSeeAll} ›'),
        ),
      ],
    );
  }
}
