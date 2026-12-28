import 'package:tamir_uy_mobile_flutter/utils/seller_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tamir_uy_mobile_flutter/l10n/app_localizations.dart';
import 'package:tamir_uy_mobile_flutter/models/business_profile.dart';
import 'package:tamir_uy_mobile_flutter/providers/business_provider.dart';
import 'package:tamir_uy_mobile_flutter/repositories/business_repository.dart';
import 'package:tamir_uy_mobile_flutter/screens/business/shop_products_screen.dart';
import 'package:tamir_uy_mobile_flutter/utils/wallpaper_brightness.dart';

class _FakeRepo implements BusinessRepository {
  final calls = <String>[];
  ModelSize? savedSize;
  List<ShopProduct> items = const [
    ShopProduct(
        id: 'a', name: 'Divan Milano', category: 'divan', priceUzs: 4500000,
        status: ModerationStatus.approved, isActive: true),
    ShopProduct(
        id: 'b', name: 'Stol', category: 'stol',
        status: ModerationStatus.rejected, isActive: false, moderationNote: 'Sifatsiz'),
  ];

  @override
  Future<List<ShopProduct>> fetchProducts() async => items;

  @override
  Future<ShopProduct> updateProduct(
    String id, {
    String? name,
    int? priceUzs,
    bool? isActive,
    ModelSize? size,
    List<String>? styles,
  }) async {
    savedSize = size;
    calls.add(styles == null ? 'update $id active=$isActive' : 'update $id styles=${styles.join(',')}');
    return items.first;
  }

  List<ShopWallpaper> wallpapers = [
    ShopWallpaper(
        id: 'w1', name: 'Gul oboy', url: '', status: 'pending', priceUzs: 85000,
        widthCm: 106, totalLengthM: 10, createdAt: DateTime(2026)),
    ShopWallpaper(
        id: 'w2', name: 'Chiziq', url: '', status: 'rejected', priceUzs: 90000,
        widthCm: 53, totalLengthM: 10.5, moderationNote: 'Xira rasm', createdAt: DateTime(2026)),
    ShopWallpaper(
        id: 'w3', name: 'Eski oboy', url: '', status: 'rejected', priceUzs: 70000,
        widthCm: 106, totalLengthM: 10, moderationNote: "Do'kon olib tashladi",
        createdAt: DateTime(2026)),
  ];

  @override
  Future<List<ShopWallpaper>> fetchWallpapers() async => wallpapers;

  @override
  Future<void> deleteWallpaper(String id) async => calls.add('delete $id');

  @override
  Future<ShopWallpaper> updateWallpaper(
    String id, {
    List<int>? bytes,
    String? filename,
    String? contentType,
    String? name,
    int? priceUzs,
    double? widthCm,
    double? totalLengthM,
    double? rapportCm,
    List<int>? originalBytes,
    String originalContentType = 'image/jpeg',
    double? brightness,
    WallpaperBrightnessMode? brightnessMode,
  }) async {
    calls.add('update-wp $id name=$name');
    return wallpapers.first;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError('${invocation.memberName}');
}

/// [f] inside the lists, not the status filter chips above them.
Finder _inList(Finder f) => find.descendant(of: find.byType(TabBarView), matching: f);

void main() {
  testWidgets('lists products with status; only approved ones have a visibility switch', (tester) async {
    final repo = _FakeRepo();
    await tester.pumpWidget(ProviderScope(
      overrides: [businessRepositoryProvider.overrideWithValue(repo)],
      child: const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale('uz'),
        home: ShopProductsScreen(),
      ),
    ));
    await tester.pumpAndSettle();

    expect(find.text('Divan Milano'), findsOneWidget);
    expect(find.text('4 500 000 so\'m'), findsOneWidget);
    expect(_inList(find.text('Tasdiqlangan')), findsOneWidget);
    expect(find.byType(Switch), findsOneWidget);

    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(repo.calls, ['update a active=false']);
  });

  testWidgets('back button has a tooltip', (tester) async {
    await tester.pumpWidget(ProviderScope(
      overrides: [businessRepositoryProvider.overrideWithValue(_FakeRepo())],
      child: const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale('uz'),
        home: ShopProductsScreen(),
      ),
    ));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Orqaga'), findsOneWidget);
  });

  testWidgets('editing measurements validates decimal precision and saves the three axes', (tester) async {
    final repo = _FakeRepo();
    await tester.binding.setSurfaceSize(const Size(800, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(ProviderScope(
      overrides: [businessRepositoryProvider.overrideWithValue(repo)],
      child: const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale('uz'),
        home: ShopProductsScreen(),
      ),
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Divan Milano'));
    await tester.pumpAndSettle();
    final fields = find.byType(TextFormField);
    for(final (i,text) in ['60,25','55.5','85.001'].indexed) {
      await tester.enterText(fields.at(i),text);
    }
    await tester.tap(find.text('Saqlash'));
    await tester.pumpAndSettle();
    expect(repo.calls,isEmpty);
    expect(find.textContaining('santimetrda kiriting'),findsOneWidget);
    await tester.enterText(fields.at(2),'85.01');
    await tester.tap(find.text('Saqlash'));
    await tester.pumpAndSettle();
    expect(repo.savedSize,(width:60.25,depth:55.5,height:85.01));
  });

  testWidgets('editing a product sends the styles picked, in the API order', (tester) async {
    final repo = _FakeRepo();
    await tester.binding.setSurfaceSize(const Size(800, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(ProviderScope(
      overrides: [businessRepositoryProvider.overrideWithValue(repo)],
      child: const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale('uz'),
        home: ShopProductsScreen(),
      ),
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Divan Milano'));
    await tester.pumpAndSettle();
    expect(find.text('Hamma uslubga mos'), findsOneWidget);
    await tester.tap(find.text('Loft'));
    await tester.pump();
    await tester.tap(find.text('Zamonaviy'));
    await tester.pumpAndSettle();
    expect(find.text('Hamma uslubga mos'), findsNothing);

    await tester.tap(find.text('Saqlash'));
    await tester.pumpAndSettle();
    expect(repo.calls, ['update a styles=zamonaviy,loft']);
  });

  Future<void> openWallpapers(WidgetTester tester, _FakeRepo repo) async {
    await tester.binding.setSurfaceSize(const Size(800, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(ProviderScope(
      overrides: [businessRepositoryProvider.overrideWithValue(repo)],
      child: const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale('uz'),
        home: ShopProductsScreen(),
      ),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Oboylar'));
    await tester.pumpAndSettle();
  }

  testWidgets('wallpapers tab: tiles with status, size, and the rejection reason', (tester) async {
    await openWallpapers(tester, _FakeRepo());
    expect(find.text('Gul oboy'), findsOneWidget);
    expect(find.text("85 000 so'm · 106 sm × 10 m"), findsOneWidget);
    expect(find.text("Ko'rib chiqilmoqda"), findsOneWidget);
    expect(_inList(find.text('Rad etilgan')), findsOneWidget);
    expect(find.text('Sabab: Xira rasm'), findsOneWidget);
    expect(find.textContaining('53 sm × 10.5 m'), findsOneWidget);
  });

  testWidgets('a shop-removed wallpaper shows "Olib tashlangan" and restores by name', (tester) async {
    final repo = _FakeRepo();
    await openWallpapers(tester, repo);
    expect(find.text('Olib tashlangan'), findsOneWidget);
    expect(find.text('Sabab: Do\'kon olib tashladi'), findsNothing);
    await tester.tap(find.text('Qaytarish'));
    await tester.pumpAndSettle();
    expect(repo.calls, ['update-wp w3 name=Eski oboy']);
  });

  testWidgets('deleting a wallpaper asks first, without promising permanent deletion', (tester) async {
    final repo = _FakeRepo();
    await openWallpapers(tester, repo);
    await tester.tap(find.byTooltip("O'chirish").first);
    await tester.pumpAndSettle();
    expect(find.text("Oboy Studio'dan olib tashlansinmi?"), findsOneWidget);
    expect(repo.calls, isEmpty);
    await tester.tap(find.descendant(
        of: find.byType(AlertDialog), matching: find.text("O'chirish")));
    await tester.pumpAndSettle();
    expect(repo.calls, ['delete w1']);
  });

  testWidgets('every furniture row shows an edit pencil that opens the edit sheet', (tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(ProviderScope(
      overrides: [businessRepositoryProvider.overrideWithValue(_FakeRepo())],
      child: const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale('uz'),
        home: ShopProductsScreen(),
      ),
    ));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Tahrirlash'), findsNWidgets(2));
    await tester.tap(find.byTooltip('Tahrirlash').first);
    await tester.pumpAndSettle();
    expect(find.widgetWithText(TextField, 'Divan Milano'), findsOneWidget);
  });

  testWidgets('wallpaper rows show an edit pencil before the bin, except removed ones', (tester) async {
    await openWallpapers(tester, _FakeRepo());
    // w1 pending, w2 rejected: editable; w3 removed by the shop: only "Qaytarish".
    expect(find.byTooltip('Tahrirlash'), findsNWidgets(2));
    final pencil = tester.getCenter(find.byTooltip('Tahrirlash').first).dx;
    final bin = tester.getCenter(find.byTooltip("O'chirish").first).dx;
    expect(pencil, lessThan(bin));
  });

  // QA 2026-12-04 (K15): with 11 products, even scrolled to the very bottom,
  // the «Yangi mahsulot» button covered the last row's switch.
  Future<void> pumpMany(WidgetTester tester, _FakeRepo repo) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(ProviderScope(
      overrides: [businessRepositoryProvider.overrideWithValue(repo)],
      child: const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale('uz'),
        home: ShopProductsScreen(),
      ),
    ));
    await tester.pumpAndSettle();
  }

  void expectClearOfFab(WidgetTester tester, Finder last) {
    final fab = tester.getRect(find.byType(FloatingActionButton));
    // QA 2026-12-08 #1: a few pixels of clearance read as «covered»; keep
    // a clear gap between the last row and the button.
    expect(tester.getRect(last).bottom + 16, lessThanOrEqualTo(fab.top),
        reason: 'the last row ends above the button');
  }

  testWidgets('the add button never covers the last product row', (tester) async {
    final repo = _FakeRepo()
      ..items = [
        for (var i = 0; i < 11; i++)
          ShopProduct(
              id: 'p$i', name: 'Mahsulot $i', category: 'divan', priceUzs: 100000,
              status: ModerationStatus.approved, isActive: true),
      ];
    await pumpMany(tester, repo);
    await tester.drag(find.byType(ListView).first, const Offset(0, -5000));
    await tester.pumpAndSettle();
    expectClearOfFab(tester, find.byType(Switch).last);
  });

  testWidgets('the add button never covers the last wallpaper row', (tester) async {
    final repo = _FakeRepo()
      ..wallpapers = [
        for (var i = 0; i < 11; i++)
          ShopWallpaper(
              id: 'w$i', name: 'Oboy $i', url: '', status: 'approved', priceUzs: 85000,
              widthCm: 106, totalLengthM: 10, createdAt: DateTime(2026)),
      ];
    await pumpMany(tester, repo);
    await tester.tap(find.text('Oboylar'));
    await tester.pumpAndSettle();
    final list = find.byType(ListView).last;
    // Twice: a lazy list's end is only an estimate during the first drag.
    for (var i = 0; i < 2; i++) {
      await tester.drag(list, const Offset(0, -5000));
      await tester.pumpAndSettle();
    }
    // The whole row (its Material), not only its title.
    expectClearOfFab(
        tester, find.ancestor(of: find.text('Oboy 10'), matching: find.byType(Material)).first);
  });
}
