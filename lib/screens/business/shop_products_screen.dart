import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../config/design_tokens.dart';
import '../../l10n/app_localizations.dart';
import '../../utils/currency.dart';
import '../../models/business_profile.dart';
import '../../models/seller_material.dart';
import '../../providers/business_provider.dart';
import '../../utils/error_mapper.dart';
import 'add_ceiling_screen.dart' show ceilingKindIcon, ceilingKindTitle;
import 'add_electrical_screen.dart'
    show cableSectionText, electricalKindIcon, electricalKindTitle, electricalVariantName;
import 'add_plinth_radiator_screen.dart' show bodyMaterialName, plinthRadiatorIcon, plinthRadiatorTitle;
import 'add_building_material_screen.dart' show buildingKindIcon, buildingKindTitle;
import 'add_plumbing_screen.dart' show plumbingKindIcon, plumbingKindTitle, plumbingVariantName, railSizeText;
import 'business_labels.dart';
import '../../widgets/common/app_image.dart';
import 'style_chips.dart';
import 'furniture_types.dart';
import '../../utils/seller_model.dart';

/// "Mahsulotlarim": the shop's own 3D models in every moderation status, with
/// the few things an owner may change on a phone — name, price, hiding an
/// approved model from the catalog, deleting. New ones are made from a photo (AddProductScreen).
///
/// [status] opens it filtered to one moderation status (a stat tile or the
/// rejected-models warning on the seller panel); chips under the tabs change
/// or clear the filter.
class ShopProductsScreen extends ConsumerStatefulWidget {
  const ShopProductsScreen({super.key, this.status});

  final ModerationStatus? status;

  /// `?status=approved|pending|rejected` → that status; anything else → none.
  static ModerationStatus? statusFromQuery(String? value) => switch (value) {
        'approved' => ModerationStatus.approved,
        'pending' => ModerationStatus.pending,
        'rejected' => ModerationStatus.rejected,
        _ => null,
      };

  @override
  ConsumerState<ShopProductsScreen> createState() => _ShopProductsScreenState();
}

class _ShopProductsScreenState extends ConsumerState<ShopProductsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(length: 3, vsync: this)
    ..addListener(() => setState(() {}));
  late ModerationStatus? _filter = widget.status;

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final wallpapers = _tabs.index == 1;
    final finishes = _tabs.index == 2;
    return Scaffold(
      backgroundColor: DesignTokens.backgroundLight,
      appBar: AppBar(
        backgroundColor: DesignTokens.backgroundLight,
        elevation: 0,
        leading: IconButton(
          tooltip: AppLocalizations.of(context)!.actionBack,
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.canPop() ? context.pop() : context.go('/business'),
        ),
        title: Text(l10n.shopProductsTitle, style: DesignTokens.heading3),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(kTextTabBarHeight + 52),
          child: Column(
            children: [
              TabBar(controller: _tabs, tabs: [
                Tab(text: l10n.wallpaperTabFurniture),
                Tab(text: l10n.wallpaperTabWallpapers),
                Tab(key: const ValueKey('shopTabFinishes'), text: l10n.shopTabFinishes),
              ]),
              SizedBox(
                height: 52,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: DesignTokens.screenPaddingHorizontal,
                    vertical: 8,
                  ),
                  child: Row(children: [
                    for (final (status, label) in [
                      (null, l10n.sellerProductsFilterAll),
                      (ModerationStatus.approved, l10n.businessStatusApproved),
                      (ModerationStatus.pending, l10n.sellerStatReview),
                      (ModerationStatus.rejected, l10n.businessStatusRejected),
                    ])
                      Padding(
                        padding: const EdgeInsets.only(right: DesignTokens.spacingSm),
                        child: ChoiceChip(
                          label: Text(label),
                          selected: _filter == status,
                          showCheckmark: false,
                          backgroundColor: DesignTokens.white,
                          selectedColor: DesignTokens.primaryTint,
                          side: BorderSide(
                            color: _filter == status
                                ? DesignTokens.primaryBlue
                                : DesignTokens.borderGrayAlt,
                          ),
                          labelStyle: DesignTokens.body2.copyWith(
                            color: _filter == status
                                ? DesignTokens.primaryBlue
                                : DesignTokens.textGray,
                            fontWeight: _filter == status ? FontWeight.w600 : null,
                          ),
                          onSelected: (_) => setState(() => _filter = status),
                        ),
                      ),
                  ]),
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          if (finishes) {
            await _addFinish(context);
          } else if (wallpapers) {
            await context.push('/business/add-wallpaper');
            ref.invalidate(shopWallpapersProvider);
          } else {
            await context.push('/business/products/new');
            ref.invalidate(myProductsProvider);
          }
        },
        icon: Icon(finishes
            ? Icons.add
            : wallpapers
                ? Icons.wallpaper_outlined
                : Icons.add_a_photo_outlined),
        label: Text(finishes
            ? l10n.shopFinishAdd
            : wallpapers
                ? l10n.wallpaperAddTitle
                : l10n.addProductTitle),
      ),
      body: TabBarView(controller: _tabs, children: [
        _FurnitureList(filter: _filter),
        _WallpaperList(filter: _filter),
        _FinishList(filter: _filter),
      ]),
    );
  }

  /// Tile or parquet/laminate? Then that form.
  Future<void> _addFinish(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final route = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ListTile(
            leading: const Icon(Icons.grid_on_outlined, color: DesignTokens.primaryBlue),
            title: Text(l10n.addTypeTile),
            subtitle: Text(l10n.addTypeTileHint),
            onTap: () => Navigator.of(ctx).pop('/business/add-tile'),
          ),
          ListTile(
            leading: const Icon(Icons.view_week_outlined, color: DesignTokens.primaryBlue),
            title: Text(l10n.addTypeBoard),
            subtitle: Text(l10n.addTypeBoardHint),
            onTap: () => Navigator.of(ctx).pop('/business/add-board'),
          ),
          ListTile(
            leading: const Icon(Icons.format_paint_outlined, color: DesignTokens.primaryBlue),
            title: Text(l10n.addTypePaint),
            subtitle: Text(l10n.addTypePaintHint),
            onTap: () => Navigator.of(ctx).pop('/business/add-paint'),
          ),
        ]),
      ),
    );
    if (route == null || !context.mounted) return;
    await context.push(route);
    ref.invalidate(shopMaterialsProvider);
  }
}

/// The extended «Yangi mahsulot» / «Oboy qo'shish» button's height
/// (Material 3: 56, not the old 48).
const _fabHeight = 56.0;

/// The lists' padding: room at the bottom for the floating add button, so
/// the last row's ✏️ and switch scroll clear of it (QA 2026-12-04, K15: the
/// button sat over them even scrolled to the very end; QA 2026-12-08 #1:
/// the 8 px left over still read as covered). Button margin + button + a
/// clear gap.
EdgeInsets _listPadding(BuildContext context) => EdgeInsets.fromLTRB(
      DesignTokens.screenPaddingHorizontal,
      DesignTokens.screenPaddingHorizontal,
      DesignTokens.screenPaddingHorizontal,
      kFloatingActionButtonMargin +
          _fabHeight +
          DesignTokens.spacingLg +
          MediaQuery.paddingOf(context).bottom,
    );

/// "Nothing in this status" under a filter that matches none of the models.
Widget _filteredEmpty(AppLocalizations l10n) => ListView(children: [
      Padding(
        padding: const EdgeInsets.all(DesignTokens.spacingLg),
        child: Text(l10n.sellerProductsFilterEmpty,
            textAlign: TextAlign.center,
            style: DesignTokens.body2.copyWith(color: DesignTokens.textGray)),
      ),
    ]);

List<ShopProduct> _filterFurniture(List<ShopProduct> items, ModerationStatus? f) =>
    f == null ? items : items.where((p) => p.status == f).toList();

List<ShopWallpaper> _filterWallpapers(List<ShopWallpaper> items, ModerationStatus? f) =>
    f == null ? items : items.where((w) => _wallpaperStatus(w) == f).toList();

ModerationStatus _wallpaperStatus(ShopWallpaper w) => switch (w.status) {
      'approved' => ModerationStatus.approved,
      'rejected' => ModerationStatus.rejected,
      _ => ModerationStatus.pending,
    };

class _FurnitureList extends ConsumerWidget {
  const _FurnitureList({required this.filter});

  final ModerationStatus? filter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    return RefreshIndicator(
        onRefresh: () async => ref.invalidate(myProductsProvider),
        child: ref.watch(myProductsProvider).when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, _) => ListView(children: [
                Padding(
                  padding: const EdgeInsets.all(DesignTokens.spacingLg),
                  child: Text(l10n.businessLoadFailed, textAlign: TextAlign.center),
                ),
              ]),
              data: (all) {
                final items = _filterFurniture(all, filter);
                if (all.isNotEmpty && items.isEmpty) return _filteredEmpty(l10n);
                return items.isEmpty
                  ? ListView(children: [
                      Padding(
                        padding: const EdgeInsets.all(DesignTokens.spacingLg),
                        child: Text(l10n.shopProductsEmpty,
                            textAlign: TextAlign.center,
                            style: DesignTokens.body2.copyWith(color: DesignTokens.textGray)),
                      ),
                    ])
                  : ListView.separated(
                      padding: _listPadding(context),
                      itemCount: items.length,
                      separatorBuilder: (_, _) => const SizedBox(height: DesignTokens.spacingSm),
                      itemBuilder: (_, i) => _ProductTile(product: items[i]),
                    );
              },
            ),
    );
  }
}

class _WallpaperList extends ConsumerWidget {
  const _WallpaperList({required this.filter});

  final ModerationStatus? filter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    return RefreshIndicator(
      onRefresh: () async => ref.invalidate(shopWallpapersProvider),
      child: ref.watch(shopWallpapersProvider).when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, _) => ListView(children: [
              Padding(
                padding: const EdgeInsets.all(DesignTokens.spacingLg),
                child: Text(l10n.businessLoadFailed, textAlign: TextAlign.center),
              ),
            ]),
            data: (all) {
              final items = _filterWallpapers(all, filter);
              if (all.isNotEmpty && items.isEmpty) return _filteredEmpty(l10n);
              return items.isEmpty
                ? ListView(children: [
                    Padding(
                      padding: const EdgeInsets.all(DesignTokens.spacingLg),
                      child: Text(l10n.wallpapersEmpty,
                          textAlign: TextAlign.center,
                          style: DesignTokens.body2.copyWith(color: DesignTokens.textGray)),
                    ),
                  ])
                : ListView.separated(
                    padding: _listPadding(context),
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: DesignTokens.spacingSm),
                    itemBuilder: (_, i) => _WallpaperTile(wallpaper: items[i]),
                  );
            },
          ),
    );
  }
}

class _WallpaperTile extends ConsumerWidget {
  const _WallpaperTile({required this.wallpaper});

  final ShopWallpaper wallpaper;

  Future<void> _run(BuildContext context, WidgetRef ref, Future<void> Function() action) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await action();
      ref.invalidate(shopWallpapersProvider);
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(mapErrorWithServerDetail(e))));
    }
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context)!;
    final repo = ref.read(businessRepositoryProvider);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        content: Text(l10n.wallpaperDeleteConfirm),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(ctx).pop(false), child: Text(l10n.shopProductCancel)),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: TextButton.styleFrom(foregroundColor: DesignTokens.errorRed),
            child: Text(l10n.shopProductDelete),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      await _run(context, ref, () => repo.deleteWallpaper(wallpaper.id));
    }
  }

  Future<void> _open(BuildContext context, WidgetRef ref) => context
      .push('/business/add-wallpaper', extra: wallpaper)
      .then((_) => ref.invalidate(shopWallpapersProvider));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final repo = ref.read(businessRepositoryProvider);
    final removed = wallpaper.isRemovedByShop;
    final status = _wallpaperStatus(wallpaper);
    final chipColor = switch (status) {
      ModerationStatus.approved => DesignTokens.successGreen,
      ModerationStatus.rejected => DesignTokens.errorRed,
      ModerationStatus.pending => DesignTokens.accentOrange,
    };
    final details = [
      if (wallpaper.priceUzs != null) formatSom(wallpaper.priceUzs!, l10n),
      if (wallpaper.widthCm != null && wallpaper.totalLengthM != null)
        l10n.wallpaperSize(_num(wallpaper.widthCm!), _num(wallpaper.totalLengthM!)),
    ].join(' · ');
    return Material(
      color: DesignTokens.white,
      borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
      child: InkWell(
        borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
        onTap: removed ? null : () => _open(context, ref),
        child: Padding(
          padding: const EdgeInsets.all(DesignTokens.spacingSm),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(DesignTokens.radiusSm),
                child: SizedBox(
                  width: 56,
                  height: 56,
                  child: AppImage(
                    url: wallpaper.url,
                    width: 56,
                    height: 56,
                    placeholder: const ColoredBox(color: DesignTokens.backgroundLight),
                    errorWidget: const ColoredBox(
                      color: DesignTokens.backgroundLight,
                      child: Icon(Icons.wallpaper_outlined, color: DesignTokens.textMuted),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: DesignTokens.spacingSm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(wallpaper.name,
                        maxLines: 1, overflow: TextOverflow.ellipsis, style: DesignTokens.subtitle2),
                    if (details.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(details, style: DesignTokens.body2.copyWith(color: DesignTokens.textGray)),
                    ],
                    const SizedBox(height: 4),
                    if (removed)
                      Text(l10n.wallpaperRemoved,
                          style: DesignTokens.caption.copyWith(
                              color: DesignTokens.textGray, fontWeight: FontWeight.w700))
                    else ...[
                      Text(statusLabel(l10n, status),
                          style: DesignTokens.caption
                              .copyWith(color: chipColor, fontWeight: FontWeight.w700)),
                      if (status == ModerationStatus.rejected &&
                          (wallpaper.moderationNote ?? '').isNotEmpty)
                        Text(l10n.businessRejectedReason(wallpaper.moderationNote!),
                            style: DesignTokens.caption.copyWith(color: DesignTokens.errorText)),
                    ],
                  ],
                ),
              ),
              if (removed)
                TextButton(
                  // Same name: the backend puts a shop-removed row back to approved.
                  onPressed: () => _run(context, ref,
                      () => repo.updateWallpaper(wallpaper.id, name: wallpaper.name)),
                  child: Text(l10n.wallpaperRestore),
                )
              else ...[
                // Tapping the row edits too; the pencil says so (testers saw
                // only the bin and thought delete was all there was).
                IconButton(
                  tooltip: l10n.shopProductEdit,
                  icon: const Icon(Icons.edit_outlined, color: DesignTokens.textGray),
                  onPressed: () => _open(context, ref),
                ),
                IconButton(
                  tooltip: l10n.shopProductDelete,
                  icon: const Icon(Icons.delete_outline, color: DesignTokens.errorRed),
                  onPressed: () => _delete(context, ref),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

String _num(double v) => v == v.roundToDouble() ? v.round().toString() : v.toString();

/// The shop's tile and parquet/laminate (2026-12-12).
class _FinishList extends ConsumerWidget {
  const _FinishList({required this.filter});

  final ModerationStatus? filter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    return RefreshIndicator(
      onRefresh: () async => ref.invalidate(shopMaterialsProvider),
      child: ref.watch(shopMaterialsProvider).when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, _) => ListView(children: [
              Padding(
                padding: const EdgeInsets.all(DesignTokens.spacingLg),
                child: Text(l10n.businessLoadFailed, textAlign: TextAlign.center),
              ),
            ]),
            data: (all) {
              final items = filter == null ? all : all.where((m) => m.status == filter).toList();
              if (all.isNotEmpty && items.isEmpty) return _filteredEmpty(l10n);
              return items.isEmpty
                  ? ListView(children: [
                      Padding(
                        padding: const EdgeInsets.all(DesignTokens.spacingLg),
                        child: Text(l10n.shopFinishesEmpty,
                            textAlign: TextAlign.center,
                            style: DesignTokens.body2.copyWith(color: DesignTokens.textGray)),
                      ),
                    ])
                  : ListView.separated(
                      padding: _listPadding(context),
                      itemCount: items.length,
                      separatorBuilder: (_, _) => const SizedBox(height: DesignTokens.spacingSm),
                      itemBuilder: (_, i) => _FinishTile(material: items[i]),
                    );
            },
          ),
    );
  }
}

/// «Kafel · 60×60 sm · Glyanets · Pol», «Laminat · 8 mm», «Bo'yoq · Polisan · #F5F0E8 · Yarim mat»,
/// «Eshik · 800×2000 mm · Ko'chma · Kirish» or «Deraza · 1200×1400 mm · PVX · 2 qavat».
String finishDetails(AppLocalizations l10n, SellerMaterial m) {
  final kind = switch (m.category) {
    SellerMaterialCategory.plitka => l10n.addTypeTile,
    SellerMaterialCategory.parket => l10n.finishParket,
    SellerMaterialCategory.laminat => l10n.finishLaminat,
    SellerMaterialCategory.boyoq => l10n.addTypePaint,
    SellerMaterialCategory.eshik => l10n.addTypeDoor,
    SellerMaterialCategory.deraza => l10n.addTypeWindow,
    final c when c.isCeiling => ceilingKindTitle(l10n, c),
    final c when c.isElectrical => electricalKindTitle(l10n, c),
    final c when c.isPlumbing => plumbingKindTitle(l10n, c),
    final c when c.isPlinthRadiator => plinthRadiatorTitle(l10n, c),
    final c when c.isBuilding => buildingKindTitle(l10n, c),
    _ => '',
  };
  if (m.isBuilding) {
    // «Suvoq (shtukaturka) · Knauf · 30 kg · 8.5 kg/m²», «Grunt · 10 l · 0.1 l/m²», «Zatirka · 2 kg · #D9D6CF».
    final unit = m.packUnit == 'litr' ? 'l' : m.packUnit;
    return [
      kind,
      if ((m.brand ?? '').isNotEmpty) m.brand!,
      if (m.packQty != null && unit != null) '${_num(m.packQty!)} $unit',
      if (m.consumptionM2 != null && unit != null) l10n.bmConsumptionN(_num(m.consumptionM2!), unit),
      if (m.colorHex != null) m.colorHex!,
    ].join(' · ');
  }
  if (m.isPlinthRadiator) {
    // «Plintus · PVX · 85×22 mm · 2.5 m», «Radiator · Bimetall · 10 seksiya · 2040 Vt», «Radiator · Po'lat panel · 800×500 mm».
    final plinth = m.category == SellerMaterialCategory.plintus;
    return [
      kind,
      ?bodyMaterialName(l10n, m.bodyMaterial),
      if (m.widthMm != null && m.heightMm != null)
        plinth ? '${m.heightMm}×${m.widthMm} mm' : '${m.widthMm}×${m.heightMm} mm',
      if (plinth && m.packQty != null) '${_num(m.packQty!)} m',
      if (m.sections != null) l10n.prSectionsN(m.sections!),
      if (m.heatW != null) l10n.prHeatN(m.heatW!),
      if ((m.brand ?? '').isNotEmpty) m.brand!,
      if (m.colorHex != null) m.colorHex!,
    ].join(' · ');
  }
  if (m.isPlumbing) {
    // «Smesitel · Oshxona (moyka) · Grohe · #C9CDD2», «Sochiq quritgich · Elektr · 500×800 mm», «Boyler · 80 l».
    return [
      kind,
      ?plumbingVariantName(l10n, m.category, m.smetaKey),
      if (m.widthMm != null && m.heightMm != null) railSizeText(m.widthMm!, m.heightMm!),
      if (m.volumeL != null) l10n.plumbVolumeN(m.volumeL!),
      if ((m.brand ?? '').isNotEmpty) m.brand!,
      if (m.colorHex != null) m.colorHex!,
    ].join(' · ');
  }
  if (m.isElectrical) {
    // «Rozetka · Ikkitalik (qo'sh) · Schneider · #FFFFFF», «Kabel · 3×2.5 mm²», «Elektr shchiti · 12 modul».
    return [
      kind,
      ?electricalVariantName(l10n, m.category, m.smetaKey),
      if (m.cableMm2 != null) cableSectionText(m.cableMm2!),
      if (m.panelModules != null) l10n.elecModulesN(m.panelModules!),
      if ((m.brand ?? '').isNotEmpty) m.brand!,
      if (m.colorHex != null) m.colorHex!,
    ].join(' · ');
  }
  if (m.isCeiling) {
    return [
      kind,
      if ((m.brand ?? '').isNotEmpty) m.brand!,
      if (m.colorHex != null) m.colorHex!,
      if (m.finish == 'matte') l10n.ceilingFilmMatte,
      if (m.finish == 'glossy') l10n.ceilingFilmGlossy,
      if (m.widthMm != null && m.heightMm != null) '${m.widthMm}×${m.heightMm} mm',
      if (m.thicknessMm != null) l10n.shopFinishThickness(_num(m.thicknessMm!)),
      if (m.packUnit == 'm' && m.packQty != null) '${_num(m.packQty!)} m',
    ].join(' · ');
  }
  if (m.isOpening) {
    return [
      kind,
      if (m.widthMm != null && m.heightMm != null) '${m.widthMm}×${m.heightMm} mm',
      if ((m.brand ?? '').isNotEmpty) m.brand!,
      ...switch (m.doorKind) {
        'hinged' => [l10n.doorKindHinged],
        'double_hinged' => [l10n.doorKindDoubleHinged],
        'sliding' => [l10n.doorKindSliding],
        'double_sliding' => [l10n.doorKindDoubleSliding],
        _ => <String>[],
      },
      if (m.doorUse == 'ichki') l10n.doorUseInterior,
      if (m.doorUse == 'kirish') l10n.doorUseEntrance,
      if (m.frameMaterial == 'pvc') l10n.frameMaterialPvc,
      if (m.frameMaterial == 'aluminum') l10n.frameMaterialAluminum,
      if (m.frameMaterial == 'wood') l10n.frameMaterialWood,
      if (m.glazing != null) l10n.openingGlazingN(m.glazing!),
    ].join(' · ');
  }
  if (m.isPaint) {
    return [
      kind,
      if ((m.brand ?? '').isNotEmpty) m.brand!,
      if (m.colorHex != null) m.colorHex!,
      if (m.finish == 'matte') l10n.finishMatte,
      if (m.finish == 'satin') l10n.paintSatin,
      if (m.finish == 'glossy') l10n.finishGlossy,
    ].join(' · ');
  }
  return [
    kind,
    if (m.tileWMm != null && m.tileHMm != null)
      l10n.shopFinishSize(_num(m.tileWMm! / 10), _num(m.tileHMm! / 10)),
    if (m.finish == 'glossy') l10n.finishGlossy,
    if (m.finish == 'matte') l10n.finishMatte,
    if (m.surface == 'pol') l10n.finishPol,
    if (m.surface == 'devor') l10n.finishDevor,
    if (m.surface == 'both') l10n.finishBoth,
    if (m.thicknessMm != null) l10n.shopFinishThickness(_num(m.thicknessMm!)),
  ].join(' · ');
}

/// The icon for a material with no photo.
IconData sellerMaterialIcon(SellerMaterial m) => switch (m.category) {
      SellerMaterialCategory.plitka => Icons.grid_on_outlined,
      SellerMaterialCategory.boyoq => Icons.format_paint_outlined,
      SellerMaterialCategory.eshik => Icons.door_front_door_outlined,
      SellerMaterialCategory.deraza => Icons.window_outlined,
      final c when c.isCeiling => ceilingKindIcon(c),
      final c when c.isElectrical => electricalKindIcon(c),
      final c when c.isPlumbing => plumbingKindIcon(c),
      final c when c.isPlinthRadiator => plinthRadiatorIcon(c),
      final c when c.isBuilding => buildingKindIcon(c),
      _ => Icons.view_week_outlined,
    };

/// A paint's own colour, for its tile when it has no photo.
Color? paintColor(SellerMaterial m) {
  final hex = m.colorHex;
  if (!m.isPaint || hex == null || hex.length != 7) return null;
  final v = int.tryParse(hex.substring(1), radix: 16);
  return v == null ? null : Color(0xFF000000 | v);
}

/// «150 000 so'm/m²», a paint's price per can: «99 000 so'm / 2.5 litr», or a door's
/// or window's per piece.
String sellerMaterialPrice(AppLocalizations l10n, SellerMaterial m) {
  if (m.isPaint && m.packQty != null) {
    final unit = m.packUnit == 'kg' ? l10n.paintKg : l10n.paintLitre;
    return '${formatSom(m.priceUzs, l10n)} / ${_num(m.packQty!)} $unit';
  }
  // Each kind's own selling unit (2026-12-14: a ceiling board is per sheet, a profile per piece).
  return formatPricePerUnit(l10n, m.priceUzs, m.category.saleUnit);
}

class _FinishTile extends ConsumerWidget {
  const _FinishTile({required this.material});

  final SellerMaterial material;

  Future<void> _open(BuildContext context, WidgetRef ref) => context
      .push(sellerMaterialRoute(material), extra: material)
      .then((_) => ref.invalidate(shopMaterialsProvider));

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context)!;
    final repo = ref.read(sellerMaterialRepositoryProvider);
    final messenger = ScaffoldMessenger.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        content: Text(l10n.shopFinishDeleteTitle),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(ctx).pop(false), child: Text(l10n.shopProductCancel)),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: TextButton.styleFrom(foregroundColor: DesignTokens.errorRed),
            child: Text(l10n.shopProductDelete),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await repo.delete(material.id);
      ref.invalidate(shopMaterialsProvider);
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(mapErrorWithServerDetail(e))));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final status = material.status;
    final chipColor = switch (status) {
      ModerationStatus.approved => DesignTokens.successGreen,
      ModerationStatus.rejected => DesignTokens.errorRed,
      ModerationStatus.pending => DesignTokens.accentOrange,
    };
    final icon = Icon(sellerMaterialIcon(material), color: DesignTokens.textMuted);
    return Material(
      color: DesignTokens.white,
      borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
      child: InkWell(
        borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
        onTap: () => _open(context, ref),
        child: Padding(
          padding: const EdgeInsets.all(DesignTokens.spacingSm),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(DesignTokens.radiusSm),
                child: SizedBox(
                  width: 56,
                  height: 56,
                  child: material.imageUrl == null
                      ? ColoredBox(color: paintColor(material) ?? DesignTokens.backgroundLight,
                          child: material.isPaint ? null : icon)
                      : AppImage(
                          url: material.imageUrl!,
                          width: 56,
                          height: 56,
                          placeholder: const ColoredBox(color: DesignTokens.backgroundLight),
                          errorWidget: ColoredBox(color: DesignTokens.backgroundLight, child: icon),
                        ),
                ),
              ),
              const SizedBox(width: DesignTokens.spacingSm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(material.name,
                        maxLines: 1, overflow: TextOverflow.ellipsis, style: DesignTokens.subtitle2),
                    const SizedBox(height: 2),
                    Text(finishDetails(l10n, material),
                        style: DesignTokens.body2.copyWith(color: DesignTokens.textGray)),
                    Text(sellerMaterialPrice(l10n, material),
                        style: DesignTokens.body2.copyWith(color: DesignTokens.textGray)),
                    const SizedBox(height: 4),
                    Text(statusLabel(l10n, status),
                        style: DesignTokens.caption.copyWith(color: chipColor, fontWeight: FontWeight.w700)),
                    if (status == ModerationStatus.rejected && (material.moderationNote ?? '').isNotEmpty)
                      Text(l10n.businessRejectedReason(material.moderationNote!),
                          style: DesignTokens.caption.copyWith(color: DesignTokens.errorText)),
                  ],
                ),
              ),
              IconButton(
                tooltip: l10n.shopProductEdit,
                icon: const Icon(Icons.edit_outlined, color: DesignTokens.textGray),
                onPressed: () => _open(context, ref),
              ),
              IconButton(
                tooltip: l10n.shopProductDelete,
                icon: const Icon(Icons.delete_outline, color: DesignTokens.errorRed),
                onPressed: () => _delete(context, ref),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProductTile extends ConsumerWidget {
  const _ProductTile({required this.product});

  final ShopProduct product;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final repo = ref.read(businessRepositoryProvider);
    final approved = product.status == ModerationStatus.approved;
    final chipColor = switch (product.status) {
      ModerationStatus.approved => DesignTokens.successGreen,
      ModerationStatus.rejected => DesignTokens.errorRed,
      ModerationStatus.pending => DesignTokens.accentOrange,
    };
    return Material(
      color: DesignTokens.white,
      borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
      child: InkWell(
        borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
        onTap: () => showEditProductSheet(context, ref, product),
        child: Padding(
          padding: const EdgeInsets.all(DesignTokens.spacingSm),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(DesignTokens.radiusSm),
                child: SizedBox(
                  width: 56,
                  height: 56,
                  child: product.thumbnailUrl == null
                      ? const ColoredBox(
                          color: DesignTokens.backgroundLight,
                          child: Icon(Icons.chair_alt_outlined, color: DesignTokens.textMuted),
                        )
                      : AppImage(
                          url: product.thumbnailUrl!,
                          width: 56,
                          height: 56,
                          placeholder: const ColoredBox(color: DesignTokens.backgroundLight),
                          errorWidget: const ColoredBox(
                            color: DesignTokens.backgroundLight,
                            child: Icon(Icons.chair_alt_outlined, color: DesignTokens.textMuted),
                          ),
                        ),
                ),
              ),
              const SizedBox(width: DesignTokens.spacingSm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(product.name,
                        maxLines: 1, overflow: TextOverflow.ellipsis, style: DesignTokens.subtitle2),
                    Text(furnitureTypeLabel(l10n, product.category), style: DesignTokens.caption),
                    if (product.footprintW != null && product.footprintD != null && product.heightCm != null)
                      Text(
                        l10n.furnitureSizeValue(
                          [product.footprintW!, product.footprintD!, product.heightCm!].map(formatModelCm).join(' × '),
                        ),
                        style: DesignTokens.caption,
                      ),
                    const SizedBox(height: 2),
                    Text(
                      product.priceUzs == null ? l10n.shopProductNoPrice : formatSom(product.priceUzs!, l10n),
                      style: DesignTokens.body2.copyWith(color: DesignTokens.textGray),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      statusLabel(l10n, product.status),
                      style: DesignTokens.caption.copyWith(color: chipColor, fontWeight: FontWeight.w700),
                    ),
                    if (product.status == ModerationStatus.rejected &&
                        (product.moderationNote ?? '').isNotEmpty)
                      Text(l10n.businessRejectedReason(product.moderationNote!),
                          style: DesignTokens.caption.copyWith(color: DesignTokens.errorText)),
                  ],
                ),
              ),
              IconButton(
                tooltip: l10n.shopProductEdit,
                icon: const Icon(Icons.edit_outlined, color: DesignTokens.textGray),
                onPressed: () => showEditProductSheet(context, ref, product),
              ),
              if (approved)
                Semantics(
                  label: l10n.shopProductVisible,
                  child: Switch(
                    value: product.isActive,
                    onChanged: (v) =>
                        _runProductAction(context, ref, () => repo.updateProduct(product.id, isActive: v)),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The edit sheet for one of the shop's 3D models: name, price, styles, and
/// delete. Opened from a row in Mahsulotlarim and from the shop block on Home.
Future<void> showEditProductSheet(BuildContext context, WidgetRef ref, ShopProduct product) async {
  final l10n = AppLocalizations.of(context)!;
  final repo = ref.read(businessRepositoryProvider);
  final name = TextEditingController(text: product.name);
  final price = TextEditingController(text: product.priceUzs == null ? '' : formatAmount(product.priceUzs!));
  final form = GlobalKey<FormState>();
  final original = [product.footprintW,product.footprintD,product.heightCm];
  final dimensions = [for(final n in original) n?.toString() ?? ''];
  bool dimensionsChanged() => dimensions.indexed.any((e)=>e.$2 != (original[e.$1]?.toString() ?? ''));
  ModelSize? changedSize;
  var styles = product.styles;
  final action = await showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (ctx) => Padding(
      padding: EdgeInsets.fromLTRB(
          DesignTokens.screenPaddingHorizontal, 0, DesignTokens.screenPaddingHorizontal,
          MediaQuery.of(ctx).viewInsets.bottom + DesignTokens.spacingLg),
      // Scrolls: with the style chips the sheet can outgrow a small screen
      // once the keyboard is up.
      child: SingleChildScrollView(
        child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.shopProductEdit, style: DesignTokens.heading3),
          Text(furnitureTypeLabel(l10n, product.category)),
          const SizedBox(height: DesignTokens.spacingMd),
          TextField(controller: name, decoration: InputDecoration(labelText: l10n.shopProductName)),
          const SizedBox(height: DesignTokens.spacingSm),
          TextField(
            controller: price,
            keyboardType: TextInputType.number,
            inputFormatters: priceInputFormatters,
            decoration: InputDecoration(labelText: l10n.shopProductPrice),
          ),
          const SizedBox(height: DesignTokens.spacingMd),
          Form(key: form, child: Column(children: [
            for(final (i, label) in [l10n.doorModelWidth, product.category == 'eshik' ? l10n.doorModelDepth : l10n.modelDepth, l10n.doorModelHeight].indexed)
              TextFormField(
                initialValue: dimensions[i],
                decoration: InputDecoration(labelText:label,errorMaxLines:4),
                keyboardType: const TextInputType.numberWithOptions(decimal:true),
                onChanged:(v) => dimensions[i]=v,
                validator: (v) => !dimensionsChanged() || parseModelCm(v ?? '',height:i==2)!=null ? null : l10n.modelSizeError,
              ),
          ])),
          StatefulBuilder(
            builder: (ctx, setSheet) => StyleChips(
              value: styles,
              onChanged: (v) => setSheet(() => styles = v),
            ),
          ),
          const SizedBox(height: DesignTokens.spacingMd),
          FilledButton(
              onPressed: () {
                if(!form.currentState!.validate()) return;
                if(dimensionsChanged()) {
                  changedSize = modelSize(dimensions[0],dimensions[1],dimensions[2]);
                }
                Navigator.of(ctx).pop('save');
              }, child: Text(l10n.shopProductSave)),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop('delete'),
            style: TextButton.styleFrom(foregroundColor: DesignTokens.errorRed),
            child: Text(l10n.shopProductDelete),
          ),
        ],
        ),
      ),
    ),
  );
  if (!context.mounted || action == null) return;
  if (action == 'save') {
    final newName = name.text.trim();
    final newPrice = parseAmount(price.text);
    await _runProductAction(
      context,
      ref,
      () => repo.updateProduct(
        product.id,
        size: changedSize,
        name: newName.isEmpty || newName == product.name ? null : newName,
        priceUzs: newPrice == product.priceUzs ? null : newPrice,
        // Sent only when changed: [] clears them, an absent field leaves them.
        styles: _sameStyles(styles, product.styles) ? null : styles,
      ),
    );
  } else {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        content: Text(l10n.shopProductDeleteConfirm),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(ctx).pop(false), child: Text(l10n.shopProductCancel)),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: TextButton.styleFrom(foregroundColor: DesignTokens.errorRed),
            child: Text(l10n.shopProductDelete),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      await _runProductAction(context, ref, () => repo.deleteProduct(product.id));
    }
  }
}

Future<void> _runProductAction(BuildContext context, WidgetRef ref, Future<void> Function() action) async {
  final l10n = AppLocalizations.of(context)!;
  final messenger = ScaffoldMessenger.of(context);
  try {
    await action();
    ref.invalidate(myProductsProvider);
  } catch (_) {
    messenger.showSnackBar(SnackBar(content: Text(l10n.shopProductFailed)));
  }
}


bool _sameStyles(List<String> a, List<String> b) =>
    a.length == b.length && a.every(b.contains);
