import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:tamir_uy_mobile_flutter/screens/business/model_dimensions.dart';
import 'package:tamir_uy_mobile_flutter/utils/model_photo.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('quarter turns swap current and original axes exactly once', () {
    final draft = ModelDimensions(149.75, 80, 75);
    for (final angle in [0, 90, 270, 270, 180, 0, 90, 180, 270, 0, 90]) {
      draft.turn(angle);
      expect(draft.values, angle % 180 == 0 ? ['149.75', '80', '75'] : ['80', '149.75', '75']);
      expect(draft.changed, isFalse);
    }
    draft.locked = true;
    draft.change(0, '40');
    expect(draft.values, ['40', '74.88', '37.5']);
    draft.turn(180);
    expect(draft.values, ['74.88', '40', '37.5']);
    draft.turn(270);
    draft.reset();
    expect(draft.values, ['80', '149.75', '75']);
  });

  test('manual input survives delayed GLB measurement and reset follows yaw', () {
    final draft = ModelDimensions()
      ..change(0, '33,5')
      ..turn(90);
    draft.measured((width: 184.12, depth: 182.7, height: 81.82));
    expect(draft.values, ['', '33,5', '']);
    draft.reset();
    expect(draft.values, ['182.7', '184.12', '81.82']);
  });

  test('thumbnail checks bytes, decoder and inclusive 5 MiB boundary', () async {
    final png = File('assets/images/2.0x/google_g.png').readAsBytesSync();
    Future<ModelPhoto> read(Uint8List b) => ModelPhoto.read(XFile.fromData(b, path: 'other.jpg'));
    final photo = await read(Uint8List(maxThumbnailBytes)..setAll(0, png));
    expect(photo.filename('photo'), 'photo.png');
    await expectLater(read(Uint8List(maxThumbnailBytes + 1)..setAll(0, png)), throwsFormatException);
    await expectLater(read(png.sublist(0, 8)), throwsA(anything));
    await expectLater(read(Uint8List.fromList('GIF89a'.codeUnits)), throwsFormatException);
    expect(modelPhotoMime([255, 216, 255]), 'image/jpeg');
    expect(modelPhotoMime('RIFF1234WEBP'.codeUnits), 'image/webp');
    expect(modelPhotoExtension('image/webp'), 'webp');
  });
}
