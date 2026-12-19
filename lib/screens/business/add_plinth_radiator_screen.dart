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

/// Same bounds as the server (`app.services.seller_kinds`): a plinth's height × thickness are the
/// Studio's skirting sliders, so the picked board reads true in 3D.
const _minPrice = 1000;
const _maxPrice = 20000000;
const _plinthHeight = (30, 200);
const _plinthThickness = (10, 40);
const _plinthLength = (0.5, 4.0);
const _sections = (1, 40);
const _panelWidth = (300, 3000);
const _panelHeight = (200, 1000);
const _heat = (50, 10000);
final _hexRe = RegExp(r'^#?[0-9A-Fa-f]{6}$');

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
  const AddPlinthRadiatorScreen({super.key, required this.kind, this.material, this.pickImage = _defaultPicker});

  final SellerMaterialCategory kind;
  final SellerMaterial? material;
  final FinishImagePicker pickImage;

  @override
  ConsumerState<AddPlinthRadiatorScreen> createState() => _AddPlinthRadiatorScreenState();
}

class _AddPlinthRadiatorScreenState extends ConsumerState<AddPlinthRadiatorScreen> {
  late final TextEditingController _name;
  late final TextEditingController _price;
  late final TextEditingController _brand;
  late final TextEditingController _hex;
  late final TextEditingController _height;
  late final TextEditingController _width;
  late final TextEditingController _length;
  late final TextEditingController _sectionsField;
  late final TextEditingController _heatField;
  String? _body;
  XFile? _photo;
  List<int>? _photoBytes;
  bool _submitted = false;
  bool _busy = false;
  bool _saved = false;
  String? _error;

  bool get _isPlinth => widget.kind == SellerMaterialCategory.plintus;
  bool get _isRadiator => !_isPlinth;
  bool get _isSectional => _isRadiator && (_body == 'aluminum' || _body == 'bimetal');
  bool get _isPanel => _isRadiator && _body == 'steel';

  /// Whether the form asks a height and a width (a plinth's height × thickness, a panel's size).
  bool get _hasSize => _isPlinth || _isPanel;
  SellerMaterial? get _editing => widget.material;
  bool get _approved => _editing?.status == ModerationStatus.approved;

  @override
  void initState() {
    super.initState();
    final m = _editing;
    String text(num? v) => v == null ? '' : (v == v.roundToDouble() ? v.round().toString() : v.toString());
    _name = TextEditingController(text: m?.name ?? '');
    _price = TextEditingController(text: m == null ? '' : formatAmount(m.priceUzs));
    _brand = TextEditingController(text: m?.brand ?? '');
    _hex = TextEditingController(text: m?.colorHex ?? '');
    _height = TextEditingController(text: text(m?.heightMm));
    _width = TextEditingController(text: text(m?.widthMm));
    _length = TextEditingController(text: text(m?.packQty));
    _sectionsField = TextEditingController(text: text(m?.sections));
    _heatField = TextEditingController(text: text(m?.heatW));
    _body = m?.bodyMaterial;
  }

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  List<TextEditingController> get _controllers =>
      [_name, _price, _brand, _hex, _height, _width, _length, _sectionsField, _heatField];

  // ---- values and their errors (null: fine) ----

  int? _int(TextEditingController c) => int.tryParse(c.text.trim());
  int? get _priceValue => parseAmount(_price.text);
  String get _brandValue => _brand.text.trim();

  /// A piece's length in metres, two decimals at most; a comma reads as a point.
  double? get _lengthValue {
    final v = double.tryParse(_length.text.trim().replaceAll(',', '.'));
    return v == null ? null : (v * 100).round() / 100;
  }

  /// The colour as the server stores it (#RRGGBB, upper case); null when empty or bad.
  String? get _color {
    final raw = _hex.text.trim();
    if (!_hexRe.hasMatch(raw)) return null;
    return '#${raw.replaceFirst('#', '').toUpperCase()}';
  }

  String? _colorError(AppLocalizations l) =>
      _hex.text.trim().isEmpty || _color != null ? null : l.paintHexInvalid;

  String? _priceError(AppLocalizations l) {
    if (_price.text.trim().isEmpty) return _submitted ? l.finishNeedPrice : null;
    final v = _priceValue;
    return v == null || v < _minPrice || v > _maxPrice ? l.finishPriceInvalid : null;
  }

  /// A required whole number in [range]: «write it» once submitted, the range when out of it.
  String? _rangeError(TextEditingController c, (int, int) range, String need, String invalid) {
    if (c.text.trim().isEmpty) return _submitted ? need : null;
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
    if (_length.text.trim().isEmpty) return _submitted ? l.prNeedLength : null;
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

  String? _bodyError(AppLocalizations l) => _submitted && _body == null ? l.prNeedMaterial : null;

  /// Every field is fine; read after a submit, so an empty required field counts as an error.
  bool get _valid {
    final l = AppLocalizations.of(context)!;
    return _name.text.trim().isNotEmpty &&
        _body != null &&
        _priceError(l) == null &&
        _heightError(l) == null &&
        _widthError(l) == null &&
        _lengthError(l) == null &&
        _sectionsError(l) == null &&
        _heatError(l) == null &&
        _colorError(l) == null;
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
        'color_hex': ?_color,
        if (_brandValue.isNotEmpty) 'brand': _brandValue,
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
      if (_color != m.colorHex) 'color_hex': _color ?? '',
      if (_brandValue != (m.brand ?? '')) 'brand': _brandValue,
    };
  }

  /// A reviewed field differs from the saved row (the server then re-reviews it).
  bool get _reviewedChanged {
    final m = _editing;
    if (m == null) return false;
    const reviewed = {'body_material', 'height_mm', 'width_mm', 'pack_qty', 'sections'};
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
      final stem = _isPlinth ? 'plinth' : 'radiator';
      final fileName = png ? '$stem.png' : '$stem.jpg';
      final photo = _photoBytes;
      if (m == null) {
        await repo.addPlinthRadiator(
          category: widget.kind,
          name: name,
          priceUzs: _priceValue!,
          fields: _allFields,
          bytes: photo,
          filename: photo == null ? null : fileName,
          contentType: photo == null ? null : type,
        );
      } else {
        await repo.updatePlinthRadiator(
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
    final icon = Icon(plinthRadiatorIcon(widget.kind), size: 56, color: DesignTokens.textMuted);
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

  bool get _hasInput => _photo != null || _body != null || _controllers.any((c) => c.text.trim().isNotEmpty);

  Widget _numberField(String key, TextEditingController c, String label, String? error,
          {int maxLength = 5, bool decimal = false}) =>
      Padding(
        padding: const EdgeInsets.only(top: DesignTokens.spacingSm),
        child: TextField(
          key: ValueKey(key),
          controller: c,
          enabled: !_busy,
          keyboardType: TextInputType.numberWithOptions(decimal: decimal),
          inputFormatters: [
            decimal ? FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')) : FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(maxLength),
          ],
          decoration: InputDecoration(labelText: label, errorText: error),
        ),
      );

  List<Widget> _bodyFields(AppLocalizations l) => [
        _label(l.prMaterial),
        Wrap(
          spacing: DesignTokens.spacingSm,
          runSpacing: DesignTokens.spacingXs,
          children: [
            for (final body in _isPlinth ? plinthMaterials : radiatorMaterials)
              ChoiceChip(
                key: ValueKey('prBody$body'),
                label: Text(bodyMaterialName(l, body)!),
                selected: _body == body,
                onSelected: _busy ? null : (_) => setState(() => _body = body),
              ),
          ],
        ),
        _errorLine(_bodyError(l)),
      ];

  List<Widget> _plinthFields(AppLocalizations l) => [
        _numberField('prHeight', _height, l.prHeight, _heightError(l), maxLength: 3),
        _numberField('prThickness', _width, l.prThickness, _widthError(l), maxLength: 2),
        _numberField('prLength', _length, l.prLength, _lengthError(l), maxLength: 4, decimal: true),
        _hint(l.prPlinthHint),
      ];

  List<Widget> _radiatorFields(AppLocalizations l) => [
        if (_isSectional) ...[
          _numberField('prSections', _sectionsField, l.prSections, _sectionsError(l), maxLength: 2),
          _hint(l.prSectionsHint),
        ],
        if (_isPanel) ...[
          _numberField('prWidth', _width, l.prWidth, _widthError(l), maxLength: 4),
          _numberField('prHeight', _height, l.prHeight, _heightError(l), maxLength: 4),
          _hint(l.prPanelHint),
        ],
        if (_body != null) _numberField('prHeat', _heatField, l.prHeat, _heatError(l)),
      ];

  List<Widget> _colorFields(AppLocalizations l) => [
        _label(l.ceilingColorOptional),
        Wrap(
          spacing: DesignTokens.spacingSm,
          runSpacing: DesignTokens.spacingXs,
          children: [
            for (final (hex, name) in plinthRadiatorColorPresets(l, widget.kind))
              ChoiceChip(
                key: ValueKey('prSwatch$hex'),
                avatar: Container(
                  width: 18,
                  height: 18,
                  decoration: BoxDecoration(
                    color: Color(int.parse('FF${hex.substring(1)}', radix: 16)),
                    shape: BoxShape.circle,
                    border: Border.all(color: DesignTokens.borderGray),
                  ),
                ),
                label: Text(name),
                selected: _color == hex,
                onSelected: _busy ? null : (_) => setState(() => _hex.text = _color == hex ? '' : hex),
              ),
          ],
        ),
        const SizedBox(height: DesignTokens.spacingSm),
        TextField(
          key: const ValueKey('prHex'),
          controller: _hex,
          enabled: !_busy,
          inputFormatters: [
            LengthLimitingTextInputFormatter(7),
          ],
          decoration: InputDecoration(labelText: l.paintColorHex, helperText: l.paintHexHint, errorText: _colorError(l)),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final editing = _editing != null;
    final kindTitle = plinthRadiatorTitle(l10n, widget.kind);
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
                _hint(l10n.plumbPhotoHint),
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
              ..._bodyFields(l10n),
              const SizedBox(height: DesignTokens.spacingMd),
              TextField(
                key: const ValueKey('prName'),
                controller: _name,
                enabled: !_busy,
                maxLength: 120,
                decoration: InputDecoration(
                  labelText: l10n.shopProductName,
                  errorText: _name.text.trim().isEmpty && _submitted ? l10n.addProductNeedName : null,
                ),
              ),
              TextField(
                key: const ValueKey('prBrand'),
                controller: _brand,
                enabled: !_busy,
                maxLength: 80,
                decoration: InputDecoration(labelText: l10n.paintBrand),
              ),
              if (_isPlinth) ..._plinthFields(l10n) else ..._radiatorFields(l10n),
              ..._colorFields(l10n),
              const SizedBox(height: DesignTokens.spacingMd),
              TextField(
                key: const ValueKey('prPrice'),
                controller: _price,
                enabled: !_busy,
                keyboardType: TextInputType.number,
                inputFormatters: priceInputFormatters,
                decoration: InputDecoration(
                  labelText: l10n.ceilingPricePerPiece,
                  errorText: _priceError(l10n),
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
