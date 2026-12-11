import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:tamir_uy_mobile_flutter/features/room_scan/floor_polygon.dart';
import 'package:tamir_uy_mobile_flutter/features/room_scan/models/captured_room.dart';
import 'package:tamir_uy_mobile_flutter/features/room_scan/room_scan_converter.dart';
import 'package:tamir_uy_mobile_flutter/features/room_scan/scan_review_edits.dart';
import 'package:tamir_uy_mobile_flutter/geometry/room_geometry.dart';
import 'package:tamir_uy_mobile_flutter/models/room_plan.dart';
import 'package:tamir_uy_mobile_flutter/utils/room_geometry_mapper.dart';

/// An L-shaped room in world XZ (metres), away from the origin like a real scan.
const _l = <List<double>>[
  [1, 2], [6, 2], [6, 5], [3.5, 5], [3.5, 7], [1, 7], //
];
const _lArea = 20.0;

Map<String, dynamic> _wall(List<double> a, List<double> b) {
  final dx = b[0] - a[0], dz = b[1] - a[1];
  final len = math.sqrt(dx * dx + dz * dz);
  final ux = dx / len, uz = dz / len;
  return {
    'dimensions': [len, 2.6, 0.1],
    'transform': [ux, 0, uz, 0, 0, 1, 0, 0, -uz, 0, ux, 0, (a[0] + b[0]) / 2, -0.3, (a[1] + b[1]) / 2, 1],
    'confidence': 'high',
  };
}

List<Map<String, dynamic>> _walls(List<List<double>> pts, {Set<int> skip = const {}}) => [
      for (var i = 0; i < pts.length; i++)
        if (!skip.contains(i)) _wall(pts[i], pts[(i + 1) % pts.length]),
    ];

double _area(List<Vec2> p) => shoelaceArea(p);

void main() {
  group('parseCapturedRoom — floors', () {
    test('reads the app’s own floorPolygons (world x, z)', () {
      final room = parseCapturedRoom({
        'floorPolygons': [
          [[0, 0], [4, 0], [4, 3], [0, 3]],
        ],
      });
      expect(room.floors, [
        const [Vec2(0, 0), Vec2(4, 0), Vec2(4, 3), Vec2(0, 3)],
      ]);
    });

    test('drops an outline with a bad point or under three points', () {
      final room = parseCapturedRoom({
        'floorPolygons': [
          [[0, 0], [1, 0]],
          [[0, 0], ['x', 1], [1, 1]],
          'nope',
          [[0, 0], [2, 0], [2, 2]],
        ],
      });
      expect(room.floors, hasLength(1));
      expect(room.floors.single, hasLength(3));
    });

    test("reads Apple's own floors when the app sent none", () {
      // A floor turned flat (local Y -> world -Z) and moved to (2, -1.6, 3).
      final room = parseCapturedRoom({
        'floors': [
          {
            'dimensions': [4, 3, 0],
            'transform': [1, 0, 0, 0, 0, 0, -1, 0, 0, 1, 0, 0, 2, -1.6, 3, 1],
            'polygonCorners': [
              [-2, -1.5, 0], [2, -1.5, 0], [2, 1.5, 0], [-2, 1.5, 0], //
            ],
          },
        ],
      });
      expect(room.floors.single, const [Vec2(0, 4.5), Vec2(4, 4.5), Vec2(4, 1.5), Vec2(0, 1.5)]);
    });

    test('an old scan has no floors', () {
      expect(parseCapturedRoom({'walls': const []}).floors, isEmpty);
    });
  });

  group('cleanFloorPolygon / linesUp', () {
    test('keeps a sane outline counter-clockwise', () {
      const sq = [Vec2(0, 0), Vec2(4, 0), Vec2(4, 3), Vec2(0, 3)];
      expect(cleanFloorPolygon(sq), sq);
      expect(signedPolygonArea(cleanFloorPolygon(sq.reversed.toList())!), greaterThan(0));
    });

    test('drops what is not one', () {
      expect(cleanFloorPolygon(const [Vec2(0, 0), Vec2(1, 0)]), isNull);
      expect(cleanFloorPolygon(const [Vec2(0, 0), Vec2(2, 2), Vec2(2, 0), Vec2(0, 2)]), isNull);
      expect(cleanFloorPolygon(const [Vec2(0, 0), Vec2(0.5, 0), Vec2(0.5, 0.5)]), isNull);
      expect(cleanFloorPolygon(const [Vec2(0, 0), Vec2(40, 0), Vec2(40, 40), Vec2(0, 40)]), isNull);
      expect(cleanFloorPolygon(const [Vec2(0, 0), Vec2(double.nan, 0), Vec2(1, 1)]), isNull);
    });

    test('lines up when the bounding boxes agree within half a metre', () {
      const walls = [Vec2(0, 0), Vec2(4, 0), Vec2(4, 3), Vec2(0, 3)];
      expect(linesUp(const [Vec2(0.1, -0.1), Vec2(4.2, 0), Vec2(4, 3.3), Vec2(0, 3)], walls), isTrue);
      expect(linesUp(const [Vec2(3, 0), Vec2(7, 0), Vec2(7, 3), Vec2(3, 3)], walls), isFalse);
    });
  });

  group('RoomScanConverter — floorPolygon', () {
    RoomPlan convert(Map<String, dynamic> json) =>
        RoomScanConverter.toRoomDraft(parseCapturedRoom(json)).plan;

    test('an L-shaped floor is kept room-local, in the walls’ frame', () {
      final plan = convert({
        'walls': _walls(_l),
        'floorPolygons': [_l],
      });
      final floor = plan.floorPolygon!;
      expect(floor, hasLength(6));
      expect(floor.map((p) => p.x).reduce(math.min), closeTo(0, 0.06));
      expect(floor.map((p) => p.y).reduce(math.min), closeTo(0, 0.06));
      expect(_area(floor), closeTo(_lArea, 0.1));
      expect(linesUp(floor, plan.corners), isTrue);
    });

    test('a floor that does not line up with the walls is dropped', () {
      final plan = convert({
        'walls': _walls(_l),
        'floorPolygons': [
          [for (final p in _l) [p[0] + 5, p[1]]],
        ],
      });
      expect(plan.floorPolygon, isNull);
    });

    test('without floors nothing changes', () {
      final plan = convert({'walls': _walls(_l)});
      expect(plan.floorPolygon, isNull);
      expect(plan.areaM2, closeTo(_lArea, 0.1));
    });

    test('a missed inner corner no longer costs the floor area', () {
      // Both walls meeting at the L's inner corner missed: the wall loop
      // closes as a 22.5 m² trapezoid. The measured floor is still 20 m².
      final walls = _walls(_l, skip: {2, 3});
      expect(convert({'walls': walls}).areaM2, closeTo(22.5, 0.1));
      expect(convert({'walls': walls, 'floorPolygons': [_l]}).areaM2, closeTo(_lArea, 0.1));
    });
  });

  group('sending the floor outline', () {
    final plan = RoomScanConverter.toRoomDraft(parseCapturedRoom({
      'walls': _walls(_l),
      'floorPolygons': [_l],
    })).plan;

    test('a polygon room is created with floor_polygon', () {
      final json = jsonDecode(jsonEncode(roomPlanToPolygonRoomCreate(plan).toJson())) as Map;
      final floor = (json['geometry'] as Map)['floor_polygon'] as List;
      expect(floor, hasLength(6));
    });

    test('a room without one sends no key', () {
      final noFloor = RoomScanConverter.toRoomDraft(parseCapturedRoom({'walls': _walls(_l)})).plan;
      final json = jsonDecode(jsonEncode(roomPlanToPolygonRoomCreate(noFloor).toJson())) as Map;
      expect((json['geometry'] as Map).containsKey('floor_polygon'), isFalse);
    });

    test('the reviewed-scan write-back (#124) keeps it', () {
      expect(scanReviewGeometry(plan)['floor_polygon'], hasLength(6));
    });
  });
}
