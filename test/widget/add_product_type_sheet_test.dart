import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tamir_uy_mobile_flutter/l10n/app_localizations.dart';
import 'package:tamir_uy_mobile_flutter/screens/business/add_product_type_sheet.dart';

/// «Nima qo'shasiz?» (2026-12-12): furniture, wallpaper, tile, parquet, and paint (2026-12-14).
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
    for (final p in ['/business/products/new', '/business/add-wallpaper', '/business/add-tile', '/business/add-board', '/business/add-paint'])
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
  testWidgets('the sheet offers five kinds', (t) async {
    await _pump(t);
    for (final title in ['Mebel', 'Oboy', 'Kafel', 'Parket / laminat', "Bo'yoq"]) {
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
