import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:tamir_uy_mobile_flutter/models/room_model.dart';
import 'package:tamir_uy_mobile_flutter/screens/room_setup/wall_measurements_screen.dart';

// Room-types QA 2026-12-03 (K10): the wizard drew a window from the floor to
// the ceiling; the Studio puts it 0.9 m up. Openings take their own height.
void main() {
  const wallRect = Rect.fromLTWH(0, 0, 400, 270); // 4 m × 2.7 m, 100 px/m
  const wall = WallMeasurement(type: WallType.wallA, length: 4, height: 2.7);

  test('a door stands on the floor at its own height', () {
    const door = WallOpening(id: 'd', type: OpeningType.single, width: 0.9, height: 2.05, offset: 1);
    final r = openingElevationRect(wallRect, wall, door);
    expect(r.left, closeTo(100, 1e-6));
    expect(r.width, closeTo(90, 1e-6));
    expect(r.bottom, closeTo(270, 1e-6));
    expect(r.height, closeTo(205, 1e-6));
  });

  test('a window sits on a 0.9 m sill', () {
    const window = WallOpening(id: 'w', type: OpeningType.dual, width: 1.2, height: 1.4, offset: 2);
    final r = openingElevationRect(wallRect, wall, window);
    expect(r.bottom, closeTo(270 - 90, 1e-6));
    expect(r.height, closeTo(140, 1e-6));
  });

  test('an opening never pokes above the ceiling', () {
    const tall = WallOpening(id: 'w', type: OpeningType.dual, width: 1, height: 2.5, offset: 0);
    expect(openingElevationRect(wallRect, wall, tall).top, greaterThanOrEqualTo(0));
  });
}
