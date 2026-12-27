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
import 'business_labels.dart';
import '../../widgets/common/form_title.dart';
import '../../widgets/common/note_snack_bar.dart';
import 'material_form/material_form_state.dart' show FinishImagePicker;
import 'photo_pick.dart';
import '../../widgets/shop/photo_remove_button.dart';

export 'material_form/material_form_state.dart' show FinishImagePicker;

/// Which form: a tile, or a parquet/laminate board.
enum FinishKind { tile, board }

Future<XFile?> _defaultPicker(ImageSource source) =>
    ImagePicker().pickImage(source: source, maxWidth: 1600, imageQuality: 88);

/// The common tile sizes, in mm, short side first (the server stores them so).
const _tileSizes = [(300, 300), (300, 600), (600, 600), (600, 1200)];

/// Same bounds as the server (`/seller/materials`).
const _minPrice = 1000;
const _maxPrice = 20000000;

/// Adds a shop's tile or parquet/laminate (2026-12-12; it waits for an admin), or
/// edits one ([material]). An approved row keeps its photo; changing its price or a
/// property sends it back to review, so the form asks first.
class AddFinishScreen extends ConsumerStatefulWidget {
  const AddFinishScreen({super.key, required this.kind, this.material, this.pickImage = _defaultPicker});

  final FinishKind kind;
  final SellerMaterial? material;
  final FinishImagePicker pickImage;

  @override
  ConsumerState<AddFinishScreen> createState() => _AddFinishScreenState();
}

class _AddFinishScreenState extends ConsumerState<AddFinishScreen> {
  late final TextEditingController _name;
  late final TextEditingController _price;
  late final TextEditingController _w;
  late final TextEditingController _h;
  late final TextEditingController _thickness;
  late final TextEditingController _faceW;
  late final TextEditingController _faceH;
  String? _finish;
  String? _surface;
  /// Index into [_tileSizes], or -1 for «Boshqa», null for none picked.
  int? _size;
  SellerMaterialCategory? _boardType;
  XFile? _photo;
  List<int>? _photoBytes;
  bool _submitted = false;
  bool _busy = false;
  bool _saved = false;
  String? _error;

  SellerMaterial? get _editing => widget.material;
  bool get _tile => widget.kind == FinishKind.tile;
  bool get _approved => _editing?.status == ModerationStatus.approved;
  bool get _canPickPhoto => !_approved;

  @override
  void initState() {
    super.initState();
    final m = _editing;
    _name = TextEditingController(text: m?.name ?? '');
    _price = TextEditingController(text: m == null ? '' : formatAmount(m.priceUzs));
    _thickness = TextEditingController(text: m?.thicknessMm == null ? '' : _fmt(m!.thicknessMm!));
    _faceW = TextEditingController(text: m?.faceWMm?.toString() ?? '');
    _faceH = TextEditingController(text: m?.faceHMm?.toString() ?? '');
    _finish = m?.finish;
    _surface = m?.surface;
    _boardType = m == null || m.isTile ? null : m.category;
    _w = TextEditingController();
    _h = TextEditingController();
    if (m != null && m.tileWMm != null && m.tileHMm != null) {
      final i = _tileSizes.indexOf((m.tileWMm!, m.tileHMm!));
      _size = i;
      if (i < 0) {
        _w.text = _fmt(m.tileWMm! / 10);
        _h.text = _fmt(m.tileHMm! / 10);
      }
    }
  }

  @override
  void dispose() {
    for (final c in [_name, _price, _w, _h, _thickness, _faceW, _faceH]) {
      c.dispose();
    }
    super.dispose();
  }

  static String _fmt(double v) => v == v.roundToDouble() ? v.round().toString() : v.toString();
  static double? _num(String s) => double.tryParse(s.trim().replaceAll(',', '.'));

  // ---- values and their errors (null: fine) ----

  int? get _priceValue => parseAmount(_price.text);

  String? _nameError(AppLocalizations l) {
    final n = _name.text.trim();
    return n.isEmpty && _submitted ? l.addProductNeedName : null;
  }

  String? _priceError(AppLocalizations l) {
    final raw = _price.text.trim();
    if (raw.isEmpty) return _submitted ? l.finishNeedPrice : null;
    final v = _priceValue;
    return v == null || v < _minPrice || v > _maxPrice ? l.finishPriceInvalid : null;
  }

  static bool _cmOk(String s) {
    final v = _num(s);
    return v != null && v >= 5 && v <= 200;
  }

  String? _cmError(AppLocalizations l, TextEditingController c) {
    if (c.text.trim().isEmpty) return _submitted ? l.finishSizeInvalid : null;
    return _cmOk(c.text) ? null : l.finishSizeInvalid;
  }

  String? _thicknessError(AppLocalizations l) {
    if (_thickness.text.trim().isEmpty) return null;
    final v = _num(_thickness.text);
    return v == null || v < 2 || v > 30 ? l.finishThicknessInvalid : null;
  }

  /// The floor size a board photo shows: optional, but both sides or neither,
  /// 50–5000 mm each (the server's rule).
  static bool _faceOk(String s) {
    final v = int.tryParse(s.trim());
    return v != null && v >= 50 && v <= 5000;
  }

  String? _faceError(AppLocalizations l) {
    final w = _faceW.text.trim(), h = _faceH.text.trim();
    if (w.isEmpty && h.isEmpty) return null;
    if (w.isEmpty || h.isEmpty) return _submitted ? l.finishFaceInvalid : null;
    return _faceOk(w) && _faceOk(h) ? null : l.finishFaceInvalid;
  }

  /// The face size in mm, or null when not given (or not valid).
  (int, int)? get _faceMm {
    if (!_faceOk(_faceW.text) || !_faceOk(_faceH.text)) return null;
    return (int.parse(_faceW.text.trim()), int.parse(_faceH.text.trim()));
  }

  /// The picked size in mm, or null.
  (int, int)? get _sizeMm {
    final s = _size;
    if (s == null) return null;
    if (s >= 0) return _tileSizes[s];
    if (!_cmOk(_w.text) || !_cmOk(_h.text)) return null;
    final a = (_num(_w.text)! * 10).round();
    final b = (_num(_h.text)! * 10).round();
    return a <= b ? (a, b) : (b, a);
  }

  double? get _thicknessValue => _thickness.text.trim().isEmpty ? null : _num(_thickness.text);

  bool get _valid {
    final l = AppLocalizations.of(context)!;
    final photoOk = _editing != null || _photoBytes != null;
    final common = photoOk &&
        _name.text.trim().isNotEmpty &&
        _price.text.trim().isNotEmpty &&
        _priceError(l) == null;
    if (_tile) return common && _finish != null && _surface != null && _sizeMm != null;
    return common && _boardType != null && _thicknessError(l) == null && _faceError(l) == null;
  }

  SellerMaterialCategory get _category => _tile ? SellerMaterialCategory.plitka : _boardType!;

  /// A reviewed field differs from the saved row (the server then re-reviews it).
  bool get _reviewedChanged {
    final m = _editing;
    if (m == null) return false;
    if (_priceValue != m.priceUzs) return true;
    if (_tile) {
      final s = _sizeMm;
      return _finish != m.finish || _surface != m.surface || s?.$1 != m.tileWMm || s?.$2 != m.tileHMm;
    }
    // A cleared thickness is not sent (PATCH has no "clear"), so it is no change.
    final t = _thicknessValue;
    return _category != m.category || (t != null && t != m.thicknessMm) || _faceChanged;
  }

  /// A face size given that differs from the saved one (a cleared one is not
  /// sent: PATCH has no "clear", as with the thickness).
  bool get _faceChanged {
    final f = _faceMm, m = _editing;
    return f != null && (m == null || f.$1 != m.faceWMm || f.$2 != m.faceHMm);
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
      final price = _priceValue!;
      final size = _sizeMm;
      final png = (_photo?.name ?? _photo?.path ?? '').toLowerCase().endsWith('.png');
      final type = png ? 'image/png' : 'image/jpeg';
      final fileName = png ? 'finish.png' : 'finish.jpg';
      if (m == null) {
        await repo.add(
          bytes: _photoBytes!,
          filename: fileName,
          contentType: type,
          category: _category,
          name: name,
          priceUzs: price,
          finish: _tile ? _finish : null,
          tileWMm: size?.$1,
          tileHMm: size?.$2,
          surface: _tile ? _surface : null,
          thicknessMm: _tile ? null : _thicknessValue,
          faceWMm: _tile ? null : _faceMm?.$1,
          faceHMm: _tile ? null : _faceMm?.$2,
        );
      } else {
        final sizeChanged = _tile && (size?.$1 != m.tileWMm || size?.$2 != m.tileHMm);
        await repo.update(
          m.id,
          bytes: _photoBytes,
          filename: _photoBytes == null ? null : fileName,
          contentType: _photoBytes == null ? null : type,
          category: _category == m.category ? null : _category,
          name: name == m.name ? null : name,
          priceUzs: price == m.priceUzs ? null : price,
          finish: _tile && _finish != m.finish ? _finish : null,
          tileWMm: sizeChanged ? size?.$1 : null,
          tileHMm: sizeChanged ? size?.$2 : null,
          surface: _tile && _surface != m.surface ? _surface : null,
          thicknessMm: !_tile && _thicknessValue != null && _thicknessValue != m.thicknessMm
              ? _thicknessValue
              : null,
          faceWMm: !_tile && _faceChanged ? _faceMm!.$1 : null,
          faceHMm: !_tile && _faceChanged ? _faceMm!.$2 : null,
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
        // The server's own sentence for 409 / 429 (photo locked, too many pending).
        final text = mapErrorWithServerDetail(e);
        _error = text == errorGeneric ? l10n.finishFailed : text;
      });
    }
  }

  // ---- widgets ----

  Widget _preview() {
    if (_photoBytes != null) return Image.memory(Uint8List.fromList(_photoBytes!), fit: BoxFit.cover);
    final url = _editing?.imageUrl;
    final icon = Icon(_tile ? Icons.grid_on_outlined : Icons.view_week_outlined,
        size: 56, color: DesignTokens.textMuted);
    if (url != null) {
      return AppImage(
        url: url,
        width: double.infinity,
        height: double.infinity,
        placeholder: const ColoredBox(color: DesignTokens.backgroundLight),
        errorWidget: icon,
      );
    }
    return icon;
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

  bool get _hasInput =>
      _photo != null ||
      _finish != null ||
      _surface != null ||
      _size != null ||
      _boardType != null ||
      [_name, _price, _w, _h, _thickness, _faceW, _faceH].any((c) => c.text.trim().isNotEmpty);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final editing = _editing != null;
    final title = editing
        ? l10n.finishEditTitle
        : _tile
            ? l10n.finishAddTileTitle
            : l10n.finishAddBoardTitle;
    return ListenableBuilder(
      listenable: Listenable.merge([_name, _price, _w, _h, _thickness, _faceW, _faceH]),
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
                _EditNote(_approved ? l10n.finishPhotoLocked : l10n.finishRejectedResubmit),
                const SizedBox(height: DesignTokens.spacingSm),
              ],
              if (_canPickPhoto) ...[
                Text(l10n.finishPhotoHint, style: DesignTokens.body2.copyWith(color: DesignTokens.textGray)),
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
                    child: ColoredBox(color: DesignTokens.white, child: _preview()),
                  ),
                ),
              ),
              if (_canPickPhoto) ...[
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
                _errorLine(_submitted && !editing && _photoBytes == null ? l10n.finishNeedPhoto : null),
              ],
              const SizedBox(height: DesignTokens.spacingMd),
              TextField(
                key: const ValueKey('finishName'),
                controller: _name,
                enabled: !_busy,
                maxLength: 120,
                decoration: InputDecoration(labelText: l10n.shopProductName, errorText: _nameError(l10n)),
              ),
              if (_tile) ...[
                _label(l10n.finishFinish),
                _chips([('glossy', l10n.finishGlossy), ('matte', l10n.finishMatte)], _finish, (v) => _finish = v),
                _errorLine(_submitted && _finish == null ? l10n.finishNeedFinish : null),
                _label(l10n.finishSize),
                _chips(
                  [
                    for (var i = 0; i < _tileSizes.length; i++)
                      (i, '${_tileSizes[i].$1 ~/ 10}×${_tileSizes[i].$2 ~/ 10}'),
                    (-1, l10n.finishSizeOther),
                  ],
                  _size,
                  (v) => _size = v,
                ),
                if (_size == -1) ...[
                  const SizedBox(height: DesignTokens.spacingSm),
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Expanded(
                      child: TextField(
                        key: const ValueKey('finishSizeW'),
                        controller: _w,
                        enabled: !_busy,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        inputFormatters: _decimalFormatters,
                        decoration: InputDecoration(labelText: l10n.finishSizeW, errorText: _cmError(l10n, _w)),
                      ),
                    ),
                    const SizedBox(width: DesignTokens.spacingSm),
                    Expanded(
                      child: TextField(
                        key: const ValueKey('finishSizeH'),
                        controller: _h,
                        enabled: !_busy,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        inputFormatters: _decimalFormatters,
                        decoration: InputDecoration(labelText: l10n.finishSizeH, errorText: _cmError(l10n, _h)),
                      ),
                    ),
                  ]),
                ],
                _errorLine(_submitted && _size == null ? l10n.finishNeedSize : null),
                _label(l10n.finishWhere),
                _chips(
                  [('pol', l10n.finishPol), ('devor', l10n.finishDevor), ('both', l10n.finishBoth)],
                  _surface,
                  (v) => _surface = v,
                ),
                _errorLine(_submitted && _surface == null ? l10n.finishNeedWhere : null),
              ] else ...[
                _label(l10n.finishBoardType),
                _chips(
                  [
                    (SellerMaterialCategory.parket, l10n.finishParket),
                    (SellerMaterialCategory.laminat, l10n.finishLaminat),
                  ],
                  _boardType,
                  (v) => _boardType = v,
                ),
                _errorLine(_submitted && _boardType == null ? l10n.finishNeedBoardType : null),
              ],
              const SizedBox(height: DesignTokens.spacingMd),
              TextField(
                key: const ValueKey('finishPrice'),
                controller: _price,
                enabled: !_busy,
                keyboardType: TextInputType.number,
                inputFormatters: priceInputFormatters,
                decoration: InputDecoration(labelText: l10n.finishPrice, errorText: _priceError(l10n)),
              ),
              if (!_tile) ...[
                const SizedBox(height: DesignTokens.spacingSm),
                TextField(
                  key: const ValueKey('finishThickness'),
                  controller: _thickness,
                  enabled: !_busy,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: _thicknessFormatters,
                  decoration: InputDecoration(labelText: l10n.finishThickness, errorText: _thicknessError(l10n)),
                ),
                _label(l10n.finishFaceSize),
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Expanded(
                    child: TextField(
                      key: const ValueKey('finishFaceW'),
                      controller: _faceW,
                      enabled: !_busy,
                      keyboardType: TextInputType.number,
                      inputFormatters: _faceFormatters,
                      decoration: InputDecoration(labelText: l10n.finishFaceW),
                    ),
                  ),
                  const SizedBox(width: DesignTokens.spacingSm),
                  Expanded(
                    child: TextField(
                      key: const ValueKey('finishFaceH'),
                      controller: _faceH,
                      enabled: !_busy,
                      keyboardType: TextInputType.number,
                      inputFormatters: _faceFormatters,
                      decoration: InputDecoration(labelText: l10n.finishFaceH),
                    ),
                  ),
                ]),
                _faceError(l10n) != null
                    ? _errorLine(_faceError(l10n))
                    : Padding(
                        padding: const EdgeInsets.only(top: DesignTokens.spacingXs),
                        child: Text(l10n.finishFaceHint,
                            style: DesignTokens.caption.copyWith(color: DesignTokens.textGray)),
                      ),
              ],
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

/// Thickness keeps one decimal, as the server stores it (Numeric(4,1)): «8.25» would be
/// saved as 8.3 and every later edit would read as a change and go back to review.
final _thicknessFormatters = <TextInputFormatter>[
  FilteringTextInputFormatter.allow(RegExp(r'^\d{0,2}([.,]\d?)?')),
];

final _faceFormatters = <TextInputFormatter>[
  FilteringTextInputFormatter.digitsOnly,
  LengthLimitingTextInputFormatter(4),
];

final _decimalFormatters = <TextInputFormatter>[
  FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
  LengthLimitingTextInputFormatter(6),
];

class _EditNote extends StatelessWidget {
  const _EditNote(this.text);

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
