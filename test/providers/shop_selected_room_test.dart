import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:riverpod/riverpod.dart';
import 'package:tamir_uy_mobile_flutter/models/api/api.dart';
import 'package:tamir_uy_mobile_flutter/models/room_model.dart';
import 'package:tamir_uy_mobile_flutter/providers/apartment_provider.dart';
import 'package:tamir_uy_mobile_flutter/providers/catalog_provider.dart';
import 'package:tamir_uy_mobile_flutter/providers/room_provider.dart';
import 'package:tamir_uy_mobile_flutter/providers/shop_provider.dart';

/// Review #08 (2026-12-20): with a room picked in Do'kon but the room list
/// still loading (or failed, or the room gone), S2 quietly computed the
/// quantities for the active room instead.
const _laminat = Material(
  id: 'lam',
  storeId: 's1',
  category: 'laminat',
  nameUz: 'Laminat',
  unit: 'm2',
  priceUzs: 100000,
);

Apartment _apt(List<RoomOut> rooms) => Apartment(
      id: 'a1',
      userId: 'u',
      name: 'Uy',
      createdAt: DateTime(2026),
      rooms: rooms,
    );

final _big = RoomOut(
  id: 'r30',
  apartmentId: 'a1',
  name: 'Zal',
  updatedAt: DateTime(2026),
  floorArea: 30,
  netWallArea: 60,
);

void main() {
  late List<Future<List<Apartment>> Function()> answers;
  late ProviderContainer c;

  Future<ProviderContainer> start() async {
    c = ProviderContainer(overrides: [
      materialsProvider(null).overrideWith((ref) async => [_laminat]),
      storesProvider.overrideWith((ref) async => const <Store>[]),
      apartmentsProvider.overrideWith((ref) => answers.removeAt(0)()),
    ]);
    addTearDown(c.dispose);
    // Keep the lists alive as S2 does.
    c.listen(apartmentsProvider, (_, _) {});
    c.listen(materialsProvider(null), (_, _) {});
    c.listen(storesProvider, (_, _) {});
    await c.read(materialsProvider(null).future);
    await c.read(storesProvider.future);
    // The active room is 3 × 4 = 12 m².
    c.read(activeRoomProvider.notifier).setLocal(Room(
          id: 'local',
          name: 'Kichik',
          dimensions: const RoomDimensions(width: 3, height: 2.8, length: 4),
          createdAt: DateTime(2026),
        ));
    return c;
  }

  double? laminatQty() => c
      .read(shopCatalogProvider)
      .firstWhere((p) => p.id == 'lam')
      .projectQuantity;

  test('selected room, list still loading: no quantities from the 12 m² room',
      () async {
    answers = [() => Completer<List<Apartment>>().future];
    await start();
    c.read(selectedShopRoomIdProvider.notifier).state = 'r30';
    expect(laminatQty(), isNot(13.2));
    expect(laminatQty(), isNull);
    expect(c.read(projectMaterialsSummaryProvider).$1, isNull);
    expect(c.read(projectMaterialsProvider), isEmpty);
  });

  test('selected room, list failed: no quantities from the 12 m² room',
      () async {
    answers = [() => Future.error(Exception('offline'))];
    await start();
    c.read(selectedShopRoomIdProvider.notifier).state = 'r30';
    await Future<void>.delayed(Duration.zero);
    expect(c.read(apartmentsProvider).hasError, isTrue);
    expect(laminatQty(), isNull);
    expect(c.read(projectMaterialsSummaryProvider).$1, isNull);
  });

  test('selected room loaded: its own 30 m², also while the list reloads',
      () async {
    final reload = Completer<List<Apartment>>();
    answers = [
      () async => [_apt([_big])],
      () => reload.future,
    ];
    await start();
    await c.read(apartmentsProvider.future);
    c.read(selectedShopRoomIdProvider.notifier).state = 'r30';
    expect(laminatQty(), 33.0);
    expect(c.read(projectMaterialsSummaryProvider).$1, 30);

    c.invalidate(apartmentsProvider);
    expect(c.read(apartmentsProvider).isLoading, isTrue);
    expect(laminatQty(), isNot(13.2));
    expect(c.read(projectMaterialsSummaryProvider).$1, isNot(12));
  });

  test('selected room deleted: the pick is cleared, the active room is used',
      () async {
    answers = [
      () async => [_apt([_big])],
      () async => [_apt(const [])],
    ];
    await start();
    await c.read(apartmentsProvider.future);
    c.read(selectedShopRoomIdProvider.notifier).state = 'r30';
    expect(laminatQty(), 33.0);

    c.invalidate(apartmentsProvider);
    await c.read(apartmentsProvider.future);
    await Future<void>.delayed(Duration.zero);
    expect(c.read(selectedShopRoomIdProvider), isNull);
    expect(laminatQty(), 13.2);
  });

  test('nothing selected: the active room, as before', () async {
    answers = [() => Completer<List<Apartment>>().future];
    await start();
    expect(laminatQty(), 13.2);
    expect(c.read(projectMaterialsSummaryProvider).$1, 12);
  });
}
