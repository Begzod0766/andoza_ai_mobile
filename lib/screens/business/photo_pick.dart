import 'package:flutter/widgets.dart';
import 'package:image_picker/image_picker.dart';

/// The picker could not open (a platform error such as `already_active`).
class PhotoPickFailed implements Exception {
  const PhotoPickFailed(this.cause);

  final Object cause;

  @override
  String toString() => 'PhotoPickFailed($cause)';
}

bool _open = false;

/// Opens [pick] for a seller form's photo so a tap is never lost in silence
/// (e2e 2026-12-14: «Galereyadan» sometimes did nothing on the first tap):
/// - the keyboard is closed first and given a moment to go, so the native
///   picker is not presented while the keyboard is still animating away;
/// - a second tap while a picker is already open is ignored (null), instead
///   of failing with the plugin's `already_active`;
/// - any other failure is thrown as [PhotoPickFailed] for the form to show,
///   and the next tap can try again.
/// Null when the seller cancels.
Future<XFile?> pickPhotoSafely(
  Future<XFile?> Function(ImageSource source) pick,
  ImageSource source,
) async {
  if (_open) return null;
  _open = true;
  try {
    final focus = FocusManager.instance.primaryFocus;
    final hadKeyboard = focus?.context?.findAncestorStateOfType<EditableTextState>() != null;
    focus?.unfocus();
    // The focus change lands in a microtask; the keyboard then animates away.
    await Future<void>.delayed(hadKeyboard ? const Duration(milliseconds: 300) : Duration.zero);
    return await pick(source);
  } catch (e) {
    throw PhotoPickFailed(e);
  } finally {
    _open = false;
  }
}
