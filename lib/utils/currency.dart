import 'package:flutter/services.dart';

import '../l10n/app_localizations.dart';
import 'shop_units.dart';

/// An integer so'm amount with space-grouped thousands and no currency word
/// (e.g. 345210 → "345 210").
String formatAmount(int amount) {
  final digits = amount.abs().toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    final posFromEnd = digits.length - i;
    buffer.write(digits[i]);
    if (posFromEnd > 1 && posFromEnd % 3 == 1) buffer.write(' ');
  }
  return '${amount < 0 ? '-' : ''}$buffer';
}

/// A typed so'm amount back to an int: the group spaces (and anything else
/// that is not a digit) are dropped; empty or too long gives null.
int? parseAmount(String text) {
  final digits = text.replaceAll(_nonDigits, '');
  if (digits.isEmpty || digits.length > 18) return null;
  return int.tryParse(digits);
}

final _nonDigits = RegExp(r'\D');

/// Groups a typed amount by thousands as the seller types ("1250000" →
/// "1 250 000"), so a long price is easy to read. Only digits are kept, the
/// first [maxDigits] of them (a longer paste is cut), leading zeros are dropped, and the cursor keeps
/// its place among the digits.
class ThousandsInputFormatter extends TextInputFormatter {
  ThousandsInputFormatter({this.maxDigits = 12});

  final int maxDigits;

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    var digits = newValue.text.replaceAll(_nonDigits, '');
    if (digits.length > maxDigits) digits = digits.substring(0, maxDigits);
    digits = digits.replaceFirst(RegExp(r'^0+(?=\d)'), '');
    if (digits.isEmpty) return const TextEditingValue();
    final text = formatAmount(int.parse(digits));
    // Digits to the right of the cursor stay to its right.
    final cursor = newValue.selection.baseOffset.clamp(0, newValue.text.length);
    final right = newValue.text.substring(cursor).replaceAll(_nonDigits, '').length;
    var offset = text.length;
    for (var seen = 0; offset > 0 && seen < right; offset--) {
      if (text[offset - 1] != ' ') seen++;
    }
    // Right after the last digit typed, not after the group space.
    while (offset > 0 && text[offset - 1] == ' ') {
      offset--;
    }
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: offset),
    );
  }
}

/// An integer so'm amount with the currency word of the UI language
/// (uz "345 210 so'm", ru "345 210 сум", en "345 210 UZS").
String formatSom(int amount, AppLocalizations l10n) => '${formatAmount(amount)} ${l10n.currencySom}';

/// A catalog price per selling unit, the same shape on every list and card:
/// ru "12 000 сум / шт.". [rawUnit] is the backend's unit value (`dona`, `m2`…).
String formatPricePerUnit(AppLocalizations l10n, int amount, String rawUnit) =>
    '${formatSom(amount, l10n)} / ${shopUnitLabel(l10n, rawUnit)}';

/// Formats a quantity, dropping the decimal point when it's a whole number
/// (e.g. 8.0 → "8", 14.4 → "14.4").
String formatQuantity(double value) {
  return value == value.roundToDouble() ? value.toInt().toString() : value.toStringAsFixed(1);
}

/// A quantity with its localised unit (ru "19.8 м²").
String formatQuantityWithUnit(AppLocalizations l10n, double value, String rawUnit) =>
    '${formatQuantity(value)} ${shopUnitLabel(l10n, rawUnit)}'.trim();
