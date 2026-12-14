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
import 'package:tamir_uy_mobile_flutter/screens/business/add_plumbing_screen.dart';
import 'package:tamir_uy_mobile_flutter/screens/business/shop_products_screen.dart';

/// A shop's plumbing parts (seller catalogue step 5, 2026-12-14): a mixer, trap or other part with
/// the variant the seller picks (its estimate line); a mixer or towel rail with a colour; a rail
/// with one of the Studio's sizes; a water heater with its tank; a WC frame. Sold by the piece.

Future<XFile?> _noPick(ImageSource _) async => null;

class _FakeRepo implements SellerMaterialRepository {
  final added = <Map<String, Object?>>[];
  final updated = <Map<String, Object?>>[];

  SellerMaterial get _row => SellerMaterial(
        id: 'n1',
        category: SellerMaterialCategory.smesitel,
        name: 'x',
        priceUzs: 1,
        status: ModerationStatus.pending,
        createdAt: DateTime(2026, 12, 14),
      );

  @override
  Future<SellerMaterial> addPlumbing({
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
  Future<SellerMaterial> updatePlumbing(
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

Future<void> _fill(WidgetTester t, {String name = 'Mahsulot', String price = '850000'}) async {
  await t.enterText(find.byKey(const ValueKey('plumbName')), name);
  await t.enterText(find.byKey(const ValueKey('plumbPrice')), price);
  await t.pumpAndSettle();
}

AddPlumbingScreen _screen(SellerMaterialCategory kind, [SellerMaterial? m]) =>
    AddPlumbingScreen(kind: kind, material: m, pickImage: _noPick);

void main() {
  testWidgets('a mixer needs what it is for; its colour is a named finish', (t) async {
    final repo = _FakeRepo();
    await _pump(t, repo, _screen(SellerMaterialCategory.smesitel));
    expect(find.text("Smesitel qo'shish"), findsOneWidget);
    expect(find.text("Narxi, so'm/dona"), findsOneWidget);
    for (final name in ['Xrom', 'Qora', 'Oltin']) {
      expect(find.text(name), findsOneWidget, reason: name);
    }
    await _fill(t, name: 'Grohe Eurosmart');
    await _tap(t, _save);
    expect(find.text('Turini tanlang'), findsOneWidget);
    expect(repo.added, isEmpty);
    await _tap(t, find.byKey(const ValueKey('plumbVariantsmesitel_oshxona')));
    await _tap(t, find.text('Qora'));
    await t.enterText(find.byKey(const ValueKey('plumbBrand')), ' Grohe ');
    await _tap(t, _save);
    expect(repo.added.single, {
      'category': SellerMaterialCategory.smesitel, 'name': 'Grohe Eurosmart', 'price': 850000, 'photo': false,
      'smeta_key': 'smesitel_oshxona', 'color_hex': '#1F1F1F', 'brand': 'Grohe',
    });
    expect(find.text('home'), findsOneWidget);
  });

  testWidgets('a trap offers its eight variants and no colour', (t) async {
    final repo = _FakeRepo();
    await _pump(t, repo, _screen(SellerMaterialCategory.sifon));
    expect(find.byType(ChoiceChip), findsNWidgets(8));
    expect(find.byKey(const ValueKey('plumbHex')), findsNothing);
    await _fill(t, name: 'McAlpine', price: '95000');
    await _tap(t, find.text('Pol trapi'));
    await _tap(t, _save);
    expect(repo.added.single['smeta_key'], 'trap_pol');
    expect(repo.added.single.containsKey('color_hex'), isFalse);
  });

  testWidgets('a towel rail needs its kind and one of the Studio sizes', (t) async {
    final repo = _FakeRepo();
    await _pump(t, repo, _screen(SellerMaterialCategory.sochiqQuritgich));
    await _fill(t, name: 'Terminus', price: '1200000');
    await _tap(t, find.text('Elektr'));
    await _tap(t, _save);
    expect(find.text("O'lchamni tanlang"), findsOneWidget);
    await _tap(t, find.text('600×1000 mm'));
    await _tap(t, _save);
    expect(repo.added.single, {
      'category': SellerMaterialCategory.sochiqQuritgich, 'name': 'Terminus', 'price': 1200000, 'photo': false,
      'smeta_key': 'sochiq_quritgich_el', 'width_mm': '600', 'height_mm': '1000',
    });
  });

  testWidgets('a water heater needs 10–300 litres and sends no key', (t) async {
    final repo = _FakeRepo();
    await _pump(t, repo, _screen(SellerMaterialCategory.boyler));
    expect(find.byType(ChoiceChip), findsNothing);
    await _fill(t, name: 'Ariston 80', price: '2400000');
    await _tap(t, _save);
    expect(find.text('Hajmini yozing'), findsOneWidget);
    await t.enterText(find.byKey(const ValueKey('plumbVolume')), '500');
    await _tap(t, _save);
    expect(find.text("10–300 litr bo'lishi kerak"), findsOneWidget);
    await t.enterText(find.byKey(const ValueKey('plumbVolume')), '80');
    await _tap(t, _save);
    expect(repo.added.single, {
      'category': SellerMaterialCategory.boyler, 'name': 'Ariston 80', 'price': 2400000, 'photo': false, 'volume_l': '80',
    });
  });

  testWidgets('a WC frame takes a name, brand and price only', (t) async {
    final repo = _FakeRepo();
    await _pump(t, repo, _screen(SellerMaterialCategory.installyatsiya));
    expect(find.byType(ChoiceChip), findsNothing);
    await _fill(t, name: 'Geberit Duofix', price: '3100000');
    await _tap(t, _save);
    expect(repo.added.single, {
      'category': SellerMaterialCategory.installyatsiya, 'name': 'Geberit Duofix', 'price': 3100000, 'photo': false,
    });
  });

  testWidgets("changing an approved mixer's variant warns about the review and sends only that", (t) async {
    final repo = _FakeRepo();
    final mixer = SellerMaterial(
      id: 'm1', category: SellerMaterialCategory.smesitel, name: 'Eurosmart', priceUzs: 850000,
      status: ModerationStatus.approved, smetaKey: 'smesitel_rakovina', createdAt: DateTime(2026, 12, 14),
    );
    await _pump(t, repo, _screen(SellerMaterialCategory.smesitel, mixer));
    expect(find.text('Smesitelni tahrirlash'), findsOneWidget);
    await _tap(t, find.byKey(const ValueKey('plumbVariantsmesitel_vanna')));
    await _tap(t, _save);
    await _tap(t, find.widgetWithText(FilledButton, 'Davom etish'));
    expect(repo.updated.single, {'id': 'm1', 'name': null, 'price': null, 'smeta_key': 'smesitel_vanna'});
  });

  testWidgets('a colour-only edit of an approved rail needs no review', (t) async {
    final repo = _FakeRepo();
    final rail = SellerMaterial(
      id: 'r1', category: SellerMaterialCategory.sochiqQuritgich, name: 'Terminus', priceUzs: 1200000,
      status: ModerationStatus.approved, smetaKey: 'sochiq_quritgich', widthMm: 500, heightMm: 800,
      createdAt: DateTime(2026, 12, 14),
    );
    await _pump(t, repo, _screen(SellerMaterialCategory.sochiqQuritgich, rail));
    await _tap(t, find.text('Oltin'));
    await _tap(t, _save);
    expect(find.text('Davom etish'), findsNothing);
    expect(repo.updated.single, {'id': 'r1', 'name': null, 'price': null, 'color_hex': '#C8A24A'});
  });

  testWidgets('the product list says the variant, size or tank, per piece', (t) async {
    late AppLocalizations l;
    await t.pumpWidget(MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('uz'),
      home: Builder(builder: (context) {
        l = AppLocalizations.of(context)!;
        return const SizedBox();
      }),
    ));
    SellerMaterial m(SellerMaterialCategory c, {String? key, int? w, int? h, int? litres}) => SellerMaterial(
        id: 'x', category: c, name: 'n', priceUzs: 95000, status: ModerationStatus.pending,
        smetaKey: key, widthMm: w, heightMm: h, volumeL: litres, createdAt: DateTime(2026, 12, 14));
    expect(finishDetails(l, m(SellerMaterialCategory.smesitel, key: 'smesitel_oshxona')), 'Smesitel · Oshxona (moyka)');
    expect(finishDetails(l, m(SellerMaterialCategory.sochiqQuritgich, key: 'sochiq_quritgich_el', w: 500, h: 800)),
        'Sochiq quritgich · Elektr · 500×800 mm');
    expect(finishDetails(l, m(SellerMaterialCategory.boyler, key: 'boyler', litres: 80)), 'Boyler · 80 l');
    expect(sellerMaterialPrice(l, m(SellerMaterialCategory.sifon)), endsWith('dona'));
  });
}
