import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Device flag (next to `appModePrefKey`): the one-time «you now have the
/// seller/usta menu» hint was shown on this device.
const modeHintShownKey = 'app_mode.hint_shown';

/// Where the one-time mode hint stands on this device.
enum ModeHintState {
  /// The device flag is still being read: show nothing (no flash).
  loading,

  /// Never shown here; shows the next time Home is in a business mode.
  due,

  /// On screen in this run (flag already stored) until closed.
  showing,

  /// Shown before or closed: never again.
  done,
}

final modeHintProvider =
    NotifierProvider<ModeHint, ModeHintState>(ModeHint.new);

class ModeHint extends Notifier<ModeHintState> {
  @override
  ModeHintState build() {
    _load();
    return ModeHintState.loading;
  }

  Future<void> _load() async {
    final prefs = await _prefs();
    if (state != ModeHintState.loading) return;
    state = prefs?.getBool(modeHintShownKey) == true
        ? ModeHintState.done
        : ModeHintState.due;
  }

  /// Home drew the hint: store the flag so the next start never shows it,
  /// but keep it on screen in this run until it is closed.
  Future<void> markShown() async {
    if (state != ModeHintState.due) return;
    state = ModeHintState.showing;
    final prefs = await _prefs();
    await prefs?.setBool(modeHintShownKey, true);
  }

  /// Closed (× or a mode picked from the switcher).
  Future<void> dismiss() async {
    if (state == ModeHintState.done) return;
    state = ModeHintState.done;
    final prefs = await _prefs();
    await prefs?.setBool(modeHintShownKey, true);
  }

  Future<SharedPreferences?> _prefs() async {
    try {
      return await SharedPreferences.getInstance();
    } catch (_) {
      return null; // No storage (e.g. a plain Dart test).
    }
  }
}
