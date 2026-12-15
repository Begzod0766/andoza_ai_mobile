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
import 'package:tamir_uy_mobile_flutter/screens/business/add_paint_screen.dart';

/// A shop's wall paint form (seller catalogue step 1, 2026-12-14): the photo is optional;
/// colour, finish, can size and price are required; a kg can needs its coverage.

final _png = base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==');

Future<XFile?> _pick(ImageSource _) async => XFile.fromData(_png, name: 'a.jpg');

class _FakeRepo implements SellerMaterialRepository {
  final added = <Map<String, Object?>>[];
  final updated = <Map<String, Object?>>[];

  SellerMaterial get _row => SellerMaterial(
        id: 'n1',
        category: SellerMaterialCategory.boyoq,
        name: 'x',
        priceUzs: 1,
        status: ModerationStatus.pending,
        createdAt: DateTime(2026, 12, 14),
      );

  @override
  Future<SellerMaterial> addPaint({
    required String name,
    required int priceUzs,
    required String colorHex,
    required String finish,
    required double packQty,
    required String packUnit,
    double? coverageM2,
    String? brand,
    List<int>? bytes,
    String? filename,
    String? contentType,
  }) async {
    added.add({
      'name': name, 'price': priceUzs, 'color': colorHex, 'finish': finish, 'pack': packQty,
      'unit': packUnit, 'coverage': coverageM2, 'brand': brand, 'photo': bytes != null,
    });
    return _row;
  }

  @override
  Future<SellerMaterial> updatePaint(
    String id, {
    String? name,
    int? priceUzs,
    String? colorHex,
    String? finish,
    double? packQty,
    String? packUnit,
    double? coverageM2,
    bool clearCoverage = false,
    String? brand,
    List<int>? bytes,
    String? filename,
    String? contentType,
  }) async {
    updated.add({'id': id, 'name': name, 'price': priceUzs, 'color': colorHex, 'brand': brand});
    return _row;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<void> _pump(WidgetTester t, _FakeRepo repo, Widget home) async {
  await t.binding.setSurfaceSize(const Size(800, 2600));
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

Future<void> _fill(WidgetTester t, {String pack = '2.5', String price = '99000'}) async {
  await t.enterText(find.byKey(const ValueKey('paintName')), 'Interyer oq');
  await _tap(t, find.byKey(const ValueKey('paintSwatch#FFFFFF')));
  await _tap(t, find.text('Yarim mat'));
  await t.enterText(find.byKey(const ValueKey('paintPack')), pack);
  await t.enterText(find.byKey(const ValueKey('paintPrice')), price);
  await t.pumpAndSettle();
}

final _approved = SellerMaterial(
  id: 'p1',
  category: SellerMaterialCategory.boyoq,
  name: 'Interyer oq',
  priceUzs: 99000,
  status: ModerationStatus.approved,
  finish: 'matte',
  colorHex: '#F5F0E8',
  packQty: 2.5,
  packUnit: 'litr',
  brand: 'Polisan',
  createdAt: DateTime(2026, 12, 14),
);

void main() {
  testWidgets('an enamel name (emal, эмаль, ПФ-115) gets a note that the Studio wall list hides it', (t) async {
    final repo = _FakeRepo();
    await _pump(t, repo, const AddPaintScreen(pickImage: _pick));
    final note = find.byKey(const ValueKey('paintEnamelNote'));
    await t.enterText(find.byKey(const ValueKey('paintName')), 'Polisan Ultra Mat');
    await t.pumpAndSettle();
    expect(note, findsNothing);
    for (final name in ['Emal oq', 'ЭМАЛЬ ПФ белая', 'Krasitel ПФ-115', 'Alkyd enamel']) {
      await t.enterText(find.byKey(const ValueKey('paintName')), name);
      await t.pumpAndSettle();
      expect(note, findsOneWidget, reason: name);
    }
    expect(enamelName.hasMatch('pf 115'), isTrue);
  });

  testWidgets('an empty submit names every missing field, but not the photo', (t) async {
    final repo = _FakeRepo();
    await _pump(t, repo, const AddPaintScreen(pickImage: _pick));
    await _tap(t, _save);
    for (final err in ['Nomini kiriting', 'Rangini tanlang', 'Yuzasini tanlang', 'Banka hajmini kiriting', 'Narxini kiriting']) {
      expect(find.text(err), findsOneWidget, reason: err);
    }
    expect(find.text("Rasm qo'shing"), findsNothing);
    expect(repo.added, isEmpty);
  });

  testWidgets('a paint without a photo is sent with its colour, finish, can and brand', (t) async {
    final repo = _FakeRepo();
    await _pump(t, repo, const AddPaintScreen(pickImage: _pick));
    await _fill(t);
    await t.enterText(find.byKey(const ValueKey('paintBrand')), ' Polisan ');
    await _tap(t, _save);
    expect(repo.added.single, {
      'name': 'Interyer oq', 'price': 99000, 'color': '#FFFFFF', 'finish': 'satin', 'pack': 2.5,
      'unit': 'litr', 'coverage': null, 'brand': 'Polisan', 'photo': false,
    });
    expect(find.text('home'), findsOneWidget);
  });

  testWidgets('a typed colour code is used, and a bad one is refused', (t) async {
    final repo = _FakeRepo();
    await _pump(t, repo, const AddPaintScreen(pickImage: _pick));
    await _fill(t);
    await t.enterText(find.byKey(const ValueKey('paintHex')), '#12ab3');
    await _tap(t, _save);
    expect(find.text(_hexRule), findsOneWidget);
    expect(repo.added, isEmpty);
    await t.enterText(find.byKey(const ValueKey('paintHex')), '12ab34');
    await _tap(t, _save);
    expect(repo.added.single['color'], '#12AB34');
  });

  testWidgets('a non-hex character is kept and refused visibly, not dropped', (t) async {
    final repo = _FakeRepo();
    await _pump(t, repo, const AddPaintScreen(pickImage: _pick));
    await _fill(t);
    // The rule is on screen before anything is typed.
    expect(find.text('6 belgi: 0–9 va A–F'), findsOneWidget);
    await t.enterText(find.byKey(const ValueKey('paintHex')), '#F5F0EG');
    await t.pumpAndSettle();
    expect(t.widget<TextField>(find.byKey(const ValueKey('paintHex'))).controller!.text, '#F5F0EG');
    expect(find.text(_hexRule), findsOneWidget);
    await _tap(t, _save);
    expect(repo.added, isEmpty);
  });

  testWidgets('a kg can needs its coverage, then sends it', (t) async {
    final repo = _FakeRepo();
    await _pump(t, repo, const AddPaintScreen(pickImage: _pick));
    await _fill(t, pack: '14', price: '180000');
    await _tap(t, find.text('kg'));
    await _tap(t, _save);
    expect(find.text("Kg bankada 1 kg necha m² bo'yashini kiriting"), findsOneWidget);
    expect(repo.added, isEmpty);
    await t.enterText(find.byKey(const ValueKey('paintCoverage')), '6');
    await _tap(t, _save);
    expect(repo.added.single, containsPair('unit', 'kg'));
    expect(repo.added.single, containsPair('coverage', 6.0));
  });

  testWidgets('can size and coverage bounds are checked', (t) async {
    final repo = _FakeRepo();
    await _pump(t, repo, const AddPaintScreen(pickImage: _pick));
    await _fill(t, pack: '500');
    await t.enterText(find.byKey(const ValueKey('paintCoverage')), '40');
    await _tap(t, _save);
    expect(find.text("0.1 dan 100 gacha bo'lsin"), findsOneWidget);
    expect(find.text("1 dan 30 m² gacha bo'lsin"), findsOneWidget);
    expect(repo.added, isEmpty);
  });

  testWidgets('a picked photo goes with the paint', (t) async {
    final repo = _FakeRepo();
    await _pump(t, repo, const AddPaintScreen(pickImage: _pick));
    await _tap(t, find.text('Galereyadan'));
    await _fill(t);
    await _tap(t, _save);
    expect(repo.added.single['photo'], isTrue);
  });

  testWidgets('a colour change on an approved paint asks first, then sends only the change', (t) async {
    final repo = _FakeRepo();
    await _pump(t, repo, AddPaintScreen(pickImage: _pick, material: _approved));
    expect(find.text("Bo'yoqni tahrirlash"), findsOneWidget);
    await _tap(t, find.byKey(const ValueKey('paintSwatch#FFFFFF')));
    await _tap(t, _save);
    expect(find.text("Narx yoki xususiyat o'zgarsa, mahsulot qayta tekshiruvga tushadi"), findsOneWidget);
    await _tap(t, find.text('Davom etish'));
    expect(repo.updated.single, {'id': 'p1', 'name': null, 'price': null, 'color': '#FFFFFF', 'brand': null});
  });

  testWidgets('a name-only edit on an approved paint does not ask', (t) async {
    final repo = _FakeRepo();
    await _pump(t, repo, AddPaintScreen(pickImage: _pick, material: _approved));
    await t.enterText(find.byKey(const ValueKey('paintName')), 'Yangi nom');
    await _tap(t, _save);
    expect(repo.updated.single['name'], 'Yangi nom');
  });

  testWidgets('a cleared brand is sent empty', (t) async {
    final repo = _FakeRepo();
    await _pump(t, repo, AddPaintScreen(pickImage: _pick, material: _approved));
    await t.enterText(find.byKey(const ValueKey('paintBrand')), '');
    await _tap(t, _save);
    expect(repo.updated.single['brand'], '');
  });
}

const _hexRule = "Faqat 0–9 va A–F, #RRGGBB ko'rinishida, masalan #F5F0E8";
