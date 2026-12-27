import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/design_tokens.dart';
import '../../l10n/app_localizations.dart';
import '../../models/seller_material.dart';
import '../../repositories/seller_material_repository.dart';
import 'add_paint_screen.dart' show paintPresets;
import 'material_form/material_form_fields.dart';
import 'material_form/material_form_scaffold.dart';
import 'material_form/material_form_state.dart';

/// Same bounds as the server (`app.services.seller_kinds`).
const _doorW = (300, 3000), _doorH = (1500, 3000);
const _windowW = (300, 3000), _windowH = (300, 3000);

/// Adds a shop's door or window (seller catalogue step 2, 2026-12-14; it waits for an
/// admin), or edits one ([material]). [kind] is [SellerMaterialCategory.eshik] or
/// [SellerMaterialCategory.deraza]. Both are sold by the piece with a photo (the Studio lays
/// it on the door leaf or in the window) and their size in mm (the Studio offers the product
/// on openings within 10 cm of it). A door has its opening (the Studio's door kinds) and
/// whether it is an interior or an entrance door; a window its opening scheme, frame
/// material and panes. Colour and brand are optional.
class AddOpeningScreen extends ConsumerStatefulWidget {
  const AddOpeningScreen({super.key, required this.kind, this.material, this.pickImage = defaultMaterialPicker});

  final SellerMaterialCategory kind;
  final SellerMaterial? material;
  final FinishImagePicker pickImage;

  @override
  ConsumerState<AddOpeningScreen> createState() => _AddOpeningScreenState();
}

class _AddOpeningScreenState extends ConsumerState<AddOpeningScreen> with MaterialFormState<AddOpeningScreen> {
  late final TextEditingController _width;
  late final TextEditingController _height;
  String? _doorKind;
  String? _doorUse;
  String? _scheme;
  String? _frame;
  int? _glazing;

  bool get _isDoor => widget.kind == SellerMaterialCategory.eshik;
  (int, int) get _wBounds => _isDoor ? _doorW : _windowW;
  (int, int) get _hBounds => _isDoor ? _doorH : _windowH;

  @override
  SellerMaterial? get editing => widget.material;
  @override
  FinishImagePicker get imagePicker => widget.pickImage;
  @override
  String get photoStem => _isDoor ? 'door' : 'window';
  @override
  List<TextEditingController> get extraFields => [_width, _height];
  @override
  bool get hasExtraInput => _doorKind != null || _doorUse != null || _scheme != null || _frame != null || _glazing != null;
  @override
  bool get photoRequired => true;

  /// A saved row without its photo is asked for one too.
  @override
  bool get photoMissing => submitted && photoBytes == null && editing?.imageUrl == null;

  @override
  void initState() {
    super.initState();
    final m = editing;
    _width = TextEditingController(text: m?.widthMm?.toString() ?? '');
    _height = TextEditingController(text: m?.heightMm?.toString() ?? '');
    _doorKind = m?.doorKind;
    _doorUse = m?.doorUse;
    _scheme = m?.windowOpening;
    _frame = m?.frameMaterial;
    _glazing = m?.glazing;
  }

  // ---- values and their errors (null: fine) ----

  int? get _widthValue => int.tryParse(_width.text.trim());
  int? get _heightValue => int.tryParse(_height.text.trim());

  String? _sizeError(AppLocalizations l, TextEditingController c, (int, int) bounds, String need) {
    if (c.text.trim().isEmpty) return submitted ? need : null;
    final v = int.tryParse(c.text.trim());
    return v == null || v < bounds.$1 || v > bounds.$2 ? l.openingSizeInvalid(bounds.$1, bounds.$2) : null;
  }

  String? _widthError(AppLocalizations l) => _sizeError(l, _width, _wBounds, l.openingNeedWidth);
  String? _heightError(AppLocalizations l) => _sizeError(l, _height, _hBounds, l.openingNeedHeight);

  bool get _kindPicked => _isDoor
      ? _doorKind != null && _doorUse != null
      : _scheme != null && _frame != null && _glazing != null;

  @override
  bool get formValid {
    final l = AppLocalizations.of(context)!;
    return _kindPicked &&
        _widthValue != null &&
        _widthError(l) == null &&
        _heightValue != null &&
        _heightError(l) == null &&
        hexError(l) == null;
  }

  /// The kind's own fields as the server takes them, every one (a new row).
  Map<String, String> get _allFields => {
        'width_mm': _widthValue.toString(),
        'height_mm': _heightValue.toString(),
        if (_isDoor) ...{'door_kind': _doorKind!, 'door_use': _doorUse!},
        if (!_isDoor) ...{
          'window_opening': _scheme!,
          'frame_material': _frame!,
          'glazing': _glazing.toString(),
        },
        if (brandValue.isNotEmpty) 'brand': brandValue,
        'color_hex': ?colorValue,
      };

  /// Only what differs from [m]; an emptied brand or colour is sent empty, to clear it.
  Map<String, String> _changedFields(SellerMaterial m) => {
        if (_widthValue != m.widthMm) 'width_mm': _widthValue.toString(),
        if (_heightValue != m.heightMm) 'height_mm': _heightValue.toString(),
        if (_isDoor && _doorKind != m.doorKind) 'door_kind': _doorKind!,
        if (_isDoor && _doorUse != m.doorUse) 'door_use': _doorUse!,
        if (!_isDoor && _scheme != m.windowOpening) 'window_opening': _scheme!,
        if (!_isDoor && _frame != m.frameMaterial) 'frame_material': _frame!,
        if (!_isDoor && _glazing != m.glazing) 'glazing': _glazing.toString(),
        if (brandValue != (m.brand ?? '')) 'brand': brandValue,
        if (colorValue != m.colorHex) 'color_hex': colorValue ?? '',
      };

  @override
  bool get reviewedChanged {
    const reviewed = {'width_mm', 'height_mm', 'door_kind', 'door_use', 'window_opening', 'frame_material', 'glazing'};
    final m = editing;
    return m != null && _changedFields(m).keys.any(reviewed.contains);
  }

  @override
  Future<void> save(SellerMaterialRepository repo, MaterialPhoto? photo) {
    final m = editing;
    return m == null
        ? repo.addOpening(
            category: widget.kind,
            name: nameValue,
            priceUzs: priceValue!,
            fields: _allFields,
            bytes: photo!.bytes,
            filename: photo.filename,
            contentType: photo.contentType,
          )
        : repo.updateOpening(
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

  Widget _chips<T>(List<(T, String)> options, T? value, ValueChanged<T> onPick) => FormChips<T>(
        options: options,
        value: value,
        onPick: busy ? null : (v) => setState(() => onPick(v)),
      );

  List<Widget> _doorFields(AppLocalizations l) => [
        FormLabel(l.openingDoorKind),
        _chips(
          [
            ('hinged', l.doorKindHinged),
            ('double_hinged', l.doorKindDoubleHinged),
            ('sliding', l.doorKindSliding),
            ('double_sliding', l.doorKindDoubleSliding),
          ],
          _doorKind,
          (v) => _doorKind = v,
        ),
        FormErrorLine(submitted && _doorKind == null ? l.openingNeedDoorKind : null),
        FormLabel(l.openingDoorUse),
        _chips([('ichki', l.doorUseInterior), ('kirish', l.doorUseEntrance)], _doorUse, (v) => _doorUse = v),
        FormErrorLine(submitted && _doorUse == null ? l.openingNeedDoorUse : null),
      ];

  List<Widget> _windowFields(AppLocalizations l) => [
        FormLabel(l.openingWindowScheme),
        _chips(
          [
            ('fixed', l.windowSchemeFixed),
            ('casement', l.windowSchemeCasement),
            ('tilt_turn', l.windowSchemeTiltTurn),
            ('sliding', l.windowSchemeSliding),
          ],
          _scheme,
          (v) => _scheme = v,
        ),
        FormErrorLine(submitted && _scheme == null ? l.openingNeedScheme : null),
        FormLabel(l.openingFrame),
        _chips(
          [('pvc', l.frameMaterialPvc), ('aluminum', l.frameMaterialAluminum), ('wood', l.frameMaterialWood)],
          _frame,
          (v) => _frame = v,
        ),
        FormErrorLine(submitted && _frame == null ? l.openingNeedFrame : null),
        FormLabel(l.openingGlazing),
        _chips([for (final n in [1, 2, 3]) (n, l.openingGlazingN(n))], _glazing, (v) => _glazing = v),
        FormErrorLine(submitted && _glazing == null ? l.openingNeedGlazing : null),
      ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isNew = editing == null;
    return MaterialFormScaffold(
      form: this,
      title: _isDoor
          ? (isNew ? l10n.openingDoorAddTitle : l10n.openingDoorEditTitle)
          : (isNew ? l10n.openingWindowAddTitle : l10n.openingWindowEditTitle),
      photoHint: FormHint(_isDoor ? l10n.openingDoorPhotoHint : l10n.openingWindowPhotoHint, style: DesignTokens.body2),
      photoAspectRatio: 4 / 3,
      preview: (_) => MaterialPreview.icon(
        bytes: photoBytes,
        url: editing?.imageUrl,
        icon: _isDoor ? Icons.door_front_door_outlined : Icons.window_outlined,
      ),
      fields: () => [
        const SizedBox(height: DesignTokens.spacingMd),
        FormNameField(form: this, fieldKey: const ValueKey('openingName')),
        FormBrandField(form: this, fieldKey: const ValueKey('openingBrand')),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            child: TextField(
              key: const ValueKey('openingWidth'),
              controller: _width,
              enabled: !busy,
              keyboardType: TextInputType.number,
              inputFormatters: _mmFormatters,
              decoration: InputDecoration(labelText: l10n.openingWidth, errorText: _widthError(l10n)),
            ),
          ),
          const SizedBox(width: DesignTokens.spacingSm),
          Expanded(
            child: TextField(
              key: const ValueKey('openingHeight'),
              controller: _height,
              enabled: !busy,
              keyboardType: TextInputType.number,
              inputFormatters: _mmFormatters,
              decoration: InputDecoration(labelText: l10n.openingHeight, errorText: _heightError(l10n)),
            ),
          ),
        ]),
        FormHint(l10n.openingSizeHint),
        ...(_isDoor ? _doorFields(l10n) : _windowFields(l10n)),
        FormLabel(l10n.openingColor),
        ColorSwatches(
          presets: paintPresets,
          keyPrefix: 'openingSwatch',
          value: colorValue,
          onPick: busy ? null : toggleColor,
        ),
        const SizedBox(height: DesignTokens.spacingSm),
        HexField(
          fieldKey: const ValueKey('openingHex'),
          controller: hexField,
          enabled: !busy,
          errorText: hexError(l10n),
        ),
        const SizedBox(height: DesignTokens.spacingMd),
        FormPriceField(form: this, fieldKey: const ValueKey('openingPrice'), label: l10n.openingPrice),
      ],
    );
  }
}

final _mmFormatters = <TextInputFormatter>[
  FilteringTextInputFormatter.digitsOnly,
  LengthLimitingTextInputFormatter(4),
];
