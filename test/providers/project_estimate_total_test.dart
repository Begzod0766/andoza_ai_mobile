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

Future<int> _total(ProviderContainer c, List<String> roomIds) async {
  final key = projectEstimateKey(roomIds);
  final sub = c.listen(projectEstimateTotalProvider(key), (_, _) {});
  addTearDown(sub.close);
  return c.read(projectEstimateTotalProvider(key).future);
}

void main() {
  // QA 2026-12-03/04 (J1): the Uy card read 34.9 mln for a living room the
  // Studio priced at 64.1 mln, and dropped to 20.1 → 17.1 mln as rooms were
  // added, because it priced only the last-edited room with the app's own
  // formula. It must show the Studio's figure, summed over the flat.
  test('the card smeta is the Studio smeta, summed over every room', () async {
    final repo = _FakeEstimates({
      'mehmonxona': 64100000,
      'yotoqxona': 23300000,
      'hammom': 17400000,
    });
    final c = ProviderContainer(overrides: [
      estimateRepositoryProvider.overrideWithValue(repo),
      apartmentsProvider.overrideWith((ref) async => const []),
    ]);
    addTearDown(c.dispose);

    expect(await _total(c, ['mehmonxona']), 64100000);
    expect(
      await _total(c, ['hammom', 'mehmonxona', 'yotoqxona']),
      64100000 + 23300000 + 17400000,
    );
  });

  test('adding a room never lowers the card total', () async {
    final c = ProviderContainer(overrides: [
      estimateRepositoryProvider
          .overrideWithValue(_FakeEstimates({'a': 30000000, 'b': 5000000})),
      apartmentsProvider.overrideWith((ref) async => const []),
    ]);
    addTearDown(c.dispose);
    final one = await _total(c, ['a']);
    final two = await _total(c, ['a', 'b']);
    expect(two, greaterThan(one));
  });

  // Rooms are edited in the web Studio, behind the app's back; leaving the
  // Studio refetches the project list, and the card must not keep the price
  // it had before.
  test('a refetched project list prices the rooms again', () async {
    final repo = _FakeEstimates({'a': 10000000});
    final c = ProviderContainer(overrides: [
      estimateRepositoryProvider.overrideWithValue(repo),
      apartmentsProvider.overrideWith((ref) async => const []),
    ]);
    addTearDown(c.dispose);
    final apartments = c.listen(apartmentsProvider, (_, _) {});
    addTearDown(apartments.close);
    await c.read(apartmentsProvider.future);
    expect(await _total(c, ['a']), 10000000);

    repo.totals = {'a': 25000000};
    c.invalidate(apartmentsProvider);
    await c.read(apartmentsProvider.future);
    await Future<void>.delayed(Duration.zero);
    expect(
      await c.read(projectEstimateTotalProvider(projectEstimateKey(['a'])).future),
      25000000,
    );
  });

  test('the key does not depend on room order', () {
    expect(projectEstimateKey(['b', 'a']), projectEstimateKey(['a', 'b']));
  });
}
