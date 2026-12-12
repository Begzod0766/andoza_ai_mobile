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
/// later. Rebuilt when the signed-in user changes, so one person's shop never
/// shows for the next. (No timer: a pending timer would outlive widget tests.)
void _cacheAcrossModeSwitches(Ref<Object?> ref) {
  ref.watch(authStateProvider.select((s) => s is AuthAuthenticated ? s.user.id : null));
  ref.keepAlive();
  DateTime? leftAt;
  ref.onCancel(() => leftAt = businessCacheClock());
  ref.onResume(() {
    final left = leftAt;
    leftAt = null;
    if (left != null && businessCacheClock().difference(left) > businessCacheTime) {
      ref.invalidateSelf();
    }
  });
}

/// The caller's own shop (null: none) and usta profile (null: none).
final myShopProvider = FutureProvider.autoDispose<ShopProfile?>((ref) {
  return ref.watch(businessRepositoryProvider).fetchShop();
});

final myProductsProvider = FutureProvider.autoDispose<List<ShopProduct>>((ref) {
  _cacheAcrossModeSwitches(ref);
  return ref.watch(businessRepositoryProvider).fetchProducts();
});

final shopWallpapersProvider = FutureProvider.autoDispose<List<ShopWallpaper>>((ref) {
  _cacheAcrossModeSwitches(ref);
  return ref.watch(businessRepositoryProvider).fetchWallpapers();
});

final sellerMaterialRepositoryProvider = Provider<SellerMaterialRepository>((ref) {
  return SellerMaterialRepository(ref.watch(apiClientProvider));
});

/// The shop's own tile and parquet/laminate. A backend without the endpoint yet (404)
/// gives an empty list, so the seller home counts never break on it.
final shopMaterialsProvider = FutureProvider.autoDispose<List<SellerMaterial>>((ref) async {
  _cacheAcrossModeSwitches(ref);
  try {
    return await ref.watch(sellerMaterialRepositoryProvider).list();
  } on ApiException catch (e) {
    if (e.statusCode == 404) return const [];
    rethrow;
  }
});

final myLeadsProvider = FutureProvider.autoDispose<List<UstaLead>>((ref) {
  _cacheAcrossModeSwitches(ref);
  return ref.watch(businessRepositoryProvider).fetchLeads();
});

final myPortfolioProvider = FutureProvider.autoDispose<List<PortfolioItem>>((ref) {
  _cacheAcrossModeSwitches(ref);
  return ref.watch(businessRepositoryProvider).fetchPortfolio();
});

/// A usta's public portfolio, for the customer-facing profile.
final ustaPortfolioProvider = FutureProvider.autoDispose.family<List<PortfolioItem>, String>((ref, ustaId) {
  return ref.watch(businessRepositoryProvider).fetchUstaPortfolio(ustaId);
});

final myInquiriesProvider = FutureProvider.autoDispose<List<ShopInquiry>>((ref) {
  return ref.watch(businessRepositoryProvider).fetchInquiries();
});

final myStatsProvider = FutureProvider.autoDispose<SellerStats>((ref) {
  _cacheAcrossModeSwitches(ref);
  return ref.watch(businessRepositoryProvider).fetchStats();
});

final myUstaProvider = FutureProvider.autoDispose<UstaProfile?>((ref) {
  _cacheAcrossModeSwitches(ref);
  return ref.watch(businessRepositoryProvider).fetchUsta();
});

/// Which business application a person asked for while registering. Read once
/// by the app shell, which then opens that application form straight away.
final pendingBusinessSetupProvider = StateProvider<BusinessKind?>((ref) => null);

enum BusinessKind { shop, usta }

final mySellerOrdersProvider = FutureProvider.autoDispose<List<SellerOrder>>((ref) {
  _cacheAcrossModeSwitches(ref);
  return ref.watch(businessRepositoryProvider).fetchSellerOrders();
});
