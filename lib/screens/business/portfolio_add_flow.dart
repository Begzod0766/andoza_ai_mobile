import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../l10n/app_localizations.dart';
import '../../providers/business_provider.dart';
import '../../utils/error_mapper.dart';

/// True while [addPortfolioWork] runs, so a second tap (shell "+" or the usta
/// panel button) cannot start a second pick or upload.
final portfolioAddInFlightProvider = StateProvider<bool>((ref) => false);

/// Adds a work to the usta's portfolio: camera/gallery choice, optional
/// caption, upload. Shared by the portfolio screen and the usta "+" slot.
/// Returns true if a photo was uploaded; shows the progress, success and
/// error snackbars itself, and ignores the call while another is running.
Future<bool> addPortfolioWork(BuildContext context, WidgetRef ref) async {
  // Everything the flow needs after an await is read here: the caller may
  // leave the screen (and unmount [ref]) while the upload runs.
  final container = ProviderScope.containerOf(context);
  if (container.read(portfolioAddInFlightProvider)) return false;
  container.read(portfolioAddInFlightProvider.notifier).state = true;
  try {
    return await _addPortfolioWork(context, container);
  } finally {
    container.read(portfolioAddInFlightProvider.notifier).state = false;
  }
}

Future<bool> _addPortfolioWork(BuildContext context, ProviderContainer container) async {
  final l10n = AppLocalizations.of(context)!;
  final messenger = ScaffoldMessenger.of(context);
  final repo = container.read(businessRepositoryProvider);
  final source = await showModalBottomSheet<ImageSource>(
    context: context,
    builder: (ctx) => SafeArea(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        ListTile(
          leading: const Icon(Icons.photo_camera_outlined),
          title: Text(l10n.addProductCamera),
          onTap: () => Navigator.pop(ctx, ImageSource.camera),
        ),
        ListTile(
          leading: const Icon(Icons.photo_library_outlined),
          title: Text(l10n.addProductGallery),
          onTap: () => Navigator.pop(ctx, ImageSource.gallery),
        ),
      ]),
    ),
  );
  if (source == null) return false;
  final picked = await ImagePicker().pickImage(source: source, maxWidth: 1600, imageQuality: 88);
  if (picked == null || !context.mounted) return false;

  final text = await askPortfolioCaption(context);
  if (text == null || !context.mounted) return false;

  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(l10n.portfolioUploading), duration: const Duration(minutes: 1)));
  try {
    final bytes = await picked.readAsBytes();
    await repo.addPortfolioItem(
          bytes,
          picked.name.isEmpty ? 'photo.jpg' : picked.name,
          _contentType(picked),
          caption: text,
        );
    container.invalidate(myPortfolioProvider);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.portfolioUploaded)));
    return true;
  } catch (e) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(mapErrorWithServerDetail(e))));
    return false;
  }
}

/// The caption step: the typed caption ('' when none), or null when the
/// usta cancelled.
///
/// The dialog owns its text controller: the dialog's future completes when it
/// starts closing, but its TextField keeps building through the closing
/// animation, so disposing the controller there was a red error screen (demo
/// QA 2026-12-15 #4).
Future<String?> askPortfolioCaption(BuildContext context) =>
    showDialog<String>(context: context, builder: (_) => const _CaptionDialog());

class _CaptionDialog extends StatefulWidget {
  const _CaptionDialog();

  @override
  State<_CaptionDialog> createState() => _CaptionDialogState();
}

class _CaptionDialogState extends State<_CaptionDialog> {
  final _caption = TextEditingController();

  @override
  void dispose() {
    _caption.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(l10n.ustaPortfolioAdd),
      content: TextField(
        controller: _caption,
        maxLength: 200,
        decoration: InputDecoration(labelText: l10n.ustaPortfolioCaption),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.shopProductCancel)),
        FilledButton(
          onPressed: () => Navigator.pop(context, _caption.text),
          child: Text(l10n.ustaPortfolioUpload),
        ),
      ],
    );
  }
}

String _contentType(XFile f) {
  final mime = f.mimeType;
  if (mime == 'image/png' || mime == 'image/webp' || mime == 'image/jpeg') return mime!;
  final n = f.name.toLowerCase();
  if (n.endsWith('.png')) return 'image/png';
  if (n.endsWith('.webp')) return 'image/webp';
  return 'image/jpeg';
}
