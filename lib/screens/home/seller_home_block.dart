import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../config/design_tokens.dart';
import '../../features/tour/seller_tour.dart';
import '../../l10n/app_localizations.dart';
import '../../models/business_profile.dart';
import '../../models/seller_material.dart';
import '../../providers/business_provider.dart';
import '../../utils/currency.dart';
import '../../widgets/common/app_image.dart';
import '../business/shop_products_screen.dart';

/// "Mahsulotlarim" on the seller panel: a row of the shop's models (furniture
/// and wallpaper) with photo, a two-line name, the price and a small status
/// chip, under one "see all" link. The shop's name and status are the panel's
/// header and the counts are its stat tiles, so neither is repeated here.
/// Everyone but a shop owner gets nothing.
///
/// Built only from existing seller endpoints (`/seller/furniture`,
/// `/seller/wallpapers`); the role comes from `/account/roles`.
class SellerHomeBlock extends ConsumerWidget {
  const SellerHomeBlock({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final roles = ref.watch(accountRolesProvider).valueOrNull;
    if (roles == null || !roles.isShopOwner) return const SizedBox.shrink();
    return const Padding(
      padding: EdgeInsets.only(bottom: DesignTokens.spacingLg),
      child: _ProductsRow(),
    );
  }
}

/// The shop's wallpapers that are still its own: one the shop removed stays
/// in the list as rejected, but it is not shown or counted.
List<ShopWallpaper> ownWallpapers(WidgetRef ref) =>
    (ref.watch(shopWallpapersProvider).valueOrNull ?? const <ShopWallpaper>[])
        .where((w) => !w.isRemovedByShop)
        .toList();

/// The shop's tile and parquet/laminate (2026-12-12); empty until loaded.
List<SellerMaterial> ownMaterials(WidgetRef ref) =>
    ref.watch(shopMaterialsProvider).valueOrNull ?? const <SellerMaterial>[];

/// How many of the shop's tile and parquet rows are in [status]. The server's
/// `/seller/stats` counts furniture only, so the panel adds these itself.
int materialCount(WidgetRef ref, ModerationStatus status) =>
    ownMaterials(ref).where((m) => m.status == status).length;

/// How many of the shop's models (furniture, wallpaper, tile and parquet) were rejected.
int rejectedModelCount(WidgetRef ref) {
  final furniture = ref.watch(myProductsProvider).valueOrNull ?? const <ShopProduct>[];
  return furniture.where((p) => p.status == ModerationStatus.rejected).length +
      ownWallpapers(ref).where((w) => wallpaperStatus(w) == ModerationStatus.rejected).length +
      materialCount(ref, ModerationStatus.rejected);
}

ModerationStatus wallpaperStatus(ShopWallpaper w) => switch (w.status) {
  'approved' => ModerationStatus.approved,
  'rejected' => ModerationStatus.rejected,
  _ => ModerationStatus.pending,
};

class _ProductsRow extends ConsumerWidget {
  const _ProductsRow();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final products = ref.watch(myProductsProvider);
    final wallpapers = ref.watch(shopWallpapersProvider);
    final furniture = products.valueOrNull ?? const <ShopProduct>[];
    final papers = ownWallpapers(ref);
    final finishes = ownMaterials(ref);
    final loading = products.isLoading || wallpapers.isLoading;

    Future<void> refresh() async {
      ref.invalidate(myProductsProvider);
      ref.invalidate(shopWallpapersProvider);
      ref.invalidate(shopMaterialsProvider);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          key: ref.watch(sellerTourKeysProvider).of(SellerTourTarget.status),
          children: [
            Expanded(child: Text(l10n.shopProductsTitle, style: DesignTokens.subtitle1)),
            TextButton(
              onPressed: () => context.push('/business/products').then((_) => refresh()),
              child: Text('${l10n.sellerHomeSeeAll} ›'),
            ),
          ],
        ),
        const SizedBox(height: DesignTokens.spacingXs),
        SizedBox(
          height: _ModelCard.height,
          child: loading
              ? const Center(child: CircularProgressIndicator())
              : (furniture.isEmpty && papers.isEmpty && finishes.isEmpty)
              ? Center(
                  child: Text(
                    l10n.shopProductsEmpty,
                    textAlign: TextAlign.center,
                    style: DesignTokens.body2.copyWith(color: DesignTokens.textGray),
                  ),
                )
              : ListView(
                  scrollDirection: Axis.horizontal,
                  clipBehavior: Clip.none,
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
                        status: wallpaperStatus(w),
                        onTap: () => context
                            .push('/business/add-wallpaper', extra: w)
                            .then((_) => ref.invalidate(shopWallpapersProvider)),
                      ),
                    for (final m in finishes)
                      _ModelCard(
                        imageUrl: m.imageUrl,
                        fallbackIcon: sellerMaterialIcon(m),
                        name: m.name,
                        price: m.priceUzs,
                        status: m.status,
                        onTap: () => context
                            .push(sellerMaterialRoute(m), extra: m)
                            .then((_) => ref.invalidate(shopMaterialsProvider)),
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}

/// A small coloured status chip: «Tasdiqlangan», «Tekshiruvda», «Rad etilgan».
class SellerStatusChip extends StatelessWidget {
  const SellerStatusChip({super.key, required this.status});

  final ModerationStatus status;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final (label, fg, bg) = switch (status) {
      ModerationStatus.approved => (
        l10n.businessStatusApproved,
        DesignTokens.successText,
        const Color(0xFFDCFCE7),
      ),
      ModerationStatus.pending => (
        l10n.sellerStatReview,
        DesignTokens.accentOrangeStrong,
        const Color(0xFFFFEDD5),
      ),
      ModerationStatus.rejected => (
        l10n.businessStatusRejected,
        DesignTokens.errorText,
        const Color(0xFFFEE2E2),
      ),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(999)),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: DesignTokens.caption.copyWith(color: fg, fontSize: 11, fontWeight: FontWeight.w700),
      ),
    );
  }
}

class _ModelCard extends StatelessWidget {
  const _ModelCard({
    required this.imageUrl,
    required this.fallbackIcon,
    required this.name,
    required this.price,
    required this.status,
    required this.onTap,
  });

  static const double width = 132;
  static const double imageHeight = 112;

  /// The row's height: room for the card plus some slack for larger text;
  /// the card itself is only as tall as its content.
  static const double height = 232;

  final String? imageUrl;
  final IconData fallbackIcon;
  final String name;
  final int? price;
  final ModerationStatus status;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final placeholder = DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [DesignTokens.primaryTint, Color(0xFFF4F7FE)],
        ),
      ),
      child: Center(
        child: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: DesignTokens.white.withValues(alpha: 0.85),
            shape: BoxShape.circle,
          ),
          child: Icon(fallbackIcon, color: DesignTokens.primaryBlue, size: 26),
        ),
      ),
    );
    return Padding(
      padding: const EdgeInsets.only(right: DesignTokens.spacingSm),
      child: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(
          width: width,
          child: Material(
            color: DesignTokens.white,
            borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              child: Ink(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
                  border: Border.all(color: DesignTokens.borderGrayAlt),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: width,
                      height: imageHeight,
                      child: (imageUrl ?? '').isEmpty
                          ? placeholder
                          : AppImage(
                              url: imageUrl!,
                              width: width,
                              height: imageHeight,
                              placeholder: const ColoredBox(color: DesignTokens.backgroundLight),
                              errorWidget: placeholder,
                            ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Two lines for every name, so prices and chips line
                          // up across the row.
                          SizedBox(
                            height: 36,
                            child: Text(
                              name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: DesignTokens.subtitle2.copyWith(fontSize: 14, height: 1.25),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            price == null ? l10n.sellerProductNoPrice : formatSom(price!, l10n),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: DesignTokens.caption.copyWith(
                              color: price == null ? DesignTokens.textGray : DesignTokens.textDark,
                              fontWeight: price == null ? null : FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 6),
                          SellerStatusChip(status: status),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
