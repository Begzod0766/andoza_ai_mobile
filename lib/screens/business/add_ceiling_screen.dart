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
const _sheetW = (500, 1500), _sheetH = (1500, 4000);
const _thickness = (6.0, 25.0);
const _lengths = {
  SellerMaterialCategory.profil: (0.5, 6.0),
  SellerMaterialCategory.ledLenta: (0.5, 100.0),
  SellerMaterialCategory.galtel: (0.5, 4.0),
};
final _hexRe = RegExp(r'^#?[0-9A-Fa-f]{6}$');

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
  const AddCeilingScreen({super.key, required this.kind, this.material, this.pickImage = _defaultPicker});

  final SellerMaterialCategory kind;
  final SellerMaterial? material;
  final FinishImagePicker pickImage;

  @override
  ConsumerState<AddCeilingScreen> createState() => _AddCeilingScreenState();
}

class _AddCeilingScreenState extends ConsumerState<AddCeilingScreen> {
  late final TextEditingController _name;
  late final TextEditingController _price;
  late final TextEditingController _brand;
  late final TextEditingController _hex;
  late final TextEditingController _width;
  late final TextEditingController _height;
  late final TextEditingController _thick;
  late final TextEditingController _length;
  String? _finish;
  XFile? _photo;
  List<int>? _photoBytes;
  bool _submitted = false;
  bool _busy = false;
  bool _saved = false;
  String? _error;

  SellerMaterialCategory get _kind => widget.kind;
  bool get _isFilm => _kind == SellerMaterialCategory.natyajnoy;
  bool get _isBoard => _kind == SellerMaterialCategory.gipsokarton;
  bool get _hasLength => _lengths.containsKey(_kind);
  bool get _hasColor => _isFilm || _kind == SellerMaterialCategory.galtel;
  SellerMaterial? get _editing => widget.material;
  bool get _approved => _editing?.status == ModerationStatus.approved;

  @override
  void initState() {
    super.initState();
    final m = _editing;
    _name = TextEditingController(text: m?.name ?? '');
    _price = TextEditingController(text: m == null ? '' : formatAmount(m.priceUzs));
    _brand = TextEditingController(text: m?.brand ?? '');
    _hex = TextEditingController(text: m?.colorHex ?? '');
    _width = TextEditingController(text: m?.widthMm?.toString() ?? '');
    _height = TextEditingController(text: m?.heightMm?.toString() ?? '');
    _thick = TextEditingController(text: m?.thicknessMm == null ? '' : _num(m!.thicknessMm!));
    _length = TextEditingController(text: m?.packQty == null || !_hasLength ? '' : _num(m!.packQty!));
    _finish = m?.finish;
  }

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  List<TextEditingController> get _controllers => [_name, _price, _brand, _hex, _width, _height, _thick, _length];

  // ---- values and their errors (null: fine) ----

  int? get _priceValue => parseAmount(_price.text);
  int? get _widthValue => int.tryParse(_width.text.trim());
  int? get _heightValue => int.tryParse(_height.text.trim());
  double? _decimal(TextEditingController c) => double.tryParse(c.text.trim().replaceAll(',', '.'));
  double? get _thickValue => _decimal(_thick);
  double? get _lengthValue => _decimal(_length);
  String get _brandValue => _brand.text.trim();

  /// The colour as the server stores it (#RRGGBB, upper case); null when empty or bad.
  String? get _color {
    final raw = _hex.text.trim();
    if (!_hexRe.hasMatch(raw)) return null;
    return '#${raw.replaceFirst('#', '').toUpperCase()}';
  }

  String? _colorError(AppLocalizations l) {
    if (!_hasColor) return null;
    if (_hex.text.trim().isEmpty) return _isFilm && _submitted ? l.ceilingNeedColor : null;
    return _color == null ? l.paintHexInvalid : null;
  }

  String? _priceError(AppLocalizations l) {
    if (_price.text.trim().isEmpty) return _submitted ? l.finishNeedPrice : null;
    final v = _priceValue;
    return v == null || v < _minPrice || v > _maxPrice ? l.finishPriceInvalid : null;
  }

  String? _sizeError(AppLocalizations l, TextEditingController c, (int, int) bounds, String need) {
    if (!_isBoard) return null;
    if (c.text.trim().isEmpty) return _submitted ? need : null;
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
    if (_length.text.trim().isEmpty) return _submitted ? l.ceilingNeedLength : null;
    final v = _lengthValue;
    return v == null || v < bounds.$1 || v > bounds.$2 ? l.ceilingLengthInvalid(_num(bounds.$1), _num(bounds.$2)) : null;
  }

  String? _finishError(AppLocalizations l) => _isFilm && _submitted && _finish == null ? l.ceilingNeedFinish : null;

  bool get _valid {
    final l = AppLocalizations.of(context)!;
    return _name.text.trim().isNotEmpty &&
        _priceValue != null &&
        _priceError(l) == null &&
        (!_isFilm || (_finish != null && _color != null)) &&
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
        if (_hasColor) 'color_hex': ?_color,
        if (_isBoard) ...{
          'width_mm': _widthValue.toString(),
          'height_mm': _heightValue.toString(),
          'thickness_mm': ?(_thickValue == null ? null : _num(_thickValue!)),
        },
        if (_hasLength) 'pack_qty': _num(_lengthValue!),
        if (_brandValue.isNotEmpty) 'brand': _brandValue,
      };

  /// Only what differs from [m]; an emptied brand or colour is sent empty, to clear it.
  Map<String, String> _changedFields(SellerMaterial m) => {
        if (_isFilm && _finish != m.finish) 'finish': _finish!,
        if (_hasColor && _color != m.colorHex) 'color_hex': _color ?? '',
        if (_isBoard && _widthValue != m.widthMm) 'width_mm': _widthValue.toString(),
        if (_isBoard && _heightValue != m.heightMm) 'height_mm': _heightValue.toString(),
        if (_isBoard && _thickValue != null && _thickValue != m.thicknessMm) 'thickness_mm': _num(_thickValue!),
        if (_hasLength && _lengthValue != m.packQty) 'pack_qty': _num(_lengthValue!),
        if (_brandValue != (m.brand ?? '')) 'brand': _brandValue,
      };

  /// A reviewed field differs from the saved row (the server then re-reviews it).
  bool get _reviewedChanged {
    final m = _editing;
    if (m == null) return false;
    final reviewed = {
      if (_isFilm) ...{'finish', 'color_hex'},
      'width_mm', 'height_mm', 'thickness_mm', 'pack_qty',
    };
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
      final fileName = png ? 'ceiling.png' : 'ceiling.jpg';
      final photo = _photoBytes;
      if (m == null) {
        await repo.addCeiling(
          category: _kind,
          name: name,
          priceUzs: _priceValue!,
          fields: _allFields,
          bytes: photo,
          filename: photo == null ? null : fileName,
          contentType: photo == null ? null : type,
        );
      } else {
        await repo.updateCeiling(
          m.id,
          name: name == m.name ? null : name,
          priceUzs: _priceValue == m.priceUzs ? null : _priceValue,
          fields: _changedFields(m),
          bytes: photo,
          filename: photo == null ? null : fileName,
          contentType: photo == null ? null : type,
        );
      }
      ref.invalidate(shopMaterialsProvider);
      final toReview = m == null || !_approved || reviewed || photo != null;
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
    final icon = Icon(ceilingKindIcon(_kind), size: 56, color: DesignTokens.textMuted);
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
    final color = _color;
    return ColoredBox(
      color: color == null ? DesignTokens.white : Color(int.parse('FF${color.substring(1)}', radix: 16)),
      child: Center(child: icon),
    );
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

  Widget _hint(String text) => Padding(
        padding: const EdgeInsets.only(top: DesignTokens.spacingXs),
        child: Text(text, style: DesignTokens.caption.copyWith(color: DesignTokens.textGray)),
      );

  Widget _swatches() => Wrap(
        spacing: DesignTokens.spacingSm,
        runSpacing: DesignTokens.spacingSm,
        children: [
          for (final hex in ceilingPresets)
            Semantics(
              button: true,
              selected: _color == hex,
              label: hex,
              child: GestureDetector(
                key: ValueKey('ceilingSwatch$hex'),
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

  bool get _hasInput => _photo != null || _finish != null || _controllers.any((c) => c.text.trim().isNotEmpty);

  List<Widget> _filmFields(AppLocalizations l) => [
        _label(l.ceilingFinish),
        Wrap(
          spacing: DesignTokens.spacingSm,
          children: [
            for (final (v, text) in [('matte', l.ceilingFilmMatte), ('glossy', l.ceilingFilmGlossy)])
              ChoiceChip(
                label: Text(text),
                selected: _finish == v,
                onSelected: _busy ? null : (_) => setState(() => _finish = v),
              ),
          ],
        ),
        _errorLine(_finishError(l)),
      ];

  List<Widget> _colorFields(AppLocalizations l) => [
        _label(_isFilm ? l.ceilingColor : l.ceilingColorOptional),
        _swatches(),
        const SizedBox(height: DesignTokens.spacingSm),
        TextField(
          key: const ValueKey('ceilingHex'),
          controller: _hex,
          enabled: !_busy,
          inputFormatters: [
            LengthLimitingTextInputFormatter(7),
          ],
          decoration: InputDecoration(labelText: l.paintColorHex, helperText: l.paintHexHint, errorText: _colorError(l)),
        ),
      ];

  List<Widget> _boardFields(AppLocalizations l) => [
        const SizedBox(height: DesignTokens.spacingSm),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            child: TextField(
              key: const ValueKey('ceilingWidth'),
              controller: _width,
              enabled: !_busy,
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
              enabled: !_busy,
              keyboardType: TextInputType.number,
              inputFormatters: _mmFormatters,
              decoration: InputDecoration(labelText: l.openingHeight, errorText: _heightError(l)),
            ),
          ),
        ]),
        _hint(l.ceilingSheetHint),
        // Room for the next field's floating label, which overlapped the hint.
        const SizedBox(height: DesignTokens.spacingMd),
        TextField(
          key: const ValueKey('ceilingThickness'),
          controller: _thick,
          enabled: !_busy,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: _decimalFormatters,
          decoration: InputDecoration(labelText: l.ceilingThickness, errorText: _thickError(l)),
        ),
      ];

  List<Widget> _lengthFields(AppLocalizations l) => [
        TextField(
          key: const ValueKey('ceilingLength'),
          controller: _length,
          enabled: !_busy,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: _decimalFormatters,
          decoration: InputDecoration(labelText: l.ceilingLength, errorText: _lengthError(l)),
        ),
        _hint(l.ceilingLengthHint),
      ];

  String _priceLabel(AppLocalizations l) => _isFilm
      ? l.ceilingPricePerM2
      : _isBoard
          ? l.ceilingPricePerSheet
          : l.ceilingPricePerPiece;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final editing = _editing != null;
    final kindTitle = ceilingKindTitle(l10n, _kind);
    final title = editing ? l10n.ceilingEditTitle(kindTitle) : l10n.ceilingAddTitle(kindTitle);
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
                aspectRatio: 16 / 9,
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
              if (!_approved) ...[
                _hint(l10n.ceilingPhotoHint),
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
              ],
              const SizedBox(height: DesignTokens.spacingMd),
              TextField(
                key: const ValueKey('ceilingName'),
                controller: _name,
                enabled: !_busy,
                maxLength: 120,
                decoration: InputDecoration(
                  labelText: l10n.shopProductName,
                  errorText: _name.text.trim().isEmpty && _submitted ? l10n.addProductNeedName : null,
                ),
              ),
              TextField(
                key: const ValueKey('ceilingBrand'),
                controller: _brand,
                enabled: !_busy,
                maxLength: 80,
                decoration: InputDecoration(labelText: l10n.paintBrand),
              ),
              if (_isFilm) ..._filmFields(l10n),
              if (_isBoard) ..._boardFields(l10n),
              if (_hasLength) ..._lengthFields(l10n),
              if (_hasColor) ..._colorFields(l10n),
              const SizedBox(height: DesignTokens.spacingMd),
              TextField(
                key: const ValueKey('ceilingPrice'),
                controller: _price,
                enabled: !_busy,
                keyboardType: TextInputType.number,
                inputFormatters: priceInputFormatters,
                decoration: InputDecoration(labelText: _priceLabel(l10n), errorText: _priceError(l10n)),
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

final _decimalFormatters = <TextInputFormatter>[
  FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
  LengthLimitingTextInputFormatter(6),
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
