import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tamir_uy_mobile_flutter/l10n/app_localizations.dart';
import 'package:tamir_uy_mobile_flutter/utils/currency.dart';

// QA 2026-12-08 #4/#11: in Russian prices read «so'm / dona», «19.8 m2».
void main() {
  final uz = lookupAppLocalizations(const Locale('uz'));
  final ru = lookupAppLocalizations(const Locale('ru'));
  final en = lookupAppLocalizations(const Locale('en'));

  test('the currency word follows the language', () {
    expect(formatSom(345210, uz), "345 210 so'm");
    expect(formatSom(345210, ru), '345 210 сум');
    expect(formatSom(345210, en), '345 210 UZS');
    expect(formatSom(-1500, ru), '-1 500 сум');
  });

  test('a bare amount has no currency word', () {
    expect(formatAmount(1250000), '1 250 000');
  });

  test('price per unit: localised currency and unit, one shape everywhere', () {
    expect(formatPricePerUnit(ru, 12000, 'dona'), '12 000 сум / шт.');
    expect(formatPricePerUnit(ru, 9000, 'm'), '9 000 сум / м');
    expect(formatPricePerUnit(ru, 85000, 'm2'), '85 000 сум / м²');
    expect(formatPricePerUnit(uz, 85000, 'm2'), "85 000 so'm / m²");
    expect(formatPricePerUnit(en, 85000, 'dona'), '85 000 UZS / pc');
  });

  test('quantity with its unit', () {
    expect(formatQuantityWithUnit(ru, 19.8, 'm2'), '19.8 м²');
    expect(formatQuantityWithUnit(uz, 3, 'dona'), '3 dona');
  });
}
