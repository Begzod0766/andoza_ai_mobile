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

/// Common wall colours to start from; any other is typed as #RRGGBB.
const paintPresets = [
  '#FFFFFF', '#F5F0E8', '#EDE6D6', '#E8DCC8', '#D9C7A7', '#C8B89A',
  '#D9D9D9', '#B0B5B9', '#7D8287', '#D6E4E5', '#A9C6D9', '#5B7FA6',
  '#DDE8D3', '#A8BF9A', '#6E8B5E', '#F3D9C9', '#E4B7A0', '#B5654A',
];

/// An enamel (alkyd, ПФ-115) is for metal and wood: the Studio leaves a paint whose name says so out of the
/// wall paint list (andoza_ai frontend lib/wallPaint.ts ENAMEL, the same pattern), so the form says so.
final enamelName = RegExp(r'enamel|emal|эмал|alkyd|алкид|пф-?\s?115|pf-?\s?115', caseSensitive: false);

/// Same bounds as the server (`app.services.seller_kinds`).
const _minPack = 0.1, _maxPack = 100.0;
const _minCoverage = 1.0, _maxCoverage = 30.0;

/// Adds a shop's wall paint (seller catalogue step 1, 2026-12-14; it waits for an admin),
/// or edits one ([material]). A paint is sold by the can: its colour, finish, the can's
/// size in litres or kg and the can's price. The photo is optional — the Studio paints a
/// wall with the colour, not the photo. Coverage (m² per litre/kg, one coat) is optional
/// for a litre can and required for a kg one, since the estimate's paint norm is per litre.
class AddPaintScreen extends ConsumerStatefulWidget {
  const AddPaintScreen({super.key, this.material, this.pickImage = defaultMaterialPicker});

  final SellerMaterial? material;
  final FinishImagePicker pickImage;

  @override
  ConsumerState<AddPaintScreen> createState() => _AddPaintScreenState();
}

class _AddPaintScreenState extends ConsumerState<AddPaintScreen> with MaterialFormState<AddPaintScreen> {
  late final TextEditingController _pack;
  late final TextEditingController _coverage;
  String? _finish;
  String _packUnit = 'litr';

  @override
  SellerMaterial? get editing => widget.material;
  @override
  FinishImagePicker get imagePicker => widget.pickImage;
  @override
  String get photoStem => 'paint';
  @override
  List<TextEditingController> get extraFields => [_pack, _coverage];
  @override
  bool get hasExtraInput => _finish != null;

  @override
  void initState() {
    super.initState();
    final m = editing;
    _pack = TextEditingController(text: m?.packQty == null ? '' : _fmt(m!.packQty!));
    _coverage = TextEditingController(text: m?.coverageM2 == null ? '' : _fmt(m!.coverageM2!));
    _finish = m?.finish;
    _packUnit = m?.packUnit == 'kg' ? 'kg' : 'litr';
  }

  static String _fmt(double v) => v == v.roundToDouble() ? v.round().toString() : v.toString();
  static double? _num(String s) => double.tryParse(s.trim().replaceAll(',', '.'));

  // ---- values and their errors (null: fine) ----

  double? get _packValue => _num(_pack.text);
  double? get _coverageValue => _coverage.text.trim().isEmpty ? null : _num(_coverage.text);

  String? _colorError(AppLocalizations l) => hexError(l, needed: l.paintNeedColor);

  String? _packError(AppLocalizations l) {
    if (_pack.text.trim().isEmpty) return submitted ? l.paintNeedPack : null;
    final v = _packValue;
    return v == null || v < _minPack || v > _maxPack ? l.paintPackInvalid : null;
  }

  String? _coverageError(AppLocalizations l) {
    if (_coverage.text.trim().isEmpty) {
      return submitted && _packUnit == 'kg' ? l.paintNeedCoverage : null;
    }
    final v = _coverageValue;
    return v == null || v < _minCoverage || v > _maxCoverage ? l.paintCoverageInvalid : null;
  }

  @override
  bool get formValid {
    final l = AppLocalizations.of(context)!;
    return _finish != null &&
        _colorError(l) == null &&
        colorValue != null &&
        _packError(l) == null &&
        _packValue != null &&
        _coverageError(l) == null;
  }

  @override
  bool get reviewedChanged {
    final m = editing;
    return m != null &&
        (colorValue != m.colorHex ||
            _finish != m.finish ||
            _packValue != m.packQty ||
            _packUnit != m.packUnit ||
            _coverageValue != m.coverageM2);
  }

  @override
  Future<void> save(SellerMaterialRepository repo, MaterialPhoto? photo) {
    final m = editing;
    final coverage = _coverageValue;
    return m == null
        ? repo.addPaint(
            name: nameValue,
            priceUzs: priceValue!,
            colorHex: colorValue!,
            finish: _finish!,
            packQty: _packValue!,
            packUnit: _packUnit,
            coverageM2: coverage,
            brand: brandValue.isEmpty ? null : brandValue,
            bytes: photo?.bytes,
            filename: photo?.filename,
            contentType: photo?.contentType,
          )
        : repo.updatePaint(
            m.id,
            name: changedName,
            priceUzs: changedPrice,
            colorHex: colorValue == m.colorHex ? null : colorValue,
            finish: _finish == m.finish ? null : _finish,
            packQty: _packValue == m.packQty ? null : _packValue,
            packUnit: _packUnit == m.packUnit ? null : _packUnit,
            coverageM2: coverage != null && coverage != m.coverageM2 ? coverage : null,
            clearCoverage: coverage == null && m.coverageM2 != null,
            brand: brandValue == (m.brand ?? '') ? null : brandValue,
            bytes: photo?.bytes,
            filename: photo?.filename,
            contentType: photo?.contentType,
          );
  }

  // ---- widgets ----

  Color get _previewColor => colorValue == null ? DesignTokens.white : hexToColor(colorValue!);

  Widget _chips<T>(List<(T, String)> options, T? value, ValueChanged<T> onPick) => FormChips<T>(
        options: options,
        value: value,
        onPick: busy ? null : (v) => setState(() => onPick(v)),
      );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return MaterialFormScaffold(
      form: this,
      title: editing != null ? l10n.paintEditTitle : l10n.paintAddTitle,
      photoHint: FormHint(l10n.paintPhotoHint, style: DesignTokens.body2),
      preview: (_) => MaterialPreview(
        bytes: photoBytes,
        url: editing?.imageUrl,
        fit: BoxFit.cover,
        placeholder: ColoredBox(
          color: _previewColor,
          child: colorValue == null
              ? const Icon(Icons.format_paint_outlined, size: 56, color: DesignTokens.textMuted)
              : null,
        ),
      ),
      fields: () => [
        const SizedBox(height: DesignTokens.spacingMd),
        FormNameField(form: this, fieldKey: const ValueKey('paintName')),
        if (enamelName.hasMatch(nameField.text)) ...[
          FormNote(l10n.paintEnamelNote, key: const ValueKey('paintEnamelNote')),
          const SizedBox(height: DesignTokens.spacingSm),
        ],
        FormBrandField(form: this, fieldKey: const ValueKey('paintBrand')),
        FormLabel(l10n.paintColor),
        // Required, so a second tap does not clear it.
        ColorSwatches(
          presets: paintPresets,
          keyPrefix: 'paintSwatch',
          value: colorValue,
          onPick: busy ? null : (hex) => setState(() => hexField.text = hex),
          size: 40,
        ),
        const SizedBox(height: DesignTokens.spacingSm),
        HexField(
          fieldKey: const ValueKey('paintHex'),
          controller: hexField,
          enabled: !busy,
          errorText: _colorError(l10n),
          prefixIcon: Padding(
            padding: const EdgeInsets.all(10),
            child: Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: _previewColor,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: DesignTokens.borderGray),
              ),
            ),
          ),
        ),
        FormLabel(l10n.paintFinish),
        _chips(
          [('matte', l10n.finishMatte), ('satin', l10n.paintSatin), ('glossy', l10n.finishGlossy)],
          _finish,
          (v) => _finish = v,
        ),
        FormErrorLine(submitted && _finish == null ? l10n.finishNeedFinish : null),
        const SizedBox(height: DesignTokens.spacingMd),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            child: TextField(
              key: const ValueKey('paintPack'),
              controller: _pack,
              enabled: !busy,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: _decimalFormatters,
              decoration: InputDecoration(labelText: l10n.paintPack, errorText: _packError(l10n)),
            ),
          ),
          const SizedBox(width: DesignTokens.spacingSm),
          Padding(
            padding: const EdgeInsets.only(top: DesignTokens.spacingSm),
            child: _chips([('litr', l10n.paintLitre), ('kg', l10n.paintKg)], _packUnit, (v) => _packUnit = v),
          ),
        ]),
        const SizedBox(height: DesignTokens.spacingMd),
        FormPriceField(form: this, fieldKey: const ValueKey('paintPrice'), label: l10n.paintPrice),
        const SizedBox(height: DesignTokens.spacingSm),
        TextField(
          key: const ValueKey('paintCoverage'),
          controller: _coverage,
          enabled: !busy,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: _decimalFormatters,
          decoration: InputDecoration(
            labelText: _packUnit == 'kg' ? l10n.paintCoverageKg : l10n.paintCoverageLitre,
            helperText: l10n.paintCoverageHint,
            helperMaxLines: 3,
            suffixText: 'm²/${_packUnit == 'kg' ? l10n.paintKg : l10n.paintLitre}',
            errorText: _coverageError(l10n),
          ),
        ),
      ],
    );
  }
}

final _decimalFormatters = <TextInputFormatter>[
  FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
  LengthLimitingTextInputFormatter(6),
];
