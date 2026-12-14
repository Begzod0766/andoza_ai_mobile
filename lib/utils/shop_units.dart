import '../l10n/app_localizations.dart';

/// The word shown for a catalog selling unit. The backend sends a raw enum
/// value (`m2`, `rulon`, `qop`…); people should read `m²`, `рулон`, `bag`.
/// A unit the app does not know yet is shown as it came.
String shopUnitLabel(AppLocalizations l10n, String raw) {
  final unit = raw.trim().toLowerCase();
  return switch (unit) {
    'm2' || 'm²' || 'kv.m' => l10n.shopUnitM2,
    'm' => l10n.shopUnitM,
    'rulon' => l10n.shopUnitRoll,
    'qop' => l10n.shopUnitBag,
    'dona' => l10n.shopUnitPiece,
    'list' => l10n.shopUnitSheet,
    'litr' || 'l' => l10n.shopUnitLitre,
    'komplekt' => l10n.shopUnitSet,
    'kg' => l10n.shopUnitKg,
    _ => raw.trim(),
  };
}
