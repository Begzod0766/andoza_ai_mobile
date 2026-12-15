import 'dart:math' as math;

import 'package:latlong2/latlong.dart';

/// Where an usta without a map point of their own is shown: near the centre
/// of their Tashkent district.
///
/// The usta application has no location field (only the district, typed by
/// hand), so a new usta reaches the directory with `lat`/`lng` null and used
/// to show at one fixed Tashkent point whatever their district (demo QA
/// 2026-12-15 #2). A point the usta set later (Edit profile) always wins.

/// Rough centres of Tashkent city's 12 districts, with the spellings people
/// type (Uzbek Latin, Russian, and the old Russian-style Latin).
const _districts = <(LatLng, List<String>)>[
  (LatLng(41.2094, 69.3344), ['bektemir', 'бектемир']),
  (LatLng(41.2756, 69.2036), ['chilonzor', 'chilanzar', 'чиланзар']),
  (LatLng(41.2905, 69.2800), ['mirobod', 'mirabad', 'мирабад']),
  (LatLng(41.3381, 69.3347), ['mirzo ulugbek', 'mirzoulugbek', 'мирзо улугбек', 'мирзоулугбек']),
  (LatLng(41.3528, 69.2236), ['olmazor', 'almazar', 'алмазар']),
  (LatLng(41.2264, 69.2186), ['sergeli', 'сергели']),
  (LatLng(41.3236, 69.2347), ['shayxontohur', 'shayhontohur', 'shaykhantahur', 'шайхантахур', 'шайхантаур']),
  (LatLng(41.2919, 69.1714), ['uchtepa', 'учтепа']),
  (LatLng(41.2869, 69.2564), ['yakkasaroy', 'yakkasaray', 'яккасарай']),
  (LatLng(41.2950, 69.3400), ['yashnobod', 'yashnabad', 'яшнабад']),
  (LatLng(41.3639, 69.2864), ['yunusobod', 'yunusabad', 'юнусабад']),
  (LatLng(41.1980, 69.2050), ['yangihayot', 'янгихаят', 'янгихает']),
];

String _normalise(String s) => s
    .toLowerCase()
    .replaceAll(RegExp("[ʻʼ'`’‘]"), '')
    .replaceAll('-', ' ')
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();

/// The centre of the Tashkent district [district] names ("Yunusobod",
/// "yunusobod tumani", "Юнусабадский район"…), or null for anything else.
LatLng? tashkentDistrictCentre(String? district) {
  if (district == null) return null;
  final name = _normalise(district);
  if (name.isEmpty) return null;
  for (final (centre, stems) in _districts) {
    if (stems.any(name.startsWith)) return centre;
  }
  return null;
}

/// [centre] moved 200–1000 m in a direction picked by [id]: the same usta
/// always lands on the same spot, and ustas of one district do not stack.
LatLng offsetFor(String id, LatLng centre) {
  // FNV-1a: stable across runs and platforms, unlike String.hashCode.
  var h = 0x811c9dc5;
  for (final unit in id.codeUnits) {
    h = ((h ^ unit) * 0x01000193) & 0xffffffff;
  }
  final metres = 200 + h % 800;
  final angle = ((h >> 10) % 360) * math.pi / 180;
  const metresPerDegree = 111320.0;
  return LatLng(
    centre.latitude + metres * math.cos(angle) / metresPerDegree,
    centre.longitude +
        metres * math.sin(angle) / (metresPerDegree * math.cos(centre.latitude * math.pi / 180)),
  );
}

/// The usta's map point: their own when they set one, else near their
/// district's centre, else none.
LatLng? ustaMapPoint({required String id, String? district, double? lat, double? lng}) {
  if (lat != null && lng != null) return LatLng(lat, lng);
  final centre = tashkentDistrictCentre(district);
  return centre == null ? null : offsetFor(id, centre);
}
