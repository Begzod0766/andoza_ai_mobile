import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tamir_uy_mobile_flutter/models/business_profile.dart';
import 'package:tamir_uy_mobile_flutter/repositories/business_repository.dart';
import 'package:tamir_uy_mobile_flutter/utils/wallpaper_brightness.dart';
import 'package:tamir_uy_mobile_flutter/services/api_client.dart';

const _row = {
  'id': 'w1',
  'name': 'Gul',
  'kind': 'oboy',
  'store_id': 's1',
  'store_name': 'Dokon',
  'price_uzs': 120000,
  'description': null,
  'width_cm': 106.5,
  'height_cm': null,
  'rapport_cm': 64.5,
  'total_length_m': 10,
  'url': 'https://x/w1.jpg',
  'content_type': 'image/jpeg',
  'size_bytes': 10,
  'created_at': '2026-11-15T10:00:00Z',
  'status': 'rejected',
  'moderation_note': "Do'kon olib tashladi",
};

class _Adapter implements HttpClientAdapter {
  RequestOptions? last;
  String body = '{}';
  int code = 200;

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async {
    last = options;
    return ResponseBody.fromString(body, code, headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    });
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  test('fromJson reads the backend WallpaperOut', () {
    final w = ShopWallpaper.fromJson(Map<String, dynamic>.from(_row));
    expect(w.id, 'w1');
    expect(w.priceUzs, 120000);
    expect(w.widthCm, 106.5);
    expect(w.rapportCm, 64.5);
    expect(w.totalLengthM, 10.0);
    expect(w.status, 'rejected');
    expect(w.createdAt, DateTime.utc(2026, 11, 15, 10));
    expect(w.isRemovedByShop, isTrue);
  });

  test('nulls and a plain rejection are not "removed by shop"', () {
    final w = ShopWallpaper.fromJson({
      ..._row,
      'price_uzs': null,
      'width_cm': null,
      'total_length_m': null,
      'moderation_note': 'Sifatsiz',
    });
    expect(w.priceUzs, isNull);
    expect(w.widthCm, isNull);
    expect(w.isRemovedByShop, isFalse);
  });

  test('fromJson reads brightness and the untoned base picture', () {
    final plain = ShopWallpaper.fromJson(Map<String, dynamic>.from(_row));
    expect(plain.brightness, 1.0);
    expect(plain.brightnessBaseUrl, isNull);
    final toned = ShopWallpaper.fromJson({
      ..._row,
      'brightness': 1.6,
      'brightness_base_url': 'https://x/pre-tone/w1.jpg?v=2',
    });
    expect(toned.brightness, 1.6);
    expect(toned.brightnessBaseUrl, 'https://x/pre-tone/w1.jpg?v=2');
  });

  test('fromJson reads the server suggestion and whether it is in use', () {
    final old = ShopWallpaper.fromJson(_row);
    expect(old.brightnessAuto, isNull);
    expect(old.brightnessIsAuto, isFalse);
    final auto = ShopWallpaper.fromJson({..._row, 'brightness': 1.55, 'brightness_auto': 1.55, 'brightness_is_auto': true});
    expect(auto.brightnessAuto, 1.55);
    expect(auto.brightnessIsAuto, isTrue);
  });

  group('brightness helpers', () {
    test('values snap to the 0.05 step inside 0.6–1.8', () {
      expect(snapBrightness(1.62), 1.6);
      expect(snapBrightness(0.1), 0.6);
      expect(snapBrightness(3), 1.8);
      expect(brightnessField(1.6), '1.60');
      expect(brightnessField(1.0), '1.00');
    });

    test('the preview curve matches the server (andoza_ai#604 values)', () {
      expect(brightnessLut(1.6)[147], 227);
      expect(brightnessLut(1.6)[190], 248);
      expect(brightnessLut(1.6)[255], 254);
      expect(brightnessLut(1.8)[255], 255);
      expect(brightnessLut(1.3)[220], 245);
      expect(brightnessLut(0.6)[200], 120);
      // The case the review measured: a plain multiply gave 253.
      expect(brightnessLut(1.55)[163], 235);
      expect(brightnessLut(1.0)[163], 163);
      expect(brightnessLut(1.0).length, 256);
    });

    test('every channel value is within 1 of the server formula', () {
      // backend wallpaper_tone.py / frontend wallpaperTone.ts, written out again.
      int server(int c, double b) {
        final t = c / 255 * b;
        final y = (b <= 1 || t <= 0.8) ? t : 1 - 0.2 * math.exp(-(t - 0.8) / 0.2);
        return (255 * y).round().clamp(0, 255);
      }

      for (final b in [0.60, 0.85, 1.00, 1.55, 1.80]) {
        final lut = brightnessLut(b);
        for (var c = 0; c < 256; c++) {
          expect((lut[c] - server(c, b)).abs(), lessThanOrEqualTo(1), reason: 'b=$b c=$c');
        }
      }
      // 1.00 leaves the picture as it is.
      final px = Uint8List.fromList([for (var c = 0; c < 256; c++) ...[c, 255 - c, (c * 7) % 256, 200]]);
      expect(applyBrightnessLut(px, brightnessLut(1.0)), px);
    });

    test('the curve is applied to R, G and B and keeps alpha', () {
      final lut = brightnessLut(1.55);
      final out = applyBrightnessLut(Uint8List.fromList([163, 100, 0, 77]), lut);
      expect(out, [235, 155, 0, 77]);
    });

    test('the percent label', () {
      expect(brightnessPercent(1.0), '100%');
      expect(brightnessPercent(1.6), '160%');
      expect(brightnessPercent(0.65), '65%');
    });
  });

  group('repository', () {
    late _Adapter adapter;
    late BusinessRepository repo;

    setUp(() {
      adapter = _Adapter();
      final client = ApiClient(baseUrl: 'http://test.local/api/v1');
      client.httpDioForTest.httpClientAdapter = adapter;
      repo = BusinessRepository(client);
    });

    test('fetchWallpapers GETs the list', () async {
      adapter.body = '[${_json(_row)}]';
      final list = await repo.fetchWallpapers();
      expect(adapter.last!.method, 'GET');
      expect(adapter.last!.path, endsWith('/seller/wallpapers'));
      expect(list.single.name, 'Gul');
    });

    test('addWallpaper POSTs the file and string fields', () async {
      adapter.body = _json(_row);
      adapter.code = 201;
      await repo.addWallpaper(
        bytes: [1],
        filename: 'a.jpg',
        contentType: 'image/jpeg',
        name: 'Gul',
        priceUzs: 120000,
        widthCm: 106.5,
        totalLengthM: 10,
      );
      expect(adapter.last!.method, 'POST');
      expect(adapter.last!.path, endsWith('/seller/wallpapers'));
      final form = adapter.last!.data as FormData;
      expect(form.files.map((f) => f.key), ['file']);
      expect(Map.fromEntries(form.fields), {
        'name': 'Gul',
        'price_uzs': '120000',
        'width_cm': '106.5',
        'total_length_m': '10.0',
      });
    });

    test('repeat is sent in cm and PATCH zero removes it', () async {
      adapter.body = _json(_row);
      await repo.addWallpaper(bytes: [1], filename: 'a.jpg', contentType: 'image/jpeg',
          name: 'Gul', priceUzs: 120000, widthCm: 106.5, totalLengthM: 10, rapportCm: 64.5);
      expect(Map.fromEntries((adapter.last!.data as FormData).fields)['rapport_cm'], '64.5');
      await repo.updateWallpaper('w1', rapportCm: 0);
      expect(Map.fromEntries((adapter.last!.data as FormData).fields), {'rapport_cm': '0.0'});
    });

    test('updateWallpaper PATCHes only what changed, no file', () async {
      adapter.body = _json(_row);
      await repo.updateWallpaper('w1', priceUzs: 99000);
      expect(adapter.last!.method, 'PATCH');
      expect(adapter.last!.path, endsWith('/seller/wallpapers/w1'));
      final form = adapter.last!.data as FormData;
      expect(form.files, isEmpty);
      expect(Map.fromEntries(form.fields), {'price_uzs': '99000'});
    });

    test('updateWallpaper sends a replacement file', () async {
      adapter.body = _json(_row);
      await repo.updateWallpaper('w1', bytes: [1], filename: 'b.png', contentType: 'image/png');
      final form = adapter.last!.data as FormData;
      expect(form.files.map((f) => f.key), ['file']);
    });

    test('addWallpaper sends brightness only when given', () async {
      adapter.body = _json(_row);
      adapter.code = 201;
      await repo.addWallpaper(
        bytes: [1],
        filename: 'a.jpg',
        contentType: 'image/jpeg',
        name: 'Gul',
        priceUzs: 120000,
        widthCm: 106.5,
        totalLengthM: 10,
        brightness: 1.6,
      );
      final form = adapter.last!.data as FormData;
      expect(Map.fromEntries(form.fields)['brightness'], '1.60');
    });

    test('updateWallpaper can change only the brightness', () async {
      adapter.body = _json(_row);
      await repo.updateWallpaper('w1', brightness: 1.3);
      final form = adapter.last!.data as FormData;
      expect(form.files, isEmpty);
      expect(Map.fromEntries(form.fields), {'brightness': '1.30'});
    });

    test('autoWallpaperBrightness POSTs the picture and reads the value', () async {
      adapter.body = '{"brightness": 1.55}';
      final v = await repo.autoWallpaperBrightness([1, 2, 3]);
      expect(v, 1.55);
      expect(adapter.last!.method, 'POST');
      expect(adapter.last!.path, endsWith('/seller/wallpapers/auto-brightness'));
      final form = adapter.last!.data as FormData;
      expect(form.files.map((f) => f.key), ['image']);
      expect(form.fields, isEmpty);
    });

    test('updateWallpaper can go back to the server suggestion', () async {
      adapter.body = _json(_row);
      await repo.updateWallpaper('w1', brightnessMode: WallpaperBrightnessMode.auto);
      final form = adapter.last!.data as FormData;
      expect(Map.fromEntries(form.fields), {'brightness_mode': 'auto'});
    });

    test('updateWallpaper can mark the current value manual without a value', () async {
      adapter.body = _json(_row);
      await repo.updateWallpaper('w1', brightnessMode: WallpaperBrightnessMode.manual);
      final form = adapter.last!.data as FormData;
      expect(Map.fromEntries(form.fields), {'brightness_mode': 'manual'});
    });

    test('addWallpaper sends brightness_mode with a manual value', () async {
      adapter.body = _json(_row);
      adapter.code = 201;
      await repo.addWallpaper(
        bytes: [1],
        filename: 'a.jpg',
        contentType: 'image/jpeg',
        name: 'Gul',
        priceUzs: 120000,
        widthCm: 106.5,
        totalLengthM: 10,
        brightness: 1.0,
        brightnessMode: WallpaperBrightnessMode.manual,
      );
      final fields = Map.fromEntries((adapter.last!.data as FormData).fields);
      expect(fields['brightness'], '1.00');
      expect(fields['brightness_mode'], 'manual');
    });

    test('autoWallpaperBrightness sends the wallpaper id when editing', () async {
      adapter.body = '{"brightness": 1.2}';
      await repo.autoWallpaperBrightness([1], wallpaperId: 'w1');
      final form = adapter.last!.data as FormData;
      expect(Map.fromEntries(form.fields), {'wallpaper_id': 'w1'});
    });

    test('deleteWallpaper DELETEs', () async {
      adapter.code = 204;
      adapter.body = '';
      await repo.deleteWallpaper('w1');
      expect(adapter.last!.method, 'DELETE');
      expect(adapter.last!.path, endsWith('/seller/wallpapers/w1'));
    });
  });
}

String _json(Map<String, Object?> m) => jsonEncode(m);
