import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../config/design_tokens.dart';
import '../../features/search/recent_searches.dart';
import '../../l10n/app_localizations.dart';
import '../../models/shop_model.dart';
import '../../providers/cart_provider.dart';
import '../../providers/catalog_provider.dart';
import '../../providers/shop_provider.dart';
import '../../utils/currency.dart';
import '../../widgets/common/app_image.dart';
import '../../widgets/common/load_status.dart';
import 'furniture_card.dart';

enum _ResultFilter { all, forMyProject, cheapest }

/// E10: Do'kon qidiruvi — the shop's search page, opened by tapping S1's
/// search box. Empty, it offers the searches made on this device, the
/// categories the active project needs and all categories; typing searches
/// the server (debounced) with filter chips (Barchasi · Loyihamga mos ·
/// Eng arzon). There is no rating chip: products carry no rating.
class E10SearchResultsScreen extends ConsumerStatefulWidget {
  const E10SearchResultsScreen({this.initialQuery = '', super.key});

  final String initialQuery;

  @override
  ConsumerState<E10SearchResultsScreen> createState() =>
      _E10SearchResultsScreenState();
}

class _E10SearchResultsScreenState
    extends ConsumerState<E10SearchResultsScreen> {
  late final _controller = TextEditingController(text: widget.initialQuery);
  final _focus = FocusNode();
  _ResultFilter _filter = _ResultFilter.all;
  ShopCategory? _category;
  // What the server is asked for: the typed text, once typing pauses.
  late String _search = shopSearchQuery(widget.initialQuery);
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _onQuery(String text) {
    setState(() {}); // the clear button and the empty state
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      if (mounted) setState(() => _search = shopSearchQuery(text));
    });
  }

  /// Runs [text] now (Enter, or a recent search tapped) and remembers it.
  void _runSearch(String text) {
    _debounce?.cancel();
    _controller.text = text;
    _controller.selection = TextSelection.collapsed(offset: text.length);
    _focus.unfocus();
    setState(() => _search = shopSearchQuery(text));
    _remember();
  }

  /// Keeps the current query among the recent searches — on this device
  /// only, when the person acted on it (submitted it or used a result).
  void _remember() =>
      ref.read(recentSearchesProvider.notifier).add(_controller.text);

  void _clear() => setState(() {
    _controller.clear();
    _debounce?.cancel();
    _search = '';
    _focus.requestFocus();
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final catalog = ref.watch(shopCatalogProvider);
    final showSuggestions =
        _controller.text.trim().isEmpty && _category == null;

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
              focusNode: _focus,
              // Opened from S1's search box: ready to type at once.
              autofocus: widget.initialQuery.isEmpty,
              textInputAction: TextInputAction.search,
              // Product and trade names are not dictionary words.
              autocorrect: false,
              decoration: InputDecoration(
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                filled: false,
                hintText: l10n.shopSearchHint,
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _controller.text.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close),
                        tooltip: l10n.actionClose,
                        onPressed: _clear,
                      ),
              ),
              onChanged: _onQuery,
              onSubmitted: _runSearch,
            ),
          ),
        ),
      ),
      body: showSuggestions
          ? _Suggestions(
              catalog: catalog,
              onSearch: _runSearch,
              onCategory: (c) {
                _focus.unfocus();
                setState(() => _category = c);
              },
            )
          : _results(context, l10n, catalog),
    );
  }

  Widget _results(
    BuildContext context,
    AppLocalizations l10n,
    List<Product> catalog,
  ) {
    // A search goes to the server, so it covers the whole catalog.
    final found = _search.isEmpty
        ? null
        : ref.watch(shopSearchProvider(_search));
    var results = found == null
        ? catalog
        : (found.valueOrNull ?? const <Product>[]);
    if (_category != null) {
      results = results.where((p) => p.category == _category).toList();
    }
    final status = found == null
        ? loadStatus(
            isEmpty: results.isEmpty,
            loading: ref.watch(shopCatalogLoadingProvider),
            error: ref.watch(shopCatalogErrorProvider),
            onRetry: () => shopCatalogSources.forEach(ref.invalidate),
          )
        : loadStatus(
            isEmpty: results.isEmpty,
            loading: found.isLoading,
            error: found.error,
            onRetry: () => ref.invalidate(materialSearchProvider(_search)),
          );

    results = switch (_filter) {
      _ResultFilter.all => results,
      _ResultFilter.forMyProject =>
        results.where((p) => p.isInProject).toList(),
      _ResultFilter.cheapest => [
        ...results,
      ]..sort((a, b) => a.pricePerUnit.compareTo(b.pricePerUnit)),
    };

    return Column(
      children: [
        // Sized by its chips (no fixed 40 px), so large text doesn't clip them.
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(
            horizontal: DesignTokens.screenPaddingHorizontal,
          ),
          child: Row(
            children: [
              if (_category != null)
                Padding(
                  padding: const EdgeInsets.only(right: DesignTokens.spacingSm),
                  child: InputChip(
                    label: Text(_category!.label(l10n)),
                    selected: true,
                    showCheckmark: false,
                    selectedColor: DesignTokens.primaryBlue.withValues(
                      alpha: 0.12,
                    ),
                    deleteButtonTooltipMessage: l10n.actionClose,
                    onDeleted: () => setState(() => _category = null),
                  ),
                ),
              _FilterChip(
                label: l10n.shopFilterAll,
                selected: _filter == _ResultFilter.all,
                onTap: () => setState(() => _filter = _ResultFilter.all),
              ),
              _FilterChip(
                label: l10n.shopFilterForProject,
                selected: _filter == _ResultFilter.forMyProject,
                onTap: () =>
                    setState(() => _filter = _ResultFilter.forMyProject),
              ),
              _FilterChip(
                label: l10n.shopFilterCheapest,
                selected: _filter == _ResultFilter.cheapest,
                onTap: () => setState(() => _filter = _ResultFilter.cheapest),
              ),
            ],
          ),
        ),
        const SizedBox(height: DesignTokens.spacingSm),
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: DesignTokens.screenPaddingHorizontal,
          ),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              l10n.shopResultCount(results.length),
              style: DesignTokens.caption.copyWith(
                color: DesignTokens.textGray,
              ),
            ),
          ),
        ),
        Expanded(
          child: ListView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.all(DesignTokens.screenPaddingHorizontal),
            children: [
              // S1 searched the shops' furniture too; keep that here.
              if (_search.isNotEmpty && _category == null)
                _FurnitureMatches(query: _search),
              if (status != null)
                status
              else if (results.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(DesignTokens.spacingXl),
                  child: Text(
                    l10n.shopNoResults,
                    textAlign: TextAlign.center,
                    style: DesignTokens.bodyMedium.copyWith(
                      color: DesignTokens.textGray,
                    ),
                  ),
                )
              else
                for (final (i, product) in results.indexed) ...[
                  if (i > 0) const SizedBox(height: DesignTokens.spacingSm),
                  _ResultRow(
                    product: product,
                    onOpen: () {
                      _remember();
                      context.push('/shop/s3', extra: product);
                    },
                    onAdded: _remember,
                  ),
                ],
            ],
          ),
        ),
      ],
    );
  }
}

/// The empty search page: recent searches, the project's categories, all
/// categories. Nothing here asks the server for anything.
class _Suggestions extends ConsumerWidget {
  const _Suggestions({
    required this.catalog,
    required this.onSearch,
    required this.onCategory,
  });

  final List<Product> catalog;
  final ValueChanged<String> onSearch;
  final ValueChanged<ShopCategory> onCategory;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final recent = ref.watch(recentSearchesProvider);
    final forProject = [
      for (final c in ShopCategory.values)
        if (catalog.any((p) => p.isInProject && p.category == c)) c,
    ];
    return ListView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.all(DesignTokens.screenPaddingHorizontal),
      children: [
        if (recent.isNotEmpty) ...[
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.shopRecentSearches,
                  style: DesignTokens.subtitle2,
                ),
              ),
              TextButton(
                onPressed: () =>
                    ref.read(recentSearchesProvider.notifier).clear(),
                child: Text(l10n.shopRecentClear),
              ),
            ],
          ),
          Wrap(
            spacing: DesignTokens.spacingSm,
            runSpacing: DesignTokens.spacingSm,
            children: [
              for (final q in recent)
                ActionChip(
                  avatar: const Icon(Icons.history, size: 18),
                  label: Text(q),
                  backgroundColor: DesignTokens.white,
                  onPressed: () => onSearch(q),
                ),
            ],
          ),
          const SizedBox(height: DesignTokens.spacingLg),
        ],
        if (forProject.isNotEmpty) ...[
          Text(l10n.shopSearchForProject, style: DesignTokens.subtitle2),
          const SizedBox(height: DesignTokens.spacingSm),
          Wrap(
            spacing: DesignTokens.spacingSm,
            runSpacing: DesignTokens.spacingSm,
            children: [
              for (final c in forProject)
                ActionChip(
                  avatar: const Icon(
                    Icons.home_work_outlined,
                    size: 18,
                    color: DesignTokens.primaryBlue,
                  ),
                  label: Text(c.label(l10n)),
                  backgroundColor: DesignTokens.white,
                  onPressed: () => onCategory(c),
                ),
            ],
          ),
          const SizedBox(height: DesignTokens.spacingLg),
        ],
        Text(l10n.shopSearchCategories, style: DesignTokens.subtitle2),
        const SizedBox(height: DesignTokens.spacingXs),
        for (final c in ShopCategory.values)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(c.label(l10n), style: DesignTokens.body2),
            trailing: const Icon(
              Icons.chevron_right,
              color: DesignTokens.textMuted,
            ),
            onTap: () => onCategory(c),
          ),
      ],
    );
  }
}

/// The shops' furniture matching the search, as a rail over the materials.
/// Hidden while it loads, on an error and when nothing matches.
class _FurnitureMatches extends ConsumerWidget {
  const _FurnitureMatches({required this.query});

  final String query;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final items =
        ref.watch(furnitureSearchProvider(query)).valueOrNull ?? const [];
    if (items.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.shopFurnitureSection, style: DesignTokens.subtitle2),
        const SizedBox(height: DesignTokens.spacingSm),
        SizedBox(
          height: 244,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: items.length,
            separatorBuilder: (_, _) =>
                const SizedBox(width: DesignTokens.spacingMd),
            itemBuilder: (context, index) =>
                SizedBox(width: 160, child: FurnitureCard(item: items[index])),
          ),
        ),
        const SizedBox(height: DesignTokens.spacingLg),
        Text(l10n.shopMaterials, style: DesignTokens.subtitle2),
        const SizedBox(height: DesignTokens.spacingSm),
      ],
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: DesignTokens.spacingSm),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
        backgroundColor: DesignTokens.white,
        selectedColor: DesignTokens.primaryBlue,
        labelStyle: DesignTokens.caption.copyWith(
          color: selected ? DesignTokens.white : DesignTokens.textDark,
        ),
      ),
    );
  }
}

class _ResultRow extends ConsumerWidget {
  const _ResultRow({
    required this.product,
    required this.onOpen,
    required this.onAdded,
  });

  final Product product;
  final VoidCallback onOpen;
  final VoidCallback onAdded;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onOpen,
        borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
        child: Container(
          padding: const EdgeInsets.all(DesignTokens.spacingSm),
          decoration: BoxDecoration(
            color: DesignTokens.white,
            borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
            border: Border.all(color: DesignTokens.borderGray),
          ),
          child: Row(
            children: [
              Builder(
                builder: (context) {
                  final placeholder = Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: DesignTokens.borderGrayAlt,
                      borderRadius: BorderRadius.circular(
                        DesignTokens.radiusSm,
                      ),
                    ),
                    child: const Icon(
                      Icons.image_outlined,
                      color: DesignTokens.textMuted,
                    ),
                  );
                  final url = product.imageUrl;
                  if (url == null) return placeholder;
                  return AppImage(
                    url: url,
                    width: 56,
                    height: 56,
                    fit: BoxFit.cover,
                    borderRadius: BorderRadius.circular(DesignTokens.radiusSm),
                    placeholder: placeholder,
                    errorWidget: placeholder,
                  );
                },
              ),
              const SizedBox(width: DesignTokens.spacingSm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            product.name,
                            style: DesignTokens.body2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (product.isInProject) ...[
                          const SizedBox(width: DesignTokens.spacingXs),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 5,
                              vertical: 1,
                            ),
                            decoration: BoxDecoration(
                              color: DesignTokens.primaryBlue,
                              borderRadius: BorderRadius.circular(
                                DesignTokens.radiusSm,
                              ),
                            ),
                            child: Text(
                              l10n.shopInProjectTag,
                              style: DesignTokens.caption.copyWith(
                                color: DesignTokens.white,
                                fontSize: 10,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    Text(
                      formatPricePerUnit(l10n, product.pricePerUnit, product.unit),
                      style: DesignTokens.caption.copyWith(
                        color: DesignTokens.primaryBlue,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(
                  Icons.add_circle_outline,
                  color: DesignTokens.primaryBlue,
                ),
                tooltip: l10n.a11yAddToCart,
                onPressed: () {
                  final dealer = bestDealer(dealersForProduct(product));
                  ref.read(cartProvider.notifier).add(product, dealer);
                  onAdded();
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text(l10n.shopAddedToCart)));
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
