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
import 'package:tamir_uy_mobile_flutter/screens/business/add_finish_screen.dart';

final _png = base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==');

Future<XFile?> _pick(ImageSource _) async => XFile.fromData(_png, name: 'a.jpg');

class _FakeRepo implements SellerMaterialRepository {
  final added = <Map<String, Object?>>[];
  final updated = <Map<String, Object?>>[];

  SellerMaterial _row(String category) => SellerMaterial(
        id: 'n1',
        category: SellerMaterialCategory.parse(category)!,
        name: 'x',
        priceUzs: 1,
        status: ModerationStatus.pending,
        createdAt: DateTime(2026, 12, 12),
      );

  @override
  Future<SellerMaterial> add({
    required List<int> bytes,
    required String filename,
    required String contentType,
    required SellerMaterialCategory category,
    required String name,
    required int priceUzs,
    String? finish,
    int? tileWMm,
    int? tileHMm,
    String? surface,
    double? thicknessMm,
  }) async {
    added.add({
      'category': category.name, 'name': name, 'price': priceUzs, 'finish': finish,
      'w': tileWMm, 'h': tileHMm, 'surface': surface, 'thickness': thicknessMm,
    });
    return _row(category.name);
  }

  @override
  Future<SellerMaterial> update(
    String id, {
    List<int>? bytes,
    String? filename,
    String? contentType,
    SellerMaterialCategory? category,
    String? name,
    int? priceUzs,
    String? finish,
    int? tileWMm,
    int? tileHMm,
    String? surface,
    double? thicknessMm,
  }) async {
    updated.add({'id': id, 'name': name, 'price': priceUzs, 'photo': bytes != null});
    return _row('plitka');
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<void> _pump(WidgetTester t, _FakeRepo repo, Widget home) async {
  await t.binding.setSurfaceSize(const Size(800, 2400));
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

Future<void> _tapText(WidgetTester t, String text) async {
  await t.ensureVisible(find.text(text).first);
  await t.tap(find.text(text).first);
  await t.pumpAndSettle();
}

final _approvedTile = SellerMaterial(
  id: 'a1',
  category: SellerMaterialCategory.plitka,
  name: 'Kafel Oq',
  priceUzs: 150000,
  status: ModerationStatus.approved,
  finish: 'glossy',
  tileWMm: 600,
  tileHMm: 600,
  surface: 'pol',
  imageUrl: 'https://x/t.webp',
  createdAt: DateTime(2026, 12, 12),
);

void main() {
  testWidgets('an empty tile submit names every missing field', (t) async {
    final repo = _FakeRepo();
    await _pump(t, repo, const AddFinishScreen(kind: FinishKind.tile, pickImage: _pick));
    await t.ensureVisible(_save);
    await t.tap(_save);
    await t.pumpAndSettle();
    for (final err in [
      'Rasm qo\'shing',
      'Nomini kiriting',
      'Yuzasini tanlang',
      'O\'lchamini tanlang',
      'Qayerga ekanini tanlang',
      'Narxini kiriting',
    ]) {
      expect(find.text(err), findsOneWidget, reason: err);
    }
    expect(repo.added, isEmpty);
  });

  testWidgets('a custom size of 0 is refused', (t) async {
    final repo = _FakeRepo();
    await _pump(t, repo, const AddFinishScreen(kind: FinishKind.tile, pickImage: _pick));
    await _tapText(t, 'Boshqa');
    await t.enterText(find.byKey(const ValueKey('finishSizeW')), '0');
    await t.enterText(find.byKey(const ValueKey('finishSizeH')), '60');
    await t.ensureVisible(_save);
    await t.tap(_save);
    await t.pumpAndSettle();
    expect(find.text('5 dan 200 sm gacha'), findsOneWidget);
  });

  testWidgets('a valid tile is sent in millimetres, then the form closes', (t) async {
    final repo = _FakeRepo();
    await _pump(t, repo, const AddFinishScreen(kind: FinishKind.tile, pickImage: _pick));
    await _tapText(t, 'Galereyadan');
    await t.enterText(find.byKey(const ValueKey('finishName')), 'Kafel Oq');
    await _tapText(t, 'Mat');
    await _tapText(t, '60×60');
    await _tapText(t, 'Ikkalasiga');
    await t.enterText(find.byKey(const ValueKey('finishPrice')), '150000');
    await t.ensureVisible(_save);
    await t.tap(_save);
    await t.pumpAndSettle();
    expect(repo.added.single, {
      'category': 'plitka', 'name': 'Kafel Oq', 'price': 150000, 'finish': 'matte',
      'w': 600, 'h': 600, 'surface': 'both', 'thickness': null,
    });
    expect(find.text('home'), findsOneWidget);
    expect(find.text('Tekshiruvga yuborildi'), findsOneWidget);
  });

  testWidgets('the board form asks type and thickness, not tile fields', (t) async {
    final repo = _FakeRepo();
    await _pump(t, repo, const AddFinishScreen(kind: FinishKind.board, pickImage: _pick));
    expect(find.text('Glyanets'), findsNothing);
    expect(find.text('60×60'), findsNothing);
    expect(find.text('Ikkalasiga'), findsNothing);
    await _tapText(t, 'Galereyadan');
    await t.enterText(find.byKey(const ValueKey('finishName')), 'Laminat Dub');
    await _tapText(t, 'Laminat');
    await t.enterText(find.byKey(const ValueKey('finishPrice')), '95000');
    await t.enterText(find.byKey(const ValueKey('finishThickness')), '8');
    await t.ensureVisible(_save);
    await t.tap(_save);
    await t.pumpAndSettle();
    expect(repo.added.single, {
      'category': 'laminat', 'name': 'Laminat Dub', 'price': 95000, 'finish': null,
      'w': null, 'h': null, 'surface': null, 'thickness': 8.0,
    });
  });

  testWidgets('an approved tile locks its photo and warns before a price change', (t) async {
    final repo = _FakeRepo();
    await _pump(t, repo, AddFinishScreen(kind: FinishKind.tile, material: _approvedTile, pickImage: _pick));
    expect(find.text('Galereyadan'), findsNothing);
    await t.enterText(find.byKey(const ValueKey('finishPrice')), '160000');
    await t.ensureVisible(_save);
    await t.tap(_save);
    await t.pumpAndSettle();
    expect(find.text("Narx yoki xususiyat o'zgarsa, mahsulot qayta tekshiruvga tushadi"), findsOneWidget);
    expect(repo.updated, isEmpty);
    await t.tap(find.text('Davom etish'));
    await t.pumpAndSettle();
    expect(repo.updated.single, {'id': 'a1', 'name': null, 'price': 160000, 'photo': false});
  });

  testWidgets('an approved tile renamed only saves with no warning', (t) async {
    final repo = _FakeRepo();
    await _pump(t, repo, AddFinishScreen(kind: FinishKind.tile, material: _approvedTile, pickImage: _pick));
    await t.enterText(find.byKey(const ValueKey('finishName')), 'Kafel Oq 2');
    await t.ensureVisible(_save);
    await t.tap(_save);
    await t.pumpAndSettle();
    expect(find.text('Davom etish'), findsNothing);
    expect(repo.updated.single, {'id': 'a1', 'name': 'Kafel Oq 2', 'price': null, 'photo': false});
  });
}
