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

/// Same bounds as the server (`app.services.seller_kinds`, building materials).
const _minPrice = 1000;
const _maxPrice = 20000000;
const _mixKg = (1.0, 60.0);
const _groutKg = (0.5, 60.0);
const _screedKg = (5.0, 60.0);
const _primerLitres = (1.0, 30.0);
const _tapeM = (1.0, 100.0);

/// What one m² takes, in the pack's unit (plaster: a 10 mm layer), by kind.
const _consumption = {
  SellerMaterialCategory.suvoq: (3.0, 20.0),
  SellerMaterialCategory.shpatlyovka: (0.3, 5.0),
  SellerMaterialCategory.grunt: (0.03, 1.0),
  SellerMaterialCategory.plitkaYelimi: (1.0, 10.0),
  SellerMaterialCategory.zatirka: (0.05, 2.0),
  SellerMaterialCategory.gidroMastika: (0.3, 5.0),
};
final _hexRe = RegExp(r'^#?[0-9A-Fa-f]{6}$');

/// The colours grout, glass and silicone usually come in, with their names.
List<(String, String)> buildingColorPresets(AppLocalizations l) => [
      ('#FFFFFF', l.bmColorWhite),
      ('#D9D6CF', l.bmColorLightGrey),
      ('#9CA3AF', l.bmColorGrey),
      ('#3F4247', l.bmColorAnthracite),
      ('#E6D8BF', l.bmColorBeige),
      ('#1F1F1F', l.bmColorBlack),
    ];

/// The name a building material goes by in the app.
String buildingKindTitle(AppLocalizations l, SellerMaterialCategory kind) => switch (kind) {
      SellerMaterialCategory.suvoq => l.bmPlaster,
      SellerMaterialCategory.shpatlyovka => l.bmPutty,
      SellerMaterialCategory.grunt => l.bmPrimer,
      SellerMaterialCategory.plitkaYelimi => l.bmTileGlue,
      SellerMaterialCategory.zatirka => l.bmGrout,
      SellerMaterialCategory.gidroMastika => l.bmMastic,
      SellerMaterialCategory.gidroLenta => l.bmTape,
      SellerMaterialCategory.skinali => l.bmSkinali,
      SellerMaterialCategory.styajka => l.bmScreed,
      _ => l.bmSilicone,
    };

/// The hint under a building material's card in the type sheet.
String buildingKindHint(AppLocalizations l, SellerMaterialCategory kind) => switch (kind) {
      SellerMaterialCategory.suvoq => l.bmPlasterHint,
      SellerMaterialCategory.shpatlyovka => l.bmPuttyHint,
      SellerMaterialCategory.grunt => l.bmPrimerHint,
      SellerMaterialCategory.plitkaYelimi => l.bmTileGlueHint,
      SellerMaterialCategory.zatirka => l.bmGroutHint,
      SellerMaterialCategory.gidroMastika => l.bmMasticHint,
      SellerMaterialCategory.gidroLenta => l.bmTapeHint,
      SellerMaterialCategory.skinali => l.bmSkinaliHint,
      SellerMaterialCategory.styajka => l.bmScreedHint,
      _ => l.bmSiliconeHint,
    };

IconData buildingKindIcon(SellerMaterialCategory kind) => switch (kind) {
      SellerMaterialCategory.suvoq || SellerMaterialCategory.shpatlyovka => Icons.format_color_fill_outlined,
      SellerMaterialCategory.grunt => Icons.water_outlined,
      SellerMaterialCategory.plitkaYelimi || SellerMaterialCategory.zatirka => Icons.grid_4x4_outlined,
      SellerMaterialCategory.gidroMastika || SellerMaterialCategory.gidroLenta => Icons.water_damage_outlined,
      SellerMaterialCategory.skinali => Icons.kitchen_outlined,
      SellerMaterialCategory.styajka => Icons.layers_outlined,
      _ => Icons.colorize_outlined,
    };

/// «8.5» for 8.5, «30» for 30.0.
String _num(double v) => v == v.roundToDouble() ? v.toInt().toString() : v.toString();

/// Adds a shop's building material (seller catalogue step 7, 2026-12-14; it waits for an admin), or
/// edits one ([material]). [kind] is one of [SellerMaterialCategory.buildingKinds]. A mix (plaster,
/// putty, primer, tile adhesive, grout, mastic, screed) is sold by the pack: its size in kg (a primer
/// also in litres) and the pack's price, and maybe what one m² takes (the estimate's norm otherwise; a
/// litre primer must say it). Tape is sold by the roll, skinali per m², silicone per tube. Grout,
/// skinali and silicone may have a colour. Photo and brand optional.
class AddBuildingMaterialScreen extends ConsumerStatefulWidget {
  const AddBuildingMaterialScreen({super.key, required this.kind, this.material, this.pickImage = _defaultPicker});

  final SellerMaterialCategory kind;
  final SellerMaterial? material;
  final FinishImagePicker pickImage;

  @override
  ConsumerState<AddBuildingMaterialScreen> createState() => _AddBuildingMaterialScreenState();
}

class _AddBuildingMaterialScreenState extends ConsumerState<AddBuildingMaterialScreen> {
  late final TextEditingController _name;
  late final TextEditingController _price;
  late final TextEditingController _brand;
  late final TextEditingController _hex;
  late final TextEditingController _pack;
  late final TextEditingController _rate;
  late String _packUnit;
  XFile? _photo;
  List<int>? _photoBytes;
  bool _submitted = false;
  bool _busy = false;
  bool _saved = false;
  String? _error;

  SellerMaterialCategory get _kind => widget.kind;
  bool get _isTape => _kind == SellerMaterialCategory.gidroLenta;
  bool get _isPrimer => _kind == SellerMaterialCategory.grunt;
  /// Sold by the pack (a size to give): every kind but skinali and silicone.
  bool get _hasPack => _kind != SellerMaterialCategory.skinali && _kind != SellerMaterialCategory.silikon;
  bool get _hasRate => _consumption.containsKey(_kind);
  bool get _hasColor =>
      _kind == SellerMaterialCategory.zatirka || _kind == SellerMaterialCategory.skinali || _kind == SellerMaterialCategory.silikon;
  bool get _litre => _packUnit == 'litr';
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
    _pack = TextEditingController(text: m?.packQty == null ? '' : _num(m!.packQty!));
    _rate = TextEditingController(text: m?.consumptionM2 == null ? '' : _num(m!.consumptionM2!));
    _packUnit = _isTape ? 'm' : (m?.packUnit == 'litr' ? 'litr' : 'kg');
  }

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  List<TextEditingController> get _controllers => [_name, _price, _brand, _hex, _pack, _rate];

  // ---- values and their errors (null: fine) ----

  int? get _priceValue => parseAmount(_price.text);
  double? get _packValue => double.tryParse(_pack.text.trim().replaceAll(',', '.'));
  double? get _rateValue => double.tryParse(_rate.text.trim().replaceAll(',', '.'));
  String get _brandValue => _brand.text.trim();

  (double, double) get _packRange => _isTape
      ? _tapeM
      : _litre
          ? _primerLitres
          : switch (_kind) {
              SellerMaterialCategory.zatirka => _groutKg,
              SellerMaterialCategory.styajka => _screedKg,
              _ => _mixKg,
            };

  String get _unitText => _isTape ? 'm' : (_litre ? 'l' : 'kg');

  /// The colour as the server stores it (#RRGGBB, upper case); null when empty or bad.
  String? get _color {
    final raw = _hex.text.trim();
    if (!_hexRe.hasMatch(raw)) return null;
    return '#${raw.replaceFirst('#', '').toUpperCase()}';
  }

  String? _colorError(AppLocalizations l) {
    if (!_hasColor || _hex.text.trim().isEmpty) return null;
    return _color == null ? l.paintHexInvalid : null;
  }

  String? _priceError(AppLocalizations l) {
    if (_price.text.trim().isEmpty) return _submitted ? l.finishNeedPrice : null;
    final v = _priceValue;
    return v == null || v < _minPrice || v > _maxPrice ? l.finishPriceInvalid : null;
  }

  String? _packError(AppLocalizations l) {
    if (!_hasPack) return null;
    if (_pack.text.trim().isEmpty) return _submitted ? l.bmNeedPack : null;
    final v = _packValue;
    final (lo, hi) = _packRange;
    return v == null || v < lo || v > hi ? l.bmPackInvalid(_num(lo), _num(hi), _unitText) : null;
  }

  String? _rateError(AppLocalizations l) {
    if (!_hasRate) return null;
    if (_rate.text.trim().isEmpty) return _litre && _submitted ? l.bmNeedConsumptionLitre : null;
    final v = _rateValue;
    final (lo, hi) = _consumption[_kind]!;
    return v == null || v < lo || v > hi ? l.bmPackInvalid(_num(lo), _num(hi), '$_unitText/m²') : null;
  }

  bool get _valid {
    final l = AppLocalizations.of(context)!;
    return _name.text.trim().isNotEmpty &&
        _priceValue != null &&
        _priceError(l) == null &&
        (!_hasPack || _packValue != null) &&
        _packError(l) == null &&
        (!_litre || _rateValue != null) &&
        _rateError(l) == null &&
        _colorError(l) == null;
  }

  /// The kind's own fields as the server takes them, every one (a new row).
  Map<String, String> get _allFields => {
        if (_hasPack) 'pack_qty': _num(_packValue!),
        if (_hasPack) 'pack_unit': _packUnit,
        if (_hasRate && _rateValue != null) 'consumption_m2': _num(_rateValue!),
        if (_hasColor) 'color_hex': ?_color,
        if (_brandValue.isNotEmpty) 'brand': _brandValue,
      };

  /// Only what differs from [m]; an emptied brand, colour or consumption is sent empty, to clear it.
  Map<String, String> _changedFields(SellerMaterial m) => {
        if (_hasPack && _packValue != m.packQty) 'pack_qty': _num(_packValue!),
        if (_hasPack && _packUnit != m.packUnit) 'pack_unit': _packUnit,
        if (_hasRate && _rateValue != m.consumptionM2) 'consumption_m2': _rateValue == null ? '' : _num(_rateValue!),
        if (_hasColor && _color != m.colorHex) 'color_hex': _color ?? '',
        if (_brandValue != (m.brand ?? '')) 'brand': _brandValue,
      };

  /// A reviewed field differs from the saved row (the server then re-reviews it).
  bool get _reviewedChanged {
    final m = _editing;
    if (m == null) return false;
    const reviewed = {'pack_qty', 'pack_unit', 'consumption_m2'};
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
      final fileName = png ? 'material.png' : 'material.jpg';
      final photo = _photoBytes;
      if (m == null) {
        await repo.addBuilding(
          category: _kind,
          name: name,
          priceUzs: _priceValue!,
          fields: _allFields,
          bytes: photo,
          filename: photo == null ? null : fileName,
          contentType: photo == null ? null : type,
        );
      } else {
        await repo.updateBuilding(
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
    final icon = Icon(buildingKindIcon(_kind), size: 56, color: DesignTokens.textMuted);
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
    final color = _hasColor ? _color : null;
    return ColoredBox(
      color: color == null ? DesignTokens.white : Color(int.parse('FF${color.substring(1)}', radix: 16)),
      child: Center(child: icon),
    );
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(top: DesignTokens.spacingMd, bottom: DesignTokens.spacingXs),
        child: Text(text, style: DesignTokens.body1.copyWith(fontWeight: FontWeight.w600)),
      );

  Widget _hint(String text) => Padding(
        padding: const EdgeInsets.only(top: DesignTokens.spacingXs),
        child: Text(text, style: DesignTokens.caption.copyWith(color: DesignTokens.textGray)),
      );

  bool get _hasInput => _photo != null || _controllers.any((c) => c.text.trim().isNotEmpty);

  static final _decimal = [
    FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
    LengthLimitingTextInputFormatter(6),
  ];

  String _priceLabel(AppLocalizations l) => switch (_kind) {
        SellerMaterialCategory.suvoq || SellerMaterialCategory.shpatlyovka || SellerMaterialCategory.plitkaYelimi =>
          l.bmPricePerBag,
        SellerMaterialCategory.gidroLenta => l.bmPricePerRoll,
        SellerMaterialCategory.skinali => l.bmPricePerM2,
        SellerMaterialCategory.silikon => l.bmPricePerTube,
        _ => l.bmPricePerPack,
      };

  // Kept short: a longer label («…10 mm qatlamda…») was cut on a phone, so the
  // layer goes in the hint.
  String _rateLabel(AppLocalizations l) => _litre ? l.bmConsumptionLitre : l.bmConsumption(_unitText);

  /// The hint agrees with the server's rule: a litre primer must say its
  /// consumption (no honest kg→litre), anything else may leave it empty.
  String _rateHint(AppLocalizations l) => _litre
      ? l.bmConsumptionLitreHint
      : _kind == SellerMaterialCategory.suvoq
          ? l.bmConsumptionPlasterHint
          : l.bmConsumptionHint;

  List<Widget> _packFields(AppLocalizations l) => [
        if (_isPrimer) ...[
          _label(l.bmPackSize),
          Wrap(
            spacing: DesignTokens.spacingSm,
            children: [
              for (final (unit, text) in [('kg', l.paintKg), ('litr', l.paintLitre)])
                ChoiceChip(
                  key: ValueKey('bmUnit$unit'),
                  label: Text(text),
                  selected: _packUnit == unit,
                  onSelected: _busy ? null : (_) => setState(() => _packUnit = unit),
                ),
            ],
          ),
        ],
        const SizedBox(height: DesignTokens.spacingSm),
        TextField(
          key: const ValueKey('bmPack'),
          controller: _pack,
          enabled: !_busy,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: _decimal,
          decoration: InputDecoration(
            labelText: _isTape ? l.bmTapeLength : (_isPrimer ? '${l.bmPackSize}, $_unitText' : l.bmPackKg),
            errorText: _packError(l),
          ),
        ),
      ];

  List<Widget> _rateFields(AppLocalizations l) => [
        const SizedBox(height: DesignTokens.spacingSm),
        TextField(
          key: const ValueKey('bmRate'),
          controller: _rate,
          enabled: !_busy,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: _decimal,
          decoration: InputDecoration(labelText: _rateLabel(l), errorText: _rateError(l)),
        ),
        _hint(_rateHint(l)),
      ];

  List<Widget> _colorFields(AppLocalizations l) => [
        _label(l.ceilingColorOptional),
        Wrap(
          spacing: DesignTokens.spacingSm,
          runSpacing: DesignTokens.spacingXs,
          children: [
            for (final (hex, name) in buildingColorPresets(l))
              ChoiceChip(
                key: ValueKey('bmSwatch$hex'),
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
          key: const ValueKey('bmHex'),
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
    final kindTitle = buildingKindTitle(l10n, _kind);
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
                _hint(l10n.bmPhotoHint),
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
                key: const ValueKey('bmName'),
                controller: _name,
                enabled: !_busy,
                maxLength: 120,
                decoration: InputDecoration(
                  labelText: l10n.shopProductName,
                  errorText: _name.text.trim().isEmpty && _submitted ? l10n.addProductNeedName : null,
                ),
              ),
              TextField(
                key: const ValueKey('bmBrand'),
                controller: _brand,
                enabled: !_busy,
                maxLength: 80,
                decoration: InputDecoration(labelText: l10n.paintBrand),
              ),
              if (_hasPack) ..._packFields(l10n),
              if (_hasRate) ..._rateFields(l10n),
              if (_hasColor) ..._colorFields(l10n),
              const SizedBox(height: DesignTokens.spacingMd),
              TextField(
                key: const ValueKey('bmPrice'),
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
