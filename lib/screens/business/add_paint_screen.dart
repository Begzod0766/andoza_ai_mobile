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
const _minPrice = 1000;
const _maxPrice = 20000000;
const _minPack = 0.1, _maxPack = 100.0;
const _minCoverage = 1.0, _maxCoverage = 30.0;
final _hexRe = RegExp(r'^#?[0-9A-Fa-f]{6}$');

/// Adds a shop's wall paint (seller catalogue step 1, 2026-12-14; it waits for an admin),
/// or edits one ([material]). A paint is sold by the can: its colour, finish, the can's
/// size in litres or kg and the can's price. The photo is optional — the Studio paints a
/// wall with the colour, not the photo. Coverage (m² per litre/kg, one coat) is optional
/// for a litre can and required for a kg one, since the estimate's paint norm is per litre.
class AddPaintScreen extends ConsumerStatefulWidget {
  const AddPaintScreen({super.key, this.material, this.pickImage = _defaultPicker});

  final SellerMaterial? material;
  final FinishImagePicker pickImage;

  @override
  ConsumerState<AddPaintScreen> createState() => _AddPaintScreenState();
}

class _AddPaintScreenState extends ConsumerState<AddPaintScreen> {
  late final TextEditingController _name;
  late final TextEditingController _price;
  late final TextEditingController _hex;
  late final TextEditingController _pack;
  late final TextEditingController _coverage;
  late final TextEditingController _brand;
  String? _finish;
  String _packUnit = 'litr';
  XFile? _photo;
  List<int>? _photoBytes;
  bool _submitted = false;
  bool _busy = false;
  bool _saved = false;
  String? _error;

  SellerMaterial? get _editing => widget.material;
  bool get _approved => _editing?.status == ModerationStatus.approved;
  bool get _canPickPhoto => !_approved;

  @override
  void initState() {
    super.initState();
    final m = _editing;
    _name = TextEditingController(text: m?.name ?? '');
    _price = TextEditingController(text: m == null ? '' : formatAmount(m.priceUzs));
    _hex = TextEditingController(text: m?.colorHex ?? '');
    _pack = TextEditingController(text: m?.packQty == null ? '' : _fmt(m!.packQty!));
    _coverage = TextEditingController(text: m?.coverageM2 == null ? '' : _fmt(m!.coverageM2!));
    _brand = TextEditingController(text: m?.brand ?? '');
    _finish = m?.finish;
    _packUnit = m?.packUnit == 'kg' ? 'kg' : 'litr';
  }

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  List<TextEditingController> get _controllers => [_name, _price, _hex, _pack, _coverage, _brand];

  static String _fmt(double v) => v == v.roundToDouble() ? v.round().toString() : v.toString();
  static double? _num(String s) => double.tryParse(s.trim().replaceAll(',', '.'));

  // ---- values and their errors (null: fine) ----

  /// The colour as the server stores it (#RRGGBB, upper case), or null.
  String? get _color {
    final raw = _hex.text.trim();
    if (!_hexRe.hasMatch(raw)) return null;
    return '#${raw.replaceFirst('#', '').toUpperCase()}';
  }

  int? get _priceValue => parseAmount(_price.text);
  double? get _packValue => _num(_pack.text);
  double? get _coverageValue => _coverage.text.trim().isEmpty ? null : _num(_coverage.text);
  String get _brandValue => _brand.text.trim();

  String? _colorError(AppLocalizations l) {
    if (_hex.text.trim().isEmpty) return _submitted ? l.paintNeedColor : null;
    return _color == null ? l.paintHexInvalid : null;
  }

  String? _priceError(AppLocalizations l) {
    if (_price.text.trim().isEmpty) return _submitted ? l.finishNeedPrice : null;
    final v = _priceValue;
    return v == null || v < _minPrice || v > _maxPrice ? l.finishPriceInvalid : null;
  }

  String? _packError(AppLocalizations l) {
    if (_pack.text.trim().isEmpty) return _submitted ? l.paintNeedPack : null;
    final v = _packValue;
    return v == null || v < _minPack || v > _maxPack ? l.paintPackInvalid : null;
  }

  String? _coverageError(AppLocalizations l) {
    if (_coverage.text.trim().isEmpty) {
      return _submitted && _packUnit == 'kg' ? l.paintNeedCoverage : null;
    }
    final v = _coverageValue;
    return v == null || v < _minCoverage || v > _maxCoverage ? l.paintCoverageInvalid : null;
  }

  bool get _valid {
    final l = AppLocalizations.of(context)!;
    return _name.text.trim().isNotEmpty &&
        _finish != null &&
        _colorError(l) == null &&
        _color != null &&
        _priceError(l) == null &&
        _priceValue != null &&
        _packError(l) == null &&
        _packValue != null &&
        _coverageError(l) == null;
  }

  /// A reviewed field differs from the saved row (the server then re-reviews it).
  bool get _reviewedChanged {
    final m = _editing;
    if (m == null) return false;
    return _priceValue != m.priceUzs ||
        _color != m.colorHex ||
        _finish != m.finish ||
        _packValue != m.packQty ||
        _packUnit != m.packUnit ||
        _coverageValue != m.coverageM2;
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
      final type = _photoBytes == null ? null : (png ? 'image/png' : 'image/jpeg');
      final fileName = _photoBytes == null ? null : (png ? 'paint.png' : 'paint.jpg');
      final brand = _brandValue;
      if (m == null) {
        await repo.addPaint(
          name: name,
          priceUzs: _priceValue!,
          colorHex: _color!,
          finish: _finish!,
          packQty: _packValue!,
          packUnit: _packUnit,
          coverageM2: _coverageValue,
          brand: brand.isEmpty ? null : brand,
          bytes: _photoBytes,
          filename: fileName,
          contentType: type,
        );
      } else {
        final coverage = _coverageValue;
        await repo.updatePaint(
          m.id,
          name: name == m.name ? null : name,
          priceUzs: _priceValue == m.priceUzs ? null : _priceValue,
          colorHex: _color == m.colorHex ? null : _color,
          finish: _finish == m.finish ? null : _finish,
          packQty: _packValue == m.packQty ? null : _packValue,
          packUnit: _packUnit == m.packUnit ? null : _packUnit,
          coverageM2: coverage != null && coverage != m.coverageM2 ? coverage : null,
          clearCoverage: coverage == null && m.coverageM2 != null,
          brand: brand == (m.brand ?? '') ? null : brand,
          bytes: _photoBytes,
          filename: fileName,
          contentType: type,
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

  Color? get _previewColor {
    final c = _color;
    return c == null ? null : Color(int.parse('FF${c.substring(1)}', radix: 16));
  }

  Widget _preview() {
    if (_photoBytes != null) return Image.memory(Uint8List.fromList(_photoBytes!), fit: BoxFit.cover);
    final url = _editing?.imageUrl;
    final swatch = ColoredBox(
      color: _previewColor ?? DesignTokens.white,
      child: _previewColor == null
          ? const Icon(Icons.format_paint_outlined, size: 56, color: DesignTokens.textMuted)
          : null,
    );
    if (url != null) {
      return AppImage(
        url: url,
        width: double.infinity,
        height: double.infinity,
        placeholder: const ColoredBox(color: DesignTokens.backgroundLight),
        errorWidget: swatch,
      );
    }
    return swatch;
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
                key: ValueKey('paintSwatch$hex'),
                onTap: _busy ? null : () => setState(() => _hex.text = hex),
                child: Container(
                  width: 40,
                  height: 40,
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final editing = _editing != null;
    final unitLabel = _packUnit == 'kg' ? l10n.paintKg : l10n.paintLitre;
    return ListenableBuilder(
      listenable: Listenable.merge(_controllers),
      builder: (context, _) => UnsavedChangesGuard(
        hasChanges: !_saved && !editing && _hasInput,
        child: Scaffold(
          backgroundColor: DesignTokens.backgroundLight,
          appBar: AppBar(
            backgroundColor: DesignTokens.backgroundLight,
            elevation: 0,
            title: FormTitle(editing ? l10n.paintEditTitle : l10n.paintAddTitle),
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
              if (_canPickPhoto) ...[
                const SizedBox(height: DesignTokens.spacingXs),
                Text(l10n.paintPhotoHint, style: DesignTokens.body2.copyWith(color: DesignTokens.textGray)),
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
                key: const ValueKey('paintName'),
                controller: _name,
                enabled: !_busy,
                maxLength: 120,
                decoration: InputDecoration(
                  labelText: l10n.shopProductName,
                  errorText: _name.text.trim().isEmpty && _submitted ? l10n.addProductNeedName : null,
                ),
              ),
              if (enamelName.hasMatch(_name.text)) ...[
                _Note(l10n.paintEnamelNote, key: const ValueKey('paintEnamelNote')),
                const SizedBox(height: DesignTokens.spacingSm),
              ],
              TextField(
                key: const ValueKey('paintBrand'),
                controller: _brand,
                enabled: !_busy,
                maxLength: 80,
                decoration: InputDecoration(labelText: l10n.paintBrand),
              ),
              _label(l10n.paintColor),
              _swatches(),
              const SizedBox(height: DesignTokens.spacingSm),
              TextField(
                key: const ValueKey('paintHex'),
                controller: _hex,
                enabled: !_busy,
                inputFormatters: [
                  LengthLimitingTextInputFormatter(7),
                ],
                decoration: InputDecoration(
                  labelText: l10n.paintColorHex,
                  helperText: l10n.paintHexHint,
                  errorText: _colorError(l10n),
                  prefixIcon: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: _previewColor ?? DesignTokens.white,
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: DesignTokens.borderGray),
                      ),
                    ),
                  ),
                ),
              ),
              _label(l10n.paintFinish),
              _chips(
                [('matte', l10n.finishMatte), ('satin', l10n.paintSatin), ('glossy', l10n.finishGlossy)],
                _finish,
                (v) => _finish = v,
              ),
              _errorLine(_submitted && _finish == null ? l10n.finishNeedFinish : null),
              const SizedBox(height: DesignTokens.spacingMd),
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(
                  child: TextField(
                    key: const ValueKey('paintPack'),
                    controller: _pack,
                    enabled: !_busy,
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
              TextField(
                key: const ValueKey('paintPrice'),
                controller: _price,
                enabled: !_busy,
                keyboardType: TextInputType.number,
                inputFormatters: priceInputFormatters,
                decoration: InputDecoration(labelText: l10n.paintPrice, errorText: _priceError(l10n)),
              ),
              const SizedBox(height: DesignTokens.spacingSm),
              TextField(
                key: const ValueKey('paintCoverage'),
                controller: _coverage,
                enabled: !_busy,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: _decimalFormatters,
                decoration: InputDecoration(
                  labelText: _packUnit == 'kg' ? l10n.paintCoverageKg : l10n.paintCoverageLitre,
                  helperText: l10n.paintCoverageHint,
                  helperMaxLines: 3,
                  suffixText: 'm²/$unitLabel',
                  errorText: _coverageError(l10n),
                ),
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

final _decimalFormatters = <TextInputFormatter>[
  FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
  LengthLimitingTextInputFormatter(6),
];

class _Note extends StatelessWidget {
  const _Note(this.text, {super.key});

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
