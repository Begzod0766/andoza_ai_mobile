import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../widgets/common/phone_field.dart';
import '../../config/design_tokens.dart';
import '../../l10n/app_localizations.dart';
import '../../models/api/api.dart';
import '../../utils/error_mapper.dart';
import '../../models/shop_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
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

/// The only payment method until Payme/Click are integrated (UX audit
/// 2026-12-10, F2/D2): the buyer settles with the shop — cash on delivery or
/// as agreed. The server's `cash` value; `card` must not be sent while no card
/// payment exists.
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
        if (!_uuidRe.hasMatch(line.product.id)) line.product.name,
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
    final repo = ref.read(ordersRepositoryProvider);
    final address = _addressController.text.trim();

    final byDealer = <String, List<CartLine>>{};
    for (final line in lines) {
      byDealer.putIfAbsent(line.dealer.id, () => []).add(line);
    }

    final analytics = ref.read(analyticsProvider);
    final created = <ServerOrder>[];
    String? failedDealer;
    Object? failure;
    for (final dealerLines in byDealer.values) {
      final dealer = dealerLines.first.dealer;
      try {
        final order = await repo.createOrder(
          dealerName: dealer.name,
          deliveryAddress: address.isEmpty ? null : address,
          phone: phone,
          paymentMethod: _paymentMethodWire,
          lines: [
            for (final line in dealerLines)
              OrderLineCreate(
                materialId: line.product.id,
                productName: line.product.name,
                unit: line.product.unit,
                unitPriceUzs: line.dealer.pricePerUnit,
                quantity: line.quantity,
              ),
          ],
        );
        created.add(order);
        // One order per dealer: log each one the server accepted.
        analytics.orderPlaced(dealerLines.length);
        final cart = ref.read(cartProvider.notifier);
        for (final line in dealerLines) {
          cart.remove(line.product.id, line.dealer.id);
        }
      } catch (e) {
        failedDealer ??= dealer.name;
        failure ??= e;
      }
    }

    if (created.isNotEmpty) ref.invalidate(serverOrdersProvider);
    if (!mounted) return;
    setState(() => _isPlacing = false);

    if (failure != null) {
      if (await handleRegistrationRequired(context, failure)) return;
      if (!mounted) return;
      final message = mapErrorWithServerDetail(failure);
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            created.isEmpty
                ? l10n.shopOrderSaveError(message)
                : l10n.shopOrderPartial(failedDealer!, message),
          ),
        ),
      );
      return;
    }
    if (created.length == 1) {
      context.push('/shop/s7', extra: serverOrderToShopOrder(created.first));
    } else {
      context.go('/history');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final lines = ref.watch(cartProvider);
    final grouped = ref.watch(cartByDealerProvider);
    final materialsTotal = cartMaterialsTotal(lines);
    final deliveryTotal = grouped.keys.fold<int>(
      0,
      (sum, dealer) => sum + deliveryFeeFor(dealer),
    );
    final grandTotal = materialsTotal + deliveryTotal;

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
                    children: [
                      _Row(
                        label: l10n.shopMaterials,
                        value: formatSom(materialsTotal, l10n),
                      ),
                      const SizedBox(height: DesignTokens.spacingXs),
                      _Row(
                        label: l10n.shopDelivery,
                        value: formatSom(deliveryTotal, l10n),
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
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
