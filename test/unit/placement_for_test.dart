import 'package:flutter_test/flutter_test.dart';
import 'package:tamir_uy_mobile_flutter/screens/business/furniture_types.dart';

/// Where a seller's model goes in the Studio, from its type and name: the same rules as
/// the website's placementFor (andoza_ai#555), so a chandelier added from the app hangs
/// from the ceiling (2026-12-13).
void main() {
  test('a lamp with no name hangs from the ceiling', () {
    expect(placementFor('lampa', ''), 'shift');
    expect(placementFor('lampa', 'Lyustra klassik'), 'shift');
  });

  test('a floor or table lamp stands on the floor', () {
    expect(placementFor('lampa', 'Torsher'), 'pol');
    expect(placementFor('lampa', 'Торшер белый'), 'pol');
    expect(placementFor('lampa', 'Stol chiroq'), 'pol');
    expect(placementFor('lampa', 'Настольная лампа'), 'pol');
    expect(placementFor('lampa', 'Floor lamp'), 'pol');
  });

  test('a sconce goes on the wall', () {
    expect(placementFor('lampa', 'Bra loft'), 'devor');
    expect(placementFor('lampa', 'Бра двойное'), 'devor');
    expect(placementFor('lampa', 'Настенный светильник'), 'devor');
    expect(placementFor('lampa', 'Wall sconce'), 'devor');
  });

  test('a chandelier by name hangs whatever its type', () {
    expect(placementFor('boshqa', 'Lyustra klassik'), 'shift');
    expect(placementFor('boshqa', 'Люстра хрустальная'), 'shift');
    expect(placementFor('boshqa', 'Qandil'), 'shift');
    expect(placementFor('boshqa', 'Pendant'), 'shift');
    expect(placementFor(null, 'Chandelier'), 'shift');
  });

  test('mirrors and hung shelves go on the wall, wardrobes with mirrors stand', () {
    expect(placementFor('shkaf', 'Oynali shkaf'), 'pol');
    expect(placementFor('hammom', 'Oynali shkaf'), 'devor');
    expect(placementFor('boshqa', "Ko'zgu"), 'devor');
    expect(placementFor('boshqa', 'Oyna'), 'devor');
    expect(placementFor('shkaf', 'Devorga javon'), 'devor');
    expect(placementFor('shkaf', 'Полка навесная'), 'devor');
    expect(placementFor('shkaf', 'Shkaf kupe oynali'), 'pol');
    expect(placementFor('boshqa', 'Зеркало'), 'devor');
  });

  test('the rest stand on the floor', () {
    expect(placementFor('divan', 'Divan'), 'pol');
    expect(placementFor('stol', ''), 'pol');
    expect(placementFor(null, ''), 'pol');
    // «Brabus» is not a «bra», nor «Кобра» a «бра».
    expect(placementFor('divan', 'Brabus'), 'pol');
    expect(placementFor('divan', 'Кобра'), 'pol');
  });
}
