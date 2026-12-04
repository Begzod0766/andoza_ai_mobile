import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../l10n/app_localizations.dart';

/// A soft offer to sign up, shown to a guest coming back from the Studio
/// (room-types QA 2026-12-03, K13: only Profile mentioned an account). A
/// closable snack bar, at most once every [interval], so it never nags.
class GuestSignupNudge {
  GuestSignupNudge._();

  static const interval = Duration(days: 3);
  static const _lastShownKey = 'guest_signup_nudge_last_ms';

  /// Shows the offer when [isGuest] and it was last shown [interval] or more
  /// before [now]; records [now]. True when it was shown.
  static Future<bool> maybeShow({
    required bool isGuest,
    required SharedPreferences prefs,
    required DateTime now,
    required ScaffoldMessengerState messenger,
    required AppLocalizations l10n,
    required VoidCallback onSignUp,
  }) async {
    if (!isGuest) return false;
    final lastMs = prefs.getInt(_lastShownKey);
    if (lastMs != null &&
        now.difference(DateTime.fromMillisecondsSinceEpoch(lastMs)) <
            interval) {
      return false;
    }
    await prefs.setInt(_lastShownKey, now.millisecondsSinceEpoch);
    messenger.showSnackBar(
      SnackBar(
        content: Text(l10n.guestStudioNudge),
        duration: const Duration(seconds: 8),
        showCloseIcon: true,
        behavior: SnackBarBehavior.floating,
        action: SnackBarAction(label: l10n.guestSheetSignUp, onPressed: onSignUp),
      ),
    );
    return true;
  }
}
