import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tamir_uy_mobile_flutter/l10n/app_localizations.dart';
import 'package:tamir_uy_mobile_flutter/utils/shop_units.dart';

void main() {
  final uz = lookupAppLocalizations(const Locale('uz'));
  final ru = lookupAppLocalizations(const Locale('ru'));
  final en = lookupAppLocalizations(const Locale('en'));

  test('m2 from the catalog is shown as m²', () {
    expect(shopUnitLabel(uz, 'm2'), 'm²');
    expect(shopUnitLabel(ru, 'm2'), 'м²');
    expect(shopUnitLabel(en, 'm2'), 'm²');
    // Some seeded rows already carry the pretty form.
    expect(shopUnitLabel(uz, 'm²'), 'm²');
  });

  test('every catalog unit has a word in each language', () {
    expect(shopUnitLabel(uz, 'rulon'), 'rulon');
    expect(shopUnitLabel(ru, 'rulon'), 'рулон');
    expect(shopUnitLabel(en, 'rulon'), 'roll');
    for (final raw in ['rulon', 'qop', 'dona', 'm', 'litr', 'komplekt', 'kg']) {
      for (final l10n in [uz, ru, en]) {
        expect(shopUnitLabel(l10n, raw), isNotEmpty, reason: '$raw in ${l10n.localeName}');
      }
    }
    expect(shopUnitLabel(ru, 'dona'), 'шт.');
    expect(shopUnitLabel(en, 'qop'), 'bag');
  });

  test('a unit the app does not know is shown as it came', () {
    expect(shopUnitLabel(uz, 'nuqta'), 'nuqta');
    expect(shopUnitLabel(uz, ' M2 '), 'm²');
  });
}
