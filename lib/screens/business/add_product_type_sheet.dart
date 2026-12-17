import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../config/design_tokens.dart';
import '../../l10n/app_localizations.dart';
import '../../models/seller_material.dart';
import 'add_building_material_screen.dart' show buildingKindHint, buildingKindIcon, buildingKindTitle;
import 'add_ceiling_screen.dart' show ceilingKindIcon;
import 'add_electrical_screen.dart' show electricalKindIcon;
import 'add_plinth_radiator_screen.dart' show plinthRadiatorIcon;
import 'add_plumbing_screen.dart' show plumbingKindIcon;

/// Which kind of product a shop is about to add.
enum AddProductType { furniture, wallpaper, tile, board, paint, door, window, ceiling, electrical, plumbing, plinth, radiator, building }

/// "Nima qo'shasiz?": asks whether the new product is furniture, wallpaper, tile,
/// parquet/laminate (2026-12-12), wall paint, a door or a window (2026-12-14) or a ceiling material
/// (2026-12-14: «Shift» asks which one in a second sheet) or an electrical product (2026-12-14:
/// «Elektr» asks socket, switch, cable, panel or light in a second sheet) or a plumbing part
/// (2026-12-14: «Santexnika» asks mixer, trap, rail, heater, frame or other part) or a skirting board
/// or a radiator (2026-12-14: two cards of their own, so the grid stays six even pairs and each
/// form is one tap away) or a building material (2026-12-14: «Qurilish materiallari», one card across
/// the sheet's foot, asks plaster, putty, primer, adhesive, grout, mastic, tape, skinali, screed or
/// silicone in a second sheet), then opens that form. Furniture and wallpaper are different forms (a 3D
/// model from a photo vs. a flat texture with a roll size), so the choice is
/// made before either opens instead of linking one form from the other.
///
/// Returns the type chosen (null: the sheet was dismissed) once the opened
/// form is closed, so a caller can refresh the list it shows.
Future<AddProductType?> showAddProductTypeSheet(BuildContext context) async {
  final type = await showModalBottomSheet<AddProductType>(
    context: context,
    showDragHandle: true,
    // Seven cards do not fit the default 9/16-height sheet on a small phone at a
    // large text size: let it grow, and scroll past the screen's height.
    isScrollControlled: true,
    builder: (ctx) => const _AddProductTypeSheet(),
  );
  if (type == null || !context.mounted) return type;
  final second = switch (type) {
    AddProductType.ceiling => (const _CeilingTypeSheet(), '/business/add-ceiling'),
    AddProductType.electrical => (const _ElectricalTypeSheet(), '/business/add-electrical'),
    AddProductType.plumbing => (const _PlumbingTypeSheet(), '/business/add-plumbing'),
    AddProductType.building => (const _BuildingTypeSheet(), '/business/add-building'),
    _ => null,
  };
  if (second != null) {
    final (sheet, route) = second;
    final picked = await showModalBottomSheet<Object>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) => sheet,
    );
    if (picked == null || !context.mounted) return null;
    // The back arrow (2026-12-17): open «Nima qo'shasiz?» again instead of making the seller start over.
    if (identical(picked, _back)) return showAddProductTypeSheet(context);
    await context.push('$route/${(picked as SellerMaterialCategory).apiName}');
    return type;
  }
  await context.push(switch (type) {
    AddProductType.furniture => '/business/products/new',
    AddProductType.wallpaper => '/business/add-wallpaper',
    AddProductType.tile => '/business/add-tile',
    AddProductType.board => '/business/add-board',
    AddProductType.paint => '/business/add-paint',
    AddProductType.door => '/business/add-door',
    AddProductType.window => '/business/add-window',
    AddProductType.plinth => '/business/add-plinth-radiator/plintus',
    AddProductType.radiator => '/business/add-plinth-radiator/radiator',
    AddProductType.ceiling || AddProductType.electrical || AddProductType.plumbing || AddProductType.building =>
      throw StateError('opened above'),
  });
  return type;
}

/// Popped by a second sheet's back arrow.
const Object _back = #back;

/// A second sheet's title with a back arrow before it (2026-12-17: a seller who opened the wrong group
/// had to close the sheet and start again).
class _SecondSheetTitle extends StatelessWidget {
  const _SecondSheetTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: AppLocalizations.of(context)!.actionBack,
          visualDensity: VisualDensity.compact,
          onPressed: () => Navigator.of(context).pop(_back),
        ),
        const SizedBox(width: DesignTokens.spacingXs),
        Expanded(child: Text(title, style: DesignTokens.heading3)),
      ],
    );
  }
}

class _AddProductTypeSheet extends StatelessWidget {
  const _AddProductTypeSheet();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(DesignTokens.screenPaddingHorizontal, 0,
            DesignTokens.screenPaddingHorizontal, DesignTokens.spacingLg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.addTypeTitle, style: DesignTokens.heading3),
            const SizedBox(height: DesignTokens.spacingMd),
            _pair(
              _TypeCard(
                icon: Icons.chair_alt_outlined,
                title: l10n.addTypeFurniture,
                hint: l10n.addTypeFurnitureHint,
                onTap: () => Navigator.of(context).pop(AddProductType.furniture),
              ),
              _TypeCard(
                icon: Icons.wallpaper_outlined,
                title: l10n.addTypeWallpaper,
                hint: l10n.addTypeWallpaperHint,
                onTap: () => Navigator.of(context).pop(AddProductType.wallpaper),
              ),
            ),
            const SizedBox(height: DesignTokens.spacingSm),
            _pair(
              _TypeCard(
                icon: Icons.grid_on_outlined,
                title: l10n.addTypeTile,
                hint: l10n.addTypeTileHint,
                onTap: () => Navigator.of(context).pop(AddProductType.tile),
              ),
              _TypeCard(
                icon: Icons.view_week_outlined,
                title: l10n.addTypeBoard,
                hint: l10n.addTypeBoardHint,
                onTap: () => Navigator.of(context).pop(AddProductType.board),
              ),
            ),
            const SizedBox(height: DesignTokens.spacingSm),
            _pair(
              _TypeCard(
                icon: Icons.format_paint_outlined,
                title: l10n.addTypePaint,
                hint: l10n.addTypePaintHint,
                onTap: () => Navigator.of(context).pop(AddProductType.paint),
              ),
              _TypeCard(
                icon: Icons.door_front_door_outlined,
                title: l10n.addTypeDoor,
                hint: l10n.addTypeDoorHint,
                onTap: () => Navigator.of(context).pop(AddProductType.door),
              ),
            ),
            const SizedBox(height: DesignTokens.spacingSm),
            _pair(
              _TypeCard(
                icon: Icons.window_outlined,
                title: l10n.addTypeWindow,
                hint: l10n.addTypeWindowHint,
                onTap: () => Navigator.of(context).pop(AddProductType.window),
              ),
              _TypeCard(
                icon: Icons.roofing_outlined,
                title: l10n.addTypeCeiling,
                hint: l10n.addTypeCeilingHint,
                onTap: () => Navigator.of(context).pop(AddProductType.ceiling),
              ),
            ),
            const SizedBox(height: DesignTokens.spacingSm),
            _pair(
              _TypeCard(
                icon: Icons.electrical_services_outlined,
                title: l10n.addTypeElectrical,
                hint: l10n.addTypeElectricalHint,
                onTap: () => Navigator.of(context).pop(AddProductType.electrical),
              ),
              _TypeCard(
                icon: Icons.plumbing_outlined,
                title: l10n.addTypePlumbing,
                hint: l10n.addTypePlumbingHint,
                onTap: () => Navigator.of(context).pop(AddProductType.plumbing),
              ),
            ),
            const SizedBox(height: DesignTokens.spacingSm),
            _pair(
              _TypeCard(
                icon: plinthRadiatorIcon(SellerMaterialCategory.plintus),
                title: l10n.addTypePlinth,
                hint: l10n.addTypePlinthHint,
                onTap: () => Navigator.of(context).pop(AddProductType.plinth),
              ),
              _TypeCard(
                icon: plinthRadiatorIcon(SellerMaterialCategory.radiator),
                title: l10n.addTypeRadiator,
                hint: l10n.addTypeRadiatorHint,
                onTap: () => Navigator.of(context).pop(AddProductType.radiator),
              ),
            ),
            const SizedBox(height: DesignTokens.spacingSm),
            // The thirteenth card (step 7) spans the row: the materials the estimate buys by the pack.
            _TypeCard(
              icon: Icons.construction_outlined,
              title: l10n.addTypeBuilding,
              hint: l10n.addTypeBuildingHint,
              onTap: () => Navigator.of(context).pop(AddProductType.building),
            ),
          ],
        ),
      ),
    );
  }
}

/// «Qaysi shift materiali?»: film, board, profile, LED strip or cornice (2026-12-14).
class _CeilingTypeSheet extends StatelessWidget {
  const _CeilingTypeSheet();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cards = [
      for (final (kind, title, hint) in [
        (SellerMaterialCategory.natyajnoy, l10n.ceilingFilm, l10n.ceilingFilmHint),
        (SellerMaterialCategory.gipsokarton, l10n.ceilingBoard, l10n.ceilingBoardHint),
        (SellerMaterialCategory.profil, l10n.ceilingProfile, l10n.ceilingProfileHint),
        (SellerMaterialCategory.ledLenta, l10n.ceilingStrip, l10n.ceilingStripHint),
        (SellerMaterialCategory.galtel, l10n.ceilingCornice, l10n.ceilingCorniceHint),
      ])
        _TypeCard(
          icon: ceilingKindIcon(kind),
          title: title,
          hint: hint,
          onTap: () => Navigator.of(context).pop(kind),
        ),
    ];
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(DesignTokens.screenPaddingHorizontal, 0,
            DesignTokens.screenPaddingHorizontal, DesignTokens.spacingLg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _SecondSheetTitle(l10n.ceilingTypeTitle),
            const SizedBox(height: DesignTokens.spacingMd),
            for (var i = 0; i < cards.length; i += 2) ...[
              if (i > 0) const SizedBox(height: DesignTokens.spacingSm),
              _pair(cards[i], i + 1 < cards.length ? cards[i + 1] : const SizedBox.shrink()),
            ],
          ],
        ),
      ),
    );
  }
}

/// «Qaysi elektr mahsuloti?»: socket, switch, cable, panel or light fixture (2026-12-14).
class _ElectricalTypeSheet extends StatelessWidget {
  const _ElectricalTypeSheet();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cards = [
      for (final (kind, title, hint) in [
        (SellerMaterialCategory.rozetka, l10n.elecSocket, l10n.elecSocketHint),
        (SellerMaterialCategory.vyklyuchatel, l10n.elecSwitch, l10n.elecSwitchHint),
        (SellerMaterialCategory.kabel, l10n.elecCable, l10n.elecCableHint),
        (SellerMaterialCategory.shchit, l10n.elecPanel, l10n.elecPanelHint),
        (SellerMaterialCategory.chiroq, l10n.elecLight, l10n.elecLightHint),
      ])
        _TypeCard(
          icon: electricalKindIcon(kind),
          title: title,
          hint: hint,
          onTap: () => Navigator.of(context).pop(kind),
        ),
    ];
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(DesignTokens.screenPaddingHorizontal, 0,
            DesignTokens.screenPaddingHorizontal, DesignTokens.spacingLg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _SecondSheetTitle(l10n.elecTypeTitle),
            const SizedBox(height: DesignTokens.spacingMd),
            for (var i = 0; i < cards.length; i += 2) ...[
              if (i > 0) const SizedBox(height: DesignTokens.spacingSm),
              _pair(cards[i], i + 1 < cards.length ? cards[i + 1] : const SizedBox.shrink()),
            ],
          ],
        ),
      ),
    );
  }
}

/// «Qaysi santexnika qismi?»: mixer, trap, towel rail, water heater, WC frame or other part (2026-12-14).
class _PlumbingTypeSheet extends StatelessWidget {
  const _PlumbingTypeSheet();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cards = [
      for (final (kind, title, hint) in [
        (SellerMaterialCategory.smesitel, l10n.plumbMixer, l10n.plumbMixerHint),
        (SellerMaterialCategory.sifon, l10n.plumbTrap, l10n.plumbTrapHint),
        (SellerMaterialCategory.sochiqQuritgich, l10n.plumbRail, l10n.plumbRailHint),
        (SellerMaterialCategory.boyler, l10n.plumbHeater, l10n.plumbHeaterHint),
        (SellerMaterialCategory.installyatsiya, l10n.plumbFrame, l10n.plumbFrameHint),
        (SellerMaterialCategory.santexQism, l10n.plumbPart, l10n.plumbPartHint),
      ])
        _TypeCard(
          icon: plumbingKindIcon(kind),
          title: title,
          hint: hint,
          onTap: () => Navigator.of(context).pop(kind),
        ),
    ];
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(DesignTokens.screenPaddingHorizontal, 0,
            DesignTokens.screenPaddingHorizontal, DesignTokens.spacingLg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _SecondSheetTitle(l10n.plumbTypeTitle),
            const SizedBox(height: DesignTokens.spacingMd),
            for (var i = 0; i < cards.length; i += 2) ...[
              if (i > 0) const SizedBox(height: DesignTokens.spacingSm),
              _pair(cards[i], i + 1 < cards.length ? cards[i + 1] : const SizedBox.shrink()),
            ],
          ],
        ),
      ),
    );
  }
}

/// «Qaysi material?»: plaster, putty, primer, tile adhesive, grout, mastic, tape, skinali, screed mix or
/// silicone (2026-12-14).
class _BuildingTypeSheet extends StatelessWidget {
  const _BuildingTypeSheet();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cards = [
      for (final kind in SellerMaterialCategory.buildingKinds)
        _TypeCard(
          key: ValueKey('bmType${kind.apiName}'),
          icon: buildingKindIcon(kind),
          title: buildingKindTitle(l10n, kind),
          hint: buildingKindHint(l10n, kind),
          onTap: () => Navigator.of(context).pop(kind),
        ),
    ];
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(DesignTokens.screenPaddingHorizontal, 0,
            DesignTokens.screenPaddingHorizontal, DesignTokens.spacingLg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _SecondSheetTitle(l10n.bmTypeTitle),
            const SizedBox(height: DesignTokens.spacingMd),
            for (var i = 0; i < cards.length; i += 2) ...[
              if (i > 0) const SizedBox(height: DesignTokens.spacingSm),
              _pair(cards[i], i + 1 < cards.length ? cards[i + 1] : const SizedBox.shrink()),
            ],
          ],
        ),
      ),
    );
  }
}

/// Two cards side by side, as tall as the taller one.
Widget _pair(Widget a, Widget b) => IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: a),
          const SizedBox(width: DesignTokens.spacingSm),
          Expanded(child: b),
        ],
      ),
    );

class _TypeCard extends StatelessWidget {
  const _TypeCard({
    super.key,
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
