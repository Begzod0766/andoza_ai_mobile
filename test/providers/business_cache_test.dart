import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tamir_uy_mobile_flutter/features/app_mode/mode_nav.dart';
import 'package:tamir_uy_mobile_flutter/features/app_mode/nav_badges.dart';
import 'package:tamir_uy_mobile_flutter/models/business_profile.dart';
import 'package:tamir_uy_mobile_flutter/models/user_model.dart';
import 'package:tamir_uy_mobile_flutter/providers/auth_provider.dart';
import 'package:tamir_uy_mobile_flutter/providers/business_provider.dart';
import 'package:tamir_uy_mobile_flutter/repositories/auth_repository.dart';
import 'package:tamir_uy_mobile_flutter/repositories/business_repository.dart';

class _AuthRepo implements AuthRepository {
  @override
  dynamic noSuchMethod(Invocation i) => null;
}

class _Auth extends AuthNotifier {
  _Auth() : super(_AuthRepo()) {
    signIn('u1');
  }

  void signIn(String id) =>
      state = AuthAuthenticated(user: User(id: id, username: id), token: 't');

  void signOutNow() => state = const AuthInitial();
}

/// Counts the requests each panel provider makes.
class _CountingRepo implements BusinessRepository {
  final calls = <String, int>{};

  /// Requests that fail (by name) until removed from here.
  final failing = <String>{};

  Future<T> _hit<T>(String name, T value) async {
    calls[name] = (calls[name] ?? 0) + 1;
    if (failing.contains(name)) throw Exception('404');
    return value;
  }

  @override
  Future<List<ShopProduct>> fetchProducts() => _hit('products', const <ShopProduct>[]);
  @override
  Future<List<ShopWallpaper>> fetchWallpapers() => _hit('wallpapers', const <ShopWallpaper>[]);
  @override
  Future<SellerStats> fetchStats() => _hit(
        'stats',
        const SellerStats(
          productsTotal: 0,
          productsApproved: 0,
          productsPending: 0,
          visible: 0,
          inquiriesTotal: 0,
          inquiriesNew: 0,
          placementsTotal: 0,
        ),
      );
  @override
  Future<List<SellerOrder>> fetchSellerOrders() => _hit('orders', const <SellerOrder>[]);
  @override
  Future<List<UstaLead>> fetchLeads() => _hit('leads', const <UstaLead>[]);
  @override
  Future<List<PortfolioItem>> fetchPortfolio() => _hit('portfolio', const <PortfolioItem>[]);
  @override
  Future<UstaProfile?> fetchUsta() => _hit<UstaProfile?>('usta', null);

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

/// The providers a business Home reads; switching modes unmounts that Home.
final _panel = <String, ProviderListenable<AsyncValue<Object?>>>{
  'products': myProductsProvider,
  'wallpapers': shopWallpapersProvider,
  'stats': myStatsProvider,
  'orders': mySellerOrdersProvider,
  'leads': myLeadsProvider,
  'portfolio': myPortfolioProvider,
  'usta': myUstaProvider,
};

late _Auth _auth;

var _now = DateTime(2026, 12, 9, 12);

ProviderContainer _container(_CountingRepo repo) {
  businessCacheClock = () => _now;
  _auth = _Auth();
  return ProviderContainer(overrides: [
    businessRepositoryProvider.overrideWithValue(repo),
    authStateProvider.overrideWith((ref) => _auth),
  ]);
}

Future<void> _tick() => Future<void>.delayed(Duration.zero);

void main() {
  test('a mode switch away and back reuses the panel data (no refetch)', () async {
    final repo = _CountingRepo();
    final c = _container(repo);
    addTearDown(c.dispose);

    for (final p in _panel.values) {
      final sub = c.listen(p, (_, _) {});
      await _tick();
      sub.close(); // the panel left the screen (switched to another mode)
    }
    _now = _now.add(const Duration(seconds: 30));

    for (final p in _panel.values) {
      final sub = c.listen(p, (_, _) {});
      await _tick();
      expect(c.read(p).hasValue, isTrue, reason: 'shown at once from the cache');
      sub.close();
    }
    expect(repo.calls, {for (final k in _panel.keys) k: 1});
  });

  test('after the cache time an unwatched panel fetches again', () async {
    final repo = _CountingRepo();
    final c = _container(repo);
    addTearDown(c.dispose);

    var sub = c.listen(myProductsProvider, (_, _) {});
    await _tick();
    sub.close();
    _now = _now.add(businessCacheTime + const Duration(seconds: 1));

    sub = c.listen(myProductsProvider, (_, _) {});
    await _tick();
    await c.read(myProductsProvider.future);
    sub.close();
    expect(repo.calls['products'], 2);
  });

  test('invalidate (pull to refresh, after an edit) still refetches a cached panel',
      () async {
    final repo = _CountingRepo();
    final c = _container(repo);
    addTearDown(c.dispose);

    final sub = c.listen(myStatsProvider, (_, _) {});
    await _tick();
    c.invalidate(myStatsProvider);
    await _tick();
    await c.read(myStatsProvider.future);
    expect(repo.calls['stats'], 2);
    sub.close();
  });

  test('another account signing in drops the cached panel', () async {
    final repo = _CountingRepo();
    final c = _container(repo);
    addTearDown(c.dispose);

    var sub = c.listen(myProductsProvider, (_, _) {});
    await _tick();
    sub.close();
    _auth.signIn('u2');
    sub = c.listen(myProductsProvider, (_, _) {});
    await _tick();
    sub.close();
    expect(repo.calls['products'], 2);
  });

  // Demo QA 2026-12-15 #7: a failed request is not data to keep: the usta
  // panel showed a stale 404 («Ma'lumotni yuklab bo'lmadi») for minutes.
  test('a failed fetch is asked again when the panel comes back', () async {
    final repo = _CountingRepo()..failing.add('leads');
    final c = _container(repo);
    addTearDown(c.dispose);

    var sub = c.listen(myLeadsProvider, (_, _) {});
    await _tick();
    expect(c.read(myLeadsProvider).hasError, isTrue);
    sub.close();

    repo.failing.clear();
    _now = _now.add(const Duration(seconds: 30));
    sub = c.listen(myLeadsProvider, (_, _) {});
    await _tick();
    expect(c.read(myLeadsProvider).hasError, isFalse);
    expect(c.read(myLeadsProvider).hasValue, isTrue);
    expect(repo.calls['leads'], 2);
    sub.close();
  });

  // Demo QA 2026-12-15 #7: once a badge had been shown, its provider never
  // went away, so every later account (a buyer, a new usta) had /seller/orders,
  // /seller/stats and /usta/leads asked for it at sign-in: 404s, cached, then
  // shown as «Ma'lumotni yuklab bo'lmadi».
  test('a badge no longer on screen asks nothing for the next account', () async {
    final repo = _CountingRepo();
    final c = _container(repo);
    addTearDown(c.dispose);

    for (final b in [NavBadge.sellerOrders, NavBadge.sellerInquiries, NavBadge.ustaLeads]) {
      final sub = c.listen(navBadgeCountProvider(b), (_, _) {});
      await _tick();
      sub.close(); // signed out / switched to buyer: the badge is gone
    }
    await _tick();
    _auth.signIn('u2');
    await _tick();
    await _tick();
    expect(repo.calls, {'orders': 1, 'stats': 1, 'leads': 1});
  });

  // Demo QA 2026-12-15 #7: signing out while the usta panel was on screen
  // asked /usta/leads once more with no token (401).
  test('signing out asks nothing more for the panel on screen', () async {
    final repo = _CountingRepo();
    final c = _container(repo);
    addTearDown(c.dispose);

    final sub = c.listen(myLeadsProvider, (_, _) {});
    await _tick();
    _auth.signOutNow();
    await _tick();
    await _tick();
    sub.close();
    expect(repo.calls['leads'], 1);
  });
}
