import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:tamir_uy_mobile_flutter/features/masters/district_point.dart';
import 'package:tamir_uy_mobile_flutter/models/api/usta.dart';
import 'package:tamir_uy_mobile_flutter/providers/masters_provider.dart';

/// Demo QA 2026-12-15 #2: an usta's application sends no map point, so a new
/// usta had none and every one showed at the same fixed Tashkent point (the
/// profile map's fallback) whatever their district.
Usta _usta(String id, String? district, {double? lat, double? lng}) => Usta(
      id: id,
      name: 'Usta $id',
      category: 'elektrik',
      phone: '+998900000000',
      district: district,
      lat: lat,
      lng: lng,
    );

const _distance = Distance();

void main() {
  test('districts have their own centres, whatever the spelling', () {
    final yunusobod = tashkentDistrictCentre('Yunusobod')!;
    final chilonzor = tashkentDistrictCentre('Chilonzor')!;
    expect(_distance.as(LengthUnit.Kilometer, yunusobod, chilonzor), greaterThan(5));
    for (final spelling in ['yunusobod tumani', 'Юнусабад', 'Юнусабадский район', ' Yunusobod ']) {
      expect(tashkentDistrictCentre(spelling), yunusobod, reason: spelling);
    }
    expect(tashkentDistrictCentre("Mirzo Ulug'bek"), tashkentDistrictCentre('Mirzo Ulugʻbek'));
    expect(tashkentDistrictCentre('Samarqand'), isNull);
    expect(tashkentDistrictCentre(null), isNull);
  });

  test('an usta without a point is placed near their district centre', () {
    final a = ustaToMaster(_usta('a', 'Yunusobod')).master;
    final b = ustaToMaster(_usta('b', 'Chilonzor')).master;
    final pa = LatLng(a.latitude!, a.longitude!);
    final pb = LatLng(b.latitude!, b.longitude!);
    expect(_distance.as(LengthUnit.Meter, pa, tashkentDistrictCentre('Yunusobod')!), lessThan(1200));
    expect(_distance.as(LengthUnit.Meter, pb, tashkentDistrictCentre('Chilonzor')!), lessThan(1200));
  });

  test('ustas of one district do not stack, and each keeps its own spot', () {
    final points = [
      for (final id in ['u1', 'u2', 'u3'])
        ustaToMaster(_usta(id, 'Yunusobod')).master,
    ].map((m) => LatLng(m.latitude!, m.longitude!)).toList();
    expect(points.toSet().length, 3);
    final again = ustaToMaster(_usta('u1', 'Yunusobod')).master;
    expect(LatLng(again.latitude!, again.longitude!), points.first);
  });

  test('a real point is kept, and an unknown district gets none', () {
    final real = ustaToMaster(_usta('r', 'Yunusobod', lat: 41.1, lng: 69.1)).master;
    expect((real.latitude, real.longitude), (41.1, 69.1));
    final unknown = ustaToMaster(_usta('x', 'Samarqand')).master;
    expect((unknown.latitude, unknown.longitude), (null, null));
  });
}
