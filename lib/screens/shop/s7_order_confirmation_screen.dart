import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../config/design_tokens.dart';
import '../../l10n/app_localizations.dart';
import '../../models/shop_model.dart';
import '../../providers/orders_provider.dart';
import '../../utils/currency.dart';
import '../../utils/order_id.dart';
import '../../widgets/periodic_refresh.dart';

/// S7: Buyurtma holati — vertical stepper (Qabul qilindi → Yig'ilmoqda →
/// Yo'lda → Yetkazildi), dealer/courier contact row, order contents and
/// total, secondary "Ustaga topshirish" to notify the craftsman once
/// materials arrive.
class S7OrderConfirmationScreen extends ConsumerWidget {
  const S7OrderConfirmationScreen({this.order, super.key});

  final ShopOrder? order;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    // Tracking: prefer the freshest server copy of this order (the list is
    // re-fetched every 30 s while this screen is open).
    final fresh = ref.watch(serverOrdersProvider).valueOrNull;
    final seed =
        order ??
        ShopOrder(
          id: 'ORD-0000',
          lines: const [],
          total: 0,
          currentStep: OrderStep.accepted,
          dealerName: '—',
          createdAt: DateTime.now(),
        );
    final o = fresh?.where((x) => x.id == seed.id).firstOrNull ?? seed;

    return PeriodicRefresh(
      onTick: () => ref.invalidate(serverOrdersProvider),
      child: Scaffold(
      backgroundColor: DesignTokens.backgroundLight,
      appBar: AppBar(
        backgroundColor: DesignTokens.backgroundLight,
        elevation: 0,
        // Reached from «Buyurtmalarim» or right after checkout: back goes
        // where it came from, or to the shop when opened on its own.
        leading: IconButton(
          tooltip: l10n.actionBack,
          icon: const Icon(Icons.arrow_back),
          onPressed: () =>
              context.canPop() ? context.pop() : context.go('/shop/s1'),
        ),
        title: Text(l10n.shopOrderStatusTitle, style: DesignTokens.heading3),
      ),
      body: ListView(
        padding: const EdgeInsets.all(DesignTokens.screenPaddingHorizontal),
        children: [
          Text(
            shortOrderId(o.id),
            style: DesignTokens.caption.copyWith(color: DesignTokens.textGray),
          ),
          const SizedBox(height: DesignTokens.spacingLg),
          Container(
            padding: const EdgeInsets.all(DesignTokens.spacingMd),
            decoration: BoxDecoration(
              color: DesignTokens.white,
              borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
              border: Border.all(color: DesignTokens.borderGray),
            ),
            // Cancelled and unknown are not stages on the way: no stepper
            // (it would light «Qabul qilindi» as if the order were live).
            child: o.currentStep.isProgress
                ? Column(
                    children: [
                      for (final step in OrderStep.progress)
                        _StepRow(
                          step: step,
                          isLast: step == OrderStep.progress.last,
                          state: step.index < o.currentStep.index
                              ? _StepState.done
                              : step.index == o.currentStep.index
                              ? _StepState.active
                              : _StepState.upcoming,
                        ),
                    ],
                  )
                : _NotInProgress(order: o),
          ),
          const SizedBox(height: DesignTokens.spacingLg),
          Container(
            padding: const EdgeInsets.all(DesignTokens.spacingMd),
            decoration: BoxDecoration(
              color: DesignTokens.white,
              borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
              border: Border.all(color: DesignTokens.borderGray),
            ),
            child: Row(
              children: [
                const CircleAvatar(
                  backgroundColor: DesignTokens.primaryBlue,
                  child: Icon(
                    Icons.local_shipping_outlined,
                    color: DesignTokens.white,
                  ),
                ),
                const SizedBox(width: DesignTokens.spacingSm),
                Expanded(
                  child: Text(o.dealerName, style: DesignTokens.subtitle2),
                ),
                IconButton(
                  icon: const Icon(Icons.call_outlined),
                  tooltip: l10n.a11yCallDealer,
                  onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        l10n.shopDealerPhoneUnavailable(o.dealerName),
                      ),
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.message_outlined),
                  tooltip: l10n.a11yMessageDealer,
                  onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        l10n.shopDealerMessageUnavailable(o.dealerName),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: DesignTokens.spacingLg),
          Text(l10n.shopOrderContents, style: DesignTokens.subtitle2),
          const SizedBox(height: DesignTokens.spacingSm),
          for (final line in o.lines) ...[
            _OrderItemRow(line: line),
            const SizedBox(height: DesignTokens.spacingXs),
          ],
          const SizedBox(height: DesignTokens.spacingSm),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(l10n.shopTotal, style: DesignTokens.subtitle1),
              Text(
                formatSom(o.total, l10n),
                style: DesignTokens.heading3.copyWith(
                  color: DesignTokens.primaryBlue,
                ),
              ),
            ],
          ),
          const SizedBox(height: DesignTokens.spacingXl),
          SizedBox(
            width: double.infinity,
            child: TextButton(
              onPressed: () => context.go('/shop/s1'),
              child: Text(l10n.shopBackToShop),
            ),
          ),
        ],
      ),
    ));
  }
}

/// A cancelled order (with its reason) or one in a status this build does
/// not know, in place of the delivery stepper.
class _NotInProgress extends StatelessWidget {
  const _NotInProgress({required this.order});

  final ShopOrder order;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cancelled = order.currentStep == OrderStep.cancelled;
    final color = cancelled ? DesignTokens.errorText : DesignTokens.textGray;
    final reason = order.cancelReason?.trim();
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          cancelled ? Icons.cancel_outlined : Icons.help_outline,
          color: color,
        ),
        const SizedBox(width: DesignTokens.spacingSm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                order.currentStep.label(l10n),
                style: DesignTokens.subtitle2.copyWith(color: color),
              ),
              const SizedBox(height: DesignTokens.spacingXs),
              Text(
                cancelled
                    ? l10n.orderCancelledMessage
                    : l10n.orderUnknownStatusMessage,
                style: DesignTokens.body2,
              ),
              if (cancelled && reason != null && reason.isNotEmpty) ...[
                const SizedBox(height: DesignTokens.spacingXs),
                Text(
                  l10n.orderCancelReason(reason),
                  style: DesignTokens.body2.copyWith(
                    color: DesignTokens.textGray,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

enum _StepState { done, active, upcoming }

class _StepRow extends StatelessWidget {
  const _StepRow({
    required this.step,
    required this.state,
    required this.isLast,
  });

  final OrderStep step;
  final _StepState state;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final color = switch (state) {
      _StepState.done => DesignTokens.successGreen,
      _StepState.active => DesignTokens.primaryBlue,
      _StepState.upcoming => DesignTokens.textMuted,
    };
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                child: state == _StepState.done
                    ? const Icon(
                        Icons.check,
                        size: 14,
                        color: DesignTokens.white,
                      )
                    : null,
              ),
              if (!isLast) Expanded(child: Container(width: 2, color: color)),
            ],
          ),
          const SizedBox(width: DesignTokens.spacingSm),
          Padding(
            padding: const EdgeInsets.only(bottom: DesignTokens.spacingMd),
            child: Text(
              step.label(l10n),
              style: DesignTokens.body2.copyWith(
                color: DesignTokens.textDark,
                fontWeight: state == _StepState.active
                    ? FontWeight.bold
                    : FontWeight.normal,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OrderItemRow extends StatelessWidget {
  const _OrderItemRow({required this.line});

  final CartLine line;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Row(
      children: [
        Expanded(
          child: Text(
            '${line.product.name} · '
            '${formatQuantityWithUnit(l10n, line.quantity, line.product.unit)}',
            style: DesignTokens.body2,
          ),
        ),
        Text(
          formatSom(line.lineTotal, l10n),
          style: DesignTokens.caption.copyWith(color: DesignTokens.textGray),
        ),
      ],
    );
  }
}
