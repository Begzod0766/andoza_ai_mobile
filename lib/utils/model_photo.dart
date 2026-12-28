import 'dart:ui' as ui;
import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';

const maxThumbnailBytes = 5 * 1024 * 1024;

/// Detect actual picker output, including platform conversions and misleading extensions.
String? modelPhotoMime(List<int> bytes) {
  bool prefix(List<int> signature, [int at = 0]) {
    if (bytes.length < at + signature.length) return false;
    for (var i = 0; i < signature.length; i++) {
      if (bytes[i + at] != signature[i]) return false;
    }
    return true;
  }

  if (prefix([255, 216, 255])) return 'image/jpeg';
  if (prefix([137, 80, 78, 71, 13, 10, 26, 10])) return 'image/png';
  if (prefix('RIFF'.codeUnits) && prefix('WEBP'.codeUnits, 8)) return 'image/webp';
  return null;
}

String modelPhotoExtension(String mime) => switch (mime) {
  'image/jpeg' => 'jpg',
  'image/png' => 'png',
  'image/webp' => 'webp',
  _ => throw const FormatException(),
};

class ModelPhoto {
  const ModelPhoto._(this.bytes, this.mime);
  final Uint8List bytes;
  final String mime;
  String filename(String stem) => '$stem.${modelPhotoExtension(mime)}';

  static Future<ModelPhoto> read(XFile file, {bool thumbnail = true}) async {
    final length = await file.length();
    if (length <= 0 || (thumbnail && length > maxThumbnailBytes)) throw const FormatException();
    final bytes = await file.readAsBytes();
    final mime = modelPhotoMime(bytes);
    if (mime == null || (thumbnail && bytes.length > maxThumbnailBytes)) throw const FormatException();
    // Validate the decoder, not just the signature. Decode a small frame to avoid a full-size bitmap.
    final codec = await ui.instantiateImageCodec(bytes, targetWidth: 32, targetHeight: 32, allowUpscaling: false);
    try {
      final frame = await codec.getNextFrame();
      frame.image.dispose();
    } finally {
      codec.dispose();
    }
    return ModelPhoto._(bytes, mime);
  }
}
