import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../utils/currency.dart';

import '../../config/design_tokens.dart';
import '../../l10n/app_localizations.dart';
import '../../models/business_profile.dart';
import '../../providers/business_provider.dart';
import '../../utils/error_mapper.dart';
import '../../utils/wallpaper_brightness.dart';
import '../../widgets/business/wallpaper_brightness_preview.dart';
import '../../widgets/common/app_image.dart';
import '../../widgets/common/unsaved_changes_guard.dart';
import 'business_labels.dart';
import 'wallpaper_photo_source.dart';
import '../../widgets/common/note_snack_bar.dart';
import 'photo_pick.dart';

/// Picks one image; a seam so tests need no platform channel.
typedef WallpaperImagePicker = Future<XFile?> Function(ImageSource source);

/// The document scanner (edges found and straightened on the phone), with the
/// plain picker as a fallback.
Future<XFile?> _defaultPicker(ImageSource source) => scanOrPickWallpaper(source);

/// Adds a wallpaper to the shop (new ones wait for an admin), or edits one
/// (`ShopWallpaper` comes in `extra`). The photo can be replaced only while the
/// wallpaper is pending or rejected.
class AddWallpaperScreen extends ConsumerStatefulWidget {
  const AddWallpaperScreen({super.key, this.wallpaper, this.pickImage = _defaultPicker});

  final ShopWallpaper? wallpaper;
  final WallpaperImagePicker pickImage;

  @override
  ConsumerState<AddWallpaperScreen> createState() => _AddWallpaperScreenState();
}

class _AddWallpaperScreenState extends ConsumerState<AddWallpaperScreen> {
  late final TextEditingController _name;
  late final TextEditingController _price;
  late final TextEditingController _width;
  late final TextEditingController _length;
  late final TextEditingController _rapport;
  XFile? _photo;
  List<int>? _photoBytes;

  // The free server cleanup of the picked photo (light, glare, tileable edges).
  List<int>? _cleaned;
  bool _cleaning = false;
  bool _cleanFailed = false;
  bool _useCleaned = true;
  int _cleanRun = 0; // a newer photo makes an older answer stale
  late double _brightness; // the seller's «Yorqinlik», 1.0 = as photographed
  // «Avto»: the server picks the brightness (only ever lighter). The value is
  // asked for the exact picture the upload will send, cleaned or original.
  // At 150% the highlight curve already compresses neutral midtones.
  static const _strongGain = 1.5;
  bool _brightnessChosen = false;
  late bool _isAuto;
  double? _autoValue;
  bool _autoLoading = false;
  final Map<bool, double> _autoByCleaned = {};
  int _autoRun = 0;
  bool _busy = false;
  bool _saved = false;
  String? _error;

  ShopWallpaper? get _editing => widget.wallpaper;

  /// A photo can be (re)chosen when creating, or while pending/rejected.
  bool get _canPickPhoto => _editing == null || _editing!.status != 'approved';

  @override
  void initState() {
    super.initState();
    final w = _editing;
    _name = TextEditingController(text: w?.name ?? '');
    _price = TextEditingController(text: w?.priceUzs == null ? '' : formatAmount(w!.priceUzs!));
    _width = TextEditingController(text: w?.widthCm == null ? '' : _fmt(w!.widthCm!));
    _length = TextEditingController(text: w?.totalLengthM == null ? '' : _fmt(w!.totalLengthM!));
    _rapport = TextEditingController(text: w?.rapportCm == null ? '' : _fmt(w!.rapportCm!));
    _brightness = snapBrightness(w?.brightness ?? 1.0);
    _isAuto = w?.brightnessIsAuto ?? false;
    _autoValue = w?.brightnessAuto;
  }

  /// What to send as `brightness` / `brightness_mode` (andoza_ai#621).
  /// A new picture always says which: «auto» lets the server apply its
  /// suggestion, «manual» sends the seller's value (even 100%, or the same
  /// number the server would suggest). Without a new picture only a change
  /// goes: every value sent rewrites the picture, so a hand-picked value
  /// equal to the saved one is sent as «manual» alone.
  ({double? brightness, WallpaperBrightnessMode? mode}) _brightnessToSend({required bool newPhoto}) {
    final w = _editing;
    if (w == null || newPhoto) {
      return _isAuto
          ? (brightness: null, mode: WallpaperBrightnessMode.auto)
          : (brightness: _brightness, mode: WallpaperBrightnessMode.manual);
    }
    if (_isAuto) {
      return w.brightnessIsAuto ? (brightness: null, mode: null) : (brightness: null, mode: WallpaperBrightnessMode.auto);
    }
    if (!sameBrightness(_brightness, w.brightness)) {
      return (brightness: _brightness, mode: WallpaperBrightnessMode.manual);
    }
    return w.brightnessIsAuto ? (brightness: null, mode: WallpaperBrightnessMode.manual) : (brightness: null, mode: null);
  }

  /// Asks the server's suggestion for the picture that would be sent now and,
  /// in «Avto», moves the slider to it. Until a suggestion arrives, keep
  /// the visible brightness so saving never opts into an unseen correction.
  Future<void> _refreshAuto() async {
    final bytes = _sendCleaned ? _cleaned : _photoBytes;
    if (bytes == null) return;
    final key = _sendCleaned;
    // A cached selection also supersedes an in-flight request for the other image.
    final run = ++_autoRun;
    final known = _autoByCleaned[key];
    if (known != null) {
      setState(() => _useAuto(known));
      return;
    }
    setState(() {
      _autoLoading = true;
      _autoValue = null;
      if (_isAuto) _brightness = 1.0;
      _isAuto = false;
    });
    double? value;
    try {
      final png = !key && (_photo?.name ?? _photo?.path ?? '').toLowerCase().endsWith('.png');
      value = await ref
          .read(businessRepositoryProvider)
          .autoWallpaperBrightness(bytes,
              contentType: png ? 'image/png' : 'image/jpeg', wallpaperId: _editing?.id);
    } catch (_) {
      value = null;
    }
    if (!mounted || run != _autoRun) return;
    setState(() {
      _autoLoading = false;
      if (value == null) {
        _autoValue = null;
        return;
      }
      _autoByCleaned[key] = value;
      _useAuto(value);
    });
  }

  void _useAuto(double value) {
    _autoLoading = false;
    _autoValue = snapBrightness(value);
    if (!_brightnessChosen) {
      _isAuto = _autoValue! < _strongGain;
      _brightness = 1.0;
    }
    if (_isAuto) _brightness = _autoValue!;
  }

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    _width.dispose();
    _length.dispose();
    _rapport.dispose();
    super.dispose();
  }

  static String _fmt(double v) => v == v.roundToDouble() ? v.round().toString() : v.toString();

  static double? _num(String s) => double.tryParse(s.trim().replaceAll(',', '.'));

  int? get _priceValue => parseAmount(_price.text);
  bool get _nameOk => _name.text.trim().isNotEmpty && _name.text.trim().length <= 120;
  bool get _priceOk => (_priceValue ?? 0) > 0;
  bool get _widthOk {
    final v = _num(_width.text);
    return v != null && v >= 30 && v <= 150;
  }

  bool get _lengthOk {
    final v = _num(_length.text);
    return v != null && v >= 1 && v <= 50;
  }

  bool get _rapportOk {
    if (_rapport.text.trim().isEmpty) return true;
    final v = _num(_rapport.text);
    return v != null && v >= 1 && v <= 200;
  }

  bool get _valid =>
      !_cleaning && _nameOk && _priceOk && _widthOk && _lengthOk && _rapportOk && (_editing != null || _photo != null);

  bool get _sendCleaned => _useCleaned && _cleaned != null;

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
    if (!mounted) return;
    final run = ++_cleanRun;
    setState(() {
      _photo = f;
      _photoBytes = bytes;
      _cleaned = null;
      _cleaning = true;
      _cleanFailed = false;
      _brightnessChosen = false;
      _autoByCleaned.clear();
      _autoRun++;
      _autoValue = null;
      _autoLoading = false;
      _isAuto = false;
      _brightness = 1.0;
      _useCleaned = true;
    });
    List<int>? cleaned;
    try {
      cleaned = await ref.read(businessRepositoryProvider).cleanWallpaperPhoto(bytes);
      if (cleaned.isEmpty) cleaned = null;
    } catch (_) {
      cleaned = null; // never blocks saving: the original is used
    }
    if (!mounted || run != _cleanRun) return;
    setState(() {
      _cleaned = cleaned;
      _cleaning = false;
      _cleanFailed = cleaned == null;
    });
    _refreshAuto();
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context)!;
    final repo = ref.read(businessRepositoryProvider);
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final name = _name.text.trim();
      final price = _priceValue!;
      final width = _num(_width.text)!;
      final length = _num(_length.text)!;
      final rapport = _num(_rapport.text);
      final png = (_photo?.name ?? _photo?.path ?? '').toLowerCase().endsWith('.png');
      final photoType = png ? 'image/png' : 'image/jpeg';
      // The cleaned picture is always a JPEG; the photo it came from goes along.
      final cleaned = _sendCleaned;
      final bytes = cleaned ? _cleaned : _photoBytes;
      final original = cleaned ? _photoBytes : null;
      final type = cleaned ? 'image/jpeg' : photoType;
      final fileName = type == 'image/png' ? 'wallpaper.png' : 'wallpaper.jpg';
      final w = _editing;
      final send = _brightnessToSend(newPhoto: bytes != null);
      if (w == null) {
        await repo.addWallpaper(
          bytes: bytes!,
          filename: fileName,
          contentType: type,
          originalBytes: original,
          originalContentType: photoType,
          name: name,
          priceUzs: price,
          widthCm: width,
          rapportCm: rapport,
          totalLengthM: length,
          brightness: send.brightness,
          brightnessMode: send.mode,
        );
      } else {
        await repo.updateWallpaper(
          w.id,
          bytes: bytes,
          filename: bytes == null ? null : fileName,
          contentType: bytes == null ? null : type,
          originalBytes: original,
          originalContentType: photoType,
          name: name == w.name ? null : name,
          priceUzs: price == w.priceUzs ? null : price,
          widthCm: width == w.widthCm ? null : width,
          // PATCH distinguishes omitted (unchanged) from zero (clear).
          rapportCm: rapport == w.rapportCm ? null : (rapport ?? 0.0),
          totalLengthM: length == w.totalLengthM ? null : length,
          brightness: send.brightness,
          brightnessMode: send.mode,
        );
      }
      ref.invalidate(shopWallpapersProvider);
      messenger.showSnackBar(noteSnackBar(w == null ? l10n.wallpaperSavedPending : l10n.wallpaperUpdated));
      _saved = true;
      router.pop();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        // The server's own sentence for 409 / 429 (duplicate, too many pending).
        final text = mapErrorWithServerDetail(e);
        _error = text == errorGeneric ? l10n.wallpaperFailed : text;
      });
    }
  }

  /// The picture with the slider's brightness on it, drawn with the server's
  /// curve (see [WallpaperBrightnessPreview]).
  Widget _preview() {
    final base = _previewBase();
    final image = _previewImage();
    if (image == null) {
      if (sameBrightness(_brightness, 1.0)) return base;
      return ColorFiltered(colorFilter: ColorFilter.matrix(brightnessPreviewMatrix(_brightness)), child: base);
    }
    return WallpaperBrightnessPreview(image: image, brightness: _brightness, fallback: base);
  }

  // One provider per picture, so the preview decodes it once.
  Object? _previewSource;
  ImageProvider? _previewProvider;

  ImageProvider? _previewImage() {
    final shown = _sendCleaned ? _cleaned : _photoBytes;
    // The saved picture before its brightness, so the slider is not applied twice.
    final url = _editing?.brightnessBaseUrl ?? _editing?.url;
    final Object? source = shown ?? ((url == null || url.isEmpty) ? null : url);
    if (source == null) return null;
    if (!identical(source, _previewSource)) {
      _previewSource = source;
      _previewProvider = source is String
          ? CachedNetworkImageProvider(source)
          : MemoryImage(Uint8List.fromList(source as List<int>));
    }
    return _previewProvider;
  }

  Widget _previewBase() {
    final shown = _sendCleaned ? _cleaned : _photoBytes;
    if (shown != null) {
      return Image.memory(Uint8List.fromList(shown), fit: BoxFit.contain, gaplessPlayback: true);
    }
    // The saved picture before its brightness, so the slider is not applied twice.
    final url = _editing?.brightnessBaseUrl ?? _editing?.url;
    if (url != null) {
      return AppImage(
        url: url,
        width: double.infinity,
        height: double.infinity,
        placeholder: const ColoredBox(color: DesignTokens.backgroundLight),
        errorWidget: const Icon(Icons.wallpaper_outlined, size: 56, color: DesignTokens.textMuted),
      );
    }
    return const Icon(Icons.wallpaper_outlined, size: 56, color: DesignTokens.textMuted);
  }

  /// Under the preview: progress while cleaning, then the cleaned/original
  /// choice, or a note that the original will be used.
  List<Widget> _cleanupControls(AppLocalizations l10n) {
    final muted = DesignTokens.body2.copyWith(color: DesignTokens.textGray);
    if (_cleaning) {
      return [
        const SizedBox(height: DesignTokens.spacingSm),
        const LinearProgressIndicator(),
        const SizedBox(height: 4),
        Text(l10n.wallpaperCleaning, style: muted),
      ];
    }
    if (_cleanFailed) {
      return [
        const SizedBox(height: DesignTokens.spacingSm),
        Text(l10n.wallpaperCleanFailed, style: muted),
      ];
    }
    if (_cleaned == null) return const [];
    return [
      const SizedBox(height: DesignTokens.spacingSm),
      SegmentedButton<bool>(
        segments: [
          ButtonSegment(value: true, label: Text(l10n.wallpaperCleaned), icon: const Icon(Icons.auto_fix_high_outlined)),
          ButtonSegment(value: false, label: Text(l10n.wallpaperOriginal), icon: const Icon(Icons.photo_outlined)),
        ],
        selected: {_useCleaned},
        onSelectionChanged: _busy
            ? null
            : (v) {
                setState(() {
                  _useCleaned = v.first;
                  if (_isAuto) _brightnessChosen = false;
                });
                _refreshAuto();
              },
      ),
      if (_useCleaned) ...[
        const SizedBox(height: 4),
        Text(l10n.wallpaperCleanedHint, style: muted),
      ],
    ];
  }

  bool get _hasPicture => _photo != null || _editing != null;

  /// «Avto» is shown while the server's suggestion is (or will be) used: a
  /// new photo, or a saved wallpaper the server set.
  bool get _showAutoBadge => _isAuto && (_photo != null || _autoValue != null);

  List<Widget> _brightnessControls(AppLocalizations l10n) => [
        const SizedBox(height: DesignTokens.spacingMd),
        Wrap(
          spacing: DesignTokens.spacingSm,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(l10n.wallpaperBrightness, style: DesignTokens.body1),
            Text(brightnessPercent(_brightness), style: DesignTokens.body1),
            if (_autoLoading)
              const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2))
            else if (_showAutoBadge)
              Text(l10n.wallpaperBrightnessAuto, key: const ValueKey('wallpaperBrightnessAutoBadge'),
                  style: DesignTokens.body2.copyWith(color: DesignTokens.primaryBlue, fontWeight: FontWeight.w600)),
          ],
        ),
        Slider(
          key: const ValueKey('wallpaperBrightnessSlider'),
          value: _brightness,
          min: kBrightnessMin,
          max: kBrightnessMax,
          divisions: ((kBrightnessMax - kBrightnessMin) / kBrightnessStep).round(),
          label: brightnessPercent(_brightness),
          onChanged: _busy
              ? null
              : (v) => setState(() {
                    _brightnessChosen = true;
                    _brightness = snapBrightness(v);
                    _isAuto = false;
                  }),
        ),
        Wrap(
          spacing: DesignTokens.spacingSm,
          children: [
            TextButton(
              key: const ValueKey('wallpaperBrightnessReset'),
              onPressed: _busy || (_brightnessChosen && !_isAuto && sameBrightness(_brightness, 1.0))
                  ? null
                  : () => setState(() {
                        _brightnessChosen = true;
                        _isAuto = false;
                        _brightness = 1.0;
                      }),
              child: Text(l10n.wallpaperPreserveTone),
            ),
            if (_autoValue != null)
              TextButton(
                key: const ValueKey('wallpaperBrightnessToAuto'),
                onPressed: _busy || _isAuto
                    ? null
                    : () => setState(() {
                          _brightnessChosen = true;
                          _isAuto = true;
                          _brightness = _autoValue!;
                        }),
                child: Text('${l10n.wallpaperBrightnessAuto} ${brightnessPercent(_autoValue!)}'),
              ),
          ],
        ),
        Text((_autoValue ?? _brightness) >= _strongGain ? l10n.wallpaperHighGain : l10n.wallpaperBrightnessHint,
            style: DesignTokens.body2.copyWith(color: DesignTokens.textGray)),
      ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final editing = _editing != null;
    return ListenableBuilder(
      listenable: Listenable.merge([_name, _price, _width, _length, _rapport]),
      builder: (context, _) => UnsavedChangesGuard(
        hasChanges: !_saved &&
            !editing &&
            (_photo != null ||
                !sameBrightness(_brightness, 1.0) ||
                _name.text.trim().isNotEmpty ||
                _price.text.trim().isNotEmpty ||
                _width.text.trim().isNotEmpty ||
                _length.text.trim().isNotEmpty ||
                _rapport.text.trim().isNotEmpty),
        child: Scaffold(
          backgroundColor: DesignTokens.backgroundLight,
          appBar: AppBar(
            backgroundColor: DesignTokens.backgroundLight,
            elevation: 0,
            title: Text(editing ? l10n.wallpaperEditTitle : l10n.wallpaperAddTitle,
                style: DesignTokens.heading3),
          ),
          body: ListView(
            padding: const EdgeInsets.all(DesignTokens.screenPaddingHorizontal),
            children: [
              // Approved: the backend refuses a new photo (409), so say why
              // the picker is gone. Rejected: saving sends it back to review.
              if (_editing?.status == 'approved' || _editing?.status == 'rejected') ...[
                _EditNote(
                  _editing!.status == 'approved'
                      ? l10n.wallpaperApprovedPhotoLocked
                      : l10n.wallpaperRejectedResubmit,
                ),
                const SizedBox(height: DesignTokens.spacingSm),
              ],
              if (_canPickPhoto) ...[
                Text(l10n.wallpaperPhotoHint,
                    style: DesignTokens.body2.copyWith(color: DesignTokens.textGray)),
                const SizedBox(height: DesignTokens.spacingSm),
              ],
              AspectRatio(
                aspectRatio: 4 / 3,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
                  child: ColoredBox(color: DesignTokens.white, child: _preview()),
                ),
              ),
              if (_photo != null) ..._cleanupControls(l10n),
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
              ],
              if (_hasPicture) ..._brightnessControls(l10n),
              const SizedBox(height: DesignTokens.spacingMd),
              TextField(
                controller: _name,
                enabled: !_busy,
                maxLength: 120,
                decoration: InputDecoration(labelText: l10n.shopProductName),
              ),
              const SizedBox(height: DesignTokens.spacingSm),
              TextField(
                controller: _price,
                enabled: !_busy,
                keyboardType: TextInputType.number,
                inputFormatters: priceInputFormatters,
                decoration: InputDecoration(
                  labelText: l10n.shopProductPrice,
                  errorText: _price.text.trim().isNotEmpty && !_priceOk ? l10n.wallpaperPriceInvalid : null,
                ),
              ),
              const SizedBox(height: DesignTokens.spacingSm),
              TextField(
                controller: _width,
                enabled: !_busy,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: _decimalFormatters,
                decoration: InputDecoration(
                  labelText: l10n.wallpaperWidth,
                  helperText: l10n.wallpaperWidthHint,
                  helperMaxLines: 4,
                  errorText: _width.text.trim().isNotEmpty && !_widthOk ? l10n.wallpaperWidthInvalid : null,
                ),
              ),
              const SizedBox(height: DesignTokens.spacingSm),
              TextField(
                controller: _length,
                enabled: !_busy,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: _decimalFormatters,
                decoration: InputDecoration(
                  labelText: l10n.wallpaperLength,
                  errorText: _length.text.trim().isNotEmpty && !_lengthOk ? l10n.wallpaperLengthInvalid : null,
                ),
              ),
              const SizedBox(height: DesignTokens.spacingSm),
              TextField(
                key: const ValueKey('wallpaperRapport'),
                controller: _rapport,
                enabled: !_busy,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: _decimalFormatters,
                decoration: InputDecoration(
                  labelText: l10n.wallpaperRapport,
                  helperText: l10n.wallpaperRapportHint,
                  helperMaxLines: 5,
                  errorText: _rapportOk ? null : l10n.wallpaperRapportInvalid,
                ),
              ),
              const SizedBox(height: DesignTokens.spacingMd),
              if (!editing && _photo == null)
                Padding(
                  padding: const EdgeInsets.only(bottom: DesignTokens.spacingSm),
                  child: Text(l10n.wallpaperNeedPhoto,
                      style: DesignTokens.body2.copyWith(color: DesignTokens.textGray)),
                ),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: DesignTokens.spacingSm),
                  child: Text(_error!, style: DesignTokens.body2.copyWith(color: DesignTokens.errorText)),
                ),
              if (_busy)
                const LinearProgressIndicator()
              else
                FilledButton(
                  onPressed: _valid ? _submit : null,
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
  LengthLimitingTextInputFormatter(7),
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
