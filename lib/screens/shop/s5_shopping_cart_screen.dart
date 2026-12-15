import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../config/design_tokens.dart';
import '../../l10n/app_localizations.dart';
import '../../models/shop_model.dart';
import '../../providers/cart_provider.dart';
import '../../utils/currency.dart';
import '../../utils/shop_units.dart';
import '../../widgets/shop/quantity_stepper.dart';

/// S5: Savat — items grouped by dealer (each block: dealer header, item
/// rows with quantity steppers, then that dealer's delivery fee), footer
/// with materials/delivery/grand total.
class S5ShoppingCartScreen extends ConsumerWidget {
  const S5ShoppingCartScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final grouped = ref.watch(cartByDealerProvider);
    final lines = ref.watch(cartProvider);
    // The total is what the orders will say: the server sums the lines.
    // Delivery has no price in the app; the buyer agrees it with the shop
    // (demo QA 2026-12-15 #5: a made-up fee here made the order look short).
    final grandTotal = cartMaterialsTotal(lines);

    return Scaffold(
      backgroundColor: DesignTokens.backgroundLight,
      appBar: AppBar(
        backgroundColor: DesignTokens.backgroundLight,
        elevation: 0,
        title: Text(l10n.shopCartTitle, style: DesignTokens.heading3),
      ),
      body: lines.isEmpty
          ? Center(
              child: Text(
                l10n.shopCartEmpty,
                style: DesignTokens.body2.copyWith(
                  color: DesignTokens.textGray,
                ),
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(
                      DesignTokens.screenPaddingHorizontal,
                    ),
                    children: [
                      for (final entry in grouped.entries) ...[
                        _DealerBlock(
                          dealer: entry.key,
                          lines: entry.value,
                          onQuantityChanged: (line, qty) => ref
                              .read(cartProvider.notifier)
                              .updateQuantity(
                                line.product.id,
                                line.dealer.id,
                                qty,
                              ),
                          onRemove: (line) => ref
                              .read(cartProvider.notifier)
                              .remove(line.product.id, line.dealer.id),
                        ),
                        const SizedBox(height: DesignTokens.spacingMd),
                      ],
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(DesignTokens.spacingMd),
                  decoration: const BoxDecoration(
                    color: DesignTokens.white,
                    boxShadow: [DesignTokens.shadowNavBar],
                  ),
                  child: SafeArea(
                    top: false,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _SummaryRow(
                          label: l10n.shopMaterials,
                          value: formatSom(grandTotal, l10n),
                        ),
                        const SizedBox(height: DesignTokens.spacingXs),
                        _SummaryRow(
                          label: l10n.shopDelivery,
                          value: l10n.shopDeliveryByAgreement,
                        ),
                        const Divider(height: DesignTokens.spacingLg),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(l10n.shopGrandTotal, style: DesignTokens.subtitle1),
                            Text(
                              formatSom(grandTotal, l10n),
                              style: DesignTokens.heading3.copyWith(
                                color: DesignTokens.primaryBlue,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: DesignTokens.spacingMd),
                        SizedBox(
                          height: DesignTokens.buttonHeightLarge,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: DesignTokens.accentOrangeStrong,
                            ),
                            onPressed: () => context.push('/shop/s6'),
                            child: Text(l10n.shopCheckout),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

class _DealerBlock extends StatelessWidget {
  const _DealerBlock({
    required this.dealer,
    required this.lines,
    required this.onQuantityChanged,
    required this.onRemove,
  });

  final Dealer dealer;
  final List<CartLine> lines;
  final void Function(CartLine line, double quantity) onQuantityChanged;
  final void Function(CartLine line) onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.all(DesignTokens.spacingMd),
      decoration: BoxDecoration(
        color: DesignTokens.white,
        borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
        border: Border.all(color: DesignTokens.borderGray),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Flexible(
                      child: Text(dealer.name, style: DesignTokens.subtitle2),
                    ),
                    if (dealer.isOfficial) ...[
                      const SizedBox(width: DesignTokens.spacingXs),
                      const Icon(
                        Icons.verified,
                        size: 14,
                        color: DesignTokens.primaryBlue,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const Divider(height: DesignTokens.spacingLg),
          for (final line in lines) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(line.product.name, style: DesignTokens.body2),
                      Text(
                        formatPricePerUnit(l10n, line.dealer.pricePerUnit, line.product.unit),
                        style: DesignTokens.caption.copyWith(
                          color: DesignTokens.textGray,
                        ),
                      ),
                    ],
                  ),
                ),
                // Up in the corner, away from "+": a slip next to the stepper
                // used to throw the line out of the cart.
                IconButton(
                  constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                  icon: const Icon(
                    Icons.close,
                    size: 20,
                    color: DesignTokens.textMuted,
                  ),
                  tooltip: l10n.a11yRemoveFromCart,
                  onPressed: () => onRemove(line),
                ),
              ],
            ),
            const SizedBox(height: DesignTokens.spacingXs),
            Row(
              children: [
                QuantityStepper(
                  value: line.quantity,
                  unitLabel: shopUnitLabel(l10n, line.product.unit),
                  max: maxLineQuantity,
                  buttonSize: 44,
                  textStyle: DesignTokens.subtitle1.copyWith(fontSize: 18),
                  onChanged: (qty) => onQuantityChanged(line, qty),
                ),
                const SizedBox(width: DesignTokens.spacingSm),
                Expanded(
                  child: Text(
                    formatSom(line.lineTotal, l10n),
                    textAlign: TextAlign.end,
                    style: DesignTokens.subtitle2,
                  ),
                ),
              ],
            ),
            const SizedBox(height: DesignTokens.spacingSm),
          ],
          const SizedBox(height: DesignTokens.spacingXs),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l10n.shopDelivery,
                style: DesignTokens.caption.copyWith(
                  color: DesignTokens.textGray,
                ),
              ),
              Text(
                l10n.shopDeliveryByAgreement,
                style: DesignTokens.caption.copyWith(
                  color: DesignTokens.textGray,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: DesignTokens.body2.copyWith(color: DesignTokens.textGray),
        ),
        Text(value, style: DesignTokens.body2),
      ],
    );
  }
}
