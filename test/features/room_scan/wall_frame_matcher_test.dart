import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:tamir_uy_mobile_flutter/features/room_scan/models/captured_room.dart';
import 'package:tamir_uy_mobile_flutter/features/room_scan/wall_frame_matcher.dart';

/// A RoomPlan wall as encoded in the CapturedRoom JSON: [width] × [height],
/// centred at ([cx], [cy], [cz]), local x along the world direction at [yaw]
/// (radians about +y), normal (local z) perpendicular to it.
Map<String, dynamic> wallJson(double cx, double cy, double cz,
    {double yaw = 0, double width = 4, double height = 2.7}) {
  final c = math.cos(yaw), s = math.sin(yaw);
  return {
    'dimensions': [width, height, 0],
    'transform': [c, 0, -s, 0, 0, 1, 0, 0, s, 0, c, 0, cx, cy, cz, 1],
    'confidence': 'high',
  };
}

/// An ARKit camera at [p] looking at [t] (lens along local -Z), column-major.
List<double> camera(List<double> p, List<double> t) {
  var bx = p[0] - t[0], by = p[1] - t[1], bz = p[2] - t[2];
  final bl = math.sqrt(bx * bx + by * by + bz * bz);
  bx /= bl;
  by /= bl;
  bz /= bl;
  // right = up(0,1,0) × back
  var rx = bz, ry = 0.0, rz = -bx;
  final rl = math.sqrt(rx * rx + rz * rz);
  rx /= rl;
  rz /= rl;
  // up = back × right
  final ux = by * rz - bz * ry, uy = bz * rx - bx * rz, uz = bx * ry - by * rx;
  return [rx, ry, rz, 0, ux, uy, uz, 0, bx, by, bz, 0, p[0], p[1], p[2], 1];
}

/// A 4 × 3 m room: walls on z = 0 (front), x = 2 (right), z = 3 (back),
/// x = -2 (left), centre at y = 1.35.
List<Map<String, dynamic>> boxRoom() => [
      wallJson(0, 1.35, 0),
      wallJson(2, 1.35, 1.5, yaw: math.pi / 2, width: 3),
      wallJson(0, 1.35, 3, yaw: math.pi),
      wallJson(-2, 1.35, 1.5, yaw: -math.pi / 2, width: 3),
    ];

List<ScanSurface> walls(List<Map<String, dynamic>> json) =>
    parseCapturedRoom({'walls': json}).walls;

void main() {
  final centre = [0.0, 1.4, 1.5];

  group('wallIndexForCamera', () {
    test('each wall of a box room is found from the middle', () {
      final w = walls(boxRoom());
      expect(wallIndexForCamera(w, camera(centre, [0, 1.4, 0])), 0);
      expect(wallIndexForCamera(w, camera(centre, [2, 1.4, 1.5])), 1);
      expect(wallIndexForCamera(w, camera(centre, [0, 1.4, 3])), 2);
      expect(wallIndexForCamera(w, camera(centre, [-2, 1.4, 1.5])), 3);
    });

    test('a wall without dimensions is not counted, as on the backend', () {
      final json = boxRoom();
      json.insert(0, {'transform': json[0]['transform']}); // no dimensions
      final w = walls(json);
      expect(w, hasLength(4));
      // The right wall is still index 1 in the uploaded list.
      expect(wallIndexForCamera(w, camera(centre, [2, 1.4, 1.5])), 1);
    });

    test('the ray at the ceiling or floor hits no wall', () {
      final w = walls(boxRoom());
      expect(wallIndexForCamera(w, camera([0, 1.4, 1.5], [0.01, 5, 1.5])), isNull);
      expect(wallIndexForCamera(w, camera([0, 1.4, 1.5], [0.01, -5, 1.5])), isNull);
    });

    test('a ray into a corner is ambiguous and dropped', () {
      final w = walls(boxRoom());
      expect(wallIndexForCamera(w, camera(centre, [2, 1.4, 0])), isNull);
    });

    test('a grazing view (> 60° off square) is dropped', () {
      // Standing near the left wall, looking far along the front wall.
      final w = walls([wallJson(0, 1.35, 0, width: 8)]);
      expect(wallIndexForCamera(w, camera([-3.5, 1.4, 1], [1, 1.4, 0])), isNull);
    });

    test('too close or too far is dropped', () {
      final w = walls([wallJson(0, 1.35, 0)]);
      expect(wallIndexForCamera(w, camera([0, 1.4, 0.3], [0, 1.4, 0])), isNull);
      expect(wallIndexForCamera(w, camera([0, 1.4, 6], [0, 1.4, 0])), isNull);
      expect(wallIndexForCamera(w, camera([0, 1.4, 2], [0, 1.4, 0])), 0);
    });

    test('every photo the native selector keeps (≤ 45°, 0.7–5 m) still matches', () {
      final w = walls([wallJson(0, 1.35, 0)]);
      // 5 m on the live wall; the final wall a few cm further.
      expect(wallIndexForCamera(w, camera([0, 1.4, 5.2], [0, 1.4, 0])), 0);
      expect(wallIndexForCamera(w, camera([0, 1.4, 0.7], [0, 1.4, 0])), 0);
      // 45° off square.
      expect(wallIndexForCamera(w, camera([-1, 1.4, 2], [1, 1.4, 0])), 0);
    });

    test('a slightly shifted final wall still matches (margin)', () {
      // The photo aimed at the very end of the live wall; the final wall is
      // 10 cm shorter.
      final w = walls([wallJson(0, 1.35, 0, width: 3.8)]);
      expect(wallIndexForCamera(w, camera([1.95, 1.4, 2], [1.95, 1.4, 0])), 0);
      expect(wallIndexForCamera(w, camera([2.2, 1.4, 2], [2.2, 1.4, 0])), isNull);
    });

    test('the nearer of two walls in line wins (a wall in front of another)', () {
      final w = walls([wallJson(0, 1.35, -2), wallJson(0, 1.35, 0, width: 1)]);
      expect(wallIndexForCamera(w, camera([0, 1.4, 2], [0, 1.4, -3])), 1);
    });

    test('a wall under 0.5 m gets no photo (the backend drops it, andoza_ai#546)', () {
      final w = walls([wallJson(0, 1.35, 0, width: 0.4)]);
      expect(wallIndexForCamera(w, camera([0, 1.4, 1.5], [0, 1.4, 0])), isNull);
      final ok = walls([wallJson(0, 1.35, 0, width: 0.5)]);
      expect(wallIndexForCamera(ok, camera([0, 1.4, 1.5], [0, 1.4, 0])), 0);
    });

    test('a malformed camera matches nothing', () {
      expect(wallIndexForCamera(walls(boxRoom()), [1, 2, 3]), isNull);
    });
  });

  group('matchFramesToWalls', () {
    ScanFrame f(String name, List<double> cam) => ScanFrame(path: name, camera: cam);

    test('keeps at most two per wall and drops misses', () {
      final w = walls(boxRoom());
      final front = camera(centre, [0, 1.4, 0]);
      final frames = [
        f('a', front),
        f('miss', camera(centre, [2, 1.4, 0])),
        f('b', front),
        f('c', front),
        f('d', camera(centre, [0, 1.4, 3])),
      ];
      final out = matchFramesToWalls(w, frames);
      expect([for (final m in out) m.frame.path], ['a', 'b', 'd']);
      expect([for (final m in out) m.wallIndex], [0, 0, 2]);
    });

    test('a wall with more matches than its limit keeps the ones with least window', () {
      final w = walls(boxRoom());
      final front = camera(centre, [0, 1.4, 0]);
      ScanFrame g(String name, double? share) =>
          ScanFrame(path: name, camera: front, windowShare: share);
      final out = matchFramesToWalls(
          w, [g('glass', 0.8), g('solid', 0.1), g('unknown', null), g('side', 0.3)]);
      // Unknown counts as no window; the order taken is kept.
      expect([for (final m in out) m.frame.path], ['solid', 'unknown']);
    });

    test('never more than maxTotal', () {
      final json = [for (var i = 0; i < 20; i++) wallJson(i * 10.0, 1.35, 0)];
      final w = walls(json);
      final frames = [
        for (var i = 0; i < 20; i++) ...[
          f('$i-1', camera([i * 10.0, 1.4, 2], [i * 10.0, 1.4, 0])),
          f('$i-2', camera([i * 10.0, 1.4, 2.5], [i * 10.0, 1.4, 0])),
        ],
      ];
      expect(matchFramesToWalls(w, frames), hasLength(24));
    });
  });

  group('photoCoverage', () {
    test('counts walls of at least 0.8 m that got a photo', () {
      // Front 4 m, a 0.5 m riser, right 3 m, back 4 m.
      final w = walls([
        wallJson(0, 1.35, 0),
        wallJson(2.25, 1.35, 0.25, yaw: math.pi / 2, width: 0.5),
        wallJson(2, 1.35, 1.5, yaw: math.pi / 2, width: 3),
        wallJson(0, 1.35, 3, yaw: math.pi),
      ]);
      final c = photoCoverage(w, [0, 1, 0]);
      expect(c.covered, 1);
      expect(c.total, 3);
      expect(photoCoverage(w, [0, 2, 3]).covered, 3);
      expect(photoCoverage(w, const []).covered, 0);
    });
  });

  group('ScanFrame.fromMap', () {
    test('reads the native map and rejects junk', () {
      final ok = ScanFrame.fromMap({
        'path': '/tmp/a.jpg',
        'camera': [for (var i = 0; i < 16; i++) i],
      });
      expect(ok?.path, '/tmp/a.jpg');
      expect(ok?.camera[15], 15.0);
      expect(ScanFrame.fromMap({'path': '/tmp/a.jpg', 'camera': [1, 2]}), isNull);
      expect(ScanFrame.fromMap({'camera': List.filled(16, 0)}), isNull);
      expect(ScanFrame.fromMap('x'), isNull);
      expect(ok?.windowShare, isNull);
    });

    test('reads windowShare, clamped to 0…1; a bad one is ignored, not fatal', () {
      Map<String, Object?> m(Object? share) => {
            'path': '/tmp/a.jpg',
            'camera': List.filled(16, 0),
            'windowShare': share,
          };
      expect(ScanFrame.fromMap(m(0.25))?.windowShare, 0.25);
      expect(ScanFrame.fromMap(m(1))?.windowShare, 1.0);
      expect(ScanFrame.fromMap(m(1.7))?.windowShare, 1.0);
      expect(ScanFrame.fromMap(m(-0.2))?.windowShare, 0.0);
      expect(ScanFrame.fromMap(m('x'))?.windowShare, isNull);
      expect(ScanFrame.fromMap(m(double.nan))?.windowShare, isNull);
    });
  });
  group('floor and ceiling frames', () {
    final cam = List<double>.filled(16, 0);

    test('fromMap reads surface floor/ceiling and drops an unknown one', () {
      ScanFrame? read(Object? surface) => ScanFrame.fromMap({
            'path': '/tmp/a.jpg',
            'camera': cam,
            'surface': ?surface,
          });
      expect(read(null)?.surface, isNull);
      expect(read('floor')?.surface, ScanSurfaceKind.floor);
      expect(read('ceiling')?.surface, ScanSurfaceKind.ceiling);
      expect(read('wall'), isNull);
      expect(read(3), isNull);
    });

    test('matchFramesToWalls leaves floor and ceiling frames out', () {
      final w = walls(boxRoom());
      final front = camera(centre, [0, 1.4, 0]);
      final out = matchFramesToWalls(w, [
        ScanFrame(path: 'floor', camera: front, surface: ScanSurfaceKind.floor),
        ScanFrame(path: 'wall', camera: front),
      ]);
      expect([for (final m in out) m.frame.path], ['wall']);
    });

    test('pickSurfaceFrames keeps at most two of each kind, in order', () {
      ScanFrame f(String p, ScanSurfaceKind? k) => ScanFrame(path: p, camera: cam, surface: k);
      final out = pickSurfaceFrames([
        f('w', null),
        f('f1', ScanSurfaceKind.floor),
        f('c1', ScanSurfaceKind.ceiling),
        f('f2', ScanSurfaceKind.floor),
        f('f3', ScanSurfaceKind.floor),
        f('c2', ScanSurfaceKind.ceiling),
      ]);
      expect([for (final s in out) s.path], ['f1', 'c1', 'f2', 'c2']);
    });
  });
}
