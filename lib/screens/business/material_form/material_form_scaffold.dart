import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../config/design_tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/business_profile.dart';
import '../../../widgets/common/form_title.dart';
import '../../../widgets/common/unsaved_changes_guard.dart';
import '../../../widgets/shop/photo_remove_button.dart';
import 'material_form_fields.dart';
import 'material_form_state.dart';

/// The page every seller product form is drawn on: the title, the unsaved-changes guard, the review
/// note, the photo with its buttons, the form's own [fields], the server's error and «Saqlash».
/// Rebuilt as the seller types, so [preview] and [fields] read the form's values directly.
class MaterialFormScaffold extends StatelessWidget {
  const MaterialFormScaffold({
    super.key,
    required this.form,
    required this.title,
    required this.preview,
    required this.photoHint,
    required this.fields,
    this.photoAspectRatio = 16 / 9,
    this.hintAbovePhoto = false,
  });

  final MaterialFormState form;
  final String title;
  final WidgetBuilder preview;
  final Widget photoHint;
  final List<Widget> Function() fields;
  final double photoAspectRatio;
  final bool hintAbovePhoto;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final approved = form.approved;
    return ListenableBuilder(
      listenable: form.fields,
      builder: (context, _) => UnsavedChangesGuard(
        hasChanges: !form.saved && form.editing == null && form.hasInput,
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
              if (approved || form.editing?.status == ModerationStatus.rejected) ...[
                FormNote(approved ? l10n.finishPhotoLocked : l10n.finishRejectedResubmit),
                const SizedBox(height: DesignTokens.spacingSm),
              ],
              // An approved row keeps its photo.
              if (!approved && hintAbovePhoto) ...[
                photoHint,
                const SizedBox(height: DesignTokens.spacingSm),
              ],
              AspectRatio(
                aspectRatio: photoAspectRatio,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
                  child: PhotoWithRemove(
                    onRemove: form.photoBytes == null || form.busy ? null : form.removePhoto,
                    child: preview(context),
                  ),
                ),
              ),
              if (!approved) ...[
                if (!hintAbovePhoto) photoHint,
                const SizedBox(height: DesignTokens.spacingSm),
                Row(children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: form.busy ? null : () => form.pickPhoto(ImageSource.camera),
                      icon: const Icon(Icons.photo_camera_outlined),
                      label: Text(l10n.addProductCamera),
                    ),
                  ),
                  const SizedBox(width: DesignTokens.spacingSm),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: form.busy ? null : () => form.pickPhoto(ImageSource.gallery),
                      icon: const Icon(Icons.photo_library_outlined),
                      label: Text(l10n.addProductGallery),
                    ),
                  ),
                ]),
                FormErrorLine(form.photoMissing ? l10n.finishNeedPhoto : null),
              ],
              ...fields(),
              const SizedBox(height: DesignTokens.spacingMd),
              if (form.submitError != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: DesignTokens.spacingSm),
                  child: Text(form.submitError!, style: DesignTokens.body2.copyWith(color: DesignTokens.errorText)),
                ),
              if (form.busy)
                const LinearProgressIndicator()
              else
                FilledButton(
                  onPressed: form.submit,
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
