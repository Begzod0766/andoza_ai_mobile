import 'package:flutter/foundation.dart';
import 'package:riverpod/riverpod.dart';

import '../models/api/api.dart';
import '../repositories/estimate_repository.dart';
import 'apartment_provider.dart';
import 'auth_provider.dart';

/// Backend smeta (estimate) repository.
final estimateRepositoryProvider = Provider<EstimateRepository>((ref) {
  return EstimateRepository(ref.watch(apiClientProvider));
});

/// A live server-computed smeta preview for a persisted room, by room id.
///
/// This is the authoritative estimate. Screens fall back to the client-side
/// `estimateProvider` when no room is persisted yet or the backend is
/// unreachable.
final estimatePreviewProvider =
    FutureProvider.autoDispose.family<Estimate, String>((ref, roomId) {
  // A guest's smeta skips AI and market prices; once they sign up (over a
  // still-open estimate screen) it is priced in full.
  ref.watch(authStateProvider.select((s) => s.isGuest));
  return ref.watch(estimateRepositoryProvider).preview(roomId);
});

/// How long a card's smeta is trusted before it is priced again.
///
/// Switching modes (Xaridor ⇄ Sotuvchi ⇄ Usta) swaps the whole Home, and every
/// return to Xaridor used to POST `estimate/preview` for each room of each
/// card — the most-called request on prod (2026-12). A card now keeps its
/// figure per room *version* (the room's `updated_at`), so only an edit asks
/// again; this bounds how stale prices (shop and market prices move without
/// touching the room) may get. Same span as `businessCacheTime`.
const estimateCacheTime = Duration(minutes: 5);

/// The clock [estimateCacheTime] is measured with; tests move it.
@visibleForTesting
DateTime Function() estimateCacheClock = DateTime.now;

/// One room's smeta as a Home card prices it: [version] is the room's
/// `updated_at` in microseconds, so an edit that the project list shows is a
/// new key (one fresh request) and anything else reuses the cached figure.
typedef RoomEstimateKey = ({String roomId, int version});

/// A room's server smeta for the Home card, cached per [RoomEstimateKey].
///
/// Kept after the card goes (a mode switch, another tab); when a card shows it
/// again more than [estimateCacheTime] after it was priced, it is priced again
/// in the background while the old figure stays on screen. Rebuilt when the
/// account or its guest status changes. (No timer: a pending timer would
/// outlive widget tests.) [estimatePreviewProvider] stays for the screens that
/// price a room live and invalidate it themselves.
final roomEstimateProvider =
    FutureProvider.autoDispose.family<Estimate, RoomEstimateKey>((ref, key) {
  ref.watch(authStateProvider.select(
      (s) => (s is AuthAuthenticated ? s.user.id : null, s.isGuest)));
  ref.keepAlive();
  final pricedAt = estimateCacheClock();
  ref.onResume(() {
    if (estimateCacheClock().difference(pricedAt) > estimateCacheTime) {
      ref.invalidateSelf();
    }
  });
  return ref.watch(estimateRepositoryProvider).preview(key.roomId);
});

/// The family key for [projectEstimateTotalProvider]: a flat's rooms (id →
/// version, see [RoomEstimateKey]), sorted so the same rooms always share one
/// total.
String projectEstimateKey(Map<String, int> roomVersions) =>
    (roomVersions.entries.map((e) => '${e.key}@${e.value}').toList()..sort())
        .join(',');

/// A flat's smeta for its Uy card: the sum of every room's server preview
/// total — the same `total_uzs` the Studio's smeta page shows by default
/// (catalog prices, furniture included). QA 2026-12 (J1): the card used the
/// app's own formula on the last-edited room only, so it disagreed with the
/// Studio and shrank as rooms were added. Keyed by [projectEstimateKey].
///
/// Synchronous over the cached [roomEstimateProvider]s, so a card that comes
/// back shows its figure in the first frame; while a room is re-priced the
/// previous sum stays.
final projectEstimateTotalProvider =
    Provider.autoDispose.family<AsyncValue<int>, String>((ref, key) {
  final rooms = [
    if (key.isNotEmpty)
      for (final part in key.split(','))
        (
          roomId: part.substring(0, part.lastIndexOf('@')),
          version: int.parse(part.substring(part.lastIndexOf('@') + 1)),
        ),
  ];
  return sumEstimates([for (final r in rooms) ref.watch(roomEstimateProvider(r))]);
});

/// The sum of rooms' smeta totals: an error when a room failed with nothing
/// to show, loading until every room has a figure, else the sum (a room being
/// re-priced counts with its previous figure).
AsyncValue<int> sumEstimates(Iterable<AsyncValue<Estimate>> rooms) {
  final values = rooms.toList();
  for (final v in values) {
    if (!v.hasValue && v.hasError) return AsyncError<int>(v.error!, v.stackTrace!);
  }
  if (values.any((v) => !v.hasValue)) return const AsyncLoading<int>();
  return AsyncData(values.fold<int>(0, (sum, v) => sum + v.requireValue.totalUzs));
}

int? _roomVersion(List<Apartment>? apartments, String roomId) {
  for (final a in apartments ?? const <Apartment>[]) {
    for (final r in a.rooms) {
      if (r.id == roomId) return r.updatedAt.microsecondsSinceEpoch;
    }
  }
  return null;
}

/// The Studio for [roomId] has closed: fetch the project list again (rooms are
/// added and measured there, behind the app's back) and make sure the room's
/// card smeta is fresh — exactly one request. When the room's `updated_at`
/// moved, the card's new [RoomEstimateKey] prices it; when it did not
/// (finishes, wiring and the stage live in their own tables), the cached
/// figure is priced again here.
Future<void> refreshAfterStudio(ProviderContainer container, String? roomId) async {
  final before = roomId == null
      ? null
      : _roomVersion(container.read(apartmentsProvider).valueOrNull, roomId);
  container.invalidate(apartmentsProvider);
  if (roomId == null || before == null) return;
  final sub = container.listen(apartmentsProvider.future, (_, _) {});
  try {
    final after = _roomVersion(await sub.read(), roomId);
    if (after == before) {
      container.invalidate(roomEstimateProvider((roomId: roomId, version: before)));
    }
  } catch (_) {
    // The list failed to load: Home shows that; the cache time still bounds it.
  } finally {
    sub.close();
  }
}

/// Paginated smeta history for a persisted room.
final estimateHistoryProvider =
    FutureProvider.autoDispose.family<PaginatedEstimates, String>((ref, roomId) {
  return ref.watch(estimateRepositoryProvider).history(roomId);
});
