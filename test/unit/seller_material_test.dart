import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tamir_uy_mobile_flutter/models/business_profile.dart';
import 'package:tamir_uy_mobile_flutter/models/seller_material.dart';
import 'package:tamir_uy_mobile_flutter/providers/business_provider.dart';
import 'package:tamir_uy_mobile_flutter/repositories/seller_material_repository.dart';
import 'package:tamir_uy_mobile_flutter/services/api_client.dart';

const _tile = {
  'id': 't1', 'category': 'plitka', 'name': 'Kafel Oq', 'price_uzs': 150000,
  'image_url': 'https://x/t.webp', 'status': 'pending', 'moderation_note': null,
  'finish': 'matte', 'tile_w_mm': 300, 'tile_h_mm': 600, 'surface': 'both',
  'thickness_mm': null, 'created_at': '2026-12-12T10:00:00Z',
};

class _Adapter implements HttpClientAdapter {
  RequestOptions? last;
  int status = 200;
  Object body = _tile;

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async {
    last = options;
    return ResponseBody.fromString(jsonEncode(body), status, headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    });
  }

  @override
  void close({bool force = false}) {}
}

class _FailingRepo implements SellerMaterialRepository {
  _FailingRepo(this.error);
  final Object error;

  @override
  Future<List<SellerMaterial>> list() async => throw error;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('a tile reads its finish, size and surface', () {
    final m = SellerMaterial.fromJson(_tile);
    expect(m.category, SellerMaterialCategory.plitka);
    expect((m.finish, m.tileWMm, m.tileHMm, m.surface), ('matte', 300, 600, 'both'));
    expect(m.status, ModerationStatus.pending);
    expect(m.priceUzs, 150000);
  });

  test('a laminate has no tile fields and may have a thickness', () {
    final m = SellerMaterial.fromJson({
      ..._tile, 'category': 'laminat', 'finish': null, 'tile_w_mm': null, 'tile_h_mm': null,
      'surface': null, 'thickness_mm': 8, 'status': 'approved',
    });
    expect(m.category, SellerMaterialCategory.laminat);
    expect(m.finish, isNull);
    expect(m.thicknessMm, 8);
    expect(m.status, ModerationStatus.approved);
  });

  test('a board reads the floor size its photo shows', () {
    final m = SellerMaterial.fromJson({
      ..._tile, 'category': 'parket', 'finish': null, 'tile_w_mm': null, 'tile_h_mm': null,
      'surface': null, 'face_w_mm': 1200, 'face_h_mm': 800, 'status': 'approved',
    });
    expect((m.faceWMm, m.faceHMm), (1200, 800));
  });

  test('add sends a board\'s face size as face_w_mm / face_h_mm', () async {
    final adapter = _Adapter();
    final client = ApiClient(baseUrl: 'http://test.local/api/v1');
    client.httpDioForTest.httpClientAdapter = adapter;
    await SellerMaterialRepository(client).add(
      bytes: [1], filename: 'p.jpg', contentType: 'image/jpeg',
      category: SellerMaterialCategory.parket, name: 'Parket Dub', priceUzs: 189000,
      thicknessMm: 14, faceWMm: 1200, faceHMm: 800,
    );
    final fields = Map.fromEntries((adapter.last!.data as FormData).fields);
    expect(fields['face_w_mm'], '1200');
    expect(fields['face_h_mm'], '800');
    expect(fields['thickness_mm'], '14');
  });

  test('add sends the tile fields as form fields', () async {
    final adapter = _Adapter();
    final client = ApiClient(baseUrl: 'http://test.local/api/v1');
    client.httpDioForTest.httpClientAdapter = adapter;
    await SellerMaterialRepository(client).add(
      bytes: [1], filename: 'p.jpg', contentType: 'image/jpeg',
      category: SellerMaterialCategory.plitka, name: 'Kafel Oq', priceUzs: 150000,
      finish: 'matte', tileWMm: 300, tileHMm: 600, surface: 'both',
    );
    expect(adapter.last!.path, endsWith('/seller/materials'));
    final form = adapter.last!.data as FormData;
    final fields = Map.fromEntries(form.fields);
    expect(fields, {
      'category': 'plitka', 'name': 'Kafel Oq', 'price_uzs': '150000',
      'finish': 'matte', 'tile_w_mm': '300', 'tile_h_mm': '600', 'surface': 'both',
    });
    expect(form.files.single.key, 'file');
  });

  test('a paint reads its colour, can, coverage and brand (2026-12-14)', () {
    final m = SellerMaterial.fromJson({
      ..._tile, 'category': 'boyoq', 'unit': 'dona', 'price_uzs': 99000, 'image_url': null,
      'finish': 'satin', 'tile_w_mm': null, 'tile_h_mm': null, 'surface': null,
      'color_hex': '#F5F0E8', 'pack_qty': 2.5, 'pack_unit': 'litr', 'coverage_m2': 10, 'brand': 'Polisan',
    });
    expect(m.category, SellerMaterialCategory.boyoq);
    expect(m.isPaint, isTrue);
    expect(m.isTile, isFalse);
    expect((m.colorHex, m.packQty, m.packUnit, m.coverageM2, m.brand), ('#F5F0E8', 2.5, 'litr', 10.0, 'Polisan'));
    expect(sellerMaterialRoute(m), '/business/add-paint');
    expect(sellerMaterialRoute(SellerMaterial.fromJson(_tile)), '/business/add-tile');
  });

  test('addPaint sends the paint fields, with no file when there is no photo', () async {
    final adapter = _Adapter();
    final client = ApiClient(baseUrl: 'http://test.local/api/v1');
    client.httpDioForTest.httpClientAdapter = adapter;
    await SellerMaterialRepository(client).addPaint(
      name: 'Interyer oq', priceUzs: 99000, colorHex: '#F5F0E8', finish: 'matte',
      packQty: 2.5, packUnit: 'litr', brand: 'Polisan',
    );
    final form = adapter.last!.data as FormData;
    expect(Map.fromEntries(form.fields), {
      'category': 'boyoq', 'name': 'Interyer oq', 'price_uzs': '99000', 'color_hex': '#F5F0E8',
      'finish': 'matte', 'pack_qty': '2.5', 'pack_unit': 'litr', 'brand': 'Polisan',
    });
    expect(form.files, isEmpty);
  });

  test('addPaint sends a photo and a kg coverage when given', () async {
    final adapter = _Adapter();
    final client = ApiClient(baseUrl: 'http://test.local/api/v1');
    client.httpDioForTest.httpClientAdapter = adapter;
    await SellerMaterialRepository(client).addPaint(
      name: 'Fasad', priceUzs: 180000, colorHex: '#FFFFFF', finish: 'matte', packQty: 14,
      packUnit: 'kg', coverageM2: 6, bytes: [1], filename: 'p.jpg', contentType: 'image/jpeg',
    );
    final form = adapter.last!.data as FormData;
    final fields = Map.fromEntries(form.fields);
    expect((fields['pack_qty'], fields['pack_unit'], fields['coverage_m2']), ('14', 'kg', '6'));
    expect(fields.containsKey('brand'), isFalse);
    expect(form.files.single.key, 'file');
  });

  test('updatePaint sends an empty brand to clear it', () async {
    final adapter = _Adapter();
    final client = ApiClient(baseUrl: 'http://test.local/api/v1');
    client.httpDioForTest.httpClientAdapter = adapter;
    await SellerMaterialRepository(client).updatePaint('p1', brand: '', colorHex: '#112233');
    expect(adapter.last!.method, 'PATCH');
    expect(Map.fromEntries((adapter.last!.data as FormData).fields), {'color_hex': '#112233', 'brand': ''});
  });

  test('a door and a window read their size and kind, and edit in their own form (2026-12-14)', () {
    final door = SellerMaterial.fromJson({
      ..._tile, 'category': 'eshik', 'unit': 'dona', 'finish': null, 'tile_w_mm': null, 'tile_h_mm': null,
      'surface': null, 'width_mm': 800, 'height_mm': 2000, 'door_kind': 'sliding', 'door_use': 'kirish',
      'color_hex': '#F2EFE8', 'brand': 'Porta',
    });
    expect(door.category, SellerMaterialCategory.eshik);
    expect((door.widthMm, door.heightMm, door.doorKind, door.doorUse), (800, 2000, 'sliding', 'kirish'));
    expect(door.isOpening, isTrue);
    expect(sellerMaterialRoute(door), '/business/add-door');
    final win = SellerMaterial.fromJson({
      ..._tile, 'category': 'deraza', 'width_mm': 1200, 'height_mm': 1400, 'window_opening': 'tilt_turn',
      'frame_material': 'pvc', 'glazing': 2,
    });
    expect(win.category, SellerMaterialCategory.deraza);
    expect((win.windowOpening, win.frameMaterial, win.glazing), ('tilt_turn', 'pvc', 2));
    expect(sellerMaterialRoute(win), '/business/add-window');
    expect(SellerMaterial.fromJson(_tile).isOpening, isFalse);
  });

  test('addOpening sends the category, photo and the door fields', () async {
    final adapter = _Adapter();
    final client = ApiClient(baseUrl: 'http://test.local/api/v1');
    client.httpDioForTest.httpClientAdapter = adapter;
    await SellerMaterialRepository(client).addOpening(
      category: SellerMaterialCategory.eshik, name: 'MDF eshik', priceUzs: 1450000,
      bytes: [1], filename: 'd.jpg', contentType: 'image/jpeg',
      fields: {'width_mm': '800', 'height_mm': '2000', 'door_kind': 'hinged', 'door_use': 'ichki'},
    );
    final form = adapter.last!.data as FormData;
    expect(Map.fromEntries(form.fields), {
      'category': 'eshik', 'name': 'MDF eshik', 'price_uzs': '1450000', 'width_mm': '800',
      'height_mm': '2000', 'door_kind': 'hinged', 'door_use': 'ichki',
    });
    expect(form.files.single.key, 'file');
  });

  test('updateOpening sends only what changed', () async {
    final adapter = _Adapter();
    final client = ApiClient(baseUrl: 'http://test.local/api/v1');
    client.httpDioForTest.httpClientAdapter = adapter;
    await SellerMaterialRepository(client).updateOpening('d1', priceUzs: 1500000, fields: {'brand': ''});
    expect(adapter.last!.method, 'PATCH');
    expect(Map.fromEntries((adapter.last!.data as FormData).fields), {'price_uzs': '1500000', 'brand': ''});
    expect((adapter.last!.data as FormData).files, isEmpty);
  });

  test('ceiling materials parse by their server name and edit in the ceiling form (2026-12-14)', () {
    const names = {
      'natyajnoy': SellerMaterialCategory.natyajnoy,
      'gipsokarton': SellerMaterialCategory.gipsokarton,
      'profil': SellerMaterialCategory.profil,
      'led_lenta': SellerMaterialCategory.ledLenta,
      'galtel': SellerMaterialCategory.galtel,
    };
    for (final MapEntry(key: raw, value: kind) in names.entries) {
      final m = SellerMaterial.fromJson({..._tile, 'category': raw, 'pack_qty': 3, 'pack_unit': 'm'});
      expect(m.category, kind);
      expect(kind.apiName, raw);
      expect(m.isCeiling, isTrue);
      expect(sellerMaterialRoute(m), '/business/add-ceiling/$raw');
    }
    expect(SellerMaterial.fromJson(_tile).isCeiling, isFalse);
  });

  test('addCeiling sends the server category name, with or without a photo', () async {
    final adapter = _Adapter();
    final client = ApiClient(baseUrl: 'http://test.local/api/v1');
    client.httpDioForTest.httpClientAdapter = adapter;
    await SellerMaterialRepository(client).addCeiling(
      category: SellerMaterialCategory.ledLenta, name: 'LED', priceUzs: 230000, fields: {'pack_qty': '5'},
    );
    final form = adapter.last!.data as FormData;
    expect(Map.fromEntries(form.fields), {'category': 'led_lenta', 'name': 'LED', 'price_uzs': '230000', 'pack_qty': '5'});
    expect(form.files, isEmpty);
  });

  test('electrical products parse with their variant, section and modules (2026-12-14)', () {
    for (final raw in ['rozetka', 'vyklyuchatel', 'kabel', 'shchit', 'chiroq']) {
      final m = SellerMaterial.fromJson({..._tile, 'category': raw});
      expect(m.category.apiName, raw);
      expect(m.isElectrical, isTrue);
      expect(m.isCeiling, isFalse);
      expect(sellerMaterialRoute(m), '/business/add-electrical/$raw');
    }
    final cable = SellerMaterial.fromJson({..._tile, 'category': 'kabel', 'smeta_key': 'kabel_kuch', 'cable_mm2': 6});
    expect((cable.smetaKey, cable.cableMm2), ('kabel_kuch', 6.0));
    final panel = SellerMaterial.fromJson({..._tile, 'category': 'shchit', 'smeta_key': 'shchit', 'panel_modules': 12});
    expect(panel.panelModules, 12);
    expect(SellerMaterial.fromJson(_tile).isElectrical, isFalse);
  });

  test('addElectrical sends the variant as smeta_key', () async {
    final adapter = _Adapter();
    final client = ApiClient(baseUrl: 'http://test.local/api/v1');
    client.httpDioForTest.httpClientAdapter = adapter;
    await SellerMaterialRepository(client).addElectrical(
      category: SellerMaterialCategory.chiroq, name: 'Loft', priceUzs: 320000, fields: {'smeta_key': 'light:pendant'},
    );
    final form = adapter.last!.data as FormData;
    expect(Map.fromEntries(form.fields),
        {'category': 'chiroq', 'name': 'Loft', 'price_uzs': '320000', 'smeta_key': 'light:pendant'});
  });

  test('a backend without the endpoint yet gives an empty list, not an error', () async {
    final c = ProviderContainer(overrides: [
      sellerMaterialRepositoryProvider.overrideWithValue(_FailingRepo(ApiException(message: 'nf', statusCode: 404))),
    ]);
    addTearDown(c.dispose);
    expect(await c.read(shopMaterialsProvider.future), isEmpty);
  });

  test('other errors still surface', () async {
    final c = ProviderContainer(overrides: [
      sellerMaterialRepositoryProvider.overrideWithValue(_FailingRepo(ApiException(message: 'x', statusCode: 500))),
    ]);
    addTearDown(c.dispose);
    await expectLater(c.read(shopMaterialsProvider.future), throwsA(isA<ApiException>()));
  });
}
