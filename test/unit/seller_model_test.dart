import 'dart:typed_data';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tamir_uy_mobile_flutter/models/api/catalog.dart';
import 'package:tamir_uy_mobile_flutter/repositories/business_repository.dart';
import 'package:tamir_uy_mobile_flutter/screens/business/furniture_types.dart';
import 'package:tamir_uy_mobile_flutter/services/api_client.dart';
import 'package:tamir_uy_mobile_flutter/utils/seller_model.dart';

import '../support/sample_model.dart';

class _Api implements HttpClientAdapter {
  final calls = <String>[];
  bool extended = false;
  final row = <String, dynamic>{'id': 'm1', 'status': 'pending'};
  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<Uint8List>? body, Future<void>? cancel) async {
    calls.add(options.path);
    Object result = row;
    if (options.path.endsWith('/furniture') && options.method == 'GET' && options.queryParameters['per_page'] == 1) {
      result = {
        'items': [
          {if (extended) 'exact_size': false},
        ],
      };
    } else if (options.method == 'POST') {
      final fields = Map.fromEntries((options.data as FormData).fields);
      row.addAll(fields);
      for (final key in ['footprint_w', 'footprint_d', 'height_cm']) {
        row[key] = double.parse(fields[key]!);
      }
    } else if (options.method == 'PATCH') {
      row.addAll(options.data as Map<String, dynamic>);
    } else {
      result = {
        'items': [row],
      };
    }
    return ResponseBody.fromString(
      jsonEncode(result),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  test('GLB 50 MiB boundary, invalid header, JSON and missing geometry', () {
    expect(maxModelBytes, 52428800);
    expect(validSellerGlb(sampleModel(length: maxModelBytes)), isTrue);
    expect(validSellerGlb(sampleModel(length: maxModelBytes + 1)), isFalse);
    expect(validSellerGlb(sampleModel(length: maxModelBytes + 4)), isFalse);
    for (final b in [
      Uint8List(5),
      sampleModel()..[0] = 0,
      sampleModel()..[4] = 1,
      sampleModel()..[8] = 1,
      sampleModel()..[16] = 0,
      sampleModel(json: 'not json'),
      sampleModel(json: '{"asset":{"version":"2.0"},"meshes":[]}'),
    ]) {
      expect(validSellerGlb(b), isFalse);
    }
  });
  test('server centimetre limits and decimal comma', () {
    expect([2000.0, 61.25, 0.01, 10.5].map(formatModelCm), ['2000', '61.25', '0.01', '10.5']);
    expect(modelSize('2000', '5,25', '1000'), (width: 2000.0, depth: 5.25, height: 1000.0));
    for (final value in [
      '',
      'NaN',
      'Infinity',
      '-5',
      '0',
      '2000.01',
      '1e3',
      '0.001',
      '1,234',
      '2.010',
      '20.999',
      '1.2.3',
    ]) {
      expect(modelSize(value, '1', '1'), isNull);
    }
    expect(modelSize('0,01', '.01', '0.01'), isNotNull);
    expect(modelSize('2', '3', '1000.1'), isNull);
  });
  test('seller submit, edit, reread and catalog retain exact size and category', () async {
    final api = _Api();
    final client = ApiClient(baseUrl: 'http://test.local/api/v1', appVersion: () async => '1.0.0');
    client.httpDioForTest.httpClientAdapter = api;
    final repo = BusinessRepository(client);
    Future<void> save(String code) async {
      await repo.createProduct(
        glb: sampleModel(),
        size: (width: 60.5, depth: 58.25, height: 85.0),
        name: 'Kir yuvish mashinasi',
        category: code,
        placement: placementFor(code, 'Kir yuvish mashinasi'),
      );
    }

    {
      await expectLater(save('unrecognized'), throwsA(isA<UnsupportedModelCategory>()));
      expect(api.calls, isEmpty);
      await expectLater(save('maishiy_texnika'), throwsA(isA<UnsupportedModelCategory>()));
      expect(api.calls.single, endsWith('/furniture'));
    }
    api.extended = true;
    for (final code in extraFurnitureTypes) {
      await save(code);
      expect(api.row['placement'], code == 'parda' ? 'devor' : 'pol');
      final item = (await repo.fetchProducts()).single;
      expect(item.category, code);
      expect([item.footprintW, item.footprintD, item.heightCm], [60.5, 58.25, 85]);
      await repo.updateProduct('m1', size: (width: 61.25, depth: 60.0, height: 90.0));
      final saved = (await repo.fetchProducts()).single;
      expect([saved.footprintW, saved.footprintD, saved.heightCm], [61.25, 60, 90]);
      expect(Furniture.fromJson(api.row).exactSize, isFalse);
      final f = Furniture.fromJson({...api.row, 'exact_size': true});
      expect(f.exactSize, isTrue);
      expect([f.category, f.footprintW, f.footprintD, f.heightCm], [code, 61.25, 60, 90]);
    }
  });
}
