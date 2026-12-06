import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../l10n/app_localizations.dart';
import '../../providers/business_provider.dart';
import '../../utils/error_mapper.dart';

/// Adds a work to the usta's portfolio: camera/gallery choice, optional
/// caption, upload. Shared by the portfolio screen and the usta "+" slot.
/// Returns true if a photo was uploaded; shows the error snackbar itself.
Future<bool> addPortfolioWork(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context)!;
  final messenger = ScaffoldMessenger.of(context);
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

  final caption = TextEditingController();
  final go = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(l10n.ustaPortfolioAdd),
      content: TextField(
        controller: caption,
        maxLength: 200,
        decoration: InputDecoration(labelText: l10n.ustaPortfolioCaption),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.shopProductCancel)),
        FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l10n.ustaPortfolioUpload)),
      ],
    ),
  );
  final text = caption.text;
  caption.dispose();
  if (go != true || !context.mounted) return false;

  try {
    final bytes = await picked.readAsBytes();
    await ref.read(businessRepositoryProvider).addPortfolioItem(
          bytes,
          picked.name.isEmpty ? 'photo.jpg' : picked.name,
          _contentType(picked),
          caption: text,
        );
    ref.invalidate(myPortfolioProvider);
    return true;
  } catch (e) {
    messenger.showSnackBar(SnackBar(content: Text(mapErrorWithServerDetail(e))));
    return false;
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
