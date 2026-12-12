import 'package:cunning_document_scanner/cunning_document_scanner.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:tamir_uy_mobile_flutter/screens/business/wallpaper_photo_source.dart';

void main() {
  group('scanOrPickWallpaper', () {
    test('camera opens the scanner on the camera, gallery on the gallery', () async {
      final asked = <ScannerSource>[];
      Future<ScanResult?> scan(ScannerSource s) async {
        asked.add(s);
        return const ScanResult(images: ['/tmp/p.jpg']);
      }

      final cam = await scanOrPickWallpaper(ImageSource.camera, scan: scan, pick: (_) async => fail('no'));
      final gal = await scanOrPickWallpaper(ImageSource.gallery, scan: scan, pick: (_) async => fail('no'));
      expect(asked, [ScannerSource.camera, ScannerSource.gallery]);
      expect(cam!.path, '/tmp/p.jpg');
      expect(gal!.path, '/tmp/p.jpg');
    });

    test('a cancelled scan is null and does not open the picker', () async {
      var picked = false;
      final r = await scanOrPickWallpaper(ImageSource.gallery,
          scan: (_) async => null, pick: (_) async {
        picked = true;
        return null;
      });
      expect(r, isNull);
      expect(picked, isFalse);
    });

    test('an empty scan is treated as cancelled', () async {
      final r = await scanOrPickWallpaper(ImageSource.camera,
          scan: (_) async => const ScanResult(), pick: (_) async => fail('no'));
      expect(r, isNull);
    });

    test('a scanner that throws falls back to the plain picker', () async {
      ImageSource? pickedFrom;
      final r = await scanOrPickWallpaper(ImageSource.camera,
          scan: (_) async => throw Exception('no scanner here'), pick: (s) async {
        pickedFrom = s;
        return XFile('/tmp/fallback.jpg');
      });
      expect(pickedFrom, ImageSource.camera);
      expect(r!.path, '/tmp/fallback.jpg');
    });
  });
}
