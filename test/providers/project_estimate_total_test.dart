import 'package:flutter_test/flutter_test.dart';
import 'package:riverpod/riverpod.dart';
import 'package:tamir_uy_mobile_flutter/models/api/api.dart';
import 'package:tamir_uy_mobile_flutter/providers/apartment_provider.dart';
import 'package:tamir_uy_mobile_flutter/providers/estimate_api_provider.dart';
import 'package:tamir_uy_mobile_flutter/repositories/estimate_repository.dart';

/// Answers each room's preview with a fixed server total.
class _FakeEstimates implements EstimateRepository {
  _FakeEstimates(this.totals);
  Map<String, int> totals;
  final calls = <String>[];

  @override
  Future<Estimate> preview(String roomId) async {
    calls.add(roomId);
    final t = totals[roomId]!;
    return Estimate(
      id: 'e-$roomId',
      roomId: roomId,
      totalUzs: t,
      totalMin: t,
      totalMax: t,
      createdAt: DateTime(2026),
    );
  }

  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError();
}

/// Every room at version 1 (its `updated_at`, as the card keys it).
Map<String, int> _v1(List<String> ids) => {for (final id in ids) id: 1};

/// Shows the card total for [rooms] (like a mounted Home card), waits for it,
/// and returns it with the subscription — close it to "leave" Home.
Future<(int, ProviderSubscription<AsyncValue<int>>)> _show(
  ProviderContainer c,
  Map<String, int> rooms,
) async {
  final provider = projectEstimateTotalProvider(projectEstimateKey(rooms));
  final sub = c.listen(provider, (_, _) {});
  addTearDown(sub.close);
  for (var i = 0; i < 10 && !sub.read().hasValue; i++) {
    await Future<void>.delayed(Duration.zero);
  }
  return (sub.read().requireValue, sub);
}

Future<int> _total(ProviderContainer c, Map<String, int> rooms) async =>
    (await _show(c, rooms)).$1;

ProviderContainer _container(_FakeEstimates repo,
    {List<Apartment> Function()? apartments}) {
  final c = ProviderContainer(overrides: [
    estimateRepositoryProvider.overrideWithValue(repo),
    apartmentsProvider.overrideWith((ref) async => apartments?.call() ?? const []),
  ]);
  addTearDown(c.dispose);
  return c;
}

Apartment _flat(String roomId, DateTime updatedAt) => Apartment(
      id: 'flat',
      userId: 'u',
      name: 'Uy',
      createdAt: DateTime(2026),
      rooms: [
        RoomOut(id: roomId, apartmentId: 'flat', name: 'Xona', updatedAt: updatedAt),
      ],
    );

void main() {
  tearDown(() => estimateCacheClock = DateTime.now);

  // QA 2026-12-03/04 (J1): the Uy card read 34.9 mln for a living room the
  // Studio priced at 64.1 mln, and dropped to 20.1 → 17.1 mln as rooms were
  // added, because it priced only the last-edited room with the app's own
  // formula. It must show the Studio's figure, summed over the flat.
  test('the card smeta is the Studio smeta, summed over every room', () async {
    final c = _container(_FakeEstimates({
      'mehmonxona': 64100000,
      'yotoqxona': 23300000,
      'hammom': 17400000,
    }));

    expect(await _total(c, _v1(['mehmonxona'])), 64100000);
    expect(
      await _total(c, _v1(['hammom', 'mehmonxona', 'yotoqxona'])),
      64100000 + 23300000 + 17400000,
    );
  });

  test('adding a room never lowers the card total', () async {
    final c = _container(_FakeEstimates({'a': 30000000, 'b': 5000000}));
    final one = await _total(c, _v1(['a']));
    final two = await _total(c, _v1(['a', 'b']));
    expect(two, greaterThan(one));
  });

  test('the key does not depend on room order', () {
    expect(
      projectEstimateKey({'b': 1, 'a': 2}),
      projectEstimateKey({'a': 2, 'b': 1}),
    );
  });

  // Prod 2026-12: estimate/preview was the most-called request — every switch
  // to Xaridor rebuilt Home and priced every card's rooms again.
  group('cache', () {
    test('leaving Home and coming back twice sends no new preview', () async {
      final repo = _FakeEstimates({'a': 10000000, 'b': 2000000});
      final c = _container(repo);
      final rooms = _v1(['a', 'b']);

      final (first, sub) = await _show(c, rooms);
      expect(first, 12000000);
      expect(repo.calls, hasLength(2));

      sub.close(); // → seller mode
      await Future<void>.delayed(Duration.zero);
      final (_, sub2) = await _show(c, rooms); // ← buyer mode
      sub2.close();
      await Future<void>.delayed(Duration.zero);
      final provider = projectEstimateTotalProvider(projectEstimateKey(rooms));
      final sub3 = c.listen(provider, (_, _) {});
      addTearDown(sub3.close);
      // The number is there at once — no loading frame.
      expect(sub3.read().valueOrNull, 12000000);
      expect(repo.calls, hasLength(2), reason: 'no request on mode switches');
    });

    test('a refetched project list with the same rooms sends nothing', () async {
      final repo = _FakeEstimates({'a': 10000000});
      final c = _container(repo, apartments: () => [_flat('a', DateTime.utc(2026))]);
      final apartments = c.listen(apartmentsProvider, (_, _) {});
      addTearDown(apartments.close);
      await c.read(apartmentsProvider.future);
      await _total(c, _v1(['a']));

      c.invalidate(apartmentsProvider);
      await c.read(apartmentsProvider.future);
      await Future<void>.delayed(Duration.zero);
      expect(repo.calls, ['a']);
    });

    test('an edited room (new updated_at) is priced exactly once more', () async {
      final repo = _FakeEstimates({'a': 10000000, 'b': 1000000});
      final c = _container(repo);
      expect(await _total(c, {'a': 1, 'b': 1}), 11000000);

      repo.totals = {'a': 25000000, 'b': 1000000};
      expect(await _total(c, {'a': 2, 'b': 1}), 26000000);
      expect(repo.calls, ['a', 'b', 'a'], reason: 'only the edited room');
    });

    test('a stale number shows at once and refreshes in the background', () async {
      var now = DateTime(2026, 12, 10, 12);
      estimateCacheClock = () => now;
      final repo = _FakeEstimates({'a': 10000000});
      final c = _container(repo);
      final (_, sub) = await _show(c, _v1(['a']));
      sub.close();
      await Future<void>.delayed(Duration.zero);

      // Back within the cache time: nothing.
      now = now.add(const Duration(minutes: 4));
      final (_, sub2) = await _show(c, _v1(['a']));
      sub2.close();
      await Future<void>.delayed(Duration.zero);
      expect(repo.calls, hasLength(1));

      // Back after it: the old number at once, one refresh behind it.
      repo.totals = {'a': 12000000};
      now = now.add(const Duration(minutes: 6));
      final provider = projectEstimateTotalProvider(projectEstimateKey(_v1(['a'])));
      final sub3 = c.listen(provider, (_, _) {});
      addTearDown(sub3.close);
      expect(sub3.read().valueOrNull, 10000000);
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);
      expect(sub3.read().valueOrNull, 12000000);
      expect(repo.calls, hasLength(2));
    });
  });

  // Finishes, wiring and the stage live in their own tables: a Studio visit
  // can change the smeta without moving the room's updated_at.
  group('leaving the Studio', () {
    test('room unchanged on the server: priced once more', () async {
      final repo = _FakeEstimates({'a': 10000000});
      final at = DateTime.utc(2026, 12, 10);
      final c = _container(repo, apartments: () => [_flat('a', at)]);
      final apartments = c.listen(apartmentsProvider, (_, _) {});
      addTearDown(apartments.close);
      await c.read(apartmentsProvider.future);
      final rooms = {'a': at.microsecondsSinceEpoch};
      await _total(c, rooms);

      repo.totals = {'a': 14000000};
      await refreshAfterStudio(c, 'a');
      for (var i = 0; i < 3; i++) {
        await Future<void>.delayed(Duration.zero);
      }
      expect(await _total(c, rooms), 14000000);
      expect(repo.calls, ['a', 'a']);
    });

    test('room edited on the server: priced once (by its new key)', () async {
      final repo = _FakeEstimates({'a': 10000000});
      var at = DateTime.utc(2026, 12, 10);
      final c = _container(repo, apartments: () => [_flat('a', at)]);
      final apartments = c.listen(apartmentsProvider, (_, _) {});
      addTearDown(apartments.close);
      await c.read(apartmentsProvider.future);
      final (_, oldCard) = await _show(c, {'a': at.microsecondsSinceEpoch});

      at = DateTime.utc(2026, 12, 10, 1);
      repo.totals = {'a': 14000000};
      await refreshAfterStudio(c, 'a');
      oldCard.close(); // Home rebuilds with the new project list
      expect(await _total(c, {'a': at.microsecondsSinceEpoch}), 14000000);
      expect(repo.calls, ['a', 'a']);
    });
  });
}
