import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../config/design_tokens.dart';
import '../../features/demo_videos/demo_videos.dart';
import '../../features/tour/seller_tour.dart';
import '../../l10n/app_localizations.dart';
import '../../models/business_profile.dart';
import '../../providers/business_provider.dart';
import '../../utils/currency.dart';
import '../business/add_product_type_sheet.dart';
import '../business/business_labels.dart';
import '../onboarding/demo_video_player_screen.dart';
import 'seller_home_block.dart';

/// Home in «Sotuvchi rejimi» (tester item 11, variant A): the shop owner's
/// panel instead of the projects list — the shop and its status, the numbers
/// from `GET /seller/stats` (each opens its list), the shop's models with
/// photos and moderation status ([SellerHomeBlock]) and the latest orders
/// (`GET /seller/orders`). A primary «Mahsulot qo'shish» button sits under
/// the header, with a warning when some models were rejected.
/// No Studio and no new-project entry here; those are in the buyer mode,
/// reached from Profil.
class SellerPanelScreen extends ConsumerWidget {
  const SellerPanelScreen({super.key});

  /// Room under the last section so it scrolls clear of the bottom bar and
  /// its raised Home button (owner's screenshot, 2026-12-06: the products
  /// card ended under the bar).
  static const double bottomGap = 112;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final roles = ref.watch(accountRolesProvider).valueOrNull ?? AccountRoles.plainUser;
    final rejected = rejectedModelCount(ref);

    Future<void> refresh() async {
      ref.invalidate(accountRolesProvider);
      ref.invalidate(myStatsProvider);
      ref.invalidate(myProductsProvider);
      ref.invalidate(shopWallpapersProvider);
      ref.invalidate(shopMaterialsProvider);
      ref.invalidate(mySellerOrdersProvider);
    }

    final tourKeys = ref.watch(sellerTourKeysProvider);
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
              _ShopHeader(roles: roles),
              const SizedBox(height: DesignTokens.spacingMd),
              SizedBox(
                key: tourKeys.of(SellerTourTarget.addProduct),
                height: 48,
                child: FilledButton.icon(
                  onPressed: () async {
                    if (await showAddProductTypeSheet(context) != null) {
                      ref.invalidate(myProductsProvider);
                      ref.invalidate(shopWallpapersProvider);
                      ref.invalidate(shopMaterialsProvider);
                      ref.invalidate(myStatsProvider);
                    }
                  },
                  icon: const Icon(Icons.add),
                  label: Text(l10n.navAddProduct),
                ),
              ),
              if (rejected > 0) ...[
                const SizedBox(height: DesignTokens.spacingMd),
                _AttentionBanner(
                  text: l10n.sellerAttentionRejected(rejected),
                  onTap: () =>
                      context.push('/business/products?status=rejected').then((_) => refresh()),
                ),
              ],
              const SizedBox(height: DesignTokens.spacingLg),
              KeyedSubtree(
                key: tourKeys.of(SellerTourTarget.moderation),
                child: const _StatsSection(),
              ),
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
          decoration: const BoxDecoration(color: DesignTokens.primaryTint, shape: BoxShape.circle),
          child: const Icon(Icons.storefront, color: DesignTokens.primaryBlue),
        ),
        const SizedBox(width: DesignTokens.spacingMd),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                roles.storeName ?? l10n.businessShopSection,
                style: DesignTokens.heading3,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              if (roles.storeStatus != null) ...[
                const SizedBox(height: 4),
                SellerStatusChip(status: roles.storeStatus!),
              ],
            ],
          ),
        ),
        const DemoVideoPanelButton(role: DemoVideoRole.seller),
        const SellerTourHelpButton(),
      ],
    );
  }
}

/// «N ta mahsulot rad etildi — ko'rib chiqing»: opens the rejected list.
class _AttentionBanner extends StatelessWidget {
  const _AttentionBanner({required this.text, required this.onTap});

  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFFEF2F2),
      borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
      child: InkWell(
        borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: DesignTokens.spacingMd, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
            border: Border.all(color: const Color(0xFFFECACA)),
          ),
          child: Row(
            children: [
              const Icon(Icons.error_outline, color: DesignTokens.errorRed),
              const SizedBox(width: DesignTokens.spacingSm),
              Expanded(
                child: Text(
                  text,
                  style: DesignTokens.body2.copyWith(
                    color: DesignTokens.errorText,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const Icon(Icons.chevron_right, color: DesignTokens.errorText),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatsSection extends ConsumerWidget {
  const _StatsSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final stats = ref.watch(myStatsProvider);
    return stats.when(
      loading: () => const SizedBox(height: 72, child: Center(child: CircularProgressIndicator())),
      error: (_, _) => Text(
        l10n.businessLoadFailed,
        style: DesignTokens.body2.copyWith(color: DesignTokens.textGray),
      ),
      // One row of four equal tiles with one-word labels; each opens the
      // list behind its number.
      data: (s) => IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _StatTile(
              // The server counts furniture; tile and parquet are added here.
              value: s.visible + materialCount(ref, ModerationStatus.approved),
              label: l10n.sellerStatCatalog,
              onTap: () => context.push('/business/products?status=approved'),
            ),
            const SizedBox(width: DesignTokens.spacingSm),
            _StatTile(
              value: s.productsPending + materialCount(ref, ModerationStatus.pending),
              label: l10n.sellerStatReview,
              onTap: () => context.push('/business/products?status=pending'),
            ),
            const SizedBox(width: DesignTokens.spacingSm),
            _StatTile(
              value: s.inquiriesNew,
              label: l10n.sellerStatInquiries,
              onTap: () => context.go('/business/inquiries'),
            ),
            const SizedBox(width: DesignTokens.spacingSm),
            _StatTile(
              value: s.placementsTotal,
              label: l10n.sellerStatPlacements,
              onTap: () => context.push('/business/stats'),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.value, required this.label, required this.onTap});

  final int value;
  final String label;
  final VoidCallback onTap;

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
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
              border: Border.all(color: DesignTokens.borderGrayAlt),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('$value', style: DesignTokens.heading3),
                const SizedBox(height: 2),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    maxLines: 1,
                    style: DesignTokens.caption.copyWith(color: DesignTokens.textGray),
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
    void openAll() => context.go('/business/orders');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionTitle(title: title, onOpen: openAll),
        const SizedBox(height: DesignTokens.spacingSm),
        orders.when(
          loading: () =>
              const SizedBox(height: 56, child: Center(child: CircularProgressIndicator())),
          error: (_, _) => Text(
            l10n.businessLoadFailed,
            style: DesignTokens.body2.copyWith(color: DesignTokens.textGray),
          ),
          data: (list) {
            if (list.isEmpty) {
              return Text(
                l10n.sellerPanelOrdersEmpty,
                style: DesignTokens.body2.copyWith(color: DesignTokens.textGray),
              );
            }
            final newest = [...list]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
            return Column(
              children: [for (final o in newest.take(_shown)) _OrderRow(order: o, onTap: openAll)],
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
                const Icon(Icons.receipt_long_outlined, color: DesignTokens.primaryBlue),
                const SizedBox(width: DesignTokens.spacingMd),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(formatSom(order.totalUzs, l10n), style: DesignTokens.subtitle2),
                      Text(
                        '$date · ${l10n.sellerPanelOrderItems(order.lines.length)}',
                        style: DesignTokens.caption.copyWith(color: DesignTokens.textGray),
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
  const _SectionTitle({required this.title, required this.onOpen});

  final String title;
  final VoidCallback onOpen;

  /// The whole title row opens the list; a chevron instead of another
  /// «Hammasini ko'rish», which the products row already has.
  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
      onTap: onOpen,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: DesignTokens.spacingSm),
        child: Row(
          children: [
            Expanded(child: Text(title, style: DesignTokens.subtitle1)),
            const Icon(Icons.chevron_right, color: DesignTokens.textGray),
          ],
        ),
      ),
    );
  }
}
