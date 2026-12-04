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

/// The family key for [projectEstimateTotalProvider]: a flat's room ids,
/// sorted so the same set of rooms always shares one cached total.
String projectEstimateKey(Iterable<String> roomIds) =>
    (roomIds.toList()..sort()).join(',');

/// A flat's smeta for its Uy card: the sum of every room's server preview
/// total — the same `total_uzs` the Studio's smeta page shows by default
/// (catalog prices, furniture included). QA 2026-12 (J1): the card used the
/// app's own formula on the last-edited room only, so it disagreed with the
/// Studio and shrank as rooms were added. Keyed by [projectEstimateKey].
final projectEstimateTotalProvider =
    FutureProvider.autoDispose.family<int, String>((ref, key) async {
  final roomIds = key.isEmpty ? const <String>[] : key.split(',');
  // Rooms are edited in the web Studio, behind the app's back. Leaving the
  // Studio refetches the project list; price the rooms again when it lands.
  ref.listen(apartmentsProvider, (_, next) {
    if (next is AsyncData) {
      for (final id in roomIds) {
        ref.invalidate(estimatePreviewProvider(id));
      }
    }
  });
  final totals = await Future.wait([
    for (final id in roomIds) ref.watch(estimatePreviewProvider(id).future),
  ]);
  return totals.fold<int>(0, (sum, e) => sum + e.totalUzs);
});

/// Paginated smeta history for a persisted room.
final estimateHistoryProvider =
    FutureProvider.autoDispose.family<PaginatedEstimates, String>((ref, roomId) {
  return ref.watch(estimateRepositoryProvider).history(roomId);
});
