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
const _litres = (10, 300);

/// The Studio's towel rail sizes, width × height mm (the server takes only these).
const railSizes = [(500, 500), (500, 600), (500, 800), (600, 800), (600, 1000)];
final _hexRe = RegExp(r'^#?[0-9A-Fa-f]{6}$');

/// The finishes mixers and towel rails usually come in, with their names.
List<(String, String)> plumbingColorPresets(AppLocalizations l) => [
      ('#C9CDD2', l.plumbColorChrome),
      ('#1F1F1F', l.plumbColorBlack),
      ('#C8A24A', l.plumbColorGold),
      ('#FFFFFF', l.plumbColorWhite),
      ('#8C6A43', l.plumbColorBronze),
      ('#5A5D63', l.plumbColorGraphite),
    ];

/// The variants (estimate keys) a seller picks from, by kind, with their names. A water heater's
/// and a WC frame's key is not picked: the server gives it.
List<(String, String)> plumbingVariants(AppLocalizations l, SellerMaterialCategory kind) => switch (kind) {
      SellerMaterialCategory.smesitel => [
          ('smesitel_rakovina', l.plumbMixerBasin),
          ('smesitel_oshxona', l.plumbMixerKitchen),
          ('smesitel_vanna', l.plumbMixerBath),
          ('smesitel_dush', l.plumbMixerShower),
          ('smesitel_bide', l.plumbMixerBidet),
        ],
      SellerMaterialCategory.sifon => [
          ('sifon_rakovina', l.plumbTrapBasin),
          ('sifon_oshxona', l.plumbTrapKitchen),
          ('sifon_vanna', l.plumbTrapBath),
          ('sifon_dush', l.plumbTrapShower),
          ('trap_pol', l.plumbTrapFloor),
          ('gofra_unitaz', l.plumbTrapToilet),
          ('sifon_kir', l.plumbTrapWasher),
          ('sifon_idish', l.plumbTrapDish),
        ],
      SellerMaterialCategory.sochiqQuritgich => [
          ('sochiq_quritgich', l.plumbRailWater),
          ('sochiq_quritgich_el', l.plumbRailElectric),
        ],
      SellerMaterialCategory.santexQism => [
          ('kran_kir', l.plumbPartTapWasher),
          ('kran_idish', l.plumbPartTapDish),
          ('podvodka', l.plumbPartHose),
          ('kollektor', l.plumbPartCollector),
          ('hisoblagich_suv', l.plumbPartMeter),
          ('filtr_suv', l.plumbPartFilter),
          ('reduktor', l.plumbPartReducer),
          ('klapan_teskari', l.plumbPartCheckValve),
        ],
      _ => const [],
    };

/// The name of the variant [key] of [kind], or null for a key this build does not know.
String? plumbingVariantName(AppLocalizations l, SellerMaterialCategory kind, String? key) {
  for (final (k, name) in plumbingVariants(l, kind)) {
    if (k == key) return name;
  }
  return null;
}

/// The name a plumbing kind goes by in the app.
String plumbingKindTitle(AppLocalizations l, SellerMaterialCategory kind) => switch (kind) {
      SellerMaterialCategory.smesitel => l.plumbMixer,
      SellerMaterialCategory.sifon => l.plumbTrap,
      SellerMaterialCategory.sochiqQuritgich => l.plumbRail,
      SellerMaterialCategory.boyler => l.plumbHeater,
      SellerMaterialCategory.installyatsiya => l.plumbFrame,
      _ => l.plumbPart,
    };

IconData plumbingKindIcon(SellerMaterialCategory kind) => switch (kind) {
      SellerMaterialCategory.smesitel => Icons.water_drop_outlined,
      SellerMaterialCategory.sifon => Icons.plumbing_outlined,
      SellerMaterialCategory.sochiqQuritgich => Icons.dry_outlined,
      SellerMaterialCategory.boyler => Icons.hot_tub_outlined,
      SellerMaterialCategory.installyatsiya => Icons.wc_outlined,
      _ => Icons.handyman_outlined,
    };

/// "500×800 mm": a towel rail's size as the shop and the Studio say it.
String railSizeText(int w, int h) => '$w×$h mm';

/// Adds a shop's plumbing part (seller catalogue step 5, 2026-12-14; it waits for an admin), or
/// edits one ([material]). [kind] is one of [SellerMaterialCategory.plumbingKinds]: a mixer, a
/// trap or a tap/other part, with the variant the seller picks (which estimate line it prices); a
/// towel rail, water or electric, with one of the Studio's sizes; a water heater with its tank;
/// a WC frame. A mixer and a rail may have a colour. Photo and brand optional; sold by the piece.
class AddPlumbingScreen extends ConsumerStatefulWidget {
  const AddPlumbingScreen({super.key, required this.kind, this.material, this.pickImage = _defaultPicker});

  final SellerMaterialCategory kind;
  final SellerMaterial? material;
  final FinishImagePicker pickImage;

  @override
  ConsumerState<AddPlumbingScreen> createState() => _AddPlumbingScreenState();
}

class _AddPlumbingScreenState extends ConsumerState<AddPlumbingScreen> {
  late final TextEditingController _name;
  late final TextEditingController _price;
  late final TextEditingController _brand;
  late final TextEditingController _hex;
  late final TextEditingController _volumeField;
  String? _variant;
  (int, int)? _size;
  XFile? _photo;
  List<int>? _photoBytes;
  bool _submitted = false;
  bool _busy = false;
  bool _saved = false;
  String? _error;

  SellerMaterialCategory get _kind => widget.kind;
  bool get _isRail => _kind == SellerMaterialCategory.sochiqQuritgich;
  bool get _isHeater => _kind == SellerMaterialCategory.boyler;
  bool get _hasVariant => plumbingVariants(AppLocalizations.of(context)!, _kind).isNotEmpty;
  bool get _hasColor => _isRail || _kind == SellerMaterialCategory.smesitel;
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
    _volumeField = TextEditingController(text: m?.volumeL?.toString() ?? '');
    final fixedKey = _kind == SellerMaterialCategory.boyler || _kind == SellerMaterialCategory.installyatsiya;
    _variant = fixedKey ? null : m?.smetaKey;
    final w = m?.widthMm, h = m?.heightMm;
    _size = _isRail && w != null && h != null ? (w, h) : null;
  }

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  List<TextEditingController> get _controllers => [_name, _price, _brand, _hex, _volumeField];

  // ---- values and their errors (null: fine) ----

  int? get _priceValue => parseAmount(_price.text);
  int? get _volumeValue => int.tryParse(_volumeField.text.trim());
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

  String? _volumeError(AppLocalizations l) {
    if (!_isHeater) return null;
    if (_volumeField.text.trim().isEmpty) return _submitted ? l.plumbNeedVolume : null;
    final v = _volumeValue;
    return v == null || v < _litres.$1 || v > _litres.$2 ? l.plumbVolumeInvalid : null;
  }

  String? _variantError(AppLocalizations l) => _hasVariant && _submitted && _variant == null ? l.elecNeedVariant : null;
  String? _sizeError(AppLocalizations l) => _isRail && _submitted && _size == null ? l.plumbNeedSize : null;

  bool get _valid {
    final l = AppLocalizations.of(context)!;
    return _name.text.trim().isNotEmpty &&
        _priceValue != null &&
        _priceError(l) == null &&
        (!_hasVariant || _variant != null) &&
        (!_isRail || _size != null) &&
        (!_isHeater || _volumeValue != null) &&
        _volumeError(l) == null &&
        _colorError(l) == null;
  }

  /// The kind's own fields as the server takes them, every one (a new row).
  Map<String, String> get _allFields => {
        if (_hasVariant) 'smeta_key': _variant!,
        if (_hasColor) 'color_hex': ?_color,
        if (_isRail) 'width_mm': _size!.$1.toString(),
        if (_isRail) 'height_mm': _size!.$2.toString(),
        if (_isHeater) 'volume_l': _volumeValue.toString(),
        if (_brandValue.isNotEmpty) 'brand': _brandValue,
      };

  /// Only what differs from [m]; an emptied brand or colour is sent empty, to clear it.
  Map<String, String> _changedFields(SellerMaterial m) => {
        if (_hasVariant && _variant != m.smetaKey) 'smeta_key': _variant!,
        if (_hasColor && _color != m.colorHex) 'color_hex': _color ?? '',
        if (_isRail && _size?.$1 != m.widthMm) 'width_mm': _size!.$1.toString(),
        if (_isRail && _size?.$2 != m.heightMm) 'height_mm': _size!.$2.toString(),
        if (_isHeater && _volumeValue != m.volumeL) 'volume_l': _volumeValue.toString(),
        if (_brandValue != (m.brand ?? '')) 'brand': _brandValue,
      };

  /// A reviewed field differs from the saved row (the server then re-reviews it).
  bool get _reviewedChanged {
    final m = _editing;
    if (m == null) return false;
    const reviewed = {'smeta_key', 'width_mm', 'height_mm', 'volume_l'};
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
      final fileName = png ? 'plumbing.png' : 'plumbing.jpg';
      final photo = _photoBytes;
      if (m == null) {
        await repo.addPlumbing(
          category: _kind,
          name: name,
          priceUzs: _priceValue!,
          fields: _allFields,
          bytes: photo,
          filename: photo == null ? null : fileName,
          contentType: photo == null ? null : type,
        );
      } else {
        await repo.updatePlumbing(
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
    final icon = Icon(plumbingKindIcon(_kind), size: 56, color: DesignTokens.textMuted);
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
      _photo != null || _variant != null || _size != null || _controllers.any((c) => c.text.trim().isNotEmpty);

  List<Widget> _variantFields(AppLocalizations l) => [
        _label(l.plumbVariant),
        Wrap(
          spacing: DesignTokens.spacingSm,
          runSpacing: DesignTokens.spacingXs,
          children: [
            for (final (key, text) in plumbingVariants(l, _kind))
              ChoiceChip(
                key: ValueKey('plumbVariant$key'),
                label: Text(text),
                selected: _variant == key,
                onSelected: _busy ? null : (_) => setState(() => _variant = key),
              ),
          ],
        ),
        _hint(l.plumbVariantHint),
        _errorLine(_variantError(l)),
      ];

  List<Widget> _railFields(AppLocalizations l) => [
        _label(l.plumbRailSize),
        Wrap(
          spacing: DesignTokens.spacingSm,
          runSpacing: DesignTokens.spacingXs,
          children: [
            for (final (w, h) in railSizes)
              ChoiceChip(
                key: ValueKey('plumbSize${w}x$h'),
                label: Text(railSizeText(w, h)),
                selected: _size == (w, h),
                onSelected: _busy ? null : (_) => setState(() => _size = (w, h)),
              ),
          ],
        ),
        _hint(l.plumbRailSizeHint),
        _errorLine(_sizeError(l)),
      ];

  List<Widget> _heaterFields(AppLocalizations l) => [
        const SizedBox(height: DesignTokens.spacingSm),
        TextField(
          key: const ValueKey('plumbVolume'),
          controller: _volumeField,
          enabled: !_busy,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(3)],
          decoration: InputDecoration(labelText: l.plumbVolume, errorText: _volumeError(l)),
        ),
      ];

  List<Widget> _colorFields(AppLocalizations l) => [
        _label(l.ceilingColorOptional),
        Wrap(
          spacing: DesignTokens.spacingSm,
          runSpacing: DesignTokens.spacingXs,
          children: [
            for (final (hex, name) in plumbingColorPresets(l))
              ChoiceChip(
                key: ValueKey('plumbSwatch$hex'),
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
          key: const ValueKey('plumbHex'),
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
    final kindTitle = plumbingKindTitle(l10n, _kind);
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
              if (_hasVariant) ..._variantFields(l10n),
              if (_isRail) ..._railFields(l10n),
              const SizedBox(height: DesignTokens.spacingMd),
              TextField(
                key: const ValueKey('plumbName'),
                controller: _name,
                enabled: !_busy,
                maxLength: 120,
                decoration: InputDecoration(
                  labelText: l10n.shopProductName,
                  errorText: _name.text.trim().isEmpty && _submitted ? l10n.addProductNeedName : null,
                ),
              ),
              TextField(
                key: const ValueKey('plumbBrand'),
                controller: _brand,
                enabled: !_busy,
                maxLength: 80,
                decoration: InputDecoration(labelText: l10n.paintBrand),
              ),
              if (_isHeater) ..._heaterFields(l10n),
              if (_hasColor) ..._colorFields(l10n),
              const SizedBox(height: DesignTokens.spacingMd),
              TextField(
                key: const ValueKey('plumbPrice'),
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
