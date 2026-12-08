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

/// An integer so'm amount with the currency word of the UI language
/// (uz "345 210 so'm", ru "345 210 сум", en "345 210 UZS").
String formatSom(int amount, AppLocalizations l10n) =>
    '${formatAmount(amount)} ${l10n.currencySom}';

/// A catalog price per selling unit, the same shape on every list and card:
/// ru "12 000 сум / шт.". [rawUnit] is the backend's unit value (`dona`, `m2`…).
String formatPricePerUnit(AppLocalizations l10n, int amount, String rawUnit) =>
    '${formatSom(amount, l10n)} / ${shopUnitLabel(l10n, rawUnit)}';

/// Formats a quantity, dropping the decimal point when it's a whole number
/// (e.g. 8.0 → "8", 14.4 → "14.4").
String formatQuantity(double value) {
  return value == value.roundToDouble()
      ? value.toInt().toString()
      : value.toStringAsFixed(1);
}

/// A quantity with its localised unit (ru "19.8 м²").
String formatQuantityWithUnit(
  AppLocalizations l10n,
  double value,
  String rawUnit,
) =>
    '${formatQuantity(value)} ${shopUnitLabel(l10n, rawUnit)}'.trim();
