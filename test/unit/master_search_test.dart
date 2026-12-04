import 'package:flutter_test/flutter_test.dart';
import 'package:tamir_uy_mobile_flutter/features/masters/master_search.dart';
import 'package:tamir_uy_mobile_flutter/repositories/masters_repository.dart';
import 'package:tamir_uy_mobile_flutter/providers/masters_provider.dart';

MockMaster _m(
  String id,
  String name,
  Trade trade, {
  String area = '',
  double rating = 0,
  int jobs = 0,
  bool verified = false,
}) =>
    MockMaster(
      master: Master(id: id, name: name, rating: rating),
      trade: trade,
      areaName: area,
      experienceYears: 1,
      isOnline: true,
      isVerified: verified,
      jobsCount: jobs,
    );

void main() {
  final aziz = _m('1', 'Aziz', Trade.elektrik, area: 'Yunusobod', rating: 4.8);
  final bobur =
      _m('2', 'Bobur', Trade.santexnik, area: 'Chilonzor', rating: 4.9);
  final dilshod = _m('3', 'Dilshod', Trade.plitkachi, area: 'Yunusobod');
  final all = [aziz, bobur, dilshod];

  group('matchesMasterQuery', () {
    test('finds by name, any case', () {
      expect(filterMasters(all, query: 'AZ'), [aziz]);
    });

    test('finds by trade name in Uzbek, Russian and English', () {
      expect(filterMasters(all, query: 'elek'), [aziz]);
      expect(filterMasters(all, query: 'сантех'), [bobur]);
      expect(filterMasters(all, query: 'plumb'), [bobur]);
    });

    test('finds by district', () {
      expect(filterMasters(all, query: 'yunus'), [aziz, dilshod]);
    });

    test('a trade filter narrows the matches', () {
      expect(
        filterMasters(all, query: 'yunus', trade: Trade.plitkachi),
        [dilshod],
      );
    });

    test('an empty query keeps everyone', () {
      expect(filterMasters(all, query: '  '), all);
    });
  });

  test('tradesMatching suggests the trade being typed', () {
    expect(tradesMatching('elek'), contains(Trade.elektrik));
    expect(tradesMatching('elek'), isNot(contains(Trade.santexnik)));
    expect(tradesMatching(''), isEmpty);
  });

  test('rankMasters: verified first, then rating, then jobs done', () {
    final a = _m('a', 'A', Trade.malyar, rating: 5.0);
    final b = _m('b', 'B', Trade.malyar, rating: 4.0, verified: true);
    final c = _m('c', 'C', Trade.malyar, rating: 4.0, verified: true, jobs: 9);
    final d = _m('d', 'D', Trade.malyar, rating: 4.5);
    expect(rankMasters([a, b, c, d]), [c, b, a, d]);
  });

  test('popularTrades lists the trades with the most craftsmen', () {
    final extra = _m('4', 'Elbek', Trade.elektrik);
    expect(popularTrades([...all, extra]).first, Trade.elektrik);
    expect(popularTrades([...all, extra], limit: 2).length, 2);
  });
}
