import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:tamir_uy_mobile_flutter/features/room_scan/scan_review_edits.dart';
import 'package:tamir_uy_mobile_flutter/geometry/room_geometry.dart';
import 'package:tamir_uy_mobile_flutter/models/room_plan.dart';
import 'package:tamir_uy_mobile_flutter/screens/scanning/scan_openings_editor.dart';

RoomPlan _box() => RoomPlan.fromCorners(
      const [Vec2(0, 0), Vec2(4, 0), Vec2(4, 3), Vec2(0, 3)],
      ceilingHeightM: 2.8,
      source: RoomSource.lidar,
    );

const _door = RoomOpening(type: 'door', width: 0.9, height: 2.05, position: 0.5);

void main() {
  group('scanReviewEdited', () {
    test('an untouched review has nothing to restore', () {
      final p = withWallOpenings(_box(), 0, const [_door]);
      expect(scanReviewEdited(p, p), isFalse);
      // A rebuilt but equal plan is not an edit either.
      expect(scanReviewEdited(p, withWallOpenings(p, 0, const [_door])), isFalse);
    });

    test('an added, moved or removed opening is an edit', () {
      final p = _box();
      final added = withWallOpenings(p, 1, const [_door]);
      expect(scanReviewEdited(p, added), isTrue);
      const moved = RoomOpening(type: 'door', width: 0.9, height: 2.05, position: 0.3);
      expect(scanReviewEdited(added, withWallOpenings(added, 1, const [moved])), isTrue);
      expect(scanReviewEdited(added, withWallOpenings(added, 1, const [])), isTrue);
    });

    test('a changed ceiling is an edit', () {
      final p = _box();
      final higher = RoomPlan(
        corners: p.corners,
        walls: p.walls,
        ceilingHeightM: 3.0,
        source: p.source,
        name: p.name,
      );
      expect(scanReviewEdited(p, higher), isTrue);
    });
  });

  test('scanReviewGeometry keeps the polygon and the added door', () {
    final p = withWallOpenings(_box(), 1, const [_door]);
    final g = scanReviewGeometry(p);
    expect(g['vertices'], [
      [0.0, 0.0],
      [4.0, 0.0],
      [4.0, 3.0],
      [0.0, 3.0],
    ]);
    final walls = (g['walls'] as List).cast<Map<String, dynamic>>();
    expect(walls, hasLength(4));
    expect([for (final w in walls) w['id']], ['0', '1', '2', '3']);
    final el = (walls[1]['elements'] as List).single as Map<String, dynamic>;
    expect(el['type'], 'eshik');
    expect(el['width'], closeTo(0.9, 1e-9));
    expect(el['position'], closeTo(0.5, 1e-9));
    expect(walls[0]['elements'], isEmpty);
  });

  group('ScanPlanFrame', () {
    // A 4 × 3 m room in a 400 × 400 box: scale (400-32)/4 = 92 px/m, centred
    // vertically, +y up on screen.
    final frame = ScanPlanFrame(_box().corners, const Size(400, 400));

    test('maps the corners into the padded box, y up', () {
      expect(frame.toScreen(const Vec2(0, 0)), const Offset(16, 338));
      expect(frame.toScreen(const Vec2(4, 3)), const Offset(384, 62));
    });

    test('a tap next to a wall finds it and where along it', () {
      // Wall 0 runs (0,0)→(4,0): the bottom edge on screen.
      final bottom = frame.wallAt(const Offset(16 + 92.0, 338 - 6))!;
      expect(bottom.wall, 0);
      expect(bottom.t, closeTo(0.25, 1e-9));
      // Wall 1 runs (4,0)→(4,3): the right edge, bottom to top.
      final right = frame.wallAt(const Offset(384 + 4, 338 - 92.0 * 2))!;
      expect(right.wall, 1);
      expect(right.t, closeTo(2 / 3, 1e-9));
    });

    test('a tap in the middle of the room is no wall', () {
      expect(frame.wallAt(const Offset(200, 200)), isNull);
    });
  });
}
