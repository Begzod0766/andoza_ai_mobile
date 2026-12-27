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

/// Same bounds as the server (`app.services.seller_kinds`): a plinth's height × thickness are the
/// Studio's skirting sliders, so the picked board reads true in 3D.
const _plinthHeight = (30, 200);
const _plinthThickness = (10, 40);
const _plinthLength = (0.5, 4.0);
const _sections = (1, 40);
const _panelWidth = (300, 3000);
const _panelHeight = (200, 1000);
const _heat = (50, 10000);

/// What a skirting board is made of, and a radiator (aluminium and bimetal are sectional, steel a panel).
const plinthMaterials = ['mdf', 'pvc', 'wood', 'aluminum', 'polyurethane'];
const radiatorMaterials = ['aluminum', 'bimetal', 'steel'];

/// The name of a body material, or null for one this build does not know.
String? bodyMaterialName(AppLocalizations l, String? body) => switch (body) {
      'mdf' => l.prBodyMdf,
      'pvc' => l.prBodyPvc,
      'wood' => l.prBodyWood,
      'aluminum' => l.prBodyAluminum,
      'polyurethane' => l.prBodyPolyurethane,
      'bimetal' => l.prBodyBimetal,
      'steel' => l.prBodySteel,
      _ => null,
    };

/// The colours skirting boards and radiators usually come in, with their names.
List<(String, String)> plinthRadiatorColorPresets(AppLocalizations l, SellerMaterialCategory kind) =>
    kind == SellerMaterialCategory.plintus
        ? [
            ('#FFFFFF', l.prColorWhite),
            ('#F5F0E6', l.prColorCream),
            ('#8B5A2B', l.prColorWalnut),
            ('#4A3426', l.prColorWenge),
            ('#9E9E9E', l.prColorGrey),
            ('#1F1F1F', l.prColorBlack),
          ]
        : [
            ('#FFFFFF', l.prColorWhite),
            ('#3C3F44', l.prColorAnthracite),
            ('#1F1F1F', l.prColorBlack),
          ];

String plinthRadiatorTitle(AppLocalizations l, SellerMaterialCategory kind) =>
    kind == SellerMaterialCategory.radiator ? l.addTypeRadiator : l.addTypePlinth;

IconData plinthRadiatorIcon(SellerMaterialCategory kind) =>
    kind == SellerMaterialCategory.radiator ? Icons.heat_pump_outlined : Icons.horizontal_rule_rounded;

/// Adds a shop's skirting board or radiator (seller catalogue step 6, 2026-12-14; it waits for an
/// admin), or edits one ([material]). A plinth: its material, height × thickness and a piece's
/// length (it prices the room's skirting and gives the 3D board its size and colour). A radiator:
/// its material and either its sections as sold (aluminium, bimetal; priced per section) or its
/// size (a steel panel; priced per radiator); heat output optional. Colour, photo and brand
/// optional; sold by the piece.
class AddPlinthRadiatorScreen extends ConsumerStatefulWidget {
  const AddPlinthRadiatorScreen({super.key, required this.kind, this.material, this.pickImage = defaultMaterialPicker});

  final SellerMaterialCategory kind;
  final SellerMaterial? material;
  final FinishImagePicker pickImage;

  @override
  ConsumerState<AddPlinthRadiatorScreen> createState() => _AddPlinthRadiatorScreenState();
}

class _AddPlinthRadiatorScreenState extends ConsumerState<AddPlinthRadiatorScreen> with MaterialFormState<AddPlinthRadiatorScreen> {
  late final TextEditingController _height;
  late final TextEditingController _width;
  late final TextEditingController _length;
  late final TextEditingController _sectionsField;
  late final TextEditingController _heatField;
  String? _body;

  bool get _isPlinth => widget.kind == SellerMaterialCategory.plintus;
  bool get _isRadiator => !_isPlinth;
  bool get _isSectional => _isRadiator && (_body == 'aluminum' || _body == 'bimetal');
  bool get _isPanel => _isRadiator && _body == 'steel';

  /// Whether the form asks a height and a width (a plinth's height × thickness, a panel's size).
  bool get _hasSize => _isPlinth || _isPanel;

  @override
  SellerMaterial? get editing => widget.material;
  @override
  FinishImagePicker get imagePicker => widget.pickImage;
  @override
  String get photoStem => _isPlinth ? 'plinth' : 'radiator';
  @override
  List<TextEditingController> get extraFields => [_height, _width, _length, _sectionsField, _heatField];
  @override
  bool get hasExtraInput => _body != null;

  @override
  void initState() {
    super.initState();
    final m = editing;
    String text(num? v) => v == null ? '' : (v == v.roundToDouble() ? v.round().toString() : v.toString());
    _height = TextEditingController(text: text(m?.heightMm));
    _width = TextEditingController(text: text(m?.widthMm));
    _length = TextEditingController(text: text(m?.packQty));
    _sectionsField = TextEditingController(text: text(m?.sections));
    _heatField = TextEditingController(text: text(m?.heatW));
    _body = m?.bodyMaterial;
  }

  // ---- values and their errors (null: fine) ----

  int? _int(TextEditingController c) => int.tryParse(c.text.trim());

  /// A piece's length in metres, two decimals at most; a comma reads as a point.
  double? get _lengthValue {
    final v = double.tryParse(_length.text.trim().replaceAll(',', '.'));
    return v == null ? null : (v * 100).round() / 100;
  }

  /// A required whole number in [range]: «write it» once submitted, the range when out of it.
  String? _rangeError(TextEditingController c, (int, int) range, String need, String invalid) {
    if (c.text.trim().isEmpty) return submitted ? need : null;
    final v = _int(c);
    return v == null || v < range.$1 || v > range.$2 ? invalid : null;
  }

  String? _heightError(AppLocalizations l) {
    if (!_hasSize) return null;
    final r = _isPlinth ? _plinthHeight : _panelHeight;
    return _rangeError(_height, r, l.prNeedHeight, l.prRangeMm(r.$1, r.$2));
  }

  String? _widthError(AppLocalizations l) {
    if (!_hasSize) return null;
    final r = _isPlinth ? _plinthThickness : _panelWidth;
    return _rangeError(_width, r, _isPlinth ? l.prNeedThickness : l.prNeedWidth, l.prRangeMm(r.$1, r.$2));
  }

  String? _lengthError(AppLocalizations l) {
    if (!_isPlinth) return null;
    if (_length.text.trim().isEmpty) return submitted ? l.prNeedLength : null;
    final v = _lengthValue;
    return v == null || v < _plinthLength.$1 || v > _plinthLength.$2 ? l.prLengthInvalid : null;
  }

  String? _sectionsError(AppLocalizations l) =>
      _isSectional ? _rangeError(_sectionsField, _sections, l.prNeedSections, l.prSectionsInvalid) : null;

  String? _heatError(AppLocalizations l) {
    if (!_isRadiator || _heatField.text.trim().isEmpty) return null;
    final v = _int(_heatField);
    return v == null || v < _heat.$1 || v > _heat.$2 ? l.prHeatInvalid : null;
  }

  String? _bodyError(AppLocalizations l) => submitted && _body == null ? l.prNeedMaterial : null;

  /// Every field is fine; read after a submit, so an empty required field counts as an error.
  @override
  bool get formValid {
    final l = AppLocalizations.of(context)!;
    return _body != null &&
        _heightError(l) == null &&
        _widthError(l) == null &&
        _lengthError(l) == null &&
        _sectionsError(l) == null &&
        _heatError(l) == null &&
        hexError(l) == null;
  }

  /// The kind's own fields as the server takes them, every one (a new row).
  Map<String, String> get _allFields => {
        'body_material': _body!,
        if (_hasSize) 'height_mm': _int(_height).toString(),
        if (_hasSize) 'width_mm': _int(_width).toString(),
        if (_isPlinth) 'pack_qty': _fmt(_lengthValue!),
        if (_isPlinth) 'pack_unit': 'm',
        if (_isSectional) 'sections': _int(_sectionsField).toString(),
        if (_isRadiator && _int(_heatField) != null) 'heat_w': _int(_heatField).toString(),
        'color_hex': ?colorValue,
        if (brandValue.isNotEmpty) 'brand': brandValue,
      };

  static String _fmt(double v) => v == v.roundToDouble() ? v.round().toString() : v.toString();

  /// Only what differs from [m]. An emptied brand, colour or heat output is sent empty, to clear it;
  /// so are a radiator's sections or size when it turns from sectional to a panel or back.
  Map<String, String> _changedFields(SellerMaterial m) {
    final height = _hasSize ? _int(_height) : null;
    final width = _hasSize ? _int(_width) : null;
    final sections = _isSectional ? _int(_sectionsField) : null;
    final heat = _isRadiator ? _int(_heatField) : null;
    return {
      if (_body != m.bodyMaterial) 'body_material': _body!,
      if (height != m.heightMm) 'height_mm': height?.toString() ?? '',
      if (width != m.widthMm) 'width_mm': width?.toString() ?? '',
      if (_isPlinth && _lengthValue != m.packQty) 'pack_qty': _fmt(_lengthValue!),
      if (_isRadiator && sections != m.sections) 'sections': sections?.toString() ?? '',
      if (_isRadiator && heat != m.heatW) 'heat_w': heat?.toString() ?? '',
      if (colorValue != m.colorHex) 'color_hex': colorValue ?? '',
      if (brandValue != (m.brand ?? '')) 'brand': brandValue,
    };
  }

  @override
  bool get reviewedChanged {
    const reviewed = {'body_material', 'height_mm', 'width_mm', 'pack_qty', 'sections'};
    final m = editing;
    return m != null && _changedFields(m).keys.any(reviewed.contains);
  }

  @override
  Future<void> save(SellerMaterialRepository repo, MaterialPhoto? photo) {
    final m = editing;
    return m == null
        ? repo.addPlinthRadiator(
            category: widget.kind,
            name: nameValue,
            priceUzs: priceValue!,
            fields: _allFields,
            bytes: photo?.bytes,
            filename: photo?.filename,
            contentType: photo?.contentType,
          )
        : repo.updatePlinthRadiator(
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

  Widget _numberField(String key, TextEditingController c, String label, String? error,
          {int maxLength = 5, bool decimal = false}) =>
      Padding(
        padding: const EdgeInsets.only(top: DesignTokens.spacingSm),
        child: TextField(
          key: ValueKey(key),
          controller: c,
          enabled: !busy,
          keyboardType: TextInputType.numberWithOptions(decimal: decimal),
          inputFormatters: [
            decimal ? FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')) : FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(maxLength),
          ],
          decoration: InputDecoration(labelText: label, errorText: error),
        ),
      );

  List<Widget> _bodyFields(AppLocalizations l) => [
        FormLabel(l.prMaterial),
        FormChips<String>(
          options: [
            for (final body in _isPlinth ? plinthMaterials : radiatorMaterials) (body, bodyMaterialName(l, body)!),
          ],
          value: _body,
          onPick: busy ? null : (v) => setState(() => _body = v),
          keyOf: (body) => 'prBody$body',
          runSpacing: DesignTokens.spacingXs,
        ),
        FormErrorLine(_bodyError(l)),
      ];

  List<Widget> _plinthFields(AppLocalizations l) => [
        _numberField('prHeight', _height, l.prHeight, _heightError(l), maxLength: 3),
        _numberField('prThickness', _width, l.prThickness, _widthError(l), maxLength: 2),
        _numberField('prLength', _length, l.prLength, _lengthError(l), maxLength: 4, decimal: true),
        FormHint(l.prPlinthHint),
      ];

  List<Widget> _radiatorFields(AppLocalizations l) => [
        if (_isSectional) ...[
          _numberField('prSections', _sectionsField, l.prSections, _sectionsError(l), maxLength: 2),
          FormHint(l.prSectionsHint),
        ],
        if (_isPanel) ...[
          _numberField('prWidth', _width, l.prWidth, _widthError(l), maxLength: 4),
          _numberField('prHeight', _height, l.prHeight, _heightError(l), maxLength: 4),
          FormHint(l.prPanelHint),
        ],
        if (_body != null) _numberField('prHeat', _heatField, l.prHeat, _heatError(l)),
      ];

  List<Widget> _colorFields(AppLocalizations l) => [
        FormLabel(l.ceilingColorOptional),
        ColorNameChips(
          presets: plinthRadiatorColorPresets(l, widget.kind),
          keyPrefix: 'prSwatch',
          value: colorValue,
          onPick: busy ? null : toggleColor,
        ),
        const SizedBox(height: DesignTokens.spacingSm),
        HexField(
          fieldKey: const ValueKey('prHex'),
          controller: hexField,
          enabled: !busy,
          errorText: hexError(l),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final kindTitle = plinthRadiatorTitle(l10n, widget.kind);
    return MaterialFormScaffold(
      form: this,
      title: editing != null ? l10n.ceilingEditTitle(kindTitle) : l10n.ceilingAddTitle(kindTitle),
      photoHint: FormHint(l10n.plumbPhotoHint),
      preview: (_) => MaterialPreview.icon(
        bytes: photoBytes,
        url: editing?.imageUrl,
        icon: plinthRadiatorIcon(widget.kind),
        colorHex: colorValue,
      ),
      fields: () => [
        ..._bodyFields(l10n),
        const SizedBox(height: DesignTokens.spacingMd),
        FormNameField(form: this, fieldKey: const ValueKey('prName')),
        FormBrandField(form: this, fieldKey: const ValueKey('prBrand')),
        if (_isPlinth) ..._plinthFields(l10n) else ..._radiatorFields(l10n),
        ..._colorFields(l10n),
        const SizedBox(height: DesignTokens.spacingMd),
        FormPriceField(form: this, fieldKey: const ValueKey('prPrice'), label: l10n.ceilingPricePerPiece),
      ],
    );
  }
}
