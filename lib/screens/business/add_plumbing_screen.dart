import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/design_tokens.dart';
import '../../l10n/app_localizations.dart';
import '../../models/seller_material.dart';
import '../../repositories/seller_material_repository.dart';
import 'material_form/material_form_fields.dart';
import 'material_form/material_form_scaffold.dart';
import 'material_form/material_form_state.dart';

/// Same bounds as the server (`app.services.seller_kinds`).
const _litres = (10, 300);

/// The Studio's towel rail sizes, width × height mm (the server takes only these).
const railSizes = [(500, 500), (500, 600), (500, 800), (600, 800), (600, 1000)];

/// The finishes mixers and towel rails usually come in, with their names.
List<(String, String)> plumbingColorPresets(AppLocalizations l) => [
      ('#C9CDD2', l.plumbColorChrome),
      ('#1F1F1F', l.plumbColorBlack),
      ('#C8A24A', l.plumbColorGold),
      ('#FFFFFF', l.plumbColorWhite),
      ('#8C6A43', l.plumbColorBronze),
      ('#5A5D63', l.plumbColorGraphite),
    ];

/// The variants (estimate keys) a seller picks from, by kind, with their names. A water heater's
/// and a WC frame's key is not picked: the server gives it.
List<(String, String)> plumbingVariants(AppLocalizations l, SellerMaterialCategory kind) => switch (kind) {
      SellerMaterialCategory.smesitel => [
          ('smesitel_rakovina', l.plumbMixerBasin),
          ('smesitel_oshxona', l.plumbMixerKitchen),
          ('smesitel_vanna', l.plumbMixerBath),
          ('smesitel_dush', l.plumbMixerShower),
          ('smesitel_bide', l.plumbMixerBidet),
        ],
      SellerMaterialCategory.sifon => [
          ('sifon_rakovina', l.plumbTrapBasin),
          ('sifon_oshxona', l.plumbTrapKitchen),
          ('sifon_vanna', l.plumbTrapBath),
          ('sifon_dush', l.plumbTrapShower),
          ('trap_pol', l.plumbTrapFloor),
          ('gofra_unitaz', l.plumbTrapToilet),
          ('sifon_kir', l.plumbTrapWasher),
          ('sifon_idish', l.plumbTrapDish),
        ],
      SellerMaterialCategory.sochiqQuritgich => [
          ('sochiq_quritgich', l.plumbRailWater),
          ('sochiq_quritgich_el', l.plumbRailElectric),
        ],
      SellerMaterialCategory.santexQism => [
          ('kran_kir', l.plumbPartTapWasher),
          ('kran_idish', l.plumbPartTapDish),
          ('podvodka', l.plumbPartHose),
          ('kollektor', l.plumbPartCollector),
          ('hisoblagich_suv', l.plumbPartMeter),
          ('filtr_suv', l.plumbPartFilter),
          ('reduktor', l.plumbPartReducer),
          ('klapan_teskari', l.plumbPartCheckValve),
        ],
      _ => const [],
    };

/// The name of the variant [key] of [kind], or null for a key this build does not know.
String? plumbingVariantName(AppLocalizations l, SellerMaterialCategory kind, String? key) {
  for (final (k, name) in plumbingVariants(l, kind)) {
    if (k == key) return name;
  }
  return null;
}

/// The name a plumbing kind goes by in the app.
String plumbingKindTitle(AppLocalizations l, SellerMaterialCategory kind) => switch (kind) {
      SellerMaterialCategory.smesitel => l.plumbMixer,
      SellerMaterialCategory.sifon => l.plumbTrap,
      SellerMaterialCategory.sochiqQuritgich => l.plumbRail,
      SellerMaterialCategory.boyler => l.plumbHeater,
      SellerMaterialCategory.installyatsiya => l.plumbFrame,
      _ => l.plumbPart,
    };

IconData plumbingKindIcon(SellerMaterialCategory kind) => switch (kind) {
      SellerMaterialCategory.smesitel => Icons.water_drop_outlined,
      SellerMaterialCategory.sifon => Icons.plumbing_outlined,
      SellerMaterialCategory.sochiqQuritgich => Icons.dry_outlined,
      SellerMaterialCategory.boyler => Icons.hot_tub_outlined,
      SellerMaterialCategory.installyatsiya => Icons.wc_outlined,
      _ => Icons.handyman_outlined,
    };

/// "500×800 mm": a towel rail's size as the shop and the Studio say it.
String railSizeText(int w, int h) => '$w×$h mm';

/// Adds a shop's plumbing part (seller catalogue step 5, 2026-12-14; it waits for an admin), or
/// edits one ([material]). [kind] is one of [SellerMaterialCategory.plumbingKinds]: a mixer, a
/// trap or a tap/other part, with the variant the seller picks (which estimate line it prices); a
/// towel rail, water or electric, with one of the Studio's sizes; a water heater with its tank;
/// a WC frame. A mixer and a rail may have a colour. Photo and brand optional; sold by the piece.
class AddPlumbingScreen extends ConsumerStatefulWidget {
  const AddPlumbingScreen({super.key, required this.kind, this.material, this.pickImage = defaultMaterialPicker});

  final SellerMaterialCategory kind;
  final SellerMaterial? material;
  final FinishImagePicker pickImage;

  @override
  ConsumerState<AddPlumbingScreen> createState() => _AddPlumbingScreenState();
}

class _AddPlumbingScreenState extends ConsumerState<AddPlumbingScreen> with MaterialFormState<AddPlumbingScreen> {
  late final TextEditingController _volumeField;
  String? _variant;
  (int, int)? _size;

  SellerMaterialCategory get _kind => widget.kind;
  bool get _isRail => _kind == SellerMaterialCategory.sochiqQuritgich;
  bool get _isHeater => _kind == SellerMaterialCategory.boyler;
  bool get _hasVariant => plumbingVariants(AppLocalizations.of(context)!, _kind).isNotEmpty;
  bool get _hasColor => _isRail || _kind == SellerMaterialCategory.smesitel;

  @override
  SellerMaterial? get editing => widget.material;
  @override
  FinishImagePicker get imagePicker => widget.pickImage;
  @override
  String get photoStem => 'plumbing';
  @override
  List<TextEditingController> get extraFields => [_volumeField];
  @override
  bool get hasExtraInput => _variant != null || _size != null;

  @override
  void initState() {
    super.initState();
    final m = editing;
    _volumeField = TextEditingController(text: m?.volumeL?.toString() ?? '');
    final fixedKey = _kind == SellerMaterialCategory.boyler || _kind == SellerMaterialCategory.installyatsiya;
    _variant = fixedKey ? null : m?.smetaKey;
    final w = m?.widthMm, h = m?.heightMm;
    _size = _isRail && w != null && h != null ? (w, h) : null;
  }

  // ---- values and their errors (null: fine) ----

  int? get _volumeValue => int.tryParse(_volumeField.text.trim());

  String? _colorError(AppLocalizations l) => _hasColor ? hexError(l) : null;

  String? _volumeError(AppLocalizations l) {
    if (!_isHeater) return null;
    if (_volumeField.text.trim().isEmpty) return submitted ? l.plumbNeedVolume : null;
    final v = _volumeValue;
    return v == null || v < _litres.$1 || v > _litres.$2 ? l.plumbVolumeInvalid : null;
  }

  String? _variantError(AppLocalizations l) => _hasVariant && submitted && _variant == null ? l.elecNeedVariant : null;
  String? _sizeError(AppLocalizations l) => _isRail && submitted && _size == null ? l.plumbNeedSize : null;

  @override
  bool get formValid {
    final l = AppLocalizations.of(context)!;
    return (!_hasVariant || _variant != null) &&
        (!_isRail || _size != null) &&
        (!_isHeater || _volumeValue != null) &&
        _volumeError(l) == null &&
        _colorError(l) == null;
  }

  /// The kind's own fields as the server takes them, every one (a new row).
  Map<String, String> get _allFields => {
        if (_hasVariant) 'smeta_key': _variant!,
        if (_hasColor) 'color_hex': ?colorValue,
        if (_isRail) 'width_mm': _size!.$1.toString(),
        if (_isRail) 'height_mm': _size!.$2.toString(),
        if (_isHeater) 'volume_l': _volumeValue.toString(),
        if (brandValue.isNotEmpty) 'brand': brandValue,
      };

  /// Only what differs from [m]; an emptied brand or colour is sent empty, to clear it.
  Map<String, String> _changedFields(SellerMaterial m) => {
        if (_hasVariant && _variant != m.smetaKey) 'smeta_key': _variant!,
        if (_hasColor && colorValue != m.colorHex) 'color_hex': colorValue ?? '',
        if (_isRail && _size?.$1 != m.widthMm) 'width_mm': _size!.$1.toString(),
        if (_isRail && _size?.$2 != m.heightMm) 'height_mm': _size!.$2.toString(),
        if (_isHeater && _volumeValue != m.volumeL) 'volume_l': _volumeValue.toString(),
        if (brandValue != (m.brand ?? '')) 'brand': brandValue,
      };

  @override
  bool get reviewedChanged {
    const reviewed = {'smeta_key', 'width_mm', 'height_mm', 'volume_l'};
    final m = editing;
    return m != null && _changedFields(m).keys.any(reviewed.contains);
  }

  @override
  Future<void> save(SellerMaterialRepository repo, MaterialPhoto? photo) {
    final m = editing;
    return m == null
        ? repo.addPlumbing(
            category: _kind,
            name: nameValue,
            priceUzs: priceValue!,
            fields: _allFields,
            bytes: photo?.bytes,
            filename: photo?.filename,
            contentType: photo?.contentType,
          )
        : repo.updatePlumbing(
            m.id,
            name: changedName,
            priceUzs: changedPrice,
            fields: _changedFields(m),
            bytes: photo?.bytes,
            filename: photo?.filename,
            contentType: photo?.contentType,
          );
  }

  // ---- widgets ----

  List<Widget> _variantFields(AppLocalizations l) => [
        FormLabel(l.plumbVariant),
        FormChips<String>(
          options: plumbingVariants(l, _kind),
          value: _variant,
          onPick: busy ? null : (v) => setState(() => _variant = v),
          keyOf: (v) => 'plumbVariant$v',
          runSpacing: DesignTokens.spacingXs,
        ),
        FormHint(l.plumbVariantHint),
        FormErrorLine(_variantError(l)),
      ];

  List<Widget> _railFields(AppLocalizations l) => [
        FormLabel(l.plumbRailSize),
        FormChips<(int, int)>(
          options: [for (final s in railSizes) (s, railSizeText(s.$1, s.$2))],
          value: _size,
          onPick: busy ? null : (v) => setState(() => _size = v),
          keyOf: (s) => 'plumbSize${s.$1}x${s.$2}',
          runSpacing: DesignTokens.spacingXs,
        ),
        FormHint(l.plumbRailSizeHint),
        FormErrorLine(_sizeError(l)),
      ];

  List<Widget> _heaterFields(AppLocalizations l) => [
        const SizedBox(height: DesignTokens.spacingSm),
        TextField(
          key: const ValueKey('plumbVolume'),
          controller: _volumeField,
          enabled: !busy,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(3)],
          decoration: InputDecoration(labelText: l.plumbVolume, errorText: _volumeError(l)),
        ),
      ];

  List<Widget> _colorFields(AppLocalizations l) => [
        FormLabel(l.ceilingColorOptional),
        ColorNameChips(
          presets: plumbingColorPresets(l),
          keyPrefix: 'plumbSwatch',
          value: colorValue,
          onPick: busy ? null : toggleColor,
        ),
        const SizedBox(height: DesignTokens.spacingSm),
        HexField(
          fieldKey: const ValueKey('plumbHex'),
          controller: hexField,
          enabled: !busy,
          errorText: _colorError(l),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final kindTitle = plumbingKindTitle(l10n, _kind);
    return MaterialFormScaffold(
      form: this,
      title: editing != null ? l10n.ceilingEditTitle(kindTitle) : l10n.ceilingAddTitle(kindTitle),
      photoHint: FormHint(l10n.plumbPhotoHint),
      preview: (_) => MaterialPreview.icon(
        bytes: photoBytes,
        url: editing?.imageUrl,
        icon: plumbingKindIcon(_kind),
        colorHex: colorValue,
      ),
      fields: () => [
        if (_hasVariant) ..._variantFields(l10n),
        if (_isRail) ..._railFields(l10n),
        const SizedBox(height: DesignTokens.spacingMd),
        FormNameField(form: this, fieldKey: const ValueKey('plumbName')),
        FormBrandField(form: this, fieldKey: const ValueKey('plumbBrand')),
        if (_isHeater) ..._heaterFields(l10n),
        if (_hasColor) ..._colorFields(l10n),
        const SizedBox(height: DesignTokens.spacingMd),
        FormPriceField(form: this, fieldKey: const ValueKey('plumbPrice'), label: l10n.ceilingPricePerPiece),
      ],
    );
  }
}
