import 'package:flutter/widgets.dart';

import '../app_mode/app_mode.dart';

/// The role demo videos (one per panel, Uzbek and Russian voice-over).
///
/// They live only on the production media volume, not in the backend's
/// database, so the base is fixed to production rather than built from
/// `AppConfig.apiBaseUrl`: a dev or emulator build (whose backend is
/// `10.0.2.2`) has no copies, and should still play the real videos.
const demoVideoBase = 'https://andozaai.uz/media/demo-videos/';

enum DemoVideoRole {
  /// Homeowner / buyer.
  user,

  /// Shop owner who sells materials.
  seller,

  /// Usta (craftsman).
  usta;

  /// Parses a `/demo-video/:role` path parameter.
  static DemoVideoRole? fromName(String? name) {
    for (final r in values) {
      if (r.name == name) return r;
    }
    return null;
  }

  static DemoVideoRole fromMode(AppMode mode) => switch (mode) {
    AppMode.buyer => user,
    AppMode.seller => seller,
    AppMode.usta => usta,
  };
}

/// Video language for the app locale: there is no English voice-over, so
/// English falls back to Russian.
String demoVideoLang(Locale locale) =>
    locale.languageCode == 'uz' ? 'uz' : 'ru';

/// URL of [role]'s video in [locale]'s language. The light copy (720×1280,
/// under 5 MB) is the default: the app has no network-type check, and the
/// light copy looks fine on a phone screen.
String demoVideoUrl(DemoVideoRole role, Locale locale, {bool light = true}) {
  final name = '${role.name}-${demoVideoLang(locale)}';
  return light
      ? '${demoVideoBase}light/$name-light.mp4'
      : '$demoVideoBase$name.mp4';
}

/// Card order: the role whose panel the user is in comes first.
List<DemoVideoRole> demoVideoOrder(AppMode mode) {
  final first = DemoVideoRole.fromMode(mode);
  return [first, ...DemoVideoRole.values.where((r) => r != first)];
}
