import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../config/design_tokens.dart';
import '../../l10n/app_localizations.dart';
import '../../models/api/api.dart';
import '../business/furniture_types.dart';
import '../../utils/currency.dart';
import '../../widgets/common/app_image.dart';

String furniturePriceLabel(Furniture item, AppLocalizations l10n) {
  final amount = item.priceUzs;
  if (amount == null || amount <= 0) return l10n.shopFurnitureNoPrice;
  final price = formatSom(amount, l10n);
  return item.priceEstimated ? '${l10n.shopFurnitureEstimatedPrice}\n$price' : price;
}

class FurnitureFilter extends StatefulWidget {
  const FurnitureFilter({super.key, required this.items, required this.builder});
  final List<Furniture> items;
  final Widget Function(List<Furniture>) builder;

  @override
  State<FurnitureFilter> createState() => _FurnitureFilterState();
}

class _FurnitureFilterState extends State<FurnitureFilter> {
  String? selected;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final codes = widget.items.map((item) => item.category).toSet();
    final active = codes.contains(selected) ? selected : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (codes.length > 1)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final code in <String?>[null, ...codes])
                  Padding(
                    padding: const EdgeInsets.only(right: 8, bottom: 8),
                    child: ChoiceChip(
                      label: Text(
                        code == null
                            ? l.shopFilterAll
                            : furnitureTypes.contains(code)
                            ? furnitureTypeLabel(l, code)
                            : code,
                      ),
                      selected: active == code,
                      onSelected: (_) => setState(() => selected = code),
                    ),
                  ),
              ],
            ),
          ),
        widget.builder(active == null ? widget.items : widget.items.where((i) => i.category == active).toList()),
      ],
    );
  }
}

/// Keep horizontal scrolling lazy. Reserve the actual localized price height
/// and enough space for two title lines and one seller line.
class FurnitureList extends StatelessWidget {
  const FurnitureList({super.key, required this.items});

  final List<Furniture> items;

  @override
  Widget build(BuildContext context) {
    final scale = MediaQuery.textScalerOf(context);
    final l10n = AppLocalizations.of(context)!;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = math.min(constraints.maxWidth, math.max(160.0, scale.scale(16) * 9));
        const inset = 2 * (DesignTokens.spacingSm + 1); // Padding and border.
        final inner = width - inset;
        final painter = TextPainter(
          textDirection: Directionality.of(context),
          textScaler: scale,
          locale: Localizations.localeOf(context),
        );
        double measure(String text, TextStyle style) {
          // Text inherits the theme’s letter spacing, which can add a line.
          painter.text = TextSpan(text: text, style: DefaultTextStyle.of(context).style.merge(style));
          painter.layout(maxWidth: inner);
          return painter.height.ceilToDouble();
        }

        final labels = items.map((item) => furniturePriceLabel(item, l10n)).toSet();
        final prices = labels.fold<double>(
          0,
          (height, label) => math.max(height, measure(label, DesignTokens.subtitle2)),
        );
        final height =
            inset +
            inner / 1.3 +
            DesignTokens.spacingSm +
            measure('Ag\nAg', DesignTokens.body2) +
            measure('Ag', DesignTokens.caption) +
            DesignTokens.spacingXs +
            prices;
        painter.dispose();
        return SizedBox(
          height: height.ceilToDouble(),
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(width: DesignTokens.spacingMd),
            itemBuilder: (_, index) => SizedBox(
              width: width,
              child: FurnitureCard(item: items[index]),
            ),
          ),
        );
      },
    );
  }
}

/// A shop's piece of furniture (one of its 3D models) as a card: picture,
/// name, shop and price. Opens the furniture's page. Shared by the shop home's
/// "Mebel" rail and a shop's own page.
class FurnitureCard extends StatelessWidget {
  const FurnitureCard({required this.item, this.showStore = true, super.key});

  final Furniture item;

  /// Off on the shop's own page, where every card is that shop's.
  final bool showStore;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Semantics(
      button: true,
      child: InkWell(
        onTap: () => context.push('/shop/furniture/${item.id}', extra: item),
        borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
        child: Container(
          padding: const EdgeInsets.all(DesignTokens.spacingSm),
          decoration: BoxDecoration(
            color: DesignTokens.white,
            borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
            border: Border.all(color: DesignTokens.borderGray),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AspectRatio(
                aspectRatio: 1.3,
                child: FurniturePicture(url: item.thumbnailUrl, radius: DesignTokens.radiusSm),
              ),
              const SizedBox(height: DesignTokens.spacingSm),
              Text(
                item.nameUz,
                style: DesignTokens.body2.copyWith(color: DesignTokens.textDark),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              if (showStore && item.storeName != null)
                Text(
                  item.storeName!,
                  style: DesignTokens.caption.copyWith(color: DesignTokens.textGray),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              if (showStore) const Spacer(),
              const SizedBox(height: DesignTokens.spacingXs),
              Text(
                furniturePriceLabel(item, l10n),
                style: DesignTokens.subtitle2.copyWith(color: DesignTokens.primaryBlue),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A furniture's picture, or a neutral placeholder when it has none.
class FurniturePicture extends StatelessWidget {
  const FurniturePicture({required this.url, required this.radius, super.key});

  final String? url;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final placeholder = Container(
      decoration: BoxDecoration(color: DesignTokens.borderGrayAlt, borderRadius: BorderRadius.circular(radius)),
      child: const Icon(Icons.chair_outlined, color: DesignTokens.textMuted),
    );
    final url = this.url;
    if (url == null || url.isEmpty) return placeholder;
    return AppImage(
      url: url,
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
      borderRadius: BorderRadius.circular(radius),
      placeholder: placeholder,
      errorWidget: placeholder,
    );
  }
}
