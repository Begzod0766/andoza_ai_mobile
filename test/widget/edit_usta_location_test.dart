import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:tamir_uy_mobile_flutter/l10n/app_localizations.dart';
import 'package:tamir_uy_mobile_flutter/models/business_profile.dart';
import 'package:tamir_uy_mobile_flutter/providers/business_provider.dart';
import 'package:tamir_uy_mobile_flutter/repositories/business_repository.dart';
import 'package:tamir_uy_mobile_flutter/screens/business/edit_usta_screen.dart';
import 'package:tamir_uy_mobile_flutter/widgets/common/location_picker.dart';

class _FakeRepo implements BusinessRepository {
  _FakeRepo(this.profile);
  final UstaProfile profile;
  LatLng? savedPoint;
  bool saved = false;

  @override
  Future<UstaProfile?> fetchUsta() async => profile;

  @override
  Future<UstaProfile> updateUsta({
    String? name,
    UstaTrade? trade,
    String? district,
    String? phone,
    String? telegram,
    int? priceMin,
    int? priceMax,
    LatLng? point,
  }) async {
    saved = true;
    savedPoint = point;
    return profile;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError('${invocation.memberName}');
}

UstaProfile _usta({double? lat, double? lng}) => UstaProfile(
      id: 'u1',
      name: 'Aziz usta',
      status: ModerationStatus.approved,
      trade: UstaTrade.elektrik,
      district: 'Chilonzor',
      phone: '+998901234567',
      lat: lat,
      lng: lng,
    );

Widget _app(_FakeRepo repo) {
  final router = GoRouter(
    initialLocation: '/edit',
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => const Scaffold(body: Text('biznes')),
        routes: [GoRoute(path: 'edit', builder: (_, _) => const EditUstaScreen())],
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

void _tall(WidgetTester tester) {
  tester.view.physicalSize = const Size(800, 1800);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

void main() {
  test('the profile reads its map point from the API', () {
    final u = UstaProfile.fromJson({
      'id': 'u1',
      'name': 'Aziz',
      'status': 'approved',
      'lat': 41.311081,
      'lng': 69.240562,
    });
    expect((u.lat, u.lng), (41.311081, 69.240562));
    final none = UstaProfile.fromJson({'id': 'u1', 'name': 'Aziz', 'status': 'approved'});
    expect((none.lat, none.lng), (null, null));
  });

  testWidgets('a profile without a point says so and offers the map', (tester) async {
    _tall(tester);
    await tester.pumpWidget(_app(_FakeRepo(_usta())));
    await tester.pumpAndSettle();
    expect(find.text('Xaritada joy tanlanmagan'), findsOneWidget);
    expect(find.text('Xaritadan tanlash'), findsOneWidget);
    expect(find.byKey(const ValueKey('location-preview')), findsNothing);
  });

  testWidgets('a saved point is shown on a small map', (tester) async {
    _tall(tester);
    await tester.pumpWidget(_app(_FakeRepo(_usta(lat: 41.3, lng: 69.2))));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('location-preview')), findsOneWidget);
    expect(find.text("O'zgartirish"), findsOneWidget);
    expect(find.text('Xaritada joy tanlanmagan'), findsNothing);
  });

  testWidgets('pick a point on the map, see it on the form, and save it', (tester) async {
    _tall(tester);
    final repo = _FakeRepo(_usta());
    await tester.pumpWidget(_app(repo));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Xaritadan tanlash'));
    await tester.pumpAndSettle();
    expect(find.byType(LocationPickerScreen), findsOneWidget);

    // Nothing chosen yet: the confirm button waits for a tap on the map.
    final confirm = find.widgetWithText(FilledButton, 'Shu joyni tanlash');
    expect(tester.widget<FilledButton>(confirm).onPressed, isNull);

    await tester.tap(find.byType(FlutterMap));
    // flutter_map holds a single tap until the double-tap window has passed.
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();
    expect(tester.widget<FilledButton>(confirm).onPressed, isNotNull);
    await tester.tap(confirm);
    await tester.pumpAndSettle();

    expect(find.byType(LocationPickerScreen), findsNothing);
    expect(find.byKey(const ValueKey('location-preview')), findsOneWidget);

    await tester.tap(find.text('Saqlash'));
    await tester.pumpAndSettle();
    expect(repo.saved, isTrue);
    expect(repo.savedPoint, isNotNull);
  });

  testWidgets('saving without touching the location does not send one', (tester) async {
    _tall(tester);
    final repo = _FakeRepo(_usta(lat: 41.3, lng: 69.2));
    await tester.pumpWidget(_app(repo));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Saqlash'));
    await tester.pumpAndSettle();
    expect(repo.saved, isTrue);
    expect(repo.savedPoint, isNull);
  });
}
