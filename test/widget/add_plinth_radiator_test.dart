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
import 'package:tamir_uy_mobile_flutter/screens/business/add_plinth_radiator_screen.dart';
import 'package:tamir_uy_mobile_flutter/screens/business/shop_products_screen.dart';

/// A shop's skirting boards and radiators (seller catalogue step 6, 2026-12-14): a plinth with its
/// material, height × thickness, a piece's length and a colour; a radiator with its material and
/// either its sections (aluminium, bimetal) or its size (a steel panel), heat output optional.

Future<XFile?> _noPick(ImageSource _) async => null;

class _FakeRepo implements SellerMaterialRepository {
  final added = <Map<String, Object?>>[];
  final updated = <Map<String, Object?>>[];

  SellerMaterial get _row => SellerMaterial(
        id: 'n1',
        category: SellerMaterialCategory.plintus,
        name: 'x',
        priceUzs: 1,
        status: ModerationStatus.pending,
        createdAt: DateTime(2026, 12, 14),
      );

  @override
  Future<SellerMaterial> addPlinthRadiator({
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
  Future<SellerMaterial> updatePlinthRadiator(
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

Future<void> _enter(WidgetTester t, String key, String text) async {
  await t.ensureVisible(find.byKey(ValueKey(key)));
  await t.enterText(find.byKey(ValueKey(key)), text);
  await t.pumpAndSettle();
}

AddPlinthRadiatorScreen _screen(SellerMaterialCategory kind, [SellerMaterial? m]) =>
    AddPlinthRadiatorScreen(kind: kind, material: m, pickImage: _noPick);

void main() {
  testWidgets('a plinth needs its material, height, thickness and length; colour optional', (t) async {
    final repo = _FakeRepo();
    await _pump(t, repo, _screen(SellerMaterialCategory.plintus));
    expect(find.text("Plintus qo'shish"), findsOneWidget);
    expect(find.text("Narxi, so'm/dona"), findsOneWidget);
    for (final name in ['MDF', 'PVX', "Yog'och", 'Alyuminiy', 'Poliuretan']) {
      expect(find.text(name), findsOneWidget, reason: name);
    }
    await _enter(t, 'prName', 'Deconika 85');
    await _enter(t, 'prPrice', '38000');
    await _tap(t, _save);
    expect(find.text('Materialini tanlang'), findsOneWidget);
    expect(find.text('Balandligini yozing'), findsOneWidget);
    expect(repo.added, isEmpty);

    await _tap(t, find.text('PVX'));
    await _enter(t, 'prHeight', '250');
    await _enter(t, 'prThickness', '22');
    await _enter(t, 'prLength', '2,5');
    await _tap(t, _save);
    expect(find.text("30–200 mm bo'lishi kerak"), findsOneWidget);
    expect(repo.added, isEmpty);

    await _enter(t, 'prHeight', '85');
    await _tap(t, find.text("Yong'oq"));
    await _tap(t, _save);
    expect(repo.added.single, {
      'category': SellerMaterialCategory.plintus, 'name': 'Deconika 85', 'price': 38000, 'photo': false,
      'body_material': 'pvc', 'height_mm': '85', 'width_mm': '22', 'pack_qty': '2.5', 'pack_unit': 'm',
      'color_hex': '#8B5A2B',
    });
    expect(find.text('home'), findsOneWidget);
  });

  testWidgets('a bimetal radiator needs its sections; heat output is optional', (t) async {
    final repo = _FakeRepo();
    await _pump(t, repo, _screen(SellerMaterialCategory.radiator));
    expect(find.text("Radiator qo'shish"), findsOneWidget);
    expect(find.byKey(const ValueKey('prSections')), findsNothing);
    await _tap(t, find.text('Bimetall'));
    expect(find.byKey(const ValueKey('prWidth')), findsNothing);
    await _enter(t, 'prName', 'Rifar Base 500');
    await _enter(t, 'prPrice', '1150000');
    await _tap(t, _save);
    expect(find.text('Seksiyalar sonini yozing'), findsOneWidget);
    await _enter(t, 'prSections', '10');
    await _enter(t, 'prHeat', '2040');
    await _tap(t, _save);
    expect(repo.added.single, {
      'category': SellerMaterialCategory.radiator, 'name': 'Rifar Base 500', 'price': 1150000, 'photo': false,
      'body_material': 'bimetal', 'sections': '10', 'heat_w': '2040',
    });
  });

  testWidgets('a steel panel needs its width and height, not sections', (t) async {
    final repo = _FakeRepo();
    await _pump(t, repo, _screen(SellerMaterialCategory.radiator));
    await _tap(t, find.text("Po'lat panel"));
    expect(find.byKey(const ValueKey('prSections')), findsNothing);
    await _enter(t, 'prName', 'Kermi FKO 22');
    await _enter(t, 'prPrice', '1900000');
    await _enter(t, 'prWidth', '800');
    await _enter(t, 'prHeight', '1500');
    await _tap(t, _save);
    expect(find.text("200–1000 mm bo'lishi kerak"), findsOneWidget);
    await _enter(t, 'prHeight', '500');
    await _tap(t, find.text('Oq'));
    await _tap(t, _save);
    expect(repo.added.single, {
      'category': SellerMaterialCategory.radiator, 'name': 'Kermi FKO 22', 'price': 1900000, 'photo': false,
      'body_material': 'steel', 'width_mm': '800', 'height_mm': '500', 'color_hex': '#FFFFFF',
    });
  });

  testWidgets('an approved bimetal radiator turned into a panel clears its sections, after a warning', (t) async {
    final repo = _FakeRepo();
    final rad = SellerMaterial(
      id: 'r1', category: SellerMaterialCategory.radiator, name: 'Rifar', priceUzs: 1150000,
      status: ModerationStatus.approved, bodyMaterial: 'bimetal', sections: 10, createdAt: DateTime(2026, 12, 14),
    );
    await _pump(t, repo, _screen(SellerMaterialCategory.radiator, rad));
    expect(find.text('Radiatorni tahrirlash'), findsOneWidget);
    await _tap(t, find.text("Po'lat panel"));
    await _enter(t, 'prWidth', '800');
    await _enter(t, 'prHeight', '500');
    await _tap(t, _save);
    await _tap(t, find.widgetWithText(FilledButton, 'Davom etish'));
    expect(repo.updated.single, {
      'id': 'r1', 'name': null, 'price': null,
      'body_material': 'steel', 'sections': '', 'width_mm': '800', 'height_mm': '500',
    });
  });

  testWidgets('a colour-only edit of an approved plinth needs no review', (t) async {
    final repo = _FakeRepo();
    final plinth = SellerMaterial(
      id: 'p1', category: SellerMaterialCategory.plintus, name: 'Deconika', priceUzs: 38000,
      status: ModerationStatus.approved, bodyMaterial: 'pvc', heightMm: 85, widthMm: 22, packQty: 2.5, packUnit: 'm',
      createdAt: DateTime(2026, 12, 14),
    );
    await _pump(t, repo, _screen(SellerMaterialCategory.plintus, plinth));
    await _tap(t, find.text('Oq'));
    await _tap(t, _save);
    expect(find.text('Davom etish'), findsNothing);
    expect(repo.updated.single, {'id': 'p1', 'name': null, 'price': null, 'color_hex': '#FFFFFF'});
  });

  testWidgets('the product list says the material, size and sections, per piece', (t) async {
    final l = lookupAppLocalizations(const Locale('uz'));
    SellerMaterial m(SellerMaterialCategory c, {String? body, int? w, int? h, double? len, int? sections, int? heat}) =>
        SellerMaterial(
            id: 'x', category: c, name: 'n', priceUzs: 38000, status: ModerationStatus.pending,
            bodyMaterial: body, widthMm: w, heightMm: h, packQty: len, packUnit: len == null ? null : 'm',
            sections: sections, heatW: heat, createdAt: DateTime(2026, 12, 14));
    expect(finishDetails(l, m(SellerMaterialCategory.plintus, body: 'pvc', w: 22, h: 85, len: 2.5)),
        'Plintus · PVX · 85×22 mm · 2.5 m');
    expect(finishDetails(l, m(SellerMaterialCategory.radiator, body: 'bimetal', sections: 10, heat: 2040)),
        'Radiator · Bimetall · 10 seksiya · 2040 Vt');
    expect(finishDetails(l, m(SellerMaterialCategory.radiator, body: 'steel', w: 800, h: 500)),
        "Radiator · Po'lat panel · 800×500 mm");
    expect(sellerMaterialPrice(l, m(SellerMaterialCategory.radiator)), endsWith('dona'));
    expect(sellerMaterialRoute(m(SellerMaterialCategory.plintus)), '/business/add-plinth-radiator/plintus');
  });
}
