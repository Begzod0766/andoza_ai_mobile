import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../config/design_tokens.dart';
import '../../features/masters/master_search.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/masters_provider.dart';
import '../../utils/currency.dart';
import '../../widgets/common/app_image.dart';
import '../../widgets/common/load_status.dart';

/// U3: Ustalar qidiruvi — the craftsmen list, opened from the map's search
/// box (and its list button). Matches name, trade (in any app language) and
/// district over the already-loaded directory; empty, it offers the trades
/// with the most craftsmen and the top-rated ones. «Xaritada» returns the
/// search to U1 as a [MastersSearchResult].
///
/// Shows only what the backend has: no "online", distance or review count.
class U3MastersSearchScreen extends ConsumerStatefulWidget {
  const U3MastersSearchScreen({this.initial, super.key});

  /// The search the map already had, to continue from.
  final MastersSearchResult? initial;

  @override
  ConsumerState<U3MastersSearchScreen> createState() =>
      _U3MastersSearchScreenState();
}

class _U3MastersSearchScreenState extends ConsumerState<U3MastersSearchScreen> {
  late final _controller =
      TextEditingController(text: widget.initial?.query ?? '');
  late Trade? _trade = widget.initial?.trade;

  /// How many craftsmen the empty page recommends.
  static const _topCount = 5;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _setTrade(Trade? trade) {
    // A picked trade is a finished search: close the keyboard so it does
    // not hide half the results (QA 2026-12-08 #7).
    FocusManager.instance.primaryFocus?.unfocus();
    _applyTrade(trade);
  }

  void _applyTrade(Trade? trade) => setState(() {
        _trade = trade;
        // A trade chip picked from the typed text replaces that text.
        if (trade != null && tradesMatching(_controller.text).contains(trade)) {
          _controller.clear();
        }
      });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final all = ref.watch(mockMastersProvider);
    final status = loadStatus(
      isEmpty: all.isEmpty,
      loading: ref.watch(mastersLoadingProvider),
      error: ref.watch(mastersLoadErrorProvider),
      onRetry: () => ref.invalidate(mastersSource),
    );
    final query = _controller.text.trim();
    final searching = query.isNotEmpty || _trade != null;
    final results =
        rankMasters(filterMasters(all, query: query, trade: _trade));
    final suggested =
        tradesMatching(query).where((t) => t != _trade).toList();

    return Scaffold(
      backgroundColor: DesignTokens.backgroundLight,
      appBar: AppBar(
        backgroundColor: DesignTokens.backgroundLight,
        elevation: 0,
        titleSpacing: 0,
        title: Padding(
          padding: const EdgeInsets.only(right: DesignTokens.spacingMd),
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: DesignTokens.spacingSm,
            ),
            decoration: BoxDecoration(
              color: DesignTokens.white,
              borderRadius: BorderRadius.circular(DesignTokens.radiusFull),
              border: Border.all(color: DesignTokens.borderGray),
            ),
            child: TextField(
              controller: _controller,
              // Ready to type, unless it continues a search from the map.
              autofocus: (widget.initial?.query ?? '').isEmpty &&
                  widget.initial?.trade == null,
              textInputAction: TextInputAction.search,
              // Product and trade names are not dictionary words.
              autocorrect: false,
              decoration: InputDecoration(
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                filled: false,
                hintText: l10n.mastersSearchHint,
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _controller.text.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close),
                        tooltip: l10n.actionClose,
                        onPressed: () => setState(_controller.clear),
                      ),
              ),
              onChanged: (_) => setState(() {}),
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: null,
        onPressed: () => context.pop(
          MastersSearchResult(query: query, trade: _trade),
        ),
        icon: const Icon(Icons.map_outlined),
        label: Text(l10n.mastersOnMap),
      ),
      body: Column(
        children: [
          _TradeChips(selected: _trade, onSelected: _setTrade),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => reloadMasters(ref),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.fromLTRB(
                  DesignTokens.screenPaddingHorizontal,
                  DesignTokens.spacingSm,
                  DesignTokens.screenPaddingHorizontal,
                  // Room for the «Xaritada» button over the last card.
                  96,
                ),
                children: [
                  if (suggested.isNotEmpty) ...[
                    Wrap(
                      spacing: DesignTokens.spacingSm,
                      runSpacing: DesignTokens.spacingSm,
                      children: [
                        for (final t in suggested)
                          ActionChip(
                            label: Text('${t.emoji} ${t.label(l10n)}'),
                            backgroundColor: DesignTokens.white,
                            onPressed: () => _setTrade(t),
                          ),
                      ],
                    ),
                    const SizedBox(height: DesignTokens.spacingMd),
                  ],
                  if (status != null)
                    status
                  else if (!searching) ...[
                    _Heading(l10n.mastersPopularTrades),
                    Wrap(
                      spacing: DesignTokens.spacingSm,
                      runSpacing: DesignTokens.spacingSm,
                      children: [
                        for (final t in popularTrades(all))
                          ActionChip(
                            label: Text('${t.emoji} ${t.label(l10n)}'),
                            backgroundColor: DesignTokens.white,
                            onPressed: () => _setTrade(t),
                          ),
                      ],
                    ),
                    const SizedBox(height: DesignTokens.spacingLg),
                    _Heading(l10n.mastersTopRated),
                    for (final m in rankMasters(all).take(_topCount))
                      _MasterCard(master: m),
                  ] else if (results.isEmpty)
                    Padding(
                      padding: const EdgeInsets.all(DesignTokens.spacingXl),
                      child: Text(
                        l10n.mastersNotFound,
                        textAlign: TextAlign.center,
                        style: DesignTokens.bodyMedium.copyWith(
                          color: DesignTokens.textGray,
                        ),
                      ),
                    )
                  else ...[
                    _Heading(l10n.shopResultCount(results.length)),
                    for (final m in results) _MasterCard(master: m),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: DesignTokens.spacingSm),
        child: Text(text, style: DesignTokens.subtitle2),
      );
}

/// Hammasi + every trade, the same chips as the map.
class _TradeChips extends StatelessWidget {
  const _TradeChips({required this.selected, required this.onSelected});

  final Trade? selected;
  final ValueChanged<Trade?> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    Widget chip(String label, Trade? trade) => Padding(
          padding: const EdgeInsets.only(right: DesignTokens.spacingSm),
          child: ChoiceChip(
            label: Text(label),
            selected: selected == trade,
            onSelected: (_) => onSelected(trade),
            backgroundColor: DesignTokens.white,
            selectedColor: DesignTokens.primaryBlue,
            labelStyle: DesignTokens.caption.copyWith(
              color: selected == trade
                  ? DesignTokens.white
                  : DesignTokens.textDark,
            ),
          ),
        );
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(
        horizontal: DesignTokens.screenPaddingHorizontal,
      ),
      child: Row(
        children: [
          chip(l10n.shopFilterAll, null),
          for (final t in Trade.values)
            if (t != Trade.boshqa) chip('${t.emoji} ${t.label(l10n)}', t),
        ],
      ),
    );
  }
}

class _MasterCard extends StatelessWidget {
  const _MasterCard({required this.master});

  final MockMaster master;

  String? _price(AppLocalizations l10n) {
    final min = master.priceMin;
    final max = master.priceMax;
    if (min != null && max != null && max > min) {
      return '${formatAmount(min)} – ${formatSom(max, l10n)}';
    }
    if (min != null) return l10n.mastersPriceFrom(formatSom(min, l10n));
    if (max != null) return formatSom(max, l10n);
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final m = master;
    final price = _price(l10n);
    final details = [
      if (m.master.rating != null && m.master.rating! > 0)
        '★ ${m.master.rating}',
      if (m.jobsCount > 0) l10n.mastersJobsCount(m.jobsCount),
      if (m.areaName.isNotEmpty) m.areaName,
    ].join(' · ');
    return Padding(
      padding: const EdgeInsets.only(bottom: DesignTokens.spacingMd),
      child: Semantics(
        button: true,
        child: InkWell(
          onTap: () => context.push('/masters/u4', extra: m),
          borderRadius: BorderRadius.circular(DesignTokens.radiusLg),
          child: Container(
            padding: const EdgeInsets.all(DesignTokens.spacingMd),
            decoration: BoxDecoration(
              color: DesignTokens.white,
              borderRadius: BorderRadius.circular(DesignTokens.radiusLg),
              border: Border.all(color: DesignTokens.borderGray),
            ),
            child: Row(
              children: [
                Builder(
                  builder: (context) {
                    final initial = CircleAvatar(
                      radius: 28,
                      backgroundColor: Color(m.trade.colorValue),
                      child: Text(
                        m.initial,
                        style: const TextStyle(color: Colors.white),
                      ),
                    );
                    final url = m.master.avatar;
                    if (url == null) return initial;
                    return ClipOval(
                      child: AppImage(
                        url: url,
                        width: 56,
                        height: 56,
                        fit: BoxFit.cover,
                        placeholder: initial,
                        errorWidget: initial,
                      ),
                    );
                  },
                ),
                const SizedBox(width: DesignTokens.spacingMd),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              m.master.name,
                              style: DesignTokens.subtitle2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (m.isVerified) ...[
                            const SizedBox(width: DesignTokens.spacingXs),
                            const Icon(
                              Icons.verified,
                              size: 14,
                              color: DesignTokens.primaryBlue,
                            ),
                          ],
                        ],
                      ),
                      Text(
                        '${m.trade.emoji} ${m.trade.label(l10n)}',
                        style: DesignTokens.caption.copyWith(
                          color: DesignTokens.textGray,
                        ),
                      ),
                      if (details.isNotEmpty)
                        Text(details, style: DesignTokens.caption),
                      if (price != null)
                        Text(
                          price,
                          style: DesignTokens.caption.copyWith(
                            color: DesignTokens.primaryBlue,
                          ),
                        ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: DesignTokens.textMuted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
