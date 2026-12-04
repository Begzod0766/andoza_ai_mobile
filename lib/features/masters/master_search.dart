import 'package:flutter/widgets.dart';

import '../../l10n/app_localizations.dart';
import '../../providers/masters_provider.dart';

/// Local search over the craftsmen directory, which is already loaded in
/// full: the backend's `q` matches names only, and people search by trade
/// ("elektrik") and district as often as by name.

final List<AppLocalizations> _allLanguages = [
  for (final code in const ['uz', 'ru', 'en'])
    lookupAppLocalizations(Locale(code)),
];

/// A trade's name in every app language, lower-cased: someone with the app in
/// Uzbek may still type «сантехник».
List<String> _tradeNames(Trade trade) => [
      for (final l10n in _allLanguages) trade.label(l10n).toLowerCase(),
    ];

/// Whether [master] matches [query] by name, trade (any language) or district.
bool matchesMasterQuery(MockMaster master, String query) {
  final q = query.trim().toLowerCase();
  if (q.isEmpty) return true;
  if (master.master.name.toLowerCase().contains(q)) return true;
  if (master.areaName.toLowerCase().contains(q)) return true;
  return _tradeNames(master.trade).any((n) => n.contains(q));
}

/// [masters] matching [query] and, when given, of [trade]; order kept.
List<MockMaster> filterMasters(
  List<MockMaster> masters, {
  String query = '',
  Trade? trade,
}) =>
    masters
        .where((m) => trade == null || m.trade == trade)
        .where((m) => matchesMasterQuery(m, query))
        .toList();

/// Trades whose name (any language) contains [query], to offer as a chip
/// while typing: «elek» → Elektrik.
List<Trade> tradesMatching(String query) {
  final q = query.trim().toLowerCase();
  if (q.isEmpty) return const [];
  return [
    for (final t in Trade.values)
      if (t != Trade.boshqa && _tradeNames(t).any((n) => n.contains(q))) t,
  ];
}

/// Best first: verified, then rating, then jobs done. No "online" or distance
/// — the backend has neither.
List<MockMaster> rankMasters(Iterable<MockMaster> masters) {
  final list = [...masters];
  list.sort((a, b) {
    if (a.isVerified != b.isVerified) return a.isVerified ? -1 : 1;
    final byRating = (b.master.rating ?? 0).compareTo(a.master.rating ?? 0);
    if (byRating != 0) return byRating;
    return b.jobsCount.compareTo(a.jobsCount);
  });
  return list;
}

/// The trades with the most craftsmen, most first — the search page's
/// "often searched" chips, from what the directory actually has.
List<Trade> popularTrades(List<MockMaster> masters, {int limit = 6}) {
  final counts = <Trade, int>{};
  for (final m in masters) {
    if (m.trade == Trade.boshqa) continue;
    counts[m.trade] = (counts[m.trade] ?? 0) + 1;
  }
  final trades = counts.keys.toList()
    ..sort((a, b) => counts[b]!.compareTo(counts[a]!));
  return trades.take(limit).toList();
}

/// What the search page hands back to the map with «Xaritada».
class MastersSearchResult {
  const MastersSearchResult({this.query = '', this.trade});

  final String query;
  final Trade? trade;
}
