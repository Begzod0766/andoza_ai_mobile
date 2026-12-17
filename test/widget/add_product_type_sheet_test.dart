import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tamir_uy_mobile_flutter/l10n/app_localizations.dart';
import 'package:tamir_uy_mobile_flutter/screens/business/add_product_type_sheet.dart';

/// «Nima qo'shasiz?» (2026-12-12): furniture, wallpaper, tile, parquet, paint, door and window (2026-12-14).
Future<GoRouter> _pump(WidgetTester t) async {
  await t.binding.setSurfaceSize(const Size(390, 844));
  addTearDown(() => t.binding.setSurfaceSize(null));
  final router = GoRouter(routes: [
    GoRoute(
      path: '/',
      builder: (_, _) => Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () => showAddProductTypeSheet(context),
            child: const Text('open'),
          ),
        ),
      ),
    ),
    for (final p in ['/business/products/new', '/business/add-wallpaper', '/business/add-tile', '/business/add-board', '/business/add-paint', '/business/add-door', '/business/add-window',
      for (final k in ['natyajnoy', 'gipsokarton', 'profil', 'led_lenta', 'galtel']) '/business/add-ceiling/$k',
      for (final k in ['rozetka', 'vyklyuchatel', 'kabel', 'shchit', 'chiroq']) '/business/add-electrical/$k',
      for (final k in ['smesitel', 'sifon', 'sochiq_quritgich', 'boyler', 'installyatsiya', 'santex_qism'])
        '/business/add-plumbing/$k',
      for (final k in ['plintus', 'radiator']) '/business/add-plinth-radiator/$k',
      for (final k in ['suvoq', 'shpatlyovka', 'grunt', 'plitka_yelimi', 'zatirka', 'gidro_mastika', 'gidro_lenta',
        'skinali', 'styajka', 'silikon']) '/business/add-building/$k'])
      GoRoute(path: p, builder: (_, _) => Scaffold(body: Text('page $p'))),
  ]);
  await t.pumpWidget(MaterialApp.router(
    routerConfig: router,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: const Locale('uz'),
  ));
  await t.tap(find.text('open'));
  await t.pumpAndSettle();
  return router;
}

void main() {
  testWidgets('the sheet offers thirteen kinds', (t) async {
    await _pump(t);
    for (final title in ['Mebel', 'Oboy', 'Kafel', 'Parket / laminat', "Bo'yoq", 'Eshik', 'Deraza', 'Shift', 'Elektr', 'Santexnika',
      'Plintus', 'Radiator', 'Qurilish materiallari']) {
      expect(find.text(title), findsOneWidget, reason: title);
    }
    expect(t.takeException(), isNull);
  });

  testWidgets('Kafel opens the tile form', (t) async {
    await _pump(t);
    await t.tap(find.text('Kafel'));
    await t.pumpAndSettle();
    expect(find.text('page /business/add-tile'), findsOneWidget);
  });

  testWidgets('Parket / laminat opens the board form', (t) async {
    await _pump(t);
    await t.tap(find.text('Parket / laminat'));
    await t.pumpAndSettle();
    expect(find.text('page /business/add-board'), findsOneWidget);
  });

  testWidgets("Bo'yoq opens the paint form", (t) async {
    await _pump(t);
    await t.ensureVisible(find.text("Bo'yoq"));
    await t.tap(find.text("Bo'yoq"));
    await t.pumpAndSettle();
    expect(find.text('page /business/add-paint'), findsOneWidget);
  });

  testWidgets('Eshik opens the door form and Deraza the window form', (t) async {
    await _pump(t);
    await t.ensureVisible(find.text('Eshik'));
    await t.tap(find.text('Eshik'));
    await t.pumpAndSettle();
    expect(find.text('page /business/add-door'), findsOneWidget);
    final router = GoRouter.of(t.element(find.text('page /business/add-door')));
    router.pop();
    await t.pumpAndSettle();
    await t.tap(find.text('open'));
    await t.pumpAndSettle();
    await t.ensureVisible(find.text('Deraza'));
    await t.tap(find.text('Deraza'));
    await t.pumpAndSettle();
    expect(find.text('page /business/add-window'), findsOneWidget);
  });

  testWidgets('Shift asks which ceiling material, then opens its form (2026-12-14)', (t) async {
    await _pump(t);
    await t.ensureVisible(find.text('Shift'));
    await t.tap(find.text('Shift'));
    await t.pumpAndSettle();
    for (final title in ['Natyajnoy plyonka', 'Gipsokarton', 'Profil', 'LED lenta', 'Galtel']) {
      expect(find.text(title), findsOneWidget, reason: title);
    }
    await t.tap(find.text('LED lenta'));
    await t.pumpAndSettle();
    expect(find.text('page /business/add-ceiling/led_lenta'), findsOneWidget);
  });

  testWidgets('Elektr asks which electrical product, then opens its form (2026-12-14)', (t) async {
    await _pump(t);
    await t.ensureVisible(find.text('Elektr'));
    await t.tap(find.text('Elektr'));
    await t.pumpAndSettle();
    for (final title in ['Rozetka', 'Kalit (vyklyuchatel)', 'Kabel', 'Elektr shchiti', 'Chiroq']) {
      expect(find.text(title), findsOneWidget, reason: title);
    }
    await t.tap(find.text('Kabel'));
    await t.pumpAndSettle();
    expect(find.text('page /business/add-electrical/kabel'), findsOneWidget);
  });

  testWidgets('Santexnika asks which plumbing part, then opens its form (2026-12-14)', (t) async {
    await _pump(t);
    await t.ensureVisible(find.text('Santexnika'));
    await t.tap(find.text('Santexnika'));
    await t.pumpAndSettle();
    for (final title in ['Smesitel', 'Sifon va trap', 'Sochiq quritgich', 'Boyler', 'Installyatsiya', 'Kran va boshqa qismlar']) {
      expect(find.text(title), findsOneWidget, reason: title);
    }
    await t.tap(find.text('Sochiq quritgich'));
    await t.pumpAndSettle();
    expect(find.text('page /business/add-plumbing/sochiq_quritgich'), findsOneWidget);
  });

  testWidgets('Plintus and Radiator open their forms straight away (2026-12-14)', (t) async {
    final router = await _pump(t);
    await t.ensureVisible(find.text('Plintus'));
    await t.tap(find.text('Plintus'));
    await t.pumpAndSettle();
    expect(find.text('page /business/add-plinth-radiator/plintus'), findsOneWidget);
    router.pop();
    await t.pumpAndSettle();
    await t.tap(find.text('open'));
    await t.pumpAndSettle();
    await t.ensureVisible(find.text('Radiator'));
    await t.tap(find.text('Radiator'));
    await t.pumpAndSettle();
    expect(find.text('page /business/add-plinth-radiator/radiator'), findsOneWidget);
  });

  testWidgets('Qurilish materiallari asks which material, then opens its form (2026-12-14, step 7)', (t) async {
    await _pump(t);
    await t.ensureVisible(find.text('Qurilish materiallari'));
    await t.tap(find.text('Qurilish materiallari'));
    await t.pumpAndSettle();
    expect(find.text('Qaysi material?'), findsOneWidget);
    for (final title in ['Suvoq (shtukaturka)', 'Shpaklyovka', 'Grunt', 'Kafel yelimi', 'Zatirka', 'Gidroizolyatsiya mastikasi',
      'Gidroizolyatsiya lentasi', 'Skinali (shisha fartuk)', 'Styajka aralashmasi', 'Sanitariya silikoni']) {
      expect(find.text(title), findsOneWidget, reason: title);
    }
    await t.ensureVisible(find.text('Grunt'));
    await t.tap(find.text('Grunt'));
    await t.pumpAndSettle();
    expect(find.text('page /business/add-building/grunt'), findsOneWidget);
  });

  // 2026-12-17: a seller who opened the wrong group had no way back to «Nima qo'shasiz?» but to close
  // the sheet and start again. Each second sheet now has a back arrow beside its title.
  for (final (card, title) in [
    ('Shift', 'Qaysi shift materiali?'),
    ('Elektr', 'Qaysi elektr mahsuloti?'),
    ('Santexnika', 'Qaysi santexnika qismi?'),
    ('Qurilish materiallari', 'Qaysi material?'),
  ]) {
    testWidgets('the back arrow on «$title» returns to «Nima qo\'shasiz?»', (t) async {
      final router = await _pump(t);
      await t.ensureVisible(find.text(card));
      await t.tap(find.text(card));
      await t.pumpAndSettle();
      expect(find.text(title), findsOneWidget);
      await t.tap(find.byTooltip('Orqaga'));
      await t.pumpAndSettle();
      expect(find.text(title), findsNothing);
      expect(find.text('Mebel'), findsOneWidget);
      expect(router.routerDelegate.currentConfiguration.uri.path, '/');
      // The first sheet still works after coming back.
      await t.tap(find.text('Kafel'));
      await t.pumpAndSettle();
      expect(find.text('page /business/add-tile'), findsOneWidget);
    });
  }

  testWidgets('closing the ceiling sheet opens nothing', (t) async {
    final router = await _pump(t);
    await t.ensureVisible(find.text('Shift'));
    await t.tap(find.text('Shift'));
    await t.pumpAndSettle();
    await t.tapAt(const Offset(10, 10));
    await t.pumpAndSettle();
    expect(router.routerDelegate.currentConfiguration.uri.path, '/');
  });

  testWidgets('fits a 320 pt phone in Russian at text scale 1.3', (t) async {
    await t.binding.setSurfaceSize(const Size(320, 640));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('ru'),
      home: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: const TextScaler.linear(1.3)),
          child: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => showAddProductTypeSheet(context),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    ));
    await t.tap(find.text('open'));
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
  });
}
