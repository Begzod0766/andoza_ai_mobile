import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tamir_uy_mobile_flutter/l10n/app_localizations.dart';
import 'package:tamir_uy_mobile_flutter/models/business_profile.dart';
import 'package:tamir_uy_mobile_flutter/models/seller_material.dart';
import 'package:tamir_uy_mobile_flutter/providers/business_provider.dart';
import 'package:tamir_uy_mobile_flutter/repositories/business_repository.dart';
import 'package:tamir_uy_mobile_flutter/repositories/seller_material_repository.dart';
import 'package:tamir_uy_mobile_flutter/screens/business/shop_products_screen.dart';

/// «Mahsulotlarim» third tab (2026-12-12): the shop's tile and parquet/laminate.
/// Kept apart from shop_products_test.dart, which the wallpaper-cleanup PR edits.
class _Business implements BusinessRepository {
  @override
  Future<List<ShopProduct>> fetchProducts() async => const [];

  @override
  Future<List<ShopWallpaper>> fetchWallpapers() async => const [];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Materials implements SellerMaterialRepository {
  _Materials(this.rows);

  List<SellerMaterial> rows;
  final deleted = <String>[];

  @override
  Future<List<SellerMaterial>> list() async => rows;

  @override
  Future<void> delete(String id) async {
    deleted.add(id);
    rows = rows.where((r) => r.id != id).toList();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final _tile = SellerMaterial(
  id: 't1',
  category: SellerMaterialCategory.plitka,
  name: 'Kafel Oq',
  priceUzs: 150000,
  status: ModerationStatus.pending,
  finish: 'glossy',
  tileWMm: 600,
  tileHMm: 600,
  surface: 'pol',
  createdAt: DateTime(2026, 12, 12),
);

final _laminate = SellerMaterial(
  id: 'l1',
  category: SellerMaterialCategory.laminat,
  name: 'Laminat Dub',
  priceUzs: 95000,
  status: ModerationStatus.approved,
  thicknessMm: 8,
  createdAt: DateTime(2026, 12, 12),
);

final _paint = SellerMaterial(
  id: 'p1',
  category: SellerMaterialCategory.boyoq,
  name: 'Interyer oq',
  priceUzs: 99000,
  status: ModerationStatus.pending,
  finish: 'satin',
  colorHex: '#F5F0E8',
  packQty: 2.5,
  packUnit: 'litr',
  brand: 'Polisan',
  createdAt: DateTime(2026, 12, 14),
);

Future<void> _pump(WidgetTester t, _Materials materials,
    {Size size = const Size(390, 844), Locale locale = const Locale('uz'), double textScale = 1.0}) async {
  await t.binding.setSurfaceSize(size);
  addTearDown(() => t.binding.setSurfaceSize(null));
  final router = GoRouter(routes: [
    GoRoute(path: '/', builder: (_, _) => const ShopProductsScreen()),
    for (final p in ['/business/add-tile', '/business/add-board', '/business/add-paint'])
      GoRoute(path: p, builder: (_, s) => Scaffold(body: Text('page $p ${(s.extra as SellerMaterial?)?.id}'))),
  ]);
  await t.pumpWidget(ProviderScope(
    overrides: [
      businessRepositoryProvider.overrideWithValue(_Business()),
      sellerMaterialRepositoryProvider.overrideWithValue(materials),
    ],
    child: MaterialApp.router(
      routerConfig: router,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: locale,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
    ),
  ));
  await t.pumpAndSettle();
}

Future<void> _openTab(WidgetTester t) async {
  await t.tap(find.byKey(const ValueKey('shopTabFinishes')));
  await t.pumpAndSettle();
}

void main() {
  testWidgets('the third tab lists tiles and boards with their properties', (t) async {
    await _pump(t, _Materials([_tile, _laminate]));
    await _openTab(t);
    expect(find.text('Kafel Oq'), findsOneWidget);
    expect(find.textContaining('60×60 sm'), findsOneWidget);
    expect(find.textContaining('Glyanets'), findsOneWidget);
    expect(find.textContaining('Pol'), findsOneWidget);
    expect(find.textContaining("150 000 so'm / m²"), findsOneWidget);
    expect(find.text('Laminat Dub'), findsOneWidget);
    expect(find.textContaining('8 mm'), findsOneWidget);
    expect(find.text("Ko'rib chiqilmoqda"), findsOneWidget);
  });

  testWidgets('the status filter applies to the third tab', (t) async {
    await _pump(t, _Materials([_tile, _laminate]));
    await _openTab(t);
    await t.tap(find.widgetWithText(ChoiceChip, 'Tasdiqlangan'));
    await t.pumpAndSettle();
    expect(find.text('Kafel Oq'), findsNothing);
    expect(find.text('Laminat Dub'), findsOneWidget);
  });

  testWidgets('an empty third tab says so', (t) async {
    await _pump(t, _Materials([]));
    await _openTab(t);
    expect(find.text("Hali kafel, parket yoki bo'yoq yo'q"), findsOneWidget);
  });

  testWidgets("a paint shows its brand, colour, finish and price per can, and opens the paint form", (t) async {
    await _pump(t, _Materials([_paint]));
    await _openTab(t);
    expect(find.text('Interyer oq'), findsOneWidget);
    expect(find.textContaining("Bo'yoq · Polisan · #F5F0E8 · Yarim mat"), findsOneWidget);
    expect(find.textContaining("99 000 so'm / 2.5 litr"), findsOneWidget);
    await t.tap(find.text('Interyer oq'));
    await t.pumpAndSettle();
    expect(find.text('page /business/add-paint p1'), findsOneWidget);
  });

  testWidgets('tapping a laminate opens the board form with it', (t) async {
    await _pump(t, _Materials([_laminate]));
    await _openTab(t);
    await t.tap(find.text('Laminat Dub'));
    await t.pumpAndSettle();
    expect(find.text('page /business/add-board l1'), findsOneWidget);
  });

  testWidgets('delete asks first, then removes the row', (t) async {
    final repo = _Materials([_tile]);
    await _pump(t, repo);
    await _openTab(t);
    await t.tap(find.byTooltip("O'chirish"));
    await t.pumpAndSettle();
    expect(find.text("Mahsulotni o'chirasizmi?"), findsOneWidget);
    await t.tap(find.widgetWithText(TextButton, "O'chirish"));
    await t.pumpAndSettle();
    expect(repo.deleted, ['t1']);
    expect(find.text('Kafel Oq'), findsNothing);
  });

  testWidgets('the add button on the third tab offers tile or parquet', (t) async {
    await _pump(t, _Materials([]));
    await _openTab(t);
    await t.tap(find.byType(FloatingActionButton));
    await t.pumpAndSettle();
    await t.tap(find.text('Kafel').last);
    await t.pumpAndSettle();
    expect(find.text('page /business/add-tile null'), findsOneWidget);
  });

  testWidgets('three tabs fit a 320 pt phone in Russian at text scale 1.3', (t) async {
    await _pump(t, _Materials([_tile]), size: const Size(320, 640), locale: const Locale('ru'), textScale: 1.3);
    expect(t.takeException(), isNull);
    await _openTab(t);
    expect(t.takeException(), isNull);
  });
}
