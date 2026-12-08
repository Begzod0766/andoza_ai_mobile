import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tamir_uy_mobile_flutter/l10n/app_localizations.dart';

// QA 2026-12-08 #2: in usta mode the "+" tab read «Добавить р…» in Russian.
// Its label must be no longer than the other tabs' labels that already fit.
void main() {
  for (final code in ['uz', 'ru', 'en']) {
    test('usta "+" tab label fits like the other tabs ($code)', () {
      final l = lookupAppLocalizations(Locale(code));
      final others = [l.navHome, l.navShop, l.navInquiries, l.navProfile];
      final longest = others.map((s) => s.length).reduce((a, b) => a > b ? a : b);
      expect(l.navAddWorkShort.length, lessThanOrEqualTo(longest));
    });

    // Same bar in buyer mode: «Новый проект» was cut to «Новый про…».
    test('buyer "+" tab label fits like the other tabs ($code)', () {
      final l = lookupAppLocalizations(Locale(code));
      final others = [l.navHome, l.navShop, l.navMasters, l.navProfile];
      final longest = others.map((s) => s.length).reduce((a, b) => a > b ? a : b);
      expect(l.navNewProjectShort.length, lessThanOrEqualTo(longest));
    });
  }
}
