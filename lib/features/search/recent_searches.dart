import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// How many past shop searches the search page offers.
const recentSearchesLimit = 8;

/// Where they live: on this device only, never sent to the server.
const recentSearchesPrefsKey = 'shop_recent_searches';

/// [list] with [query] added at the front: trimmed, a repeat (any case) moved
/// up rather than doubled, at most [recentSearchesLimit] kept. Blank and
/// one-letter queries are not worth offering again and are dropped.
List<String> pushRecentSearch(List<String> list, String query) {
  final q = query.trim();
  if (q.length < 2) return list;
  final lower = q.toLowerCase();
  return [
    q,
    ...list.where((s) => s.toLowerCase() != lower),
  ].take(recentSearchesLimit).toList();
}

/// The shop's recent searches, newest first, kept in [SharedPreferences].
final recentSearchesProvider =
    NotifierProvider<RecentSearchesNotifier, List<String>>(
  RecentSearchesNotifier.new,
);

class RecentSearchesNotifier extends Notifier<List<String>> {
  /// Completes once the saved list (if any) has loaded.
  late Future<void> loaded;

  bool _touched = false;

  @override
  List<String> build() {
    loaded = _load();
    return const [];
  }

  Future<void> _load() async {
    final prefs = await _prefs();
    if (prefs == null || _touched) return;
    state = prefs.getStringList(recentSearchesPrefsKey) ?? const [];
  }

  Future<void> add(String query) async {
    final next = pushRecentSearch(state, query);
    if (identical(next, state)) return;
    _touched = true;
    state = next;
    await (await _prefs())?.setStringList(recentSearchesPrefsKey, next);
  }

  Future<void> clear() async {
    _touched = true;
    state = const [];
    await (await _prefs())?.setStringList(recentSearchesPrefsKey, const []);
  }

  Future<SharedPreferences?> _prefs() async {
    try {
      return await SharedPreferences.getInstance();
    } catch (_) {
      return null; // No storage (e.g. a plain Dart test).
    }
  }
}
