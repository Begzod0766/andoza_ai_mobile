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
import 'package:tamir_uy_mobile_flutter/screens/business/add_ceiling_screen.dart';

/// A shop's ceiling materials (seller catalogue step 3, 2026-12-14): a stretch film per m² with
/// its finish and colour, a gypsum board by the sheet with its size, a profile, LED strip or
/// cornice by the piece with its length (a cornice may have a colour). The photo is optional.

final _png = base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==');

Future<XFile?> _pick(ImageSource _) async => XFile.fromData(_png, name: 'a.jpg');

class _FakeRepo implements SellerMaterialRepository {
  final added = <Map<String, Object?>>[];
  final updated = <Map<String, Object?>>[];

  SellerMaterial get _row => SellerMaterial(
        id: 'n1',
        category: SellerMaterialCategory.profil,
        name: 'x',
        priceUzs: 1,
        status: ModerationStatus.pending,
        createdAt: DateTime(2026, 12, 14),
      );

  @override
  Future<SellerMaterial> addCeiling({
    required SellerMaterialCategory category,
    required String name,
    required int priceUzs,
    Map<String, String> fields = const {},
    List<int>? bytes,
    String? filename,
    String? contentType,
  }) async {
    added.add({'category': category, 'name': name, 'price': priceUzs, 'photo': bytes != null, ...fields});
    return _row;
  }

  @override
  Future<SellerMaterial> updateCeiling(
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

Future<void> _fill(WidgetTester t, {String name = 'Mahsulot', String price = '38000'}) async {
  await t.enterText(find.byKey(const ValueKey('ceilingName')), name);
  await t.enterText(find.byKey(const ValueKey('ceilingPrice')), price);
  await t.pumpAndSettle();
}

AddCeilingScreen _screen(SellerMaterialCategory kind, [SellerMaterial? m]) =>
    AddCeilingScreen(kind: kind, material: m, pickImage: _pick);

void main() {
  testWidgets('a film needs its finish and colour, and is priced per m²', (t) async {
    final repo = _FakeRepo();
    await _pump(t, repo, _screen(SellerMaterialCategory.natyajnoy));
    expect(find.text("Natyajnoy plyonka qo'shish"), findsOneWidget);
    expect(find.text("Narxi, so'm/m²"), findsOneWidget);
    await _fill(t, name: 'MSD Premium');
    await _tap(t, _save);
    expect(find.text('Yuzasini tanlang'), findsOneWidget);
    expect(find.text('Rangini tanlang'), findsOneWidget);
    expect(repo.added, isEmpty);
    await _tap(t, find.text('Yaltiroq'));
    await _tap(t, find.byKey(const ValueKey('ceilingSwatch#FFFFFF')));
    await t.enterText(find.byKey(const ValueKey('ceilingBrand')), ' MSD ');
    await _tap(t, _save);
    expect(repo.added.single, {
      'category': SellerMaterialCategory.natyajnoy, 'name': 'MSD Premium', 'price': 38000, 'photo': false,
      'finish': 'glossy', 'color_hex': '#FFFFFF', 'brand': 'MSD',
    });
    expect(find.text('home'), findsOneWidget);
  });

  testWidgets('a board is sold by the sheet with its size; thickness is optional', (t) async {
    final repo = _FakeRepo();
    await _pump(t, repo, _screen(SellerMaterialCategory.gipsokarton));
    expect(find.text("Narxi, so'm/list"), findsOneWidget);
    await _fill(t, name: 'Knauf GKL', price: '96000');
    await _tap(t, _save);
    expect(find.text('Enini kiriting'), findsOneWidget);
    await t.enterText(find.byKey(const ValueKey('ceilingWidth')), '1200');
    await t.enterText(find.byKey(const ValueKey('ceilingHeight')), '2500');
    await t.enterText(find.byKey(const ValueKey('ceilingThickness')), '12,5');
    await _tap(t, _save);
    expect(repo.added.single, {
      'category': SellerMaterialCategory.gipsokarton, 'name': 'Knauf GKL', 'price': 96000, 'photo': false,
      'width_mm': '1200', 'height_mm': '2500', 'thickness_mm': '12.5',
    });
  });

  testWidgets('a board size outside the bounds is refused', (t) async {
    final repo = _FakeRepo();
    await _pump(t, repo, _screen(SellerMaterialCategory.gipsokarton));
    await _fill(t);
    await t.enterText(find.byKey(const ValueKey('ceilingWidth')), '400');
    await t.enterText(find.byKey(const ValueKey('ceilingHeight')), '2500');
    await _tap(t, _save);
    expect(find.text("500 dan 1500 mm gacha bo'lsin"), findsOneWidget);
    expect(repo.added, isEmpty);
  });

  testWidgets('a profile is a piece with its length, a photo may be added', (t) async {
    final repo = _FakeRepo();
    await _pump(t, repo, _screen(SellerMaterialCategory.profil));
    expect(find.text("Narxi, so'm/dona"), findsOneWidget);
    expect(find.byKey(const ValueKey('ceilingHex')), findsNothing);
    await _fill(t, name: 'CD 60', price: '31000');
    await _tap(t, _save);
    expect(find.text('Uzunligini kiriting'), findsOneWidget);
    await t.enterText(find.byKey(const ValueKey('ceilingLength')), '7');
    await _tap(t, _save);
    expect(find.text("0.5 dan 6 m gacha bo'lsin"), findsOneWidget);
    await t.enterText(find.byKey(const ValueKey('ceilingLength')), '3');
    await _tap(t, find.text('Galereyadan'));
    await _tap(t, _save);
    expect(repo.added.single, {
      'category': SellerMaterialCategory.profil, 'name': 'CD 60', 'price': 31000, 'photo': true, 'pack_qty': '3',
    });
  });

  testWidgets('the trash badge takes a photo picked by mistake away (2026-12-17)', (t) async {
    final repo = _FakeRepo();
    await _pump(t, repo, _screen(SellerMaterialCategory.profil));
    expect(find.byTooltip("O'chirish"), findsNothing);
    await _tap(t, find.text('Galereyadan'));
    expect(find.byTooltip("O'chirish"), findsOneWidget);
    await _tap(t, find.byTooltip("O'chirish"));
    expect(find.byTooltip("O'chirish"), findsNothing);
    await _fill(t, name: 'CD 60', price: '31000');
    await t.enterText(find.byKey(const ValueKey('ceilingLength')), '3');
    await _tap(t, _save);
    expect(repo.added.single['photo'], false);
  });

  testWidgets('a cornice may have a colour', (t) async {
    final repo = _FakeRepo();
    await _pump(t, repo, _screen(SellerMaterialCategory.galtel));
    await _fill(t, name: 'P-50', price: '11000');
    await t.enterText(find.byKey(const ValueKey('ceilingLength')), '2');
    await t.enterText(find.byKey(const ValueKey('ceilingHex')), 'f5f5f0');
    await _tap(t, _save);
    expect(repo.added.single, {
      'category': SellerMaterialCategory.galtel, 'name': 'P-50', 'price': 11000, 'photo': false,
      'pack_qty': '2', 'color_hex': '#F5F5F0',
    });
  });

  testWidgets('an LED strip roll up to 100 m', (t) async {
    final repo = _FakeRepo();
    await _pump(t, repo, _screen(SellerMaterialCategory.ledLenta));
    expect(find.text("LED lenta qo'shish"), findsOneWidget);
    await _fill(t, name: 'LED 12V', price: '230000');
    await t.enterText(find.byKey(const ValueKey('ceilingLength')), '5');
    await _tap(t, _save);
    expect(repo.added.single['pack_qty'], '5');
    expect(repo.added.single['category'], SellerMaterialCategory.ledLenta);
  });

  testWidgets('editing an approved film sends only what changed and warns about the review', (t) async {
    final repo = _FakeRepo();
    final film = SellerMaterial(
      id: 'f1', category: SellerMaterialCategory.natyajnoy, name: 'MSD', priceUzs: 38000,
      status: ModerationStatus.approved, finish: 'matte', colorHex: '#FFFFFF', createdAt: DateTime(2026, 12, 14),
    );
    await _pump(t, repo, _screen(SellerMaterialCategory.natyajnoy, film));
    expect(find.text('Natyajnoy plyonkani tahrirlash'), findsOneWidget);
    expect(find.text("Narxi, so'm/m²"), findsOneWidget);
    await _tap(t, find.text('Yaltiroq'));
    await _tap(t, _save);
    await _tap(t, find.widgetWithText(FilledButton, 'Davom etish'));
    expect(repo.updated.single, {'id': 'f1', 'name': null, 'price': null, 'finish': 'glossy'});
  });

  testWidgets('a brand-only edit of an approved profile needs no review', (t) async {
    final repo = _FakeRepo();
    final profile = SellerMaterial(
      id: 'p1', category: SellerMaterialCategory.profil, name: 'CD', priceUzs: 31000,
      status: ModerationStatus.approved, packQty: 3, packUnit: 'm', createdAt: DateTime(2026, 12, 14),
    );
    await _pump(t, repo, _screen(SellerMaterialCategory.profil, profile));
    await t.enterText(find.byKey(const ValueKey('ceilingBrand')), 'Knauf');
    await _tap(t, _save);
    expect(find.text('Davom etish'), findsNothing);
    expect(repo.updated.single, {'id': 'p1', 'name': null, 'price': null, 'brand': 'Knauf'});
  });
}
