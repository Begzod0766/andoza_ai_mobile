import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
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
}

/// Counts the requests each panel provider makes.
class _CountingRepo implements BusinessRepository {
  final calls = <String, int>{};

  Future<T> _hit<T>(String name, T value) async {
    calls[name] = (calls[name] ?? 0) + 1;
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
}
