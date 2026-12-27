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

/// Which form: a tile, or a parquet/laminate board.
enum FinishKind { tile, board }

/// The common tile sizes, in mm, short side first (the server stores them so).
const _tileSizes = [(300, 300), (300, 600), (600, 600), (600, 1200)];

/// Same bounds as the server (`/seller/materials`).

/// Adds a shop's tile or parquet/laminate (2026-12-12; it waits for an admin), or
/// edits one ([material]). An approved row keeps its photo; changing its price or a
/// property sends it back to review, so the form asks first.
class AddFinishScreen extends ConsumerStatefulWidget {
  const AddFinishScreen({super.key, required this.kind, this.material, this.pickImage = defaultMaterialPicker});

  final FinishKind kind;
  final SellerMaterial? material;
  final FinishImagePicker pickImage;

  @override
  ConsumerState<AddFinishScreen> createState() => _AddFinishScreenState();
}

class _AddFinishScreenState extends ConsumerState<AddFinishScreen> with MaterialFormState<AddFinishScreen> {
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

  bool get _tile => widget.kind == FinishKind.tile;

  @override
  SellerMaterial? get editing => widget.material;
  @override
  FinishImagePicker get imagePicker => widget.pickImage;
  @override
  String get photoStem => 'finish';
  @override
  List<TextEditingController> get extraFields => [_w, _h, _thickness, _faceW, _faceH];
  @override
  bool get hasExtraInput => _finish != null || _surface != null || _size != null || _boardType != null;
  @override
  bool get photoRequired => true;

  @override
  void initState() {
    super.initState();
    final m = editing;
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

  static String _fmt(double v) => v == v.roundToDouble() ? v.round().toString() : v.toString();
  static double? _num(String s) => double.tryParse(s.trim().replaceAll(',', '.'));

  // ---- values and their errors (null: fine) ----

  static bool _cmOk(String s) {
    final v = _num(s);
    return v != null && v >= 5 && v <= 200;
  }

  String? _cmError(AppLocalizations l, TextEditingController c) {
    if (c.text.trim().isEmpty) return submitted ? l.finishSizeInvalid : null;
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
    if (w.isEmpty || h.isEmpty) return submitted ? l.finishFaceInvalid : null;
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

  @override
  bool get formValid {
    if (_tile) return _finish != null && _surface != null && _sizeMm != null;
    final l = AppLocalizations.of(context)!;
    return _boardType != null && _thicknessError(l) == null && _faceError(l) == null;
  }

  SellerMaterialCategory get _category => _tile ? SellerMaterialCategory.plitka : _boardType!;

  @override
  bool get reviewedChanged {
    final m = editing;
    if (m == null) return false;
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
    final f = _faceMm, m = editing;
    return f != null && (m == null || f.$1 != m.faceWMm || f.$2 != m.faceHMm);
  }

  @override
  Future<void> save(SellerMaterialRepository repo, MaterialPhoto? photo) {
    final m = editing;
    final size = _sizeMm;
    if (m == null) {
      return repo.add(
        bytes: photo!.bytes,
        filename: photo.filename,
        contentType: photo.contentType,
        category: _category,
        name: nameValue,
        priceUzs: priceValue!,
        finish: _tile ? _finish : null,
        tileWMm: size?.$1,
        tileHMm: size?.$2,
        surface: _tile ? _surface : null,
        thicknessMm: _tile ? null : _thicknessValue,
        faceWMm: _tile ? null : _faceMm?.$1,
        faceHMm: _tile ? null : _faceMm?.$2,
      );
    }
    final sizeChanged = _tile && (size?.$1 != m.tileWMm || size?.$2 != m.tileHMm);
    return repo.update(
      m.id,
      bytes: photo?.bytes,
      filename: photo?.filename,
      contentType: photo?.contentType,
      category: _category == m.category ? null : _category,
      name: changedName,
      priceUzs: changedPrice,
      finish: _tile && _finish != m.finish ? _finish : null,
      tileWMm: sizeChanged ? size?.$1 : null,
      tileHMm: sizeChanged ? size?.$2 : null,
      surface: _tile && _surface != m.surface ? _surface : null,
      thicknessMm: !_tile && _thicknessValue != null && _thicknessValue != m.thicknessMm ? _thicknessValue : null,
      faceWMm: !_tile && _faceChanged ? _faceMm!.$1 : null,
      faceHMm: !_tile && _faceChanged ? _faceMm!.$2 : null,
    );
  }

  // ---- widgets ----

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
      title: editing != null
          ? l10n.finishEditTitle
          : _tile
              ? l10n.finishAddTileTitle
              : l10n.finishAddBoardTitle,
      photoHint: Text(l10n.finishPhotoHint, style: DesignTokens.body2.copyWith(color: DesignTokens.textGray)),
      photoAspectRatio: 4 / 3,
      hintAbovePhoto: true,
      preview: (_) => ColoredBox(
        color: DesignTokens.white,
        child: MaterialPreview(
          bytes: photoBytes,
          url: editing?.imageUrl,
          fit: BoxFit.cover,
          placeholder: Icon(
            _tile ? Icons.grid_on_outlined : Icons.view_week_outlined,
            size: 56,
            color: DesignTokens.textMuted,
          ),
        ),
      ),
      fields: () => [
        const SizedBox(height: DesignTokens.spacingMd),
        FormNameField(form: this, fieldKey: const ValueKey('finishName')),
        if (_tile) ...[
          FormLabel(l10n.finishFinish),
          _chips([('glossy', l10n.finishGlossy), ('matte', l10n.finishMatte)], _finish, (v) => _finish = v),
          FormErrorLine(submitted && _finish == null ? l10n.finishNeedFinish : null),
          FormLabel(l10n.finishSize),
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
                  enabled: !busy,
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
                  enabled: !busy,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: _decimalFormatters,
                  decoration: InputDecoration(labelText: l10n.finishSizeH, errorText: _cmError(l10n, _h)),
                ),
              ),
            ]),
          ],
          FormErrorLine(submitted && _size == null ? l10n.finishNeedSize : null),
          FormLabel(l10n.finishWhere),
          _chips(
            [('pol', l10n.finishPol), ('devor', l10n.finishDevor), ('both', l10n.finishBoth)],
            _surface,
            (v) => _surface = v,
          ),
          FormErrorLine(submitted && _surface == null ? l10n.finishNeedWhere : null),
        ] else ...[
          FormLabel(l10n.finishBoardType),
          _chips(
            [
              (SellerMaterialCategory.parket, l10n.finishParket),
              (SellerMaterialCategory.laminat, l10n.finishLaminat),
            ],
            _boardType,
            (v) => _boardType = v,
          ),
          FormErrorLine(submitted && _boardType == null ? l10n.finishNeedBoardType : null),
        ],
        const SizedBox(height: DesignTokens.spacingMd),
        FormPriceField(form: this, fieldKey: const ValueKey('finishPrice'), label: l10n.finishPrice),
        if (!_tile) ...[
          const SizedBox(height: DesignTokens.spacingSm),
          TextField(
            key: const ValueKey('finishThickness'),
            controller: _thickness,
            enabled: !busy,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: _thicknessFormatters,
            decoration: InputDecoration(labelText: l10n.finishThickness, errorText: _thicknessError(l10n)),
          ),
          FormLabel(l10n.finishFaceSize),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(
              child: TextField(
                key: const ValueKey('finishFaceW'),
                controller: _faceW,
                enabled: !busy,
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
                enabled: !busy,
                keyboardType: TextInputType.number,
                inputFormatters: _faceFormatters,
                decoration: InputDecoration(labelText: l10n.finishFaceH),
              ),
            ),
          ]),
          if (_faceError(l10n) != null) FormErrorLine(_faceError(l10n)) else FormHint(l10n.finishFaceHint),
        ],
      ],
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
