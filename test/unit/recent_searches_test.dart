import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tamir_uy_mobile_flutter/features/search/recent_searches.dart';

void main() {
  group('pushRecentSearch', () {
    test('puts the newest first and trims spaces', () {
      expect(pushRecentSearch(['oboy'], '  laminat '), ['laminat', 'oboy']);
    });

    test('moves a repeat to the front, ignoring case', () {
      expect(
        pushRecentSearch(['oboy', 'Laminat', 'kafel'], 'laminat'),
        ['laminat', 'oboy', 'kafel'],
      );
    });

    test('ignores blank and one-letter queries', () {
      expect(pushRecentSearch(['oboy'], ' '), ['oboy']);
      expect(pushRecentSearch(['oboy'], 'a'), ['oboy']);
    });

    test('keeps at most $recentSearchesLimit', () {
      var list = <String>[];
      for (var i = 0; i < 12; i++) {
        list = pushRecentSearch(list, 'q$i');
      }
      expect(list.length, recentSearchesLimit);
      expect(list.first, 'q11');
    });
  });

  group('recentSearchesProvider', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    test('remembers searches on the device across restarts', () async {
      final first = ProviderContainer();
      await first.read(recentSearchesProvider.notifier).loaded;
      await first.read(recentSearchesProvider.notifier).add('laminat');
      await first.read(recentSearchesProvider.notifier).add('oboy oq');
      expect(first.read(recentSearchesProvider), ['oboy oq', 'laminat']);
      first.dispose();

      final second = ProviderContainer();
      await second.read(recentSearchesProvider.notifier).loaded;
      expect(second.read(recentSearchesProvider), ['oboy oq', 'laminat']);
      second.dispose();
    });

    test('clear forgets them', () async {
      final c = ProviderContainer();
      await c.read(recentSearchesProvider.notifier).loaded;
      await c.read(recentSearchesProvider.notifier).add('laminat');
      await c.read(recentSearchesProvider.notifier).clear();
      expect(c.read(recentSearchesProvider), isEmpty);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getStringList(recentSearchesPrefsKey), isEmpty);
      c.dispose();
    });
  });
}
