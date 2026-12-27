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

/// Same bounds as the server (`app.services.seller_kinds`, building materials).
const _mixKg = (1.0, 60.0);
const _groutKg = (0.5, 60.0);
const _screedKg = (5.0, 60.0);
const _primerLitres = (1.0, 30.0);
const _tapeM = (1.0, 100.0);

/// What one m² takes, in the pack's unit (plaster: a 10 mm layer), by kind.
const _consumption = {
  SellerMaterialCategory.suvoq: (3.0, 20.0),
  SellerMaterialCategory.shpatlyovka: (0.3, 5.0),
  SellerMaterialCategory.grunt: (0.03, 1.0),
  SellerMaterialCategory.plitkaYelimi: (1.0, 10.0),
  SellerMaterialCategory.zatirka: (0.05, 2.0),
  SellerMaterialCategory.gidroMastika: (0.3, 5.0),
};

/// The colours grout, glass and silicone usually come in, with their names.
List<(String, String)> buildingColorPresets(AppLocalizations l) => [
      ('#FFFFFF', l.bmColorWhite),
      ('#D9D6CF', l.bmColorLightGrey),
      ('#9CA3AF', l.bmColorGrey),
      ('#3F4247', l.bmColorAnthracite),
      ('#E6D8BF', l.bmColorBeige),
      ('#1F1F1F', l.bmColorBlack),
    ];

/// The name a building material goes by in the app.
String buildingKindTitle(AppLocalizations l, SellerMaterialCategory kind) => switch (kind) {
      SellerMaterialCategory.suvoq => l.bmPlaster,
      SellerMaterialCategory.shpatlyovka => l.bmPutty,
      SellerMaterialCategory.grunt => l.bmPrimer,
      SellerMaterialCategory.plitkaYelimi => l.bmTileGlue,
      SellerMaterialCategory.zatirka => l.bmGrout,
      SellerMaterialCategory.gidroMastika => l.bmMastic,
      SellerMaterialCategory.gidroLenta => l.bmTape,
      SellerMaterialCategory.skinali => l.bmSkinali,
      SellerMaterialCategory.styajka => l.bmScreed,
      _ => l.bmSilicone,
    };

/// The hint under a building material's card in the type sheet.
String buildingKindHint(AppLocalizations l, SellerMaterialCategory kind) => switch (kind) {
      SellerMaterialCategory.suvoq => l.bmPlasterHint,
      SellerMaterialCategory.shpatlyovka => l.bmPuttyHint,
      SellerMaterialCategory.grunt => l.bmPrimerHint,
      SellerMaterialCategory.plitkaYelimi => l.bmTileGlueHint,
      SellerMaterialCategory.zatirka => l.bmGroutHint,
      SellerMaterialCategory.gidroMastika => l.bmMasticHint,
      SellerMaterialCategory.gidroLenta => l.bmTapeHint,
      SellerMaterialCategory.skinali => l.bmSkinaliHint,
      SellerMaterialCategory.styajka => l.bmScreedHint,
      _ => l.bmSiliconeHint,
    };

IconData buildingKindIcon(SellerMaterialCategory kind) => switch (kind) {
      SellerMaterialCategory.suvoq || SellerMaterialCategory.shpatlyovka => Icons.format_color_fill_outlined,
      SellerMaterialCategory.grunt => Icons.water_outlined,
      SellerMaterialCategory.plitkaYelimi || SellerMaterialCategory.zatirka => Icons.grid_4x4_outlined,
      SellerMaterialCategory.gidroMastika || SellerMaterialCategory.gidroLenta => Icons.water_damage_outlined,
      SellerMaterialCategory.skinali => Icons.kitchen_outlined,
      SellerMaterialCategory.styajka => Icons.layers_outlined,
      _ => Icons.colorize_outlined,
    };

/// «8.5» for 8.5, «30» for 30.0.
String _num(double v) => v == v.roundToDouble() ? v.toInt().toString() : v.toString();

/// Adds a shop's building material (seller catalogue step 7, 2026-12-14; it waits for an admin), or
/// edits one ([material]). [kind] is one of [SellerMaterialCategory.buildingKinds]. A mix (plaster,
/// putty, primer, tile adhesive, grout, mastic, screed) is sold by the pack: its size in kg (a primer
/// also in litres) and the pack's price, and maybe what one m² takes (the estimate's norm otherwise; a
/// litre primer must say it). Tape is sold by the roll, skinali per m², silicone per tube. Grout,
/// skinali and silicone may have a colour. Photo and brand optional.
class AddBuildingMaterialScreen extends ConsumerStatefulWidget {
  const AddBuildingMaterialScreen({super.key, required this.kind, this.material, this.pickImage = defaultMaterialPicker});

  final SellerMaterialCategory kind;
  final SellerMaterial? material;
  final FinishImagePicker pickImage;

  @override
  ConsumerState<AddBuildingMaterialScreen> createState() => _AddBuildingMaterialScreenState();
}

class _AddBuildingMaterialScreenState extends ConsumerState<AddBuildingMaterialScreen> with MaterialFormState<AddBuildingMaterialScreen> {
  late final TextEditingController _pack;
  late final TextEditingController _rate;
  late String _packUnit;

  SellerMaterialCategory get _kind => widget.kind;
  bool get _isTape => _kind == SellerMaterialCategory.gidroLenta;
  bool get _isPrimer => _kind == SellerMaterialCategory.grunt;
  /// Sold by the pack (a size to give): every kind but skinali and silicone.
  bool get _hasPack => _kind != SellerMaterialCategory.skinali && _kind != SellerMaterialCategory.silikon;
  bool get _hasRate => _consumption.containsKey(_kind);
  bool get _hasColor =>
      _kind == SellerMaterialCategory.zatirka || _kind == SellerMaterialCategory.skinali || _kind == SellerMaterialCategory.silikon;
  bool get _litre => _packUnit == 'litr';

  @override
  SellerMaterial? get editing => widget.material;
  @override
  FinishImagePicker get imagePicker => widget.pickImage;
  @override
  String get photoStem => 'material';
  @override
  List<TextEditingController> get extraFields => [_pack, _rate];
  @override
  bool get hasExtraInput => false;

  @override
  void initState() {
    super.initState();
    final m = editing;
    _pack = TextEditingController(text: m?.packQty == null ? '' : _num(m!.packQty!));
    _rate = TextEditingController(text: m?.consumptionM2 == null ? '' : _num(m!.consumptionM2!));
    _packUnit = _isTape ? 'm' : (m?.packUnit == 'litr' ? 'litr' : 'kg');
  }

  // ---- values and their errors (null: fine) ----

  double? get _packValue => double.tryParse(_pack.text.trim().replaceAll(',', '.'));
  double? get _rateValue => double.tryParse(_rate.text.trim().replaceAll(',', '.'));

  (double, double) get _packRange => _isTape
      ? _tapeM
      : _litre
          ? _primerLitres
          : switch (_kind) {
              SellerMaterialCategory.zatirka => _groutKg,
              SellerMaterialCategory.styajka => _screedKg,
              _ => _mixKg,
            };

  String get _unitText => _isTape ? 'm' : (_litre ? 'l' : 'kg');

  String? _colorError(AppLocalizations l) => _hasColor ? hexError(l) : null;

  String? _packError(AppLocalizations l) {
    if (!_hasPack) return null;
    if (_pack.text.trim().isEmpty) return submitted ? l.bmNeedPack : null;
    final v = _packValue;
    final (lo, hi) = _packRange;
    return v == null || v < lo || v > hi ? l.bmPackInvalid(_num(lo), _num(hi), _unitText) : null;
  }

  String? _rateError(AppLocalizations l) {
    if (!_hasRate) return null;
    if (_rate.text.trim().isEmpty) return _litre && submitted ? l.bmNeedConsumptionLitre : null;
    final v = _rateValue;
    final (lo, hi) = _consumption[_kind]!;
    return v == null || v < lo || v > hi ? l.bmPackInvalid(_num(lo), _num(hi), '$_unitText/m²') : null;
  }

  @override
  bool get formValid {
    final l = AppLocalizations.of(context)!;
    return (!_hasPack || _packValue != null) &&
        _packError(l) == null &&
        (!_litre || _rateValue != null) &&
        _rateError(l) == null &&
        _colorError(l) == null;
  }

  /// The kind's own fields as the server takes them, every one (a new row).
  Map<String, String> get _allFields => {
        if (_hasPack) 'pack_qty': _num(_packValue!),
        if (_hasPack) 'pack_unit': _packUnit,
        if (_hasRate && _rateValue != null) 'consumption_m2': _num(_rateValue!),
        if (_hasColor) 'color_hex': ?colorValue,
        if (brandValue.isNotEmpty) 'brand': brandValue,
      };

  /// Only what differs from [m]; an emptied brand, colour or consumption is sent empty, to clear it.
  Map<String, String> _changedFields(SellerMaterial m) => {
        if (_hasPack && _packValue != m.packQty) 'pack_qty': _num(_packValue!),
        if (_hasPack && _packUnit != m.packUnit) 'pack_unit': _packUnit,
        if (_hasRate && _rateValue != m.consumptionM2) 'consumption_m2': _rateValue == null ? '' : _num(_rateValue!),
        if (_hasColor && colorValue != m.colorHex) 'color_hex': colorValue ?? '',
        if (brandValue != (m.brand ?? '')) 'brand': brandValue,
      };

  @override
  bool get reviewedChanged {
    const reviewed = {'pack_qty', 'pack_unit', 'consumption_m2'};
    final m = editing;
    return m != null && _changedFields(m).keys.any(reviewed.contains);
  }

  @override
  Future<void> save(SellerMaterialRepository repo, MaterialPhoto? photo) {
    final m = editing;
    return m == null
        ? repo.addBuilding(
            category: _kind,
            name: nameValue,
            priceUzs: priceValue!,
            fields: _allFields,
            bytes: photo?.bytes,
            filename: photo?.filename,
            contentType: photo?.contentType,
          )
        : repo.updateBuilding(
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

  static final _decimal = [
    FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
    LengthLimitingTextInputFormatter(6),
  ];

  String _priceLabel(AppLocalizations l) => switch (_kind) {
        SellerMaterialCategory.suvoq || SellerMaterialCategory.shpatlyovka || SellerMaterialCategory.plitkaYelimi =>
          l.bmPricePerBag,
        SellerMaterialCategory.gidroLenta => l.bmPricePerRoll,
        SellerMaterialCategory.skinali => l.bmPricePerM2,
        SellerMaterialCategory.silikon => l.bmPricePerTube,
        _ => l.bmPricePerPack,
      };

  // Kept short: a longer label («…10 mm qatlamda…») was cut on a phone, so the
  // layer goes in the hint.
  String _rateLabel(AppLocalizations l) => _litre ? l.bmConsumptionLitre : l.bmConsumption(_unitText);

  /// The hint agrees with the server's rule: a litre primer must say its
  /// consumption (no honest kg→litre), anything else may leave it empty.
  String _rateHint(AppLocalizations l) => _litre
      ? l.bmConsumptionLitreHint
      : _kind == SellerMaterialCategory.suvoq
          ? l.bmConsumptionPlasterHint
          : l.bmConsumptionHint;

  List<Widget> _packFields(AppLocalizations l) => [
        if (_isPrimer) ...[
          FormLabel(l.bmPackSize),
          FormChips<String>(
            options: [('kg', l.paintKg), ('litr', l.paintLitre)],
            value: _packUnit,
            onPick: busy ? null : (v) => setState(() => _packUnit = v),
            keyOf: (unit) => 'bmUnit$unit',
            runSpacing: 0,
          ),
        ],
        const SizedBox(height: DesignTokens.spacingSm),
        TextField(
          key: const ValueKey('bmPack'),
          controller: _pack,
          enabled: !busy,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: _decimal,
          decoration: InputDecoration(
            labelText: _isTape ? l.bmTapeLength : (_isPrimer ? '${l.bmPackSize}, $_unitText' : l.bmPackKg),
            errorText: _packError(l),
          ),
        ),
      ];

  List<Widget> _rateFields(AppLocalizations l) => [
        const SizedBox(height: DesignTokens.spacingSm),
        TextField(
          key: const ValueKey('bmRate'),
          controller: _rate,
          enabled: !busy,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: _decimal,
          decoration: InputDecoration(labelText: _rateLabel(l), errorText: _rateError(l)),
        ),
        FormHint(_rateHint(l)),
      ];

  List<Widget> _colorFields(AppLocalizations l) => [
        FormLabel(l.ceilingColorOptional),
        ColorNameChips(
          presets: buildingColorPresets(l),
          keyPrefix: 'bmSwatch',
          value: colorValue,
          onPick: busy ? null : toggleColor,
        ),
        const SizedBox(height: DesignTokens.spacingSm),
        HexField(
          fieldKey: const ValueKey('bmHex'),
          controller: hexField,
          enabled: !busy,
          errorText: _colorError(l),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final kindTitle = buildingKindTitle(l10n, _kind);
    return MaterialFormScaffold(
      form: this,
      title: editing != null ? l10n.ceilingEditTitle(kindTitle) : l10n.ceilingAddTitle(kindTitle),
      photoHint: FormHint(l10n.bmPhotoHint),
      preview: (_) => MaterialPreview.icon(
        bytes: photoBytes,
        url: editing?.imageUrl,
        icon: buildingKindIcon(_kind),
        colorHex: _hasColor ? colorValue : null,
      ),
      fields: () => [
        const SizedBox(height: DesignTokens.spacingMd),
        FormNameField(form: this, fieldKey: const ValueKey('bmName')),
        FormBrandField(form: this, fieldKey: const ValueKey('bmBrand')),
        if (_hasPack) ..._packFields(l10n),
        if (_hasRate) ..._rateFields(l10n),
        if (_hasColor) ..._colorFields(l10n),
        const SizedBox(height: DesignTokens.spacingMd),
        FormPriceField(form: this, fieldKey: const ValueKey('bmPrice'), label: _priceLabel(l10n)),
      ],
    );
  }
}
