// The seller panel's first-time tour (2026-12-15): add a product, moderation,
// where the status shows, and the "?" that replays it.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tamir_uy_mobile_flutter/features/tour/seller_tour.dart';
import 'package:tamir_uy_mobile_flutter/l10n/app_localizations.dart';
import 'package:tamir_uy_mobile_flutter/models/business_profile.dart';
import 'package:tamir_uy_mobile_flutter/models/seller_material.dart';
import 'package:tamir_uy_mobile_flutter/providers/business_provider.dart';
import 'package:tamir_uy_mobile_flutter/screens/home/seller_panel_screen.dart';

late AppLocalizations l10n;

const _shopOwner = AccountRoles(
  roles: ['user', 'shop_owner'],
  storeStatus: ModerationStatus.approved,
  storeName: "Mening Do'konim",
);

const _stats = SellerStats(
  productsTotal: 1,
  productsApproved: 0,
  productsPending: 1,
  visible: 0,
  inquiriesTotal: 0,
  inquiriesNew: 0,
  placementsTotal: 0,
);

Future<void> _pump(WidgetTester t, {required bool done}) async {
  t.view.physicalSize = const Size(402, 874);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  SharedPreferences.setMockInitialValues({if (done) sellerTourDoneKey: true});
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => const SellerTourLauncher(child: SellerPanelScreen()),
      ),
    ],
  );
  await t.pumpWidget(
    ProviderScope(
      overrides: [
        accountRolesProvider.overrideWith((ref) async => _shopOwner),
        myStatsProvider.overrideWith((ref) async => _stats),
        myProductsProvider.overrideWith(
          (ref) async => const [
            ShopProduct(
              id: 'p1',
              name: 'Moyka',
              category: 'moyka',
              priceUzs: 900000,
              status: ModerationStatus.pending,
              isActive: false,
            ),
          ],
        ),
        shopWallpapersProvider.overrideWith((ref) async => const <ShopWallpaper>[]),
        shopMaterialsProvider.overrideWith((ref) async => const <SellerMaterial>[]),
        mySellerOrdersProvider.overrideWith((ref) async => const <SellerOrder>[]),
      ],
      child: MaterialApp.router(
        routerConfig: router,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('uz'),
      ),
    ),
  );
  await t.pump();
}

Future<void> _settle(WidgetTester t, {int ms = 3000}) async {
  for (var i = 0; i < ms ~/ 500; i++) {
    await t.pump(const Duration(milliseconds: 500));
  }
}

Future<bool> _done() async =>
    (await SharedPreferences.getInstance()).getBool(sellerTourDoneKey) ?? false;

void main() {
  setUpAll(() async {
    l10n = await AppLocalizations.delegate.load(const Locale('uz'));
  });

  testWidgets('first open: four steps, add → moderation → status → help', (t) async {
    await _pump(t, done: false);
    await _settle(t);
    expect(find.text(l10n.sellerTourAddBody), findsOneWidget);
    expect(find.text('1/4'), findsOneWidget);
    for (final body in [l10n.sellerTourModerationBody, l10n.sellerTourStatusBody, l10n.homeTourHelpBody]) {
      await t.tap(find.text(l10n.tourNext));
      await _settle(t);
      expect(find.text(body), findsOneWidget);
    }
    await t.tap(find.text(l10n.tourDone));
    await _settle(t);
    expect(find.text(l10n.homeTourHelpBody), findsNothing);
    expect(await t.runAsync(_done), isTrue);
  });

  testWidgets('skip closes it and marks it seen', (t) async {
    await _pump(t, done: false);
    await _settle(t);
    await t.tap(find.text(l10n.tourSkip));
    await _settle(t);
    expect(find.text(l10n.sellerTourAddBody), findsNothing);
    expect(await t.runAsync(_done), isTrue);
  });

  testWidgets('seen once: no auto-start, the ? button replays it', (t) async {
    await _pump(t, done: true);
    await _settle(t);
    expect(find.text(l10n.sellerTourAddBody), findsNothing);
    expect(find.byType(SellerTourHelpButton), findsOneWidget);
    await t.tap(find.byType(SellerTourHelpButton));
    await t.pump();
    await _settle(t);
    expect(find.text(l10n.sellerTourAddBody), findsOneWidget);
  });

  test('the add step names every kind in the add-product sheet', () {
    // tile+board, paint, door+window, ceiling, electrical, plumbing,
    // plinth, radiator, building materials; furniture and wallpaper too.
    for (final word in ['mebel', 'oboy', 'kafel', "bo'yoq", 'eshik', 'ship', 'elektr', 'santexnika', 'plintus', 'radiator', 'qurilish']) {
      expect(l10n.sellerTourAddBody.toLowerCase(), contains(word));
    }
  });
}
