import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../config/design_tokens.dart';
import '../../l10n/app_localizations.dart';
import '../../models/business_profile.dart';
import '../../providers/business_provider.dart';
import '../../utils/currency.dart';
import '../../widgets/common/app_image.dart';
import '../business/add_product_type_sheet.dart';
import '../business/business_labels.dart';
import '../business/shop_products_screen.dart';

/// "Mening do'konim" on a shop owner's Home: the shop's status, how many of
/// its models are live / in review / rejected, and a row of them with photos
/// (furniture and wallpaper), ending in an "add" card. Everyone else gets
/// nothing here, so the Home of an ordinary user is unchanged.
///
/// Built only from existing seller endpoints (`/seller/furniture`,
/// `/seller/wallpapers`); the role comes from `/account/roles`.
class SellerHomeBlock extends ConsumerWidget {
  const SellerHomeBlock({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final roles = ref.watch(accountRolesProvider).valueOrNull;
    if (roles == null || !roles.isShopOwner) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: DesignTokens.spacingLg),
      child: _ShopCard(roles: roles),
    );
  }
}

class _ShopCard extends ConsumerWidget {
  const _ShopCard({required this.roles});

  final AccountRoles roles;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final products = ref.watch(myProductsProvider);
    final wallpapers = ref.watch(shopWallpapersProvider);
    final furniture = products.valueOrNull ?? const <ShopProduct>[];
    // A wallpaper the shop removed stays in the list as rejected; it is not
    // the shop's any more, so it is not shown or counted here.
    final papers = (wallpapers.valueOrNull ?? const <ShopWallpaper>[])
        .where((w) => !w.isRemovedByShop)
        .toList();
    final loading = products.isLoading || wallpapers.isLoading;

    final statuses = [
      for (final p in furniture) p.status,
      for (final w in papers) _wallpaperStatus(w),
    ];
    final pending = statuses.where((s) => s == ModerationStatus.pending).length;
    final rejected = statuses.where((s) => s == ModerationStatus.rejected).length;

    Future<void> refresh() async {
      ref.invalidate(myProductsProvider);
      ref.invalidate(shopWallpapersProvider);
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: DesignTokens.spacingMd),
      decoration: BoxDecoration(
        color: DesignTokens.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: DesignTokens.borderGrayAlt),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: DesignTokens.spacingMd),
            child: Row(
              children: [
                const Icon(Icons.storefront_outlined, color: DesignTokens.primaryBlue),
                const SizedBox(width: DesignTokens.spacingSm),
                Flexible(child: Text(l10n.sellerHomeTitle, style: DesignTokens.subtitle1)),
                if (roles.storeStatus != null) ...[
                  const SizedBox(width: DesignTokens.spacingSm),
                  Text(
                    statusLabel(l10n, roles.storeStatus!),
                    style: DesignTokens.caption.copyWith(
                        color: _statusColor(roles.storeStatus!), fontWeight: FontWeight.w700),
                  ),
                ],
              ],
            ),
          ),
          if (!loading) ...[
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: DesignTokens.spacingMd),
              child: Text(
                l10n.sellerHomeCounts(statuses.length, pending, rejected),
                style: DesignTokens.body2.copyWith(color: DesignTokens.textGray),
              ),
            ),
          ],
          const SizedBox(height: DesignTokens.spacingSm),
          SizedBox(
            height: _ModelCard.height,
            child: loading
                ? const Center(child: CircularProgressIndicator())
                : ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: DesignTokens.spacingMd),
                    children: [
                      for (final p in furniture)
                        _ModelCard(
                          imageUrl: p.thumbnailUrl,
                          fallbackIcon: Icons.chair_alt_outlined,
                          name: p.name,
                          price: p.priceUzs,
                          status: p.status,
                          onTap: () => showEditProductSheet(context, ref, p),
                        ),
                      for (final w in papers)
                        _ModelCard(
                          imageUrl: w.url,
                          fallbackIcon: Icons.wallpaper_outlined,
                          name: w.name,
                          price: w.priceUzs,
                          status: _wallpaperStatus(w),
                          onTap: () => context
                              .push('/business/add-wallpaper', extra: w)
                              .then((_) => ref.invalidate(shopWallpapersProvider)),
                        ),
                      _AddCard(
                        label: l10n.sellerHomeAdd,
                        onTap: () async {
                          if (await showAddProductTypeSheet(context) != null) await refresh();
                        },
                      ),
                    ],
                  ),
          ),
          Padding(
            padding: const EdgeInsets.only(left: DesignTokens.spacingXs),
            child: TextButton(
              onPressed: () => context.push('/business/products').then((_) => refresh()),
              child: Text('${l10n.sellerHomeSeeAll} ›'),
            ),
          ),
        ],
      ),
    );
  }
}

ModerationStatus _wallpaperStatus(ShopWallpaper w) => switch (w.status) {
      'approved' => ModerationStatus.approved,
      'rejected' => ModerationStatus.rejected,
      _ => ModerationStatus.pending,
    };

Color _statusColor(ModerationStatus s) => switch (s) {
      ModerationStatus.approved => DesignTokens.successGreen,
      ModerationStatus.rejected => DesignTokens.errorRed,
      ModerationStatus.pending => DesignTokens.accentOrange,
    };

class _ModelCard extends StatelessWidget {
  const _ModelCard({
    required this.imageUrl,
    required this.fallbackIcon,
    required this.name,
    required this.price,
    required this.status,
    required this.onTap,
  });

  static const double width = 120;
  static const double height = 176;

  final String? imageUrl;
  final IconData fallbackIcon;
  final String name;
  final int? price;
  final ModerationStatus status;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final placeholder = ColoredBox(
      color: DesignTokens.backgroundLight,
      child: Icon(fallbackIcon, color: DesignTokens.textMuted),
    );
    // An approved model shows its price; one still in review or rejected
    // shows that instead, since it is not in the catalog yet.
    final subtitle = status == ModerationStatus.approved
        ? (price == null ? l10n.shopProductNoPrice : formatSom(price!))
        : statusLabel(l10n, status);
    return Padding(
      padding: const EdgeInsets.only(right: DesignTokens.spacingSm),
      child: SizedBox(
        width: width,
        child: InkWell(
          borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
                child: SizedBox(
                  width: width,
                  height: width,
                  child: (imageUrl ?? '').isEmpty
                      ? placeholder
                      : AppImage(
                          url: imageUrl!,
                          width: width,
                          height: width,
                          placeholder: const ColoredBox(color: DesignTokens.backgroundLight),
                          errorWidget: placeholder,
                        ),
                ),
              ),
              const SizedBox(height: 6),
              Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: DesignTokens.subtitle2),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: DesignTokens.caption.copyWith(
                  color: status == ModerationStatus.approved
                      ? DesignTokens.textGray
                      : _statusColor(status),
                  fontWeight: status == ModerationStatus.approved ? null : FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AddCard extends StatelessWidget {
  const _AddCard({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: _ModelCard.width,
      child: InkWell(
        borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: _ModelCard.width,
              height: _ModelCard.width,
              decoration: BoxDecoration(
                color: DesignTokens.primaryTint,
                borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
              ),
              child: const Icon(Icons.add, size: 36, color: DesignTokens.primaryBlue),
            ),
            const SizedBox(height: 6),
            Text(label,
                style: DesignTokens.subtitle2.copyWith(color: DesignTokens.primaryBlue)),
          ],
        ),
      ),
    );
  }
}
