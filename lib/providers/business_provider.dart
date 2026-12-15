import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/business_profile.dart';
import '../models/seller_material.dart';
import '../repositories/business_repository.dart';
import '../repositories/seller_material_repository.dart';
import '../services/api_client.dart';
import 'auth_provider.dart';

final businessRepositoryProvider = Provider<BusinessRepository>((ref) {
  return BusinessRepository(ref.watch(apiClientProvider));
});

/// The account's roles. Re-fetched whenever the signed-in user changes (a new
/// login, a logout), so one person's roles never show for the next; falls back
/// to "ordinary user" when it cannot be fetched, which is what everyone is at
/// the least — a failed roles call must never lock someone out of the app.
final accountRolesProvider = FutureProvider<AccountRoles>((ref) async {
  final auth = ref.watch(authStateProvider);
  if (auth is! AuthAuthenticated) return AccountRoles.plainUser;
  try {
    return await ref.watch(businessRepositoryProvider).fetchRoles();
  } catch (_) {
    return AccountRoles.plainUser;
  }
});

/// How long a business panel's data outlives the last screen showing it.
///
/// Switching modes (Sotuvchi ⇄ Xaridor ⇄ Usta) swaps the whole Home, so an
/// autoDispose provider used to drop its data the moment the panel left and
/// fetch it again (with spinners and a layout jump) on the way back. Pull to
/// refresh, an edit and the app coming back to the front still `invalidate`
/// these providers, which refetches at once.
const businessCacheTime = Duration(minutes: 5);

/// The clock [businessCacheTime] is measured with; tests move it.
@visibleForTesting
DateTime Function() businessCacheClock = DateTime.now;

/// Keeps an autoDispose provider's data after its last listener goes, and
/// fetches again when a listener comes back more than [businessCacheTime]
/// later, or at once if the last fetch failed (an error is not data to keep).
///
/// When the signed-in user changes, a provider still on screen fetches for the
/// new account; one nobody shows any more (or a sign-out) drops it instead, so a sign-in
/// never asks a buyer's or a new usta's account for another mode's panel
/// (demo QA 2026-12-15: 404s cached as «Ma'lumotni yuklab bo'lmadi»).
/// (No timer: a pending timer would outlive widget tests.)
Future<T> _cacheAcrossModeSwitches<T>(Ref<Object?> ref, Future<T> Function() fetch) {
  final link = ref.keepAlive();
  DateTime? leftAt;
  // Fetch again when shown next: the last fetch failed, or it was for
  // another account.
  var stale = false;
  ref.listen(authStateProvider.select((s) => s is AuthAuthenticated ? s.user.id : null), (_, userId) {
    // Signed out, or nobody shows it: fetch only when it is shown again.
    if (userId == null || leftAt != null) {
      stale = true;
      link.close();
    } else {
      ref.invalidateSelf();
    }
  });
  ref.onCancel(() => leftAt = businessCacheClock());
  ref.onResume(() {
    final left = leftAt;
    leftAt = null;
    if (stale || (left != null && businessCacheClock().difference(left) > businessCacheTime)) {
      ref.invalidateSelf();
    }
  });
  return fetch().catchError((Object e, StackTrace st) {
    stale = true;
    Error.throwWithStackTrace(e, st);
  });
}

/// The caller's own shop (null: none) and usta profile (null: none).
final myShopProvider = FutureProvider.autoDispose<ShopProfile?>((ref) {
  return ref.watch(businessRepositoryProvider).fetchShop();
});

final myProductsProvider = FutureProvider.autoDispose<List<ShopProduct>>((ref) {
  final repo = ref.watch(businessRepositoryProvider);
  return _cacheAcrossModeSwitches(ref, () => repo.fetchProducts());
});

final shopWallpapersProvider = FutureProvider.autoDispose<List<ShopWallpaper>>((ref) {
  final repo = ref.watch(businessRepositoryProvider);
  return _cacheAcrossModeSwitches(ref, () => repo.fetchWallpapers());
});

final sellerMaterialRepositoryProvider = Provider<SellerMaterialRepository>((ref) {
  return SellerMaterialRepository(ref.watch(apiClientProvider));
});

/// The shop's own tile and parquet/laminate. A backend without the endpoint yet (404)
/// gives an empty list, so the seller home counts never break on it.
final shopMaterialsProvider = FutureProvider.autoDispose<List<SellerMaterial>>((ref) {
  final repo = ref.watch(sellerMaterialRepositoryProvider);
  return _cacheAcrossModeSwitches(ref, () async {
    try {
      return await repo.list();
    } on ApiException catch (e) {
      if (e.statusCode == 404) return const <SellerMaterial>[];
      rethrow;
    }
  });
});

final myLeadsProvider = FutureProvider.autoDispose<List<UstaLead>>((ref) {
  final repo = ref.watch(businessRepositoryProvider);
  return _cacheAcrossModeSwitches(ref, () => repo.fetchLeads());
});

final myPortfolioProvider = FutureProvider.autoDispose<List<PortfolioItem>>((ref) {
  final repo = ref.watch(businessRepositoryProvider);
  return _cacheAcrossModeSwitches(ref, () => repo.fetchPortfolio());
});

/// A usta's public portfolio, for the customer-facing profile.
final ustaPortfolioProvider = FutureProvider.autoDispose.family<List<PortfolioItem>, String>((ref, ustaId) {
  return ref.watch(businessRepositoryProvider).fetchUstaPortfolio(ustaId);
});

final myInquiriesProvider = FutureProvider.autoDispose<List<ShopInquiry>>((ref) {
  return ref.watch(businessRepositoryProvider).fetchInquiries();
});

final myStatsProvider = FutureProvider.autoDispose<SellerStats>((ref) {
  final repo = ref.watch(businessRepositoryProvider);
  return _cacheAcrossModeSwitches(ref, () => repo.fetchStats());
});

final myUstaProvider = FutureProvider.autoDispose<UstaProfile?>((ref) {
  final repo = ref.watch(businessRepositoryProvider);
  return _cacheAcrossModeSwitches(ref, () => repo.fetchUsta());
});

/// Which business application a person asked for while registering. Read once
/// by the app shell, which then opens that application form straight away.
final pendingBusinessSetupProvider = StateProvider<BusinessKind?>((ref) => null);

enum BusinessKind { shop, usta }

final mySellerOrdersProvider = FutureProvider.autoDispose<List<SellerOrder>>((ref) {
  final repo = ref.watch(businessRepositoryProvider);
  return _cacheAcrossModeSwitches(ref, () => repo.fetchSellerOrders());
});
