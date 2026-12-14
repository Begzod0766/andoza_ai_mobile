import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tamir_uy_mobile_flutter/l10n/app_localizations.dart';
import 'package:tamir_uy_mobile_flutter/models/business_profile.dart';
import 'package:tamir_uy_mobile_flutter/models/seller_material.dart';
import 'package:tamir_uy_mobile_flutter/screens/business/shop_products_screen.dart';

SellerMaterial _m(SellerMaterialCategory c, {double? packQty, String? packUnit}) => SellerMaterial(
      id: 'x',
      category: c,
      name: 'X',
      priceUzs: 10000,
      status: ModerationStatus.approved,
      createdAt: DateTime(2026, 12, 14),
      packQty: packQty,
      packUnit: packUnit,
    );

/// The shop list says each product's own selling unit (step 4 found ceiling pieces shown «so'm/m²»).
void main() {
  final l = lookupAppLocalizations(const Locale('uz'));
  String unit(SellerMaterialCategory c, {double? packQty, String? packUnit}) =>
      sellerMaterialPrice(l, _m(c, packQty: packQty, packUnit: packUnit)).split('/').last.trim();

  test('every kind shows its own unit', () {
    const C = SellerMaterialCategory.values;
    final want = {
      for (final c in C) c: l.shopUnitPiece,
      SellerMaterialCategory.plitka: l.shopUnitM2,
      SellerMaterialCategory.parket: l.shopUnitM2,
      SellerMaterialCategory.laminat: l.shopUnitM2,
      SellerMaterialCategory.natyajnoy: l.shopUnitM2,
      SellerMaterialCategory.gipsokarton: l.shopUnitSheet,
      SellerMaterialCategory.kabel: l.shopUnitM,
      // Building materials (step 7): bags, a roll of tape, skinali per m²; the rest by the piece.
      SellerMaterialCategory.suvoq: l.shopUnitBag,
      SellerMaterialCategory.shpatlyovka: l.shopUnitBag,
      SellerMaterialCategory.plitkaYelimi: l.shopUnitBag,
      SellerMaterialCategory.gidroLenta: l.shopUnitRoll,
      SellerMaterialCategory.skinali: l.shopUnitM2,
    };
    for (final c in C) {
      if (c == SellerMaterialCategory.boyoq) continue;
      expect(unit(c), want[c], reason: c.name);
    }
  });

  test('a ceiling profile, strip and cornice are sold by the piece, a board by the sheet', () {
    expect(unit(SellerMaterialCategory.profil, packQty: 3, packUnit: 'm'), 'dona');
    expect(unit(SellerMaterialCategory.ledLenta, packQty: 5, packUnit: 'm'), 'dona');
    expect(unit(SellerMaterialCategory.galtel, packQty: 2, packUnit: 'm'), 'dona');
    expect(unit(SellerMaterialCategory.gipsokarton), 'list');
  });

  test('a paint still says its can', () {
    expect(sellerMaterialPrice(l, _m(SellerMaterialCategory.boyoq, packQty: 2.5, packUnit: 'litr')), contains('2.5'));
  });

  test('plumbing rows parse with their category, variant and tank', () {
    for (final c in SellerMaterialCategory.plumbingKinds) {
      expect(SellerMaterialCategory.parse(c.apiName), c, reason: c.apiName);
    }
    final m = SellerMaterial.fromJson({
      'id': 'b1', 'category': 'boyler', 'name': 'Ariston', 'price_uzs': 2400000, 'status': 'pending',
      'smeta_key': 'boyler', 'volume_l': 80, 'created_at': '2026-12-14T10:00:00Z',
    });
    expect((m.category, m.smetaKey, m.volumeL, m.isPlumbing), (SellerMaterialCategory.boyler, 'boyler', 80, true));
    expect(SellerMaterialCategory.sochiqQuritgich.apiName, 'sochiq_quritgich');
    expect(SellerMaterialCategory.santexQism.apiName, 'santex_qism');
    expect(sellerMaterialRoute(m), '/business/add-plumbing/boyler');
  });
}
