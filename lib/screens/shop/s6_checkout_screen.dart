import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../utils/shop_visibility.dart';
import '../../widgets/common/phone_field.dart';
import '../../config/design_tokens.dart';
import '../../l10n/app_localizations.dart';
import '../../models/api/api.dart';
import '../../utils/error_mapper.dart';
import '../../models/shop_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/checkout_provider.dart';
import '../../providers/orders_provider.dart';
import '../../services/analytics_service.dart';
import '../../utils/currency.dart';
import '../../utils/phone.dart';
import '../../widgets/registration_required_sheet.dart';

/// Matches a canonical UUID — used to decide whether a cart product's id is a
/// real backend material UUID (send as `material_id`) or a local/synthetic
/// slug (send null).
final _uuidRe = RegExp(
  r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
);

/// The payment method sent: cash to the courier on delivery (UX audit
/// 2026-12-10, F2/D2). The server also knows `card` (card to the courier on
/// delivery); there is no online payment.
const _paymentMethodWire = 'cash';

/// S6: placing an order — delivery address, phone, how payment works (cash /
/// agreement with the shop; nothing is charged in the app), order summary and
/// a sticky "Buyurtma berish" total.
class S6CheckoutScreen extends ConsumerStatefulWidget {
  const S6CheckoutScreen({super.key});

  @override
  ConsumerState<S6CheckoutScreen> createState() => _S6CheckoutScreenState();
}

class _S6CheckoutScreenState extends ConsumerState<S6CheckoutScreen> {
  // Empty: a prefilled district was sent unnoticed (UX audit F3).
  final _addressController = TextEditingController();
  final _phoneController = TextEditingController();

  /// Set when the phone was refused, cleared as soon as it is edited.
  bool _phoneInvalid = false;
  final _phoneKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    // The shop calls this number about delivery: start from the account's
    // own phone when it has one (OTP accounts do, username accounts don't).
    final auth = ref.read(authStateProvider);
    final phone = auth is AuthAuthenticated ? auth.user.phone : null;
    if (phone != null) _phoneController.text = displayPhone(phone);
  }
  bool _isPlacing = false;

  @override
  void dispose() {
    _addressController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  /// Places one server order per dealer (the server refuses an order that
  /// mixes shops). Nothing is shown as placed unless the server accepted it:
  /// accepted dealers' lines leave the cart, a refused dealer's lines stay and
  /// the error is shown here. When every dealer's order is accepted the
  /// confirmation opens.
  Future<void> _placeOrder(List<CartLine> lines) async {
    // Ordering needs an account (`POST /orders` 403s for a guest).
    if (!await ensureRegistered(context, ref, 'order')) return;
    if (!mounted) return;
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);

    // A line with no catalog id can never be priced or routed by the server.
    final unlinked = [
      for (final line in lines)
        if (!_uuidRe.hasMatch(line.product.id) ||
            isStudioSampleStore(line.product.storeId) ||
            isStudioSampleStore(line.dealer.id) ||
            line.dealer.pricePerUnit <= 0)
          line.product.name,
    ];
    if (unlinked.isNotEmpty) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(l10n.shopCheckoutUnlinkedLines(unlinked.join(', '))),
        ),
      );
      return;
    }

    // The shop needs a number it can call, and the API refuses one that is
    // not Uzbek with a 422: say so here, by the field.
    final phone = normalizeUzPhone(_phoneController.text);
    if (phone == null) {
      setState(() => _phoneInvalid = true);
      // The field sits low in the list, and with the keyboard up its error
      // fell behind the total panel: bring both into view.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final field = _phoneKey.currentContext;
        if (field != null && field.mounted) {
          Scrollable.ensureVisible(
            field,
            alignment: 0.2,
            duration: const Duration(milliseconds: 250),
          );
        }
      });
      return;
    }

    setState(() => _isPlacing = true);
    final address = _addressController.text.trim();
    // One order per dealer, each with a key kept across retries (a lost
    // answer then returns the order already made) and the price the buyer
    // saw, which the server checks against the catalog (review #06).
    final result = await placeDealerOrders(
      repo: ref.read(ordersRepositoryProvider),
      keys: ref.read(orderKeysProvider),
      lines: lines,
      address: address.isEmpty ? null : address,
      phone: phone,
      paymentMethod: _paymentMethodWire,
    );

    final analytics = ref.read(analyticsProvider);
    final cart = ref.read(cartProvider.notifier);
    final created = <ServerOrder>[...?_placedEarlier];
    for (final placed in result.created) {
      created.add(placed.order);
      // One order per dealer: log each one the server accepted.
      analytics.orderPlaced(placed.lines.length);
      for (final line in placed.lines) {
        cart.remove(line.product.id, line.dealer.id);
      }
    }

    if (result.created.isNotEmpty) ref.invalidate(serverOrdersProvider);
    if (!mounted) return;
    setState(() => _isPlacing = false);

    if (result.priceChanges.isNotEmpty) {
      // Prices moved since the items went into the cart: show the new ones
      // and the new total, and send again only once the buyer agrees.
      final confirmed = await _confirmNewPrices(result.priceChanges);
      if (!mounted) return;
      if (confirmed) {
        cart.applyPriceChanges(result.priceChanges);
        _placedEarlier = created;
        try {
          await _placeOrder(ref.read(cartProvider));
        } finally {
          _placedEarlier = null;
        }
        return;
      }
    }

    final failures = result.failures;
    if (failures.isNotEmpty) {
      final first = failures.first;
      if (await handleRegistrationRequired(context, first.error)) return;
      if (!mounted) return;
      final message = first.outOfStock.isNotEmpty
          ? l10n.shopOrderOutOfStock(
              first.dealerName,
              first.outOfStock.join(', '),
            )
          : mapErrorWithServerDetail(first.error);
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            first.outOfStock.isNotEmpty
                ? message
                : created.isEmpty
                ? l10n.shopOrderSaveError(message)
                : l10n.shopOrderPartial(first.dealerName, message),
          ),
        ),
      );
      return;
    }
    if (created.length == 1) {
      context.push('/shop/s7', extra: serverOrderToShopOrder(created.first));
    } else if (created.isNotEmpty) {
      context.go('/history');
    }
  }

  /// Orders placed before a price-change confirmation resent the rest, so
  /// the confirmation step after the resend counts them too.
  List<ServerOrder>? _placedEarlier;

  Future<bool> _confirmNewPrices(List<PriceChange> changes) async {
    final l10n = AppLocalizations.of(context)!;
    final current = ref.read(cartProvider);
    final newTotal = cartMaterialsTotal([
      for (final line in current)
        switch (changes
            .where((c) =>
                c.productId == line.product.id && c.dealerId == line.dealer.id)
            .firstOrNull) {
          final c? => CartLine(
              product: line.product,
              dealer: line.dealer.withPrice(c.newPrice),
              quantity: line.quantity,
            ),
          null => line,
        },
    ]);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.shopPriceChangedTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final c in changes)
              Padding(
                padding: const EdgeInsets.only(bottom: DesignTokens.spacingXs),
                child: Text(
                  l10n.shopPriceChangedLine(
                    c.productName,
                    formatSom(c.oldPrice, l10n),
                    formatSom(c.newPrice, l10n),
                  ),
                  style: DesignTokens.body2,
                ),
              ),
            const SizedBox(height: DesignTokens.spacingSm),
            Text(
              l10n.shopPriceChangedNewTotal(formatSom(newTotal, l10n)),
              style: DesignTokens.subtitle2,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.actionCancel),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.shopPriceChangedConfirm),
          ),
        ],
      ),
    );
    return ok ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final lines = ref.watch(cartProvider);
    // The total is what the orders will say (S7 and the shop's order view
    // show the server's sum of the lines). Delivery is agreed with the shop
    // (demo QA 2026-12-15 #5).
    final grandTotal = cartMaterialsTotal(lines);

    return Scaffold(
      backgroundColor: DesignTokens.backgroundLight,
      appBar: AppBar(
        backgroundColor: DesignTokens.backgroundLight,
        elevation: 0,
        title: Text(l10n.shopCheckoutTitle, style: DesignTokens.heading3),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(
                DesignTokens.screenPaddingHorizontal,
              ),
              children: [
                Text(l10n.shopDeliveryAddress, style: DesignTokens.subtitle2),
                const SizedBox(height: DesignTokens.spacingSm),
                // No map: it had no pin or picker and only looked like one.
                TextField(
                  key: const ValueKey('checkout-address'),
                  controller: _addressController,
                  keyboardType: TextInputType.streetAddress,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(hintText: l10n.shopAddressHint),
                ),
                const SizedBox(height: DesignTokens.spacingSm),
                PhoneField(
                  key: _phoneKey,
                  controller: _phoneController,
                  hint: l10n.shopPhoneHint,
                  errorText: _phoneInvalid ? l10n.phoneErrorInvalid : null,
                  onChanged: (_) {
                    if (_phoneInvalid) setState(() => _phoneInvalid = false);
                  },
                ),
                const SizedBox(height: DesignTokens.spacingLg),
                Text(l10n.shopPaymentMethod, style: DesignTokens.subtitle2),
                const SizedBox(height: DesignTokens.spacingSm),
                const _CashPaymentCard(),
                const SizedBox(height: DesignTokens.spacingLg),
                Text(l10n.shopOrderSummary, style: DesignTokens.subtitle2),
                const SizedBox(height: DesignTokens.spacingSm),
                Container(
                  padding: const EdgeInsets.all(DesignTokens.spacingMd),
                  decoration: BoxDecoration(
                    color: DesignTokens.white,
                    borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
                    border: Border.all(color: DesignTokens.borderGray),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _Row(
                        label: l10n.shopMaterials,
                        value: formatSom(grandTotal, l10n),
                      ),
                      const SizedBox(height: DesignTokens.spacingXs),
                      _Row(
                        label: l10n.shopDelivery,
                        value: l10n.shopDeliveryByAgreement,
                      ),
                    ],
                  ),
                ),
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
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: DesignTokens.spacingSm,
                    runSpacing: DesignTokens.spacingXs,
                    children: [
                      Text(l10n.shopTotal, style: DesignTokens.subtitle1),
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
                      onPressed: _isPlacing || lines.isEmpty
                          ? null
                          : () => _placeOrder(lines),
                      child: _isPlacing
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: DesignTokens.white,
                              ),
                            )
                          : Text(l10n.shopPlaceOrder),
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

/// The one payment method, shown as information rather than a choice.
class _CashPaymentCard extends StatelessWidget {
  const _CashPaymentCard();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.all(DesignTokens.spacingMd),
      decoration: BoxDecoration(
        color: DesignTokens.primaryBlue.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
        border: Border.all(color: DesignTokens.primaryBlue),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.payments_outlined, color: DesignTokens.primaryBlue),
          const SizedBox(width: DesignTokens.spacingSm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.shopPaymentCashTitle,
                  style: DesignTokens.body2.copyWith(
                    color: DesignTokens.primaryBlue,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: DesignTokens.spacingXs),
                Text(
                  l10n.shopPaymentCashHint,
                  style: DesignTokens.caption.copyWith(
                    color: DesignTokens.textGray,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: DesignTokens.spacingSm,
      runSpacing: DesignTokens.spacingXs,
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
