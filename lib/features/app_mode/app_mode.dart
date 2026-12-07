import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../models/business_profile.dart';
import '../../providers/business_provider.dart';

/// Which UI the app shows: each mode has its own bottom menu.
enum AppMode { buyer, seller, usta }

/// Modes the account can use, the default first.
List<AppMode> availableModes(AccountRoles roles) => [
      if (roles.isShopOwner) AppMode.seller,
      if (roles.isUsta) AppMode.usta,
      AppMode.buyer,
    ];

/// Device preference (shared_preferences, not secure storage: a UI choice).
const appModePrefKey = 'app_mode.preferred';

/// Old key: a shop owner chose the buyer UI. Migrated once on load.
const legacyBuyerPrefKey = 'app_mode.buyer_preferred';

/// The mode saved on this device, or null when none (use the role default).
final appModePreferenceProvider =
    NotifierProvider<AppModePreference, AppMode?>(AppModePreference.new);

class AppModePreference extends Notifier<AppMode?> {
  bool _touched = false;

  @override
  AppMode? build() {
    _load();
    return null;
  }

  Future<void> _load() async {
    final prefs = await _prefs();
    if (prefs == null || _touched) return;
    AppMode? stored;
    if (prefs.getBool(legacyBuyerPrefKey) == true) {
      stored = AppMode.buyer;
      await prefs.setString(appModePrefKey, stored.name);
    } else {
      final name = prefs.getString(appModePrefKey);
      for (final m in AppMode.values) {
        if (m.name == name) stored = m;
      }
    }
    await prefs.remove(legacyBuyerPrefKey);
    if (_touched) return;
    if (stored != state) state = stored;
  }

  /// Switches to [mode] and remembers it on this device.
  Future<void> set(AppMode mode) async {
    _touched = true;
    state = mode;
    final prefs = await _prefs();
    await prefs?.setString(appModePrefKey, mode.name);
    await prefs?.remove(legacyBuyerPrefKey); // a fresh choice beats the old flag
  }

  Future<SharedPreferences?> _prefs() async {
    try {
      return await SharedPreferences.getInstance();
    } catch (_) {
      return null; // No storage (e.g. a plain Dart test).
    }
  }
}

/// The active mode: buyer while roles load or fail, else the saved mode if
/// the account may use it, else the role default.
final appModeProvider = Provider<AppMode>((ref) {
  final roles = ref.watch(accountRolesProvider).valueOrNull;
  if (roles == null) return AppMode.buyer;
  final modes = availableModes(roles);
  final saved = ref.watch(appModePreferenceProvider);
  return saved != null && modes.contains(saved) ? saved : modes.first;
});
