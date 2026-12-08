import 'package:flutter_test/flutter_test.dart';
import 'package:tamir_uy_mobile_flutter/config/app_config.dart';
import 'package:tamir_uy_mobile_flutter/utils/catalog_image.dart';

void main() {
  test('random stock photos from the seed catalog are hidden', () {
    expect(catalogImageUrl('https://picsum.photos/seed/laminat/600/400'), isNull);
    expect(catalogImageUrl('https://i.picsum.photos/id/12/600/400.jpg'), isNull);
  });

  test('a real product picture is kept, an empty one is none', () {
    expect(catalogImageUrl('https://cdn.example.uz/laminat.jpg'), 'https://cdn.example.uz/laminat.jpg');
    expect(catalogImageUrl('http://cdn.example.uz/laminat.jpg'), 'http://cdn.example.uz/laminat.jpg');
    expect(catalogImageUrl(null), isNull);
    expect(catalogImageUrl(''), isNull);
    expect(catalogImageUrl('  '), isNull);
    expect(catalogImageUrl('not a url'), isNull);
  });

  group('host-less /media paths from the backend (QA #3)', () {
    const path = '/media/materials/demo/laminat.webp';

    test('are resolved against the backend origin', () {
      expect(
        catalogImageUrl(path, baseUrl: 'https://andozaai.uz'),
        'https://andozaai.uz/media/materials/demo/laminat.webp',
      );
    });

    test('never get a double slash when the origin ends with one', () {
      expect(
        catalogImageUrl(path, baseUrl: 'https://andozaai.uz/'),
        'https://andozaai.uz/media/materials/demo/laminat.webp',
      );
    });

    test('use API_BASE_URL by default', () {
      expect(catalogImageUrl(path), '${AppConfig.apiBaseUrl}$path');
    });

    test('a path without a leading slash is still no picture', () {
      expect(catalogImageUrl('media/x.webp', baseUrl: 'https://andozaai.uz'), isNull);
    });
  });
}
