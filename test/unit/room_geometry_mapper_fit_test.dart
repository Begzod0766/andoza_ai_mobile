import 'package:flutter_test/flutter_test.dart';
import 'package:tamir_uy_mobile_flutter/geometry/room_geometry.dart';
import 'package:tamir_uy_mobile_flutter/models/api/room_create.dart';
import 'package:tamir_uy_mobile_flutter/models/room_plan.dart';
import 'package:tamir_uy_mobile_flutter/utils/room_geometry_mapper.dart';

/// The backend's RoomCreate + compute_metrics rules for openings. A room that
/// breaks one is refused whole with a 422 — what happened to a real LiDAR scan
/// on 2026-12-10 (App Store 1.0.7).
void expectBackendAccepts(RoomCreate body) {
  for (final wall in body.geometry.walls) {
    var area = 0.0;
    for (final e in wall.elements) {
      expect(
        e.height + e.sillHeight,
        lessThanOrEqualTo(body.ceilingH + 0.01),
        reason: 'wall ${wall.id}: opening above the ceiling',
      );
      expect(e.width, inInclusiveRange(0.3, 5.0));
      expect(e.height, inInclusiveRange(0.3, 3.5));
      expect(e.sillHeight, inInclusiveRange(0.0, 2.5));
      area += e.width * e.height;
    }
    expect(
      area,
      lessThanOrEqualTo(wall.length * body.ceilingH),
      reason: 'wall ${wall.id}: openings cover more than the wall',
    );
  }
}

/// An L-ish scanned outline with a 0.6 m jog (wall 1) — RoomPlan's nearest-wall
/// match can pin a door onto such a jog.
RoomPlan _lWithJog(List<RoomOpening> jogOpenings, {double ceiling = 2.5}) {
  const corners = <Vec2>[
    Vec2(0, 0),
    Vec2(4, 0),
    Vec2(4, 0.6),
    Vec2(3.4, 0.6),
    Vec2(3.4, 3),
    Vec2(0, 3),
  ];
  return RoomPlan(
    corners: corners,
    walls: [
      for (var i = 0; i < corners.length; i++)
        RoomWall(
          i,
          (i + 1) % corners.length,
          corners[i].distanceTo(corners[(i + 1) % corners.length]),
          openings: i == 1 ? jogOpenings : const [],
        ),
    ],
    ceilingHeightM: ceiling,
    source: RoomSource.lidar,
  );
}

void main() {
  group('roomPlanToPolygonRoomCreate fits openings to their wall', () {
    test('a door wider than its short wall is narrowed to the wall', () {
      final body = roomPlanToPolygonRoomCreate(
        _lWithJog(const [RoomOpening(type: 'door', width: 0.9, height: 2.05)]),
      );
      final door = body.geometry.walls[1].elements.single;
      expect(door.width, lessThanOrEqualTo(0.6));
      expect(door.height, closeTo(2.05, 1e-9));
      expectBackendAccepts(body);
    });

    test('several openings on one wall are shrunk until they fit', () {
      final body = roomPlanToPolygonRoomCreate(
        _lWithJog(const [
          RoomOpening(type: 'door', width: 0.6, height: 2.4),
          RoomOpening(type: 'door', width: 0.6, height: 2.4),
        ]),
      );
      expect(body.geometry.walls[1].elements, isNotEmpty);
      expectBackendAccepts(body);
    });

    test('a pass-through taller than a lowered ceiling still fits', () {
      // The review screen lets the user pick a lower ceiling chip after the
      // scan was converted against the median wall.
      final body = roomPlanToPolygonRoomCreate(
        _lWithJog(const [
          RoomOpening(type: 'door', width: 0.5, height: 2.6),
        ], ceiling: 2.4),
      );
      expectBackendAccepts(body);
    });

    test('openings that fit are sent as measured', () {
      final body = roomPlanToPolygonRoomCreate(
        RoomPlan.rectangle(
          width: 4,
          length: 3,
          ceilingHeightM: 2.7,
          source: RoomSource.lidar,
          wallOpenings: const [
            [
              RoomOpening(
                type: 'window',
                width: 1.2,
                height: 1.4,
                sillHeight: 0.9,
              ),
            ],
            [],
            [RoomOpening(type: 'door', width: 0.9, height: 2.05)],
            [],
          ],
        ),
      );
      final w = body.geometry.walls[0].elements.single;
      expect((w.width, w.height, w.sillHeight), (1.2, 1.4, 0.9));
      final d = body.geometry.walls[2].elements.single;
      expect((d.width, d.height), (0.9, 2.05));
    });
  });

  test('roomToRoomCreate (rectangles) applies the same wall fit', () {
    final plan = RoomPlan.rectangle(
      width: 0.6,
      length: 3,
      ceilingHeightM: 2.5,
      source: RoomSource.lidar,
      wallOpenings: const [
        [],
        [RoomOpening(type: 'door', width: 0.9, height: 2.05)],
        [],
        [],
      ],
    );
    expectBackendAccepts(roomToRoomCreate(plan.toLegacyRoom()));
  });
}
