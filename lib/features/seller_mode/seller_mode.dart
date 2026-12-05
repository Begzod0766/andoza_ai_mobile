import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../providers/business_provider.dart';

/// Device flag: a shop owner chose the buyer UI (Studio, projects) over the
/// seller panel. Absent means the default for their role. Kept in
/// shared_preferences, not secure storage: it is a UI preference, no secret.
const buyerModePrefKey = 'app_mode.buyer_preferred';

/// Whether a shop owner on this device picked the buyer UI. Ignored for
/// everyone without a shop (see [sellerModeProvider]).
final buyerModePreferredProvider = NotifierProvider<BuyerModePreference, bool>(
  BuyerModePreference.new,
);

class BuyerModePreference extends Notifier<bool> {
  bool _touched = false;

  @override
  bool build() {
    _load();
    return false;
  }

  Future<void> _load() async {
    final prefs = await _prefs();
    if (prefs == null || _touched) return;
    final stored = prefs.getBool(buyerModePrefKey) ?? false;
    if (stored != state) state = stored;
  }

  /// Switches to the buyer UI ([buyer] true) or back to the seller panel,
  /// and remembers the choice on this device.
  Future<void> set(bool buyer) async {
    _touched = true;
    state = buyer;
    final prefs = await _prefs();
    if (buyer) {
      await prefs?.setBool(buyerModePrefKey, true);
    } else {
      await prefs?.remove(buyerModePrefKey);
    }
  }

  Future<SharedPreferences?> _prefs() async {
    try {
      return await SharedPreferences.getInstance();
    } catch (_) {
      return null; // No storage (e.g. a plain Dart test).
    }
  }
}

/// «Sotuvchi rejimi» (tester item 11, variant A): true when the app shows the
/// seller UI — Home is the seller panel, the menu "+" adds a product, and the
/// Studio and new-project entries are hidden. On by default for a shop owner;
/// they can switch to the buyer UI in Profil (and back). Always false for an
/// ordinary user or an usta without a shop, whose app does not change.
final sellerModeProvider = Provider<bool>((ref) {
  final roles = ref.watch(accountRolesProvider).valueOrNull;
  if (roles == null || !roles.isShopOwner) return false;
  return !ref.watch(buyerModePreferredProvider);
});
