import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../l10n/app_localizations.dart';
import '../../../models/business_profile.dart';
import '../../../models/seller_material.dart';
import '../../../providers/business_provider.dart';
import '../../../repositories/seller_material_repository.dart';
import '../../../utils/currency.dart';
import '../../../utils/error_mapper.dart';
import '../../../widgets/common/note_snack_bar.dart';
import '../photo_pick.dart';

/// Picks one image; a seam so tests need no platform channel.
typedef FinishImagePicker = Future<XFile?> Function(ImageSource source);

Future<XFile?> defaultMaterialPicker(ImageSource source) =>
    ImagePicker().pickImage(source: source, maxWidth: 1600, imageQuality: 88);

/// A picked photo as the repository uploads it.
typedef MaterialPhoto = ({List<int> bytes, String filename, String contentType});

/// Same bounds as the server (`/seller/materials`).
const _minPrice = 1000;
const _maxPrice = 20000000;
final _hexRe = RegExp(r'^#?[0-9A-Fa-f]{6}$');

/// What every seller product form shares (2026-12-27): the name, price, brand and colour fields, the
/// photo, and the way a form is checked, confirmed and sent. A form gives its own fields, their
/// validity and the repository call; `MaterialFormScaffold` draws the page.
mixin MaterialFormState<W extends ConsumerStatefulWidget> on ConsumerState<W> {
  // ---- what a form gives ----

  /// The row being edited, or null for a new product.
  SellerMaterial? get editing;
  FinishImagePicker get imagePicker;

  /// The upload's file name without its extension.
  String get photoStem;

  /// The form's own text fields; listened to and disposed here.
  List<TextEditingController> get extraFields;

  /// The form's own fields are fine (the name, price and photo are checked here). Read after a submit.
  bool get formValid;

  /// One of the form's own reviewed fields differs from [editing] (the server then re-reviews the
  /// row). The price is checked here.
  bool get reviewedChanged;

  /// Something other than a text field or the photo was given (a chip was picked).
  bool get hasExtraInput;

  bool get photoRequired => false;

  /// Adds or updates the product.
  Future<void> save(SellerMaterialRepository repo, MaterialPhoto? photo);

  // ---- what a form gets ----

  late final TextEditingController nameField;
  late final TextEditingController priceField;
  late final TextEditingController brandField;
  late final TextEditingController hexField;
  XFile? _photo;
  List<int>? _photoBytes;
  bool _submitted = false;
  bool _busy = false;
  bool _saved = false;
  String? _error;

  bool get submitted => _submitted;
  bool get busy => _busy;
  bool get saved => _saved;
  String? get submitError => _error;
  List<int>? get photoBytes => _photoBytes;
  bool get approved => editing?.status == ModerationStatus.approved;

  @override
  void initState() {
    super.initState();
    final m = editing;
    nameField = TextEditingController(text: m?.name ?? '');
    priceField = TextEditingController(text: m == null ? '' : formatAmount(m.priceUzs));
    brandField = TextEditingController(text: m?.brand ?? '');
    hexField = TextEditingController(text: m?.colorHex ?? '');
  }

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  List<TextEditingController> get _controllers => [nameField, priceField, brandField, hexField, ...extraFields];

  /// Every text field, for the page to follow.
  Listenable get fields => Listenable.merge(_controllers);

  bool get hasInput => _photo != null || hasExtraInput || _controllers.any((c) => c.text.trim().isNotEmpty);

  // ---- values and their errors (null: fine) ----

  String get nameValue => nameField.text.trim();
  int? get priceValue => parseAmount(priceField.text);
  String get brandValue => brandField.text.trim();

  /// The colour as the server stores it (#RRGGBB, upper case); null when empty or bad.
  String? get colorValue {
    final raw = hexField.text.trim();
    if (!_hexRe.hasMatch(raw)) return null;
    return '#${raw.replaceFirst('#', '').toUpperCase()}';
  }

  /// The name when it differs from the saved one, else null.
  String? get changedName => nameValue == editing?.name ? null : nameValue;

  /// The price when it differs from the saved one, else null.
  int? get changedPrice => priceValue == editing?.priceUzs ? null : priceValue;

  String? nameError(AppLocalizations l) => nameValue.isEmpty && _submitted ? l.addProductNeedName : null;

  String? priceError(AppLocalizations l) {
    if (priceField.text.trim().isEmpty) return _submitted ? l.finishNeedPrice : null;
    final v = priceValue;
    return v == null || v < _minPrice || v > _maxPrice ? l.finishPriceInvalid : null;
  }

  /// [needed]: what an empty field says after a submit, where the colour is required.
  String? hexError(AppLocalizations l, {String? needed}) {
    if (hexField.text.trim().isEmpty) return _submitted ? needed : null;
    return colorValue == null ? l.paintHexInvalid : null;
  }

  bool get photoMissing => _submitted && photoRequired && _photoBytes == null && editing == null;

  /// Picks the preset [hex], or clears it when it is the colour already.
  void toggleColor(String hex) => setState(() => hexField.text = colorValue == hex ? '' : hex);

  // ---- the photo ----

  Future<void> pickPhoto(ImageSource source) async {
    final XFile? f;
    try {
      f = await pickPhotoSafely(imagePicker, source, context: context);
    } on PhotoPickFailed {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(noteSnackBar(AppLocalizations.of(context)!.photoPickFailed));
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

  void removePhoto() => setState(() {
        _photo = null;
        _photoBytes = null;
      });

  MaterialPhoto? get _upload {
    final bytes = _photoBytes;
    if (bytes == null) return null;
    final png = (_photo?.name ?? _photo?.path ?? '').toLowerCase().endsWith('.png');
    return (
      bytes: bytes,
      filename: png ? '$photoStem.png' : '$photoStem.jpg',
      contentType: png ? 'image/png' : 'image/jpeg',
    );
  }

  // ---- sending ----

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

  /// Checks the form, asks first when an approved row would go back to review, sends it, and closes
  /// the form. What was typed stays when the server refuses.
  Future<void> submit() async {
    final l10n = AppLocalizations.of(context)!;
    setState(() => _submitted = true);
    final valid =
        nameValue.isNotEmpty && priceValue != null && priceError(l10n) == null && !photoMissing && formValid;
    if (!valid) return;
    final m = editing;
    final reviewed = m != null && (priceValue != m.priceUzs || reviewedChanged);
    if (approved && reviewed && !await _confirmRecheck(l10n)) return;
    if (!mounted) return;
    final repo = ref.read(sellerMaterialRepositoryProvider);
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final photo = _upload;
      await save(repo, photo);
      ref.invalidate(shopMaterialsProvider);
      final toReview = !approved || reviewed || photo != null;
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
}
