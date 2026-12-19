import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../utils/currency.dart';

import '../../config/design_tokens.dart';
import '../../l10n/app_localizations.dart';
import '../../models/business_profile.dart';
import '../../models/seller_material.dart';
import '../../providers/business_provider.dart';
import '../../utils/error_mapper.dart';
import '../../widgets/common/app_image.dart';
import '../../widgets/common/unsaved_changes_guard.dart';
import 'add_finish_screen.dart' show FinishImagePicker;
import 'add_paint_screen.dart' show paintPresets;
import 'business_labels.dart';
import '../../widgets/common/form_title.dart';
import '../../widgets/common/note_snack_bar.dart';
import 'photo_pick.dart';
import '../../widgets/shop/photo_remove_button.dart';

Future<XFile?> _defaultPicker(ImageSource source) =>
    ImagePicker().pickImage(source: source, maxWidth: 1600, imageQuality: 88);

/// Same bounds as the server (`app.services.seller_kinds`).
const _minPrice = 1000;
const _maxPrice = 20000000;
const _doorW = (300, 3000), _doorH = (1500, 3000);
const _windowW = (300, 3000), _windowH = (300, 3000);
final _hexRe = RegExp(r'^#?[0-9A-Fa-f]{6}$');

/// Adds a shop's door or window (seller catalogue step 2, 2026-12-14; it waits for an
/// admin), or edits one ([material]). [kind] is [SellerMaterialCategory.eshik] or
/// [SellerMaterialCategory.deraza]. Both are sold by the piece with a photo (the Studio lays
/// it on the door leaf or in the window) and their size in mm (the Studio offers the product
/// on openings within 10 cm of it). A door has its opening (the Studio's door kinds) and
/// whether it is an interior or an entrance door; a window its opening scheme, frame
/// material and panes. Colour and brand are optional.
class AddOpeningScreen extends ConsumerStatefulWidget {
  const AddOpeningScreen({super.key, required this.kind, this.material, this.pickImage = _defaultPicker});

  final SellerMaterialCategory kind;
  final SellerMaterial? material;
  final FinishImagePicker pickImage;

  @override
  ConsumerState<AddOpeningScreen> createState() => _AddOpeningScreenState();
}

class _AddOpeningScreenState extends ConsumerState<AddOpeningScreen> {
  late final TextEditingController _name;
  late final TextEditingController _price;
  late final TextEditingController _width;
  late final TextEditingController _height;
  late final TextEditingController _hex;
  late final TextEditingController _brand;
  String? _doorKind;
  String? _doorUse;
  String? _scheme;
  String? _frame;
  int? _glazing;
  XFile? _photo;
  List<int>? _photoBytes;
  bool _submitted = false;
  bool _busy = false;
  bool _saved = false;
  String? _error;

  bool get _isDoor => widget.kind == SellerMaterialCategory.eshik;
  SellerMaterial? get _editing => widget.material;
  bool get _approved => _editing?.status == ModerationStatus.approved;
  bool get _canPickPhoto => !_approved;
  (int, int) get _wBounds => _isDoor ? _doorW : _windowW;
  (int, int) get _hBounds => _isDoor ? _doorH : _windowH;

  @override
  void initState() {
    super.initState();
    final m = _editing;
    _name = TextEditingController(text: m?.name ?? '');
    _price = TextEditingController(text: m == null ? '' : formatAmount(m.priceUzs));
    _width = TextEditingController(text: m?.widthMm?.toString() ?? '');
    _height = TextEditingController(text: m?.heightMm?.toString() ?? '');
    _hex = TextEditingController(text: m?.colorHex ?? '');
    _brand = TextEditingController(text: m?.brand ?? '');
    _doorKind = m?.doorKind;
    _doorUse = m?.doorUse;
    _scheme = m?.windowOpening;
    _frame = m?.frameMaterial;
    _glazing = m?.glazing;
  }

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  List<TextEditingController> get _controllers => [_name, _price, _width, _height, _hex, _brand];

  // ---- values and their errors (null: fine) ----

  int? get _priceValue => parseAmount(_price.text);
  int? get _widthValue => int.tryParse(_width.text.trim());
  int? get _heightValue => int.tryParse(_height.text.trim());
  String get _brandValue => _brand.text.trim();

  /// The colour as the server stores it (#RRGGBB, upper case); null when empty or bad.
  String? get _color {
    final raw = _hex.text.trim();
    if (!_hexRe.hasMatch(raw)) return null;
    return '#${raw.replaceFirst('#', '').toUpperCase()}';
  }

  String? _colorError(AppLocalizations l) =>
      _hex.text.trim().isNotEmpty && _color == null ? l.paintHexInvalid : null;

  String? _priceError(AppLocalizations l) {
    if (_price.text.trim().isEmpty) return _submitted ? l.finishNeedPrice : null;
    final v = _priceValue;
    return v == null || v < _minPrice || v > _maxPrice ? l.finishPriceInvalid : null;
  }

  String? _sizeError(AppLocalizations l, TextEditingController c, (int, int) bounds, String need) {
    if (c.text.trim().isEmpty) return _submitted ? need : null;
    final v = int.tryParse(c.text.trim());
    return v == null || v < bounds.$1 || v > bounds.$2 ? l.openingSizeInvalid(bounds.$1, bounds.$2) : null;
  }

  String? _widthError(AppLocalizations l) => _sizeError(l, _width, _wBounds, l.openingNeedWidth);
  String? _heightError(AppLocalizations l) => _sizeError(l, _height, _hBounds, l.openingNeedHeight);

  bool get _hasPhoto => _photoBytes != null || _editing?.imageUrl != null;

  bool get _kindPicked => _isDoor
      ? _doorKind != null && _doorUse != null
      : _scheme != null && _frame != null && _glazing != null;

  bool get _valid {
    final l = AppLocalizations.of(context)!;
    return _hasPhoto &&
        _name.text.trim().isNotEmpty &&
        _kindPicked &&
        _widthValue != null &&
        _widthError(l) == null &&
        _heightValue != null &&
        _heightError(l) == null &&
        _priceValue != null &&
        _priceError(l) == null &&
        _colorError(l) == null;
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
        if (_brandValue.isNotEmpty) 'brand': _brandValue,
        'color_hex': ?_color,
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
        if (_brandValue != (m.brand ?? '')) 'brand': _brandValue,
        if (_color != m.colorHex) 'color_hex': _color ?? '',
      };

  /// A reviewed field differs from the saved row (the server then re-reviews it).
  bool get _reviewedChanged {
    final m = _editing;
    if (m == null) return false;
    const reviewed = {'width_mm', 'height_mm', 'door_kind', 'door_use', 'window_opening', 'frame_material', 'glazing'};
    return _priceValue != m.priceUzs || _changedFields(m).keys.any(reviewed.contains);
  }

  Future<void> _pick(ImageSource source) async {
    final XFile? f;
    try {
      f = await pickPhotoSafely(widget.pickImage, source, context: context);
    } on PhotoPickFailed {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(noteSnackBar(AppLocalizations.of(context)!.photoPickFailed));
      }
      return;
    }
    if (f == null) return;
    final bytes = await f.readAsBytes();
    if (mounted) {
      setState(() {
        _photo = f;
        _photoBytes = bytes;
      });
    }
  }

  Future<bool> _confirmRecheck(AppLocalizations l) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.finishRecheckTitle),
        content: Text(l.finishRecheckBody),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: Text(l.actionCancel)),
          FilledButton(onPressed: () => Navigator.of(ctx).pop(true), child: Text(l.finishRecheckConfirm)),
        ],
      ),
    );
    return ok ?? false;
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context)!;
    setState(() => _submitted = true);
    if (!_valid) return;
    final m = _editing;
    final reviewed = _reviewedChanged;
    if (m != null && _approved && reviewed && !await _confirmRecheck(l10n)) return;
    if (!mounted) return;
    final repo = ref.read(sellerMaterialRepositoryProvider);
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final name = _name.text.trim();
      final png = (_photo?.name ?? _photo?.path ?? '').toLowerCase().endsWith('.png');
      final type = png ? 'image/png' : 'image/jpeg';
      final base = _isDoor ? 'door' : 'window';
      final fileName = png ? '$base.png' : '$base.jpg';
      if (m == null) {
        await repo.addOpening(
          category: widget.kind,
          name: name,
          priceUzs: _priceValue!,
          bytes: _photoBytes!,
          filename: fileName,
          contentType: type,
          fields: _allFields,
        );
      } else {
        await repo.updateOpening(
          m.id,
          name: name == m.name ? null : name,
          priceUzs: _priceValue == m.priceUzs ? null : _priceValue,
          fields: _changedFields(m),
          bytes: _photoBytes,
          filename: _photoBytes == null ? null : fileName,
          contentType: _photoBytes == null ? null : type,
        );
      }
      ref.invalidate(shopMaterialsProvider);
      final toReview = m == null || !_approved || reviewed || _photoBytes != null;
      messenger.showSnackBar(noteSnackBar(toReview ? l10n.finishSentForReview : l10n.finishUpdated));
      _saved = true;
      router.pop();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        final text = mapErrorWithServerDetail(e);
        _error = text == errorGeneric ? l10n.finishFailed : text;
      });
    }
  }

  // ---- widgets ----

  Widget _preview() {
    final icon = Icon(_isDoor ? Icons.door_front_door_outlined : Icons.window_outlined,
        size: 56, color: DesignTokens.textMuted);
    if (_photoBytes != null) return Image.memory(Uint8List.fromList(_photoBytes!), fit: BoxFit.contain);
    final url = _editing?.imageUrl;
    if (url != null) {
      return AppImage(
        url: url,
        width: double.infinity,
        height: double.infinity,
        fit: BoxFit.contain,
        placeholder: const ColoredBox(color: DesignTokens.backgroundLight),
        errorWidget: Center(child: icon),
      );
    }
    return ColoredBox(color: DesignTokens.white, child: Center(child: icon));
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(top: DesignTokens.spacingMd, bottom: DesignTokens.spacingXs),
        child: Text(text, style: DesignTokens.body1.copyWith(fontWeight: FontWeight.w600)),
      );

  Widget _errorLine(String? text) => text == null
      ? const SizedBox.shrink()
      : Padding(
          padding: const EdgeInsets.only(top: DesignTokens.spacingXs),
          child: Text(text, style: DesignTokens.body2.copyWith(color: DesignTokens.errorText)),
        );

  Widget _chips<T>(List<(T, String)> options, T? value, ValueChanged<T> onPick) => Wrap(
        spacing: DesignTokens.spacingSm,
        runSpacing: DesignTokens.spacingSm,
        children: [
          for (final (v, text) in options)
            ChoiceChip(
              label: Text(text),
              selected: value == v,
              onSelected: _busy ? null : (_) => setState(() => onPick(v)),
            ),
        ],
      );

  Widget _swatches() => Wrap(
        spacing: DesignTokens.spacingSm,
        runSpacing: DesignTokens.spacingSm,
        children: [
          for (final hex in paintPresets)
            Semantics(
              button: true,
              selected: _color == hex,
              label: hex,
              child: GestureDetector(
                key: ValueKey('openingSwatch$hex'),
                onTap: _busy ? null : () => setState(() => _hex.text = _color == hex ? '' : hex),
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: Color(int.parse('FF${hex.substring(1)}', radix: 16)),
                    borderRadius: BorderRadius.circular(DesignTokens.radiusSm),
                    border: Border.all(
                      color: _color == hex ? DesignTokens.primaryBlue : DesignTokens.borderGray,
                      width: _color == hex ? 3 : 1,
                    ),
                  ),
                ),
              ),
            ),
        ],
      );

  bool get _hasInput =>
      _photo != null ||
      _doorKind != null ||
      _doorUse != null ||
      _scheme != null ||
      _frame != null ||
      _glazing != null ||
      _controllers.any((c) => c.text.trim().isNotEmpty);

  List<Widget> _doorFields(AppLocalizations l) => [
        _label(l.openingDoorKind),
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
        _errorLine(_submitted && _doorKind == null ? l.openingNeedDoorKind : null),
        _label(l.openingDoorUse),
        _chips([('ichki', l.doorUseInterior), ('kirish', l.doorUseEntrance)], _doorUse, (v) => _doorUse = v),
        _errorLine(_submitted && _doorUse == null ? l.openingNeedDoorUse : null),
      ];

  List<Widget> _windowFields(AppLocalizations l) => [
        _label(l.openingWindowScheme),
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
        _errorLine(_submitted && _scheme == null ? l.openingNeedScheme : null),
        _label(l.openingFrame),
        _chips(
          [('pvc', l.frameMaterialPvc), ('aluminum', l.frameMaterialAluminum), ('wood', l.frameMaterialWood)],
          _frame,
          (v) => _frame = v,
        ),
        _errorLine(_submitted && _frame == null ? l.openingNeedFrame : null),
        _label(l.openingGlazing),
        _chips([for (final n in [1, 2, 3]) (n, l.openingGlazingN(n))], _glazing, (v) => _glazing = v),
        _errorLine(_submitted && _glazing == null ? l.openingNeedGlazing : null),
      ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final editing = _editing != null;
    final title = _isDoor
        ? (editing ? l10n.openingDoorEditTitle : l10n.openingDoorAddTitle)
        : (editing ? l10n.openingWindowEditTitle : l10n.openingWindowAddTitle);
    return ListenableBuilder(
      listenable: Listenable.merge(_controllers),
      builder: (context, _) => UnsavedChangesGuard(
        hasChanges: !_saved && !editing && _hasInput,
        child: Scaffold(
          backgroundColor: DesignTokens.backgroundLight,
          appBar: AppBar(
            backgroundColor: DesignTokens.backgroundLight,
            elevation: 0,
            title: FormTitle(title),
          ),
          body: ListView(
            padding: const EdgeInsets.all(DesignTokens.screenPaddingHorizontal),
            children: [
              if (_approved || _editing?.status == ModerationStatus.rejected) ...[
                _Note(_approved ? l10n.finishPhotoLocked : l10n.finishRejectedResubmit),
                const SizedBox(height: DesignTokens.spacingSm),
              ],
              AspectRatio(
                aspectRatio: 4 / 3,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
                  child: PhotoWithRemove(
                    onRemove: _photoBytes == null || _busy
                        ? null
                        : () => setState(() {
                              _photo = null;
                              _photoBytes = null;
                            }),
                    child: _preview(),
                  ),
                ),
              ),
              if (_canPickPhoto) ...[
                const SizedBox(height: DesignTokens.spacingXs),
                Text(_isDoor ? l10n.openingDoorPhotoHint : l10n.openingWindowPhotoHint,
                    style: DesignTokens.body2.copyWith(color: DesignTokens.textGray)),
                const SizedBox(height: DesignTokens.spacingSm),
                Row(children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _busy ? null : () => _pick(ImageSource.camera),
                      icon: const Icon(Icons.photo_camera_outlined),
                      label: Text(l10n.addProductCamera),
                    ),
                  ),
                  const SizedBox(width: DesignTokens.spacingSm),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _busy ? null : () => _pick(ImageSource.gallery),
                      icon: const Icon(Icons.photo_library_outlined),
                      label: Text(l10n.addProductGallery),
                    ),
                  ),
                ]),
                _errorLine(_submitted && !_hasPhoto ? l10n.finishNeedPhoto : null),
              ],
              const SizedBox(height: DesignTokens.spacingMd),
              TextField(
                key: const ValueKey('openingName'),
                controller: _name,
                enabled: !_busy,
                maxLength: 120,
                decoration: InputDecoration(
                  labelText: l10n.shopProductName,
                  errorText: _name.text.trim().isEmpty && _submitted ? l10n.addProductNeedName : null,
                ),
              ),
              TextField(
                key: const ValueKey('openingBrand'),
                controller: _brand,
                enabled: !_busy,
                maxLength: 80,
                decoration: InputDecoration(labelText: l10n.paintBrand),
              ),
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(
                  child: TextField(
                    key: const ValueKey('openingWidth'),
                    controller: _width,
                    enabled: !_busy,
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
                    enabled: !_busy,
                    keyboardType: TextInputType.number,
                    inputFormatters: _mmFormatters,
                    decoration: InputDecoration(labelText: l10n.openingHeight, errorText: _heightError(l10n)),
                  ),
                ),
              ]),
              const SizedBox(height: DesignTokens.spacingXs),
              Text(l10n.openingSizeHint, style: DesignTokens.caption.copyWith(color: DesignTokens.textGray)),
              ...(_isDoor ? _doorFields(l10n) : _windowFields(l10n)),
              _label(l10n.openingColor),
              _swatches(),
              const SizedBox(height: DesignTokens.spacingSm),
              TextField(
                key: const ValueKey('openingHex'),
                controller: _hex,
                enabled: !_busy,
                inputFormatters: [
                  LengthLimitingTextInputFormatter(7),
                ],
                decoration: InputDecoration(labelText: l10n.paintColorHex, helperText: l10n.paintHexHint, errorText: _colorError(l10n)),
              ),
              const SizedBox(height: DesignTokens.spacingMd),
              TextField(
                key: const ValueKey('openingPrice'),
                controller: _price,
                enabled: !_busy,
                keyboardType: TextInputType.number,
                inputFormatters: priceInputFormatters,
                decoration: InputDecoration(labelText: l10n.openingPrice, errorText: _priceError(l10n)),
              ),
              const SizedBox(height: DesignTokens.spacingMd),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: DesignTokens.spacingSm),
                  child: Text(_error!, style: DesignTokens.body2.copyWith(color: DesignTokens.errorText)),
                ),
              if (_busy)
                const LinearProgressIndicator()
              else
                FilledButton(
                  onPressed: _submit,
                  style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(50)),
                  child: Text(l10n.shopProductSave),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

final _mmFormatters = <TextInputFormatter>[
  FilteringTextInputFormatter.digitsOnly,
  LengthLimitingTextInputFormatter(4),
];

class _Note extends StatelessWidget {
  const _Note(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(DesignTokens.spacingSm),
      decoration: BoxDecoration(
        color: DesignTokens.primaryTint,
        borderRadius: BorderRadius.circular(DesignTokens.radiusSm),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline, size: 18, color: DesignTokens.primaryBlue),
          const SizedBox(width: DesignTokens.spacingSm),
          Expanded(child: Text(text, style: DesignTokens.body2)),
        ],
      ),
    );
  }
}
