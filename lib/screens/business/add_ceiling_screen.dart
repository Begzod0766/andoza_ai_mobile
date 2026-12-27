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
const _sheetW = (500, 1500), _sheetH = (1500, 4000);
const _thickness = (6.0, 25.0);
const _lengths = {
  SellerMaterialCategory.profil: (0.5, 6.0),
  SellerMaterialCategory.ledLenta: (0.5, 100.0),
  SellerMaterialCategory.galtel: (0.5, 4.0),
};

/// Ceiling white and the warm whites and greys a stretch film or cornice usually comes in.
const ceilingPresets = ['#FFFFFF', '#F4F1EA', '#EDE9E0', '#E3E6E8', '#D8D3C8', '#1F1F1F'];

/// The name a ceiling kind goes by in the app.
String ceilingKindTitle(AppLocalizations l, SellerMaterialCategory kind) => switch (kind) {
      SellerMaterialCategory.natyajnoy => l.ceilingFilm,
      SellerMaterialCategory.gipsokarton => l.ceilingBoard,
      SellerMaterialCategory.profil => l.ceilingProfile,
      SellerMaterialCategory.ledLenta => l.ceilingStrip,
      _ => l.ceilingCornice,
    };

IconData ceilingKindIcon(SellerMaterialCategory kind) => switch (kind) {
      SellerMaterialCategory.natyajnoy => Icons.layers_outlined,
      SellerMaterialCategory.gipsokarton => Icons.crop_portrait_outlined,
      SellerMaterialCategory.profil => Icons.straighten_outlined,
      SellerMaterialCategory.ledLenta => Icons.light_outlined,
      _ => Icons.border_top_outlined,
    };

String _num(double v) => v == v.roundToDouble() ? v.round().toString() : v.toString();

/// Adds a shop's ceiling material (seller catalogue step 3, 2026-12-14; it waits for an admin),
/// or edits one ([material]). [kind] is one of [SellerMaterialCategory.ceilingKinds]:
/// a stretch film, sold per m², with its finish and colour (the Studio puts both on the 3D
/// ceiling); a gypsum board, sold by the sheet, with its size and maybe thickness; a profile,
/// LED strip roll or cornice strip, sold by the piece, with its length (a cornice may have a
/// colour). Each prices its own line of the estimate when a user picks it in the Studio. The
/// photo and brand are optional.
class AddCeilingScreen extends ConsumerStatefulWidget {
  const AddCeilingScreen({super.key, required this.kind, this.material, this.pickImage = defaultMaterialPicker});

  final SellerMaterialCategory kind;
  final SellerMaterial? material;
  final FinishImagePicker pickImage;

  @override
  ConsumerState<AddCeilingScreen> createState() => _AddCeilingScreenState();
}

class _AddCeilingScreenState extends ConsumerState<AddCeilingScreen> with MaterialFormState<AddCeilingScreen> {
  late final TextEditingController _width;
  late final TextEditingController _height;
  late final TextEditingController _thick;
  late final TextEditingController _length;
  String? _finish;

  SellerMaterialCategory get _kind => widget.kind;
  bool get _isFilm => _kind == SellerMaterialCategory.natyajnoy;
  bool get _isBoard => _kind == SellerMaterialCategory.gipsokarton;
  bool get _hasLength => _lengths.containsKey(_kind);
  bool get _hasColor => _isFilm || _kind == SellerMaterialCategory.galtel;

  @override
  SellerMaterial? get editing => widget.material;
  @override
  FinishImagePicker get imagePicker => widget.pickImage;
  @override
  String get photoStem => 'ceiling';
  @override
  List<TextEditingController> get extraFields => [_width, _height, _thick, _length];
  @override
  bool get hasExtraInput => _finish != null;

  @override
  void initState() {
    super.initState();
    final m = editing;
    _width = TextEditingController(text: m?.widthMm?.toString() ?? '');
    _height = TextEditingController(text: m?.heightMm?.toString() ?? '');
    _thick = TextEditingController(text: m?.thicknessMm == null ? '' : _num(m!.thicknessMm!));
    _length = TextEditingController(text: m?.packQty == null || !_hasLength ? '' : _num(m!.packQty!));
    _finish = m?.finish;
  }

  // ---- values and their errors (null: fine) ----

  int? get _widthValue => int.tryParse(_width.text.trim());
  int? get _heightValue => int.tryParse(_height.text.trim());
  double? _decimal(TextEditingController c) => double.tryParse(c.text.trim().replaceAll(',', '.'));
  double? get _thickValue => _decimal(_thick);
  double? get _lengthValue => _decimal(_length);

  /// A film's colour is required, a cornice's is not.
  String? _colorError(AppLocalizations l) =>
      _hasColor ? hexError(l, needed: _isFilm ? l.ceilingNeedColor : null) : null;

  String? _sizeError(AppLocalizations l, TextEditingController c, (int, int) bounds, String need) {
    if (!_isBoard) return null;
    if (c.text.trim().isEmpty) return submitted ? need : null;
    final v = int.tryParse(c.text.trim());
    return v == null || v < bounds.$1 || v > bounds.$2 ? l.openingSizeInvalid(bounds.$1, bounds.$2) : null;
  }

  String? _widthError(AppLocalizations l) => _sizeError(l, _width, _sheetW, l.openingNeedWidth);
  String? _heightError(AppLocalizations l) => _sizeError(l, _height, _sheetH, l.openingNeedHeight);

  String? _thickError(AppLocalizations l) {
    if (!_isBoard || _thick.text.trim().isEmpty) return null;
    final v = _thickValue;
    return v == null || v < _thickness.$1 || v > _thickness.$2 ? l.ceilingThicknessInvalid : null;
  }

  String? _lengthError(AppLocalizations l) {
    final bounds = _lengths[_kind];
    if (bounds == null) return null;
    if (_length.text.trim().isEmpty) return submitted ? l.ceilingNeedLength : null;
    final v = _lengthValue;
    return v == null || v < bounds.$1 || v > bounds.$2 ? l.ceilingLengthInvalid(_num(bounds.$1), _num(bounds.$2)) : null;
  }

  String? _finishError(AppLocalizations l) => _isFilm && submitted && _finish == null ? l.ceilingNeedFinish : null;

  @override
  bool get formValid {
    final l = AppLocalizations.of(context)!;
    return (!_isFilm || (_finish != null && colorValue != null)) &&
        _colorError(l) == null &&
        (!_isBoard || (_widthValue != null && _heightValue != null)) &&
        _widthError(l) == null &&
        _heightError(l) == null &&
        _thickError(l) == null &&
        (!_hasLength || _lengthValue != null) &&
        _lengthError(l) == null;
  }

  /// The kind's own fields as the server takes them, every one (a new row).
  Map<String, String> get _allFields => {
        if (_isFilm) 'finish': _finish!,
        if (_hasColor) 'color_hex': ?colorValue,
        if (_isBoard) ...{
          'width_mm': _widthValue.toString(),
          'height_mm': _heightValue.toString(),
          'thickness_mm': ?(_thickValue == null ? null : _num(_thickValue!)),
        },
        if (_hasLength) 'pack_qty': _num(_lengthValue!),
        if (brandValue.isNotEmpty) 'brand': brandValue,
      };

  /// Only what differs from [m]; an emptied brand or colour is sent empty, to clear it.
  Map<String, String> _changedFields(SellerMaterial m) => {
        if (_isFilm && _finish != m.finish) 'finish': _finish!,
        if (_hasColor && colorValue != m.colorHex) 'color_hex': colorValue ?? '',
        if (_isBoard && _widthValue != m.widthMm) 'width_mm': _widthValue.toString(),
        if (_isBoard && _heightValue != m.heightMm) 'height_mm': _heightValue.toString(),
        if (_isBoard && _thickValue != null && _thickValue != m.thicknessMm) 'thickness_mm': _num(_thickValue!),
        if (_hasLength && _lengthValue != m.packQty) 'pack_qty': _num(_lengthValue!),
        if (brandValue != (m.brand ?? '')) 'brand': brandValue,
      };

  @override
  bool get reviewedChanged {
    final reviewed = {
      if (_isFilm) ...{'finish', 'color_hex'},
      'width_mm', 'height_mm', 'thickness_mm', 'pack_qty',
    };
    final m = editing;
    return m != null && _changedFields(m).keys.any(reviewed.contains);
  }

  @override
  Future<void> save(SellerMaterialRepository repo, MaterialPhoto? photo) {
    final m = editing;
    return m == null
        ? repo.addCeiling(
            category: _kind,
            name: nameValue,
            priceUzs: priceValue!,
            fields: _allFields,
            bytes: photo?.bytes,
            filename: photo?.filename,
            contentType: photo?.contentType,
          )
        : repo.updateCeiling(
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

  List<Widget> _filmFields(AppLocalizations l) => [
        FormLabel(l.ceilingFinish),
        FormChips<String>(
          options: [('matte', l.ceilingFilmMatte), ('glossy', l.ceilingFilmGlossy)],
          value: _finish,
          onPick: busy ? null : (v) => setState(() => _finish = v),
          runSpacing: 0,
        ),
        FormErrorLine(_finishError(l)),
      ];

  List<Widget> _colorFields(AppLocalizations l) => [
        FormLabel(_isFilm ? l.ceilingColor : l.ceilingColorOptional),
        ColorSwatches(
          presets: ceilingPresets,
          keyPrefix: 'ceilingSwatch',
          value: colorValue,
          onPick: busy ? null : toggleColor,
        ),
        const SizedBox(height: DesignTokens.spacingSm),
        HexField(
          fieldKey: const ValueKey('ceilingHex'),
          controller: hexField,
          enabled: !busy,
          errorText: _colorError(l),
        ),
      ];

  List<Widget> _boardFields(AppLocalizations l) => [
        const SizedBox(height: DesignTokens.spacingSm),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            child: TextField(
              key: const ValueKey('ceilingWidth'),
              controller: _width,
              enabled: !busy,
              keyboardType: TextInputType.number,
              inputFormatters: _mmFormatters,
              decoration: InputDecoration(labelText: l.openingWidth, errorText: _widthError(l)),
            ),
          ),
          const SizedBox(width: DesignTokens.spacingSm),
          Expanded(
            child: TextField(
              key: const ValueKey('ceilingHeight'),
              controller: _height,
              enabled: !busy,
              keyboardType: TextInputType.number,
              inputFormatters: _mmFormatters,
              decoration: InputDecoration(labelText: l.openingHeight, errorText: _heightError(l)),
            ),
          ),
        ]),
        FormHint(l.ceilingSheetHint),
        // Room for the next field's floating label, which overlapped the hint.
        const SizedBox(height: DesignTokens.spacingMd),
        TextField(
          key: const ValueKey('ceilingThickness'),
          controller: _thick,
          enabled: !busy,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: _decimalFormatters,
          decoration: InputDecoration(labelText: l.ceilingThickness, errorText: _thickError(l)),
        ),
      ];

  List<Widget> _lengthFields(AppLocalizations l) => [
        TextField(
          key: const ValueKey('ceilingLength'),
          controller: _length,
          enabled: !busy,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: _decimalFormatters,
          decoration: InputDecoration(labelText: l.ceilingLength, errorText: _lengthError(l)),
        ),
        FormHint(l.ceilingLengthHint),
      ];

  String _priceLabel(AppLocalizations l) => _isFilm
      ? l.ceilingPricePerM2
      : _isBoard
          ? l.ceilingPricePerSheet
          : l.ceilingPricePerPiece;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final kindTitle = ceilingKindTitle(l10n, _kind);
    return MaterialFormScaffold(
      form: this,
      title: editing != null ? l10n.ceilingEditTitle(kindTitle) : l10n.ceilingAddTitle(kindTitle),
      photoHint: FormHint(l10n.ceilingPhotoHint),
      preview: (_) => MaterialPreview.icon(
        bytes: photoBytes,
        url: editing?.imageUrl,
        icon: ceilingKindIcon(_kind),
        colorHex: colorValue,
      ),
      fields: () => [
        const SizedBox(height: DesignTokens.spacingMd),
        FormNameField(form: this, fieldKey: const ValueKey('ceilingName')),
        FormBrandField(form: this, fieldKey: const ValueKey('ceilingBrand')),
        if (_isFilm) ..._filmFields(l10n),
        if (_isBoard) ..._boardFields(l10n),
        if (_hasLength) ..._lengthFields(l10n),
        if (_hasColor) ..._colorFields(l10n),
        const SizedBox(height: DesignTokens.spacingMd),
        FormPriceField(form: this, fieldKey: const ValueKey('ceilingPrice'), label: _priceLabel(l10n)),
      ],
    );
  }
}

final _mmFormatters = <TextInputFormatter>[
  FilteringTextInputFormatter.digitsOnly,
  LengthLimitingTextInputFormatter(4),
];

final _decimalFormatters = <TextInputFormatter>[
  FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
  LengthLimitingTextInputFormatter(6),
];
