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
const _modules = (2, 72);

/// A 3-core cable's sections the server takes; 6 mm² prices the cooker's own line.
const cableSections = [1.5, 2.5, 4.0, 6.0];

/// The frame colours sockets, switches and fittings usually come in.
const electricalPresets = ['#FFFFFF', '#F3EEE3', '#C0C0C0', '#5A5D63', '#1F1F1F', '#C9A45C'];

/// The variants (estimate keys) a seller picks from, by kind, with their names. A cable's and
/// a panel's key is not picked: the server gives it.
List<(String, String)> electricalVariants(AppLocalizations l, SellerMaterialCategory kind) => switch (kind) {
      SellerMaterialCategory.rozetka => [
          ('rozetka', l.elecSocketSingle),
          ('rozetka_2', l.elecSocketDouble),
          ('rozetka_media', l.elecSocketMedia),
          ('rozetka_kuch', l.elecSocketPower),
          ('rozetka_ip44', l.elecSocketIp44),
        ],
      SellerMaterialCategory.vyklyuchatel => [
          ('vyklyuchatel', l.elecSwitchOne),
          ('vyklyuchatel_2', l.elecSwitchTwo),
        ],
      SellerMaterialCategory.chiroq => [
          ('light:pendant', l.lightPendant),
          ('light:chandelier', l.lightChandelier),
          ('light:ceiling', l.lightCeiling),
          ('light:downlight', l.lightDownlight),
          ('light:spotlight', l.lightSpotlight),
          ('light:ies', l.lightIes),
          ('light:led_panel', l.lightLedPanel),
          ('light:led_linear', l.lightLedLinear),
          ('light:track', l.lightTrack),
          ('light:led_track', l.lightLedTrack),
          ('light:bra', l.lightBra),
          ('light:bath', l.lightBath),
          ('light:floor_lamp', l.lightFloorLamp),
        ],
      _ => const [],
    };

/// The name of the variant [key] of [kind], or null for a key this build does not know.
String? electricalVariantName(AppLocalizations l, SellerMaterialCategory kind, String? key) {
  for (final (k, name) in electricalVariants(l, kind)) {
    if (k == key) return name;
  }
  return null;
}

/// The name an electrical kind goes by in the app.
String electricalKindTitle(AppLocalizations l, SellerMaterialCategory kind) => switch (kind) {
      SellerMaterialCategory.rozetka => l.elecSocket,
      SellerMaterialCategory.vyklyuchatel => l.elecSwitch,
      SellerMaterialCategory.kabel => l.elecCable,
      SellerMaterialCategory.shchit => l.elecPanel,
      _ => l.elecLight,
    };

IconData electricalKindIcon(SellerMaterialCategory kind) => switch (kind) {
      SellerMaterialCategory.rozetka => Icons.power_outlined,
      SellerMaterialCategory.vyklyuchatel => Icons.toggle_on_outlined,
      SellerMaterialCategory.kabel => Icons.cable_outlined,
      SellerMaterialCategory.shchit => Icons.electrical_services_outlined,
      _ => Icons.lightbulb_outline,
    };

String _num(double v) => v == v.roundToDouble() ? v.round().toString() : v.toString();

/// "3×2.5 mm²": a cable's section as the shop and the Studio say it.
String cableSectionText(double mm2) => '3×${_num(mm2)} mm²';

/// Adds a shop's electrical product (seller catalogue step 4, 2026-12-14; it waits for an admin),
/// or edits one ([material]). [kind] is one of [SellerMaterialCategory.electricalKinds]:
/// a socket, switch or light fixture, with the variant the seller picks (which estimate line it
/// prices: a double socket, a 2-key switch, a pendant light) and maybe a colour; a cable, priced
/// per metre, with its section (3×6 mm² is the cooker line's); a distribution panel with its
/// module count. The photo and brand are optional.
class AddElectricalScreen extends ConsumerStatefulWidget {
  const AddElectricalScreen({super.key, required this.kind, this.material, this.pickImage = defaultMaterialPicker});

  final SellerMaterialCategory kind;
  final SellerMaterial? material;
  final FinishImagePicker pickImage;

  @override
  ConsumerState<AddElectricalScreen> createState() => _AddElectricalScreenState();
}

class _AddElectricalScreenState extends ConsumerState<AddElectricalScreen> with MaterialFormState<AddElectricalScreen> {
  late final TextEditingController _modulesField;
  String? _variant;
  double? _section;

  SellerMaterialCategory get _kind => widget.kind;
  bool get _isCable => _kind == SellerMaterialCategory.kabel;
  bool get _isPanel => _kind == SellerMaterialCategory.shchit;
  bool get _hasVariant => !_isCable && !_isPanel;
  bool get _hasColor => _hasVariant;

  @override
  SellerMaterial? get editing => widget.material;
  @override
  FinishImagePicker get imagePicker => widget.pickImage;
  @override
  String get photoStem => 'electrical';
  @override
  List<TextEditingController> get extraFields => [_modulesField];
  @override
  bool get hasExtraInput => _variant != null || _section != null;

  @override
  void initState() {
    super.initState();
    final m = editing;
    _modulesField = TextEditingController(text: m?.panelModules?.toString() ?? '');
    _variant = _hasVariant ? m?.smetaKey : null;
    _section = m?.cableMm2;
  }

  // ---- values and their errors (null: fine) ----

  int? get _modulesValue => int.tryParse(_modulesField.text.trim());

  String? _colorError(AppLocalizations l) => _hasColor ? hexError(l) : null;

  String? _modulesError(AppLocalizations l) {
    if (!_isPanel) return null;
    if (_modulesField.text.trim().isEmpty) return submitted ? l.elecNeedModules : null;
    final v = _modulesValue;
    return v == null || v < _modules.$1 || v > _modules.$2 ? l.elecModulesInvalid : null;
  }

  String? _variantError(AppLocalizations l) => _hasVariant && submitted && _variant == null ? l.elecNeedVariant : null;
  String? _sectionError(AppLocalizations l) => _isCable && submitted && _section == null ? l.elecNeedSection : null;

  @override
  bool get formValid {
    final l = AppLocalizations.of(context)!;
    return (!_hasVariant || _variant != null) &&
        (!_isCable || _section != null) &&
        (!_isPanel || _modulesValue != null) &&
        _modulesError(l) == null &&
        _colorError(l) == null;
  }

  /// The kind's own fields as the server takes them, every one (a new row).
  Map<String, String> get _allFields => {
        if (_hasVariant) 'smeta_key': _variant!,
        if (_hasColor) 'color_hex': ?colorValue,
        if (_isCable) 'cable_mm2': _num(_section!),
        if (_isPanel) 'panel_modules': _modulesValue.toString(),
        if (brandValue.isNotEmpty) 'brand': brandValue,
      };

  /// Only what differs from [m]; an emptied brand or colour is sent empty, to clear it.
  Map<String, String> _changedFields(SellerMaterial m) => {
        if (_hasVariant && _variant != m.smetaKey) 'smeta_key': _variant!,
        if (_hasColor && colorValue != m.colorHex) 'color_hex': colorValue ?? '',
        if (_isCable && _section != m.cableMm2) 'cable_mm2': _num(_section!),
        if (_isPanel && _modulesValue != m.panelModules) 'panel_modules': _modulesValue.toString(),
        if (brandValue != (m.brand ?? '')) 'brand': brandValue,
      };

  @override
  bool get reviewedChanged {
    const reviewed = {'smeta_key', 'cable_mm2', 'panel_modules'};
    final m = editing;
    return m != null && _changedFields(m).keys.any(reviewed.contains);
  }

  @override
  Future<void> save(SellerMaterialRepository repo, MaterialPhoto? photo) {
    final m = editing;
    return m == null
        ? repo.addElectrical(
            category: _kind,
            name: nameValue,
            priceUzs: priceValue!,
            fields: _allFields,
            bytes: photo?.bytes,
            filename: photo?.filename,
            contentType: photo?.contentType,
          )
        : repo.updateElectrical(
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
        FormLabel(_kind == SellerMaterialCategory.chiroq ? l.elecLightType : l.elecVariant),
        FormChips<String>(
          options: electricalVariants(l, _kind),
          value: _variant,
          onPick: busy ? null : (v) => setState(() => _variant = v),
          keyOf: (v) => 'elecVariant$v',
          runSpacing: DesignTokens.spacingXs,
        ),
        if (_kind == SellerMaterialCategory.chiroq) FormHint(l.elecLightTypeHint),
        FormErrorLine(_variantError(l)),
      ];

  List<Widget> _cableFields(AppLocalizations l) => [
        FormLabel(l.elecCableSection),
        FormChips<double>(
          options: [for (final mm2 in cableSections) (mm2, cableSectionText(mm2))],
          value: _section,
          onPick: busy ? null : (v) => setState(() => _section = v),
          keyOf: (mm2) => 'elecSection${_num(mm2)}',
          runSpacing: 0,
        ),
        FormHint(l.elecCableSectionHint),
        FormErrorLine(_sectionError(l)),
      ];

  List<Widget> _panelFields(AppLocalizations l) => [
        const SizedBox(height: DesignTokens.spacingSm),
        TextField(
          key: const ValueKey('elecModules'),
          controller: _modulesField,
          enabled: !busy,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(2)],
          decoration: InputDecoration(labelText: l.elecPanelModules, errorText: _modulesError(l)),
        ),
      ];

  List<Widget> _colorFields(AppLocalizations l) => [
        FormLabel(l.ceilingColorOptional),
        ColorSwatches(
          presets: electricalPresets,
          keyPrefix: 'elecSwatch',
          value: colorValue,
          onPick: busy ? null : toggleColor,
        ),
        const SizedBox(height: DesignTokens.spacingSm),
        HexField(
          fieldKey: const ValueKey('elecHex'),
          controller: hexField,
          enabled: !busy,
          errorText: _colorError(l),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final kindTitle = electricalKindTitle(l10n, _kind);
    return MaterialFormScaffold(
      form: this,
      title: editing != null ? l10n.ceilingEditTitle(kindTitle) : l10n.ceilingAddTitle(kindTitle),
      photoHint: FormHint(l10n.elecPhotoHint),
      preview: (_) => MaterialPreview.icon(
        bytes: photoBytes,
        url: editing?.imageUrl,
        icon: electricalKindIcon(_kind),
        colorHex: colorValue,
      ),
      fields: () => [
        if (_hasVariant) ..._variantFields(l10n),
        if (_isCable) ..._cableFields(l10n),
        const SizedBox(height: DesignTokens.spacingMd),
        FormNameField(form: this, fieldKey: const ValueKey('elecName')),
        FormBrandField(form: this, fieldKey: const ValueKey('elecBrand')),
        if (_isPanel) ..._panelFields(l10n),
        if (_hasColor) ..._colorFields(l10n),
        const SizedBox(height: DesignTokens.spacingMd),
        FormPriceField(
          form: this,
          fieldKey: const ValueKey('elecPrice'),
          label: _isCable ? l10n.elecPricePerMetre : l10n.ceilingPricePerPiece,
        ),
      ],
    );
  }
}
