import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:tamir_uy_mobile_flutter/l10n/app_localizations.dart';
import 'package:tamir_uy_mobile_flutter/models/business_profile.dart';
import 'package:tamir_uy_mobile_flutter/providers/business_provider.dart';
import 'package:tamir_uy_mobile_flutter/repositories/business_repository.dart';
import 'package:tamir_uy_mobile_flutter/screens/business/edit_shop_screen.dart';

class _FakeRepo implements BusinessRepository {
  Map<String, Object?>? updated;

  @override
  Future<ShopProfile?> fetchShop() async => const ShopProfile(
        id: 's1',
        name: 'Laminat uyi',
        status: ModerationStatus.approved,
        address: 'Chilonzor 9',
        landmark: 'Metro yonida',
        point: LatLng(41.28, 69.2),
      );

  @override
  Future<ShopProfile> updateShop({
    String? name,
    String? district,
    String? phone,
    String? telegram,
    String? address,
    String? landmark,
    LatLng? point,
    bool clearPoint = false,
  }) async {
    updated = {'address': address, 'landmark': landmark, 'point': point, 'clearPoint': clearPoint};
    return ShopProfile(id: 's1', name: name ?? '', status: ModerationStatus.approved);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError('${invocation.memberName}');
}

Widget _app(_FakeRepo repo) {
  final router = GoRouter(
    initialLocation: '/edit',
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => const Scaffold(body: Text('biznes')),
        routes: [GoRoute(path: 'edit', builder: (_, _) => const EditShopScreen())],
      ),
    ],
  );
  return ProviderScope(
    overrides: [businessRepositoryProvider.overrideWithValue(repo)],
    child: MaterialApp.router(
      routerConfig: router,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('uz'),
    ),
  );
}

void main() {
  testWidgets('the shop edit form shows the saved address, landmark and point', (tester) async {
    tester.view.physicalSize = const Size(800, 1800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final repo = _FakeRepo();
    await tester.pumpWidget(_app(repo));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(TextField, 'Chilonzor 9'), findsOneWidget);
    expect(find.widgetWithText(TextField, 'Metro yonida'), findsOneWidget);
    expect(find.textContaining('Joy belgilandi'), findsOneWidget);

    // Unchanged point: not sent again.
    await tester.tap(find.text('Saqlash'));
    await tester.pumpAndSettle();
    expect(repo.updated, {'address': 'Chilonzor 9', 'landmark': 'Metro yonida', 'point': null, 'clearPoint': false});
  });

  testWidgets('removing the point on the edit form clears it on the server', (tester) async {
    tester.view.physicalSize = const Size(800, 1800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final repo = _FakeRepo();
    await tester.pumpWidget(_app(repo));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Olib tashlash'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Metro yonida'), '');
    await tester.tap(find.text('Saqlash'));
    await tester.pumpAndSettle();
    expect(repo.updated, {'address': 'Chilonzor 9', 'landmark': '', 'point': null, 'clearPoint': true});
  });
}
