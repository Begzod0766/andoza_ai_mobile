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
import 'package:tamir_uy_mobile_flutter/screens/business/add_building_material_screen.dart';
import 'package:tamir_uy_mobile_flutter/screens/business/shop_products_screen.dart';

/// A shop's building materials (seller catalogue step 7, 2026-12-14): a mix by the pack with its size
/// and maybe what one m² takes (a litre primer must say it); tape by the roll; skinali per m²; silicone
/// per tube; grout, skinali and silicone with a colour.

Future<XFile?> _noPick(ImageSource _) async => null;

class _FakeRepo implements SellerMaterialRepository {
  final added = <Map<String, Object?>>[];
  final updated = <Map<String, Object?>>[];

  SellerMaterial get _row => SellerMaterial(
        id: 'n1',
        category: SellerMaterialCategory.suvoq,
        name: 'x',
        priceUzs: 1,
        status: ModerationStatus.pending,
        createdAt: DateTime(2026, 12, 14),
      );

  @override
  Future<SellerMaterial> addBuilding({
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
  Future<SellerMaterial> updateBuilding(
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
  await t.enterText(find.byKey(const ValueKey('bmName')), name);
  await t.enterText(find.byKey(const ValueKey('bmPrice')), price);
  await t.pumpAndSettle();
}

AddBuildingMaterialScreen _screen(SellerMaterialCategory kind, [SellerMaterial? m]) =>
    AddBuildingMaterialScreen(kind: kind, material: m, pickImage: _noPick);

void main() {
  testWidgets('plaster: a bag with its kg and, optionally, its consumption for a 10 mm layer', (t) async {
    final repo = _FakeRepo();
    await _pump(t, repo, _screen(SellerMaterialCategory.suvoq));
    expect(find.text("Suvoq (shtukaturka) qo'shish"), findsOneWidget);
    expect(find.text('Qop narxi'), findsOneWidget);
    // A short label (it was cut on a phone); the 10 mm layer is in the hint.
    expect(find.text('1 m² ga sarf, kg (ixtiyoriy)'), findsOneWidget);
    expect(find.text("10 mm qatlam uchun. Qadoqda yoziladi. Bo'sh qolsa, smeta o'z me'yorini oladi."),
        findsOneWidget);
    await _fill(t, name: 'Knauf Rotband 30 kg', price: '95000');
    await _tap(t, _save);
    expect(find.text('Qadoq hajmini kiriting'), findsOneWidget);
    expect(repo.added, isEmpty);
    await t.enterText(find.byKey(const ValueKey('bmPack')), '80');
    await t.pumpAndSettle();
    expect(find.text("1–60 kg bo'lishi kerak"), findsOneWidget);
    await t.enterText(find.byKey(const ValueKey('bmPack')), '30');
    await t.enterText(find.byKey(const ValueKey('bmRate')), '8,5');
    await t.enterText(find.byKey(const ValueKey('bmBrand')), 'Knauf');
    await _tap(t, _save);
    expect(repo.added.single, {
      'category': SellerMaterialCategory.suvoq, 'name': 'Knauf Rotband 30 kg', 'price': 95000, 'photo': false,
      'pack_qty': '30', 'pack_unit': 'kg', 'consumption_m2': '8.5', 'brand': 'Knauf',
    });
  });

  testWidgets('a primer in litres must say its litres per m²', (t) async {
    final repo = _FakeRepo();
    await _pump(t, repo, _screen(SellerMaterialCategory.grunt));
    await _fill(t, name: 'Ceresit CT17', price: '210000');
    await _tap(t, find.byKey(const ValueKey('bmUnitlitr')));
    await t.enterText(find.byKey(const ValueKey('bmPack')), '10');
    await _tap(t, _save);
    expect(find.text("Litrli grunt uchun 1 m² ga necha litr ketishini yozing"), findsOneWidget);
    expect(repo.added, isEmpty);
    expect(find.text('1 m² ga sarf, l'), findsOneWidget);
    // The hint agrees with the rule: a litre primer's consumption is required.
    expect(find.textContaining("Bo'sh qolsa"), findsNothing);
    expect(find.text('Qadoqda yoziladi. Litrli grunt uchun majburiy.'), findsOneWidget);
    await t.enterText(find.byKey(const ValueKey('bmRate')), '0.1');
    await _tap(t, _save);
    expect(repo.added.single, {
      'category': SellerMaterialCategory.grunt, 'name': 'Ceresit CT17', 'price': 210000, 'photo': false,
      'pack_qty': '10', 'pack_unit': 'litr', 'consumption_m2': '0.1',
    });
  });

  testWidgets('a primer in kg may leave its consumption empty, and says so', (t) async {
    final repo = _FakeRepo();
    await _pump(t, repo, _screen(SellerMaterialCategory.grunt));
    await _fill(t, name: 'Ceresit CT17', price: '210000');
    await _tap(t, find.byKey(const ValueKey('bmUnitkg')));
    expect(find.text("Qadoqda yoziladi. Bo'sh qolsa, smeta o'z me'yorini oladi."), findsOneWidget);
    await t.enterText(find.byKey(const ValueKey('bmPack')), '10');
    await _tap(t, _save);
    expect(repo.added.single['pack_unit'], 'kg');
    expect(repo.added.single.containsKey('consumption_m2'), isFalse);
  });

  testWidgets('grout keeps a colour; tape is a roll in metres', (t) async {
    final repo = _FakeRepo();
    await _pump(t, repo, _screen(SellerMaterialCategory.zatirka));
    await _fill(t, name: 'Ceresit CE40', price: '65000');
    await t.enterText(find.byKey(const ValueKey('bmPack')), '2');
    await _tap(t, find.text('Och kulrang'));
    await _tap(t, _save);
    expect(repo.added.single, {
      'category': SellerMaterialCategory.zatirka, 'name': 'Ceresit CE40', 'price': 65000, 'photo': false,
      'pack_qty': '2', 'pack_unit': 'kg', 'color_hex': '#D9D6CF',
    });
    final tape = _FakeRepo();
    await _pump(t, tape, _screen(SellerMaterialCategory.gidroLenta));
    expect(find.text('Rulon narxi'), findsOneWidget);
    expect(find.byKey(const ValueKey('bmRate')), findsNothing);
    await _fill(t, name: 'Ceresit CL152', price: '180000');
    await t.enterText(find.byKey(const ValueKey('bmPack')), '10');
    await _tap(t, _save);
    expect(tape.added.single['pack_unit'], 'm');
  });

  testWidgets('a skinali colour code with a non-hex letter is refused visibly', (t) async {
    final repo = _FakeRepo();
    await _pump(t, repo, _screen(SellerMaterialCategory.skinali));
    await _fill(t, name: 'Skinali 6 mm', price: '450000');
    await t.enterText(find.byKey(const ValueKey('bmHex')), 'OOOOOO');
    await t.pumpAndSettle();
    expect(find.text("Faqat 0–9 va A–F, #RRGGBB ko'rinishida, masalan #F5F0E8"), findsOneWidget);
    await _tap(t, _save);
    expect(repo.added, isEmpty);
  });

  testWidgets('skinali is priced per m² and silicone per tube, with no pack', (t) async {
    final repo = _FakeRepo();
    await _pump(t, repo, _screen(SellerMaterialCategory.skinali));
    expect(find.text('1 m² narxi'), findsOneWidget);
    expect(find.byKey(const ValueKey('bmPack')), findsNothing);
    await _fill(t, name: 'Skinali 6 mm', price: '450000');
    await _tap(t, find.text('Qora'));
    await _tap(t, _save);
    expect(repo.added.single, {
      'category': SellerMaterialCategory.skinali, 'name': 'Skinali 6 mm', 'price': 450000, 'photo': false,
      'color_hex': '#1F1F1F',
    });
  });

  testWidgets('editing an approved bag: a new size asks to recheck; clearing consumption sends it empty', (t) async {
    final repo = _FakeRepo();
    final m = SellerMaterial(
      id: 'm1', category: SellerMaterialCategory.plitkaYelimi, name: 'CM11', priceUzs: 85000,
      status: ModerationStatus.approved, createdAt: DateTime(2026, 12, 14), packQty: 25, packUnit: 'kg', consumptionM2: 5,
    );
    await _pump(t, repo, _screen(SellerMaterialCategory.plitkaYelimi, m));
    await t.enterText(find.byKey(const ValueKey('bmPack')), '20');
    await t.enterText(find.byKey(const ValueKey('bmRate')), '');
    await _tap(t, _save);
    expect(find.byType(AlertDialog), findsOneWidget);
    await _tap(t, find.widgetWithText(FilledButton, 'Davom etish'));
    expect(repo.updated.single, {'id': 'm1', 'name': null, 'price': null, 'pack_qty': '20', 'consumption_m2': ''});
  });

  testWidgets('the shop list says the pack and consumption', (t) async {
    final m = SellerMaterial(
      id: 'm1', category: SellerMaterialCategory.grunt, name: 'CT17', priceUzs: 210000,
      status: ModerationStatus.approved, createdAt: DateTime(2026, 12, 14), packQty: 10, packUnit: 'litr',
      consumptionM2: 0.1, brand: 'Ceresit',
    );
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
    expect(finishDetails(l, m), 'Grunt · Ceresit · 10 l · 0.1 l/m²');
    expect(sellerMaterialPrice(l, m), contains('dona'));
    expect(sellerMaterialRoute(m), '/business/add-building/grunt');
    expect(SellerMaterialCategory.parse('plitka_yelimi'), SellerMaterialCategory.plitkaYelimi);
    expect(SellerMaterialCategory.plitkaYelimi.saleUnit, 'qop');
  });
}
