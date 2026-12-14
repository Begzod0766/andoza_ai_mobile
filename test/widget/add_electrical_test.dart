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
import 'package:tamir_uy_mobile_flutter/screens/business/add_electrical_screen.dart';
import 'package:tamir_uy_mobile_flutter/screens/business/shop_products_screen.dart';

/// A shop's electrical products (seller catalogue step 4, 2026-12-14): a socket, switch or light
/// with the variant the seller picks (its estimate line) and maybe a colour; a cable per metre
/// with its section; a panel with its module count. The photo is optional.

Future<XFile?> _noPick(ImageSource _) async => null;

class _FakeRepo implements SellerMaterialRepository {
  final added = <Map<String, Object?>>[];
  final updated = <Map<String, Object?>>[];

  SellerMaterial get _row => SellerMaterial(
        id: 'n1',
        category: SellerMaterialCategory.rozetka,
        name: 'x',
        priceUzs: 1,
        status: ModerationStatus.pending,
        createdAt: DateTime(2026, 12, 14),
      );

  @override
  Future<SellerMaterial> addElectrical({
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
  Future<SellerMaterial> updateElectrical(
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
  await t.enterText(find.byKey(const ValueKey('elecName')), name);
  await t.enterText(find.byKey(const ValueKey('elecPrice')), price);
  await t.pumpAndSettle();
}

AddElectricalScreen _screen(SellerMaterialCategory kind, [SellerMaterial? m]) =>
    AddElectricalScreen(kind: kind, material: m, pickImage: _noPick);

void main() {
  testWidgets('a socket needs its type; colour and brand are optional', (t) async {
    final repo = _FakeRepo();
    await _pump(t, repo, _screen(SellerMaterialCategory.rozetka));
    expect(find.text("Rozetka qo'shish"), findsOneWidget);
    expect(find.text("Narxi, so'm/dona"), findsOneWidget);
    await _fill(t, name: 'Schneider Atlas');
    await _tap(t, _save);
    expect(find.text('Turini tanlang'), findsOneWidget);
    expect(repo.added, isEmpty);
    await _tap(t, find.byKey(const ValueKey('elecVariantrozetka_2')));
    await _tap(t, find.byKey(const ValueKey('elecSwatch#FFFFFF')));
    await t.enterText(find.byKey(const ValueKey('elecBrand')), ' Schneider ');
    await _tap(t, _save);
    expect(repo.added.single, {
      'category': SellerMaterialCategory.rozetka, 'name': 'Schneider Atlas', 'price': 38000, 'photo': false,
      'smeta_key': 'rozetka_2', 'color_hex': '#FFFFFF', 'brand': 'Schneider',
    });
    expect(find.text('home'), findsOneWidget);
  });

  testWidgets('a switch offers 1 and 2 keys', (t) async {
    final repo = _FakeRepo();
    await _pump(t, repo, _screen(SellerMaterialCategory.vyklyuchatel));
    expect(find.text('1 tugmali'), findsOneWidget);
    await _fill(t, name: 'Valena');
    await _tap(t, find.text('2 tugmali'));
    await _tap(t, _save);
    expect(repo.added.single['smeta_key'], 'vyklyuchatel_2');
    expect(repo.added.single.containsKey('color_hex'), isFalse);
  });

  testWidgets('a light is one of the 13 Studio light types', (t) async {
    final repo = _FakeRepo();
    await _pump(t, repo, _screen(SellerMaterialCategory.chiroq));
    expect(find.text('Chiroq turi'), findsOneWidget);
    expect(find.byType(ChoiceChip), findsNWidgets(13));
    await _fill(t, name: 'Loft', price: '320000');
    await _tap(t, find.text('Osma chiroq'));
    await _tap(t, _save);
    expect(repo.added.single['smeta_key'], 'light:pendant');
  });

  testWidgets('a cable is priced per metre with its section, and sends no key', (t) async {
    final repo = _FakeRepo();
    await _pump(t, repo, _screen(SellerMaterialCategory.kabel));
    expect(find.text("Narxi, so'm/metr"), findsOneWidget);
    expect(find.byKey(const ValueKey('elecHex')), findsNothing);
    await _fill(t, name: 'VVG 3×2.5', price: '9500');
    await _tap(t, _save);
    expect(find.text('Kesimini tanlang'), findsOneWidget);
    await _tap(t, find.text('3×2.5 mm²'));
    await _tap(t, _save);
    expect(repo.added.single, {
      'category': SellerMaterialCategory.kabel, 'name': 'VVG 3×2.5', 'price': 9500, 'photo': false, 'cable_mm2': '2.5',
    });
  });

  testWidgets('a panel needs 2–72 modules', (t) async {
    final repo = _FakeRepo();
    await _pump(t, repo, _screen(SellerMaterialCategory.shchit));
    await _fill(t, name: 'ABB Mistral', price: '410000');
    await _tap(t, _save);
    expect(find.text('Modullar sonini kiriting'), findsOneWidget);
    await t.enterText(find.byKey(const ValueKey('elecModules')), '80');
    await _tap(t, _save);
    expect(find.text("2 dan 72 gacha bo'lsin"), findsOneWidget);
    await t.enterText(find.byKey(const ValueKey('elecModules')), '12');
    await _tap(t, _save);
    expect(repo.added.single['panel_modules'], '12');
  });

  testWidgets('changing an approved socket\'s type warns about the review and sends only that', (t) async {
    final repo = _FakeRepo();
    final socket = SellerMaterial(
      id: 's1', category: SellerMaterialCategory.rozetka, name: 'Atlas', priceUzs: 38000,
      status: ModerationStatus.approved, smetaKey: 'rozetka', createdAt: DateTime(2026, 12, 14),
    );
    await _pump(t, repo, _screen(SellerMaterialCategory.rozetka, socket));
    expect(find.text('Rozetkani tahrirlash'), findsOneWidget);
    await _tap(t, find.byKey(const ValueKey('elecVariantrozetka_media')));
    await _tap(t, _save);
    await _tap(t, find.widgetWithText(FilledButton, 'Davom etish'));
    expect(repo.updated.single, {'id': 's1', 'name': null, 'price': null, 'smeta_key': 'rozetka_media'});
  });

  testWidgets('a brand-only edit of an approved cable needs no review', (t) async {
    final repo = _FakeRepo();
    final cable = SellerMaterial(
      id: 'k1', category: SellerMaterialCategory.kabel, name: 'VVG', priceUzs: 9500,
      status: ModerationStatus.approved, smetaKey: 'kabel', cableMm2: 2.5, createdAt: DateTime(2026, 12, 14),
    );
    await _pump(t, repo, _screen(SellerMaterialCategory.kabel, cable));
    await t.enterText(find.byKey(const ValueKey('elecBrand')), 'Uzkabel');
    await _tap(t, _save);
    expect(find.text('Davom etish'), findsNothing);
    expect(repo.updated.single, {'id': 'k1', 'name': null, 'price': null, 'brand': 'Uzkabel'});
  });

  testWidgets('the product list says the variant, section or modules', (t) async {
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
    SellerMaterial m(SellerMaterialCategory c, {String? key, double? mm2, int? modules}) => SellerMaterial(
        id: 'x', category: c, name: 'n', priceUzs: 9500, status: ModerationStatus.pending,
        smetaKey: key, cableMm2: mm2, panelModules: modules, createdAt: DateTime(2026, 12, 14));
    expect(finishDetails(l, m(SellerMaterialCategory.rozetka, key: 'rozetka_2')), "Rozetka · Ikkitalik (qo'sh)");
    expect(finishDetails(l, m(SellerMaterialCategory.kabel, key: 'kabel', mm2: 2.5)), 'Kabel · 3×2.5 mm²');
    expect(finishDetails(l, m(SellerMaterialCategory.shchit, key: 'shchit', modules: 12)), 'Elektr shchiti · 12 modul');
    expect(sellerMaterialPrice(l, m(SellerMaterialCategory.kabel)), contains('/'));
    expect(sellerMaterialPrice(l, m(SellerMaterialCategory.kabel)), isNot(contains('m²')));
  });
}
