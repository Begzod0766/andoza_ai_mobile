import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:tamir_uy_mobile_flutter/l10n/app_localizations.dart';
import 'package:tamir_uy_mobile_flutter/models/business_profile.dart';
import 'package:tamir_uy_mobile_flutter/models/seller_material.dart';
import 'package:tamir_uy_mobile_flutter/providers/business_provider.dart';
import 'package:tamir_uy_mobile_flutter/repositories/seller_material_repository.dart';
import 'package:tamir_uy_mobile_flutter/screens/business/add_opening_screen.dart';

/// A shop's door or window form (seller catalogue step 2, 2026-12-14): photo, name, size in mm,
/// a door's opening and use or a window's scheme, frame and panes, and the price per piece are
/// required; colour and brand are optional. The Studio offers it on openings of its size.

final _png = base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==');

Future<XFile?> _pick(ImageSource _) async => XFile.fromData(_png, name: 'a.jpg');

class _FakeRepo implements SellerMaterialRepository {
  final added = <Map<String, Object?>>[];
  final updated = <Map<String, Object?>>[];

  SellerMaterial get _row => SellerMaterial(
        id: 'n1',
        category: SellerMaterialCategory.eshik,
        name: 'x',
        priceUzs: 1,
        status: ModerationStatus.pending,
        createdAt: DateTime(2026, 12, 14),
      );

  @override
  Future<SellerMaterial> addOpening({
    required SellerMaterialCategory category,
    required String name,
    required int priceUzs,
    required List<int> bytes,
    required String filename,
    required String contentType,
    Map<String, String> fields = const {},
  }) async {
    added.add({'category': category, 'name': name, 'price': priceUzs, ...fields});
    return _row;
  }

  @override
  Future<SellerMaterial> updateOpening(
    String id, {
    String? name,
    int? priceUzs,
    Map<String, String> fields = const {},
    List<int>? bytes,
    String? filename,
    String? contentType,
  }) async {
    updated.add({'id': id, 'name': name, 'price': priceUzs, ...fields});
    return _row;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<void> _pump(WidgetTester t, _FakeRepo repo, Widget home) async {
  await t.binding.setSurfaceSize(const Size(800, 3000));
  addTearDown(() => t.binding.setSurfaceSize(null));
  final router = GoRouter(routes: [
    GoRoute(path: '/', builder: (_, _) => const Scaffold(body: Text('home'))),
    GoRoute(path: '/form', builder: (_, _) => home),
  ]);
  await t.pumpWidget(ProviderScope(
    overrides: [sellerMaterialRepositoryProvider.overrideWithValue(repo)],
    child: MaterialApp.router(
      routerConfig: router,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('uz'),
    ),
  ));
  await t.pumpAndSettle();
  router.push('/form');
  await t.pumpAndSettle();
}

Finder get _save => find.widgetWithText(FilledButton, 'Saqlash');

Future<void> _tap(WidgetTester t, Finder f) async {
  await t.ensureVisible(f.first);
  await t.tap(f.first);
  await t.pumpAndSettle();
}

Future<void> _fillCommon(WidgetTester t, {String w = '800', String h = '2000'}) async {
  await _tap(t, find.text('Galereyadan'));
  await t.enterText(find.byKey(const ValueKey('openingName')), 'MDF eshik Oq');
  await t.enterText(find.byKey(const ValueKey('openingWidth')), w);
  await t.enterText(find.byKey(const ValueKey('openingHeight')), h);
  await t.enterText(find.byKey(const ValueKey('openingPrice')), '1450000');
  await t.pumpAndSettle();
}

final _approvedDoor = SellerMaterial(
  id: 'd1',
  category: SellerMaterialCategory.eshik,
  name: 'MDF eshik Oq',
  priceUzs: 1450000,
  status: ModerationStatus.approved,
  imageUrl: 'https://x/d.webp',
  widthMm: 800,
  heightMm: 2000,
  doorKind: 'hinged',
  doorUse: 'ichki',
  brand: 'Porta',
  createdAt: DateTime(2026, 12, 14),
);

void main() {
  testWidgets('an empty door names every missing field, the photo first', (t) async {
    final repo = _FakeRepo();
    await _pump(t, repo, const AddOpeningScreen(kind: SellerMaterialCategory.eshik, pickImage: _pick));
    expect(find.text("Eshik qo'shish"), findsOneWidget);
    await _tap(t, _save);
    for (final err in [
      "Rasm qo'shing", 'Nomini kiriting', 'Enini kiriting', "Bo'yini kiriting", 'Ochilishini tanlang',
      'Ichki yoki kirish eshik ekanini tanlang', 'Narxini kiriting',
    ]) {
      expect(find.text(err), findsOneWidget, reason: err);
    }
    expect(repo.added, isEmpty);
  });

  testWidgets('a door is sent with its size, opening, use, brand and colour', (t) async {
    final repo = _FakeRepo();
    await _pump(t, repo, const AddOpeningScreen(kind: SellerMaterialCategory.eshik, pickImage: _pick));
    await _fillCommon(t);
    await _tap(t, find.text("Ko'chma"));
    await _tap(t, find.text('Kirish'));
    await t.enterText(find.byKey(const ValueKey('openingBrand')), ' Porta ');
    await _tap(t, find.byKey(const ValueKey('openingSwatch#FFFFFF')));
    await _tap(t, _save);
    expect(repo.added.single, {
      'category': SellerMaterialCategory.eshik, 'name': 'MDF eshik Oq', 'price': 1450000,
      'width_mm': '800', 'height_mm': '2000', 'door_kind': 'sliding', 'door_use': 'kirish',
      'brand': 'Porta', 'color_hex': '#FFFFFF',
    });
    expect(find.text('home'), findsOneWidget);
  });

  testWidgets('a size outside the bounds is refused', (t) async {
    final repo = _FakeRepo();
    await _pump(t, repo, const AddOpeningScreen(kind: SellerMaterialCategory.eshik, pickImage: _pick));
    await _fillCommon(t, w: '200', h: '1200');
    await _tap(t, find.text('Bir tabaqali'));
    await _tap(t, find.text('Ichki'));
    await _tap(t, _save);
    expect(find.text("300 dan 3000 mm gacha bo'lsin"), findsOneWidget);
    expect(find.text("1500 dan 3000 mm gacha bo'lsin"), findsOneWidget);
    expect(repo.added, isEmpty);
  });

  testWidgets('a window asks its scheme, frame and panes instead', (t) async {
    final repo = _FakeRepo();
    await _pump(t, repo, const AddOpeningScreen(kind: SellerMaterialCategory.deraza, pickImage: _pick));
    expect(find.text("Deraza qo'shish"), findsOneWidget);
    expect(find.text('Ochilishi'), findsNothing);
    await _fillCommon(t, w: '1200', h: '1400');
    await _tap(t, _save);
    for (final err in ['Ochilish sxemasini tanlang', 'Romini tanlang', 'Oyna qavatini tanlang']) {
      expect(find.text(err), findsOneWidget, reason: err);
    }
    await _tap(t, find.text('Burilib-qayriladigan'));
    await _tap(t, find.text('PVX'));
    await _tap(t, find.text('2 qavat'));
    await _tap(t, _save);
    expect(repo.added.single, {
      'category': SellerMaterialCategory.deraza, 'name': 'MDF eshik Oq', 'price': 1450000,
      'width_mm': '1200', 'height_mm': '1400', 'window_opening': 'tilt_turn', 'frame_material': 'pvc',
      'glazing': '2',
    });
  });

  testWidgets('editing an approved door sends only what changed and warns about the review', (t) async {
    final repo = _FakeRepo();
    await _pump(t, repo, AddOpeningScreen(kind: SellerMaterialCategory.eshik, material: _approvedDoor, pickImage: _pick));
    expect(find.text('Eshikni tahrirlash'), findsOneWidget);
    expect(find.text('Galereyadan'), findsNothing);
    await t.enterText(find.byKey(const ValueKey('openingWidth')), '900');
    await t.enterText(find.byKey(const ValueKey('openingBrand')), '');
    await _tap(t, _save);
    await _tap(t, find.widgetWithText(FilledButton, 'Davom etish'));
    expect(repo.updated.single, {'id': 'd1', 'name': null, 'price': null, 'width_mm': '900', 'brand': ''});
  });

  testWidgets('a name-only edit of an approved door needs no review', (t) async {
    final repo = _FakeRepo();
    await _pump(t, repo, AddOpeningScreen(kind: SellerMaterialCategory.eshik, material: _approvedDoor, pickImage: _pick));
    await t.enterText(find.byKey(const ValueKey('openingName')), 'Yangi nom');
    await _tap(t, _save);
    expect(repo.updated.single, {'id': 'd1', 'name': 'Yangi nom', 'price': null});
  });
}
