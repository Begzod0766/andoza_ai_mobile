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
const _modules = (2, 72);

/// A 3-core cable's sections the server takes; 6 mm² prices the cooker's own line.
const cableSections = [1.5, 2.5, 4.0, 6.0];
final _hexRe = RegExp(r'^#?[0-9A-Fa-f]{6}$');

/// The frame colours sockets, switches and fittings usually come in.
const electricalPresets = ['#FFFFFF', '#F3EEE3', '#C0C0C0', '#5A5D63', '#1F1F1F', '#C9A45C'];

/// The variants (estimate keys) a seller picks from, by kind, with their names. A cable's and
/// a panel's key is not picked: the server gives it.
List<(String, String)> electricalVariants(AppLocalizations l, SellerMaterialCategory kind) => switch (kind) {
      SellerMaterialCategory.rozetka => [
          ('rozetka', l.elecSocketSingle),
          ('rozetka_2', l.elecSocketDouble),
          ('rozetka_media', l.elecSocketMedia),
          ('rozetka_kuch', l.elecSocketPower),
          ('rozetka_ip44', l.elecSocketIp44),
        ],
      SellerMaterialCategory.vyklyuchatel => [
          ('vyklyuchatel', l.elecSwitchOne),
          ('vyklyuchatel_2', l.elecSwitchTwo),
        ],
      SellerMaterialCategory.chiroq => [
          ('light:pendant', l.lightPendant),
          ('light:chandelier', l.lightChandelier),
          ('light:ceiling', l.lightCeiling),
          ('light:downlight', l.lightDownlight),
          ('light:spotlight', l.lightSpotlight),
          ('light:ies', l.lightIes),
          ('light:led_panel', l.lightLedPanel),
          ('light:led_linear', l.lightLedLinear),
          ('light:track', l.lightTrack),
          ('light:led_track', l.lightLedTrack),
          ('light:bra', l.lightBra),
          ('light:bath', l.lightBath),
          ('light:floor_lamp', l.lightFloorLamp),
        ],
      _ => const [],
    };

/// The name of the variant [key] of [kind], or null for a key this build does not know.
String? electricalVariantName(AppLocalizations l, SellerMaterialCategory kind, String? key) {
  for (final (k, name) in electricalVariants(l, kind)) {
    if (k == key) return name;
  }
  return null;
}

/// The name an electrical kind goes by in the app.
String electricalKindTitle(AppLocalizations l, SellerMaterialCategory kind) => switch (kind) {
      SellerMaterialCategory.rozetka => l.elecSocket,
      SellerMaterialCategory.vyklyuchatel => l.elecSwitch,
      SellerMaterialCategory.kabel => l.elecCable,
      SellerMaterialCategory.shchit => l.elecPanel,
      _ => l.elecLight,
    };

IconData electricalKindIcon(SellerMaterialCategory kind) => switch (kind) {
      SellerMaterialCategory.rozetka => Icons.power_outlined,
      SellerMaterialCategory.vyklyuchatel => Icons.toggle_on_outlined,
      SellerMaterialCategory.kabel => Icons.cable_outlined,
      SellerMaterialCategory.shchit => Icons.electrical_services_outlined,
      _ => Icons.lightbulb_outline,
    };

String _num(double v) => v == v.roundToDouble() ? v.round().toString() : v.toString();

/// "3×2.5 mm²": a cable's section as the shop and the Studio say it.
String cableSectionText(double mm2) => '3×${_num(mm2)} mm²';

/// Adds a shop's electrical product (seller catalogue step 4, 2026-12-14; it waits for an admin),
/// or edits one ([material]). [kind] is one of [SellerMaterialCategory.electricalKinds]:
/// a socket, switch or light fixture, with the variant the seller picks (which estimate line it
/// prices: a double socket, a 2-key switch, a pendant light) and maybe a colour; a cable, priced
/// per metre, with its section (3×6 mm² is the cooker line's); a distribution panel with its
/// module count. The photo and brand are optional.
class AddElectricalScreen extends ConsumerStatefulWidget {
  const AddElectricalScreen({super.key, required this.kind, this.material, this.pickImage = _defaultPicker});

  final SellerMaterialCategory kind;
  final SellerMaterial? material;
  final FinishImagePicker pickImage;

  @override
  ConsumerState<AddElectricalScreen> createState() => _AddElectricalScreenState();
}

class _AddElectricalScreenState extends ConsumerState<AddElectricalScreen> {
  late final TextEditingController _name;
  late final TextEditingController _price;
  late final TextEditingController _brand;
  late final TextEditingController _hex;
  late final TextEditingController _modulesField;
  String? _variant;
  double? _section;
  XFile? _photo;
  List<int>? _photoBytes;
  bool _submitted = false;
  bool _busy = false;
  bool _saved = false;
  String? _error;

  SellerMaterialCategory get _kind => widget.kind;
  bool get _isCable => _kind == SellerMaterialCategory.kabel;
  bool get _isPanel => _kind == SellerMaterialCategory.shchit;
  bool get _hasVariant => !_isCable && !_isPanel;
  bool get _hasColor => _hasVariant;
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
    _modulesField = TextEditingController(text: m?.panelModules?.toString() ?? '');
    _variant = _hasVariant ? m?.smetaKey : null;
    _section = m?.cableMm2;
  }

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  List<TextEditingController> get _controllers => [_name, _price, _brand, _hex, _modulesField];

  // ---- values and their errors (null: fine) ----

  int? get _priceValue => parseAmount(_price.text);
  int? get _modulesValue => int.tryParse(_modulesField.text.trim());
  String get _brandValue => _brand.text.trim();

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

  String? _modulesError(AppLocalizations l) {
    if (!_isPanel) return null;
    if (_modulesField.text.trim().isEmpty) return _submitted ? l.elecNeedModules : null;
    final v = _modulesValue;
    return v == null || v < _modules.$1 || v > _modules.$2 ? l.elecModulesInvalid : null;
  }

  String? _variantError(AppLocalizations l) => _hasVariant && _submitted && _variant == null ? l.elecNeedVariant : null;
  String? _sectionError(AppLocalizations l) => _isCable && _submitted && _section == null ? l.elecNeedSection : null;

  bool get _valid {
    final l = AppLocalizations.of(context)!;
    return _name.text.trim().isNotEmpty &&
        _priceValue != null &&
        _priceError(l) == null &&
        (!_hasVariant || _variant != null) &&
        (!_isCable || _section != null) &&
        (!_isPanel || _modulesValue != null) &&
        _modulesError(l) == null &&
        _colorError(l) == null;
  }

  /// The kind's own fields as the server takes them, every one (a new row).
  Map<String, String> get _allFields => {
        if (_hasVariant) 'smeta_key': _variant!,
        if (_hasColor) 'color_hex': ?_color,
        if (_isCable) 'cable_mm2': _num(_section!),
        if (_isPanel) 'panel_modules': _modulesValue.toString(),
        if (_brandValue.isNotEmpty) 'brand': _brandValue,
      };

  /// Only what differs from [m]; an emptied brand or colour is sent empty, to clear it.
  Map<String, String> _changedFields(SellerMaterial m) => {
        if (_hasVariant && _variant != m.smetaKey) 'smeta_key': _variant!,
        if (_hasColor && _color != m.colorHex) 'color_hex': _color ?? '',
        if (_isCable && _section != m.cableMm2) 'cable_mm2': _num(_section!),
        if (_isPanel && _modulesValue != m.panelModules) 'panel_modules': _modulesValue.toString(),
        if (_brandValue != (m.brand ?? '')) 'brand': _brandValue,
      };

  /// A reviewed field differs from the saved row (the server then re-reviews it).
  bool get _reviewedChanged {
    final m = _editing;
    if (m == null) return false;
    const reviewed = {'smeta_key', 'cable_mm2', 'panel_modules'};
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
      final fileName = png ? 'electrical.png' : 'electrical.jpg';
      final photo = _photoBytes;
      if (m == null) {
        await repo.addElectrical(
          category: _kind,
          name: name,
          priceUzs: _priceValue!,
          fields: _allFields,
          bytes: photo,
          filename: photo == null ? null : fileName,
          contentType: photo == null ? null : type,
        );
      } else {
        await repo.updateElectrical(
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
    final icon = Icon(electricalKindIcon(_kind), size: 56, color: DesignTokens.textMuted);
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

  bool get _hasInput =>
      _photo != null || _variant != null || _section != null || _controllers.any((c) => c.text.trim().isNotEmpty);

  List<Widget> _variantFields(AppLocalizations l) => [
        _label(_kind == SellerMaterialCategory.chiroq ? l.elecLightType : l.elecVariant),
        Wrap(
          spacing: DesignTokens.spacingSm,
          runSpacing: DesignTokens.spacingXs,
          children: [
            for (final (key, text) in electricalVariants(l, _kind))
              ChoiceChip(
                key: ValueKey('elecVariant$key'),
                label: Text(text),
                selected: _variant == key,
                onSelected: _busy ? null : (_) => setState(() => _variant = key),
              ),
          ],
        ),
        if (_kind == SellerMaterialCategory.chiroq) _hint(l.elecLightTypeHint),
        _errorLine(_variantError(l)),
      ];

  List<Widget> _cableFields(AppLocalizations l) => [
        _label(l.elecCableSection),
        Wrap(
          spacing: DesignTokens.spacingSm,
          children: [
            for (final mm2 in cableSections)
              ChoiceChip(
                key: ValueKey('elecSection${_num(mm2)}'),
                label: Text(cableSectionText(mm2)),
                selected: _section == mm2,
                onSelected: _busy ? null : (_) => setState(() => _section = mm2),
              ),
          ],
        ),
        _hint(l.elecCableSectionHint),
        _errorLine(_sectionError(l)),
      ];

  List<Widget> _panelFields(AppLocalizations l) => [
        const SizedBox(height: DesignTokens.spacingSm),
        TextField(
          key: const ValueKey('elecModules'),
          controller: _modulesField,
          enabled: !_busy,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(2)],
          decoration: InputDecoration(labelText: l.elecPanelModules, errorText: _modulesError(l)),
        ),
      ];

  List<Widget> _colorFields(AppLocalizations l) => [
        _label(l.ceilingColorOptional),
        Wrap(
          spacing: DesignTokens.spacingSm,
          runSpacing: DesignTokens.spacingSm,
          children: [
            for (final hex in electricalPresets)
              Semantics(
                button: true,
                selected: _color == hex,
                label: hex,
                child: GestureDetector(
                  key: ValueKey('elecSwatch$hex'),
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
        ),
        const SizedBox(height: DesignTokens.spacingSm),
        TextField(
          key: const ValueKey('elecHex'),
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
    final kindTitle = electricalKindTitle(l10n, _kind);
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
                _hint(l10n.elecPhotoHint),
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
              if (_hasVariant) ..._variantFields(l10n),
              if (_isCable) ..._cableFields(l10n),
              const SizedBox(height: DesignTokens.spacingMd),
              TextField(
                key: const ValueKey('elecName'),
                controller: _name,
                enabled: !_busy,
                maxLength: 120,
                decoration: InputDecoration(
                  labelText: l10n.shopProductName,
                  errorText: _name.text.trim().isEmpty && _submitted ? l10n.addProductNeedName : null,
                ),
              ),
              TextField(
                key: const ValueKey('elecBrand'),
                controller: _brand,
                enabled: !_busy,
                maxLength: 80,
                decoration: InputDecoration(labelText: l10n.paintBrand),
              ),
              if (_isPanel) ..._panelFields(l10n),
              if (_hasColor) ..._colorFields(l10n),
              const SizedBox(height: DesignTokens.spacingMd),
              TextField(
                key: const ValueKey('elecPrice'),
                controller: _price,
                enabled: !_busy,
                keyboardType: TextInputType.number,
                inputFormatters: priceInputFormatters,
                decoration: InputDecoration(
                  labelText: _isCable ? l10n.elecPricePerMetre : l10n.ceilingPricePerPiece,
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
