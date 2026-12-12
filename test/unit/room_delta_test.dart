import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:tamir_uy_mobile_flutter/geometry/room_geometry.dart';
import 'package:tamir_uy_mobile_flutter/models/api/api.dart';
import 'package:tamir_uy_mobile_flutter/models/room_model.dart' as client;
import 'package:tamir_uy_mobile_flutter/models/room_plan.dart';
import 'package:tamir_uy_mobile_flutter/utils/room_geometry_mapper.dart';

/// Fixtures below are REAL responses captured from the running backend on
/// 2026-08-04 (create room, then GET delta), so these verify the Phase 2
/// models against the actual wire format.
void main() {
  group('RoomOut', () {
    test('parses a real created-room payload with computed metrics', () {
      final room = RoomOut.fromJson({
        'id': 'b37bf2ae-4113-4f25-a7d7-7e04c2331e18',
        'apartment_id': '21f0673f-7626-472c-a2cc-1a5f3ce24c8e',
        'name': 'Mehmonxona',
        'ceiling_h': 2.8,
        'geometry': {
          'walls': [
            {'id': 'A', 'length': 4.5, 'elements': []},
          ],
          'vertices': [
            [0.0, 0.0],
            [4.5, 0.0],
          ],
        },
        'surfaces': null,
        'furniture_layout': null,
        'state': null,
        'floor_area': 16.2,
        'net_wall_area': 41.37,
        'perimeter': 16.2,
        'openings_count': 2,
        'updated_at': '2026-08-04T17:18:30.822139Z',
      });

      expect(room.apartmentId, '21f0673f-7626-472c-a2cc-1a5f3ce24c8e');
      expect(room.ceilingH, 2.8);
      expect(room.floorArea, 16.2);
      expect(room.openingsCount, 2);
      expect(room.surfaces, isNull);
      expect(room.geometry, isNotNull);
    });
  });

  group('DeltaResponse', () {
    test('parses a real delta payload (stages + lines)', () {
      final delta = DeltaResponse.fromJson({
        'room_id': 'b37bf2ae-4113-4f25-a7d7-7e04c2331e18',
        'current_state': 'suvoq',
        'full_lines': [
          {
            'label': 'Elektr kabel (taxminiy)',
            'formula': '8 nuqta × 8.0 m × 1.15 (zaxira) = 74 m',
            'quantity': 74.0,
            'unit': 'm',
            'unit_price': 10000,
            'total_uzs': 740000,
            'is_approximate': true,
            'store_id': null,
            'category': 'elektr',
          },
        ],
        'full_total_uzs': 0,
        'delta_lines': [],
        'delta_total_uzs': 0,
        'delta_savings_uzs': 0,
        'completed_stages': [
          {
            'stage': 'xom',
            'label_uz': 'Qora qurilish (korobka)',
            'already_done': true,
          },
        ],
        'remaining_stages': [
          {'stage': 'suvoq', 'label_uz': 'Suvoq', 'already_done': false},
          {
            'stage': 'shpaklovka',
            'label_uz': 'Shpaklovka / Grunt',
            'already_done': false,
          },
          {
            'stage': 'tayyor',
            'label_uz': 'Pardoz (tayyor)',
            'already_done': false,
          },
        ],
      });

      expect(delta.currentState, RoomStateValue.suvoq);
      expect(delta.deltaSavingsUzs, 0);
      expect(delta.fullLines.single.label, 'Elektr kabel (taxminiy)');
      expect(delta.fullLines.single.isApproximate, isTrue);
      expect(delta.completedStages.single.stage, RoomStateValue.xom);
      expect(delta.remainingStages, hasLength(3));
      expect(delta.remainingStages.first.labelUz, 'Suvoq');
    });
  });

  group('roomToRoomCreate mapper', () {
    test('maps a captured 4-wall room with a door and window', () {
      final room = client.Room(
        id: 'r1',
        name: 'Mehmonxona',
        createdAt: DateTime(2026, 1, 1),
        dimensions: const client.RoomDimensions(
          width: 4.5,
          height: 2.8,
          length: 3.6,
        ),
        walls: [
          const client.Wall(
            id: 'wA',
            type: client.WallType.wallA,
            measurements: client.WallMeasurements(height: 2.8, length: 4.5),
          ),
          const client.Wall(
            id: 'wB',
            type: client.WallType.wallB,
            measurements: client.WallMeasurements(height: 2.8, length: 3.6),
          ),
          const client.Wall(
            id: 'wC',
            type: client.WallType.wallC,
            measurements: client.WallMeasurements(height: 2.8, length: 4.5),
          ),
        ],
        doors: [
          const client.Door(
            id: 'd1',
            wallId: 'wA',
            position: 0.5,
            width: 0.9,
            height: 2.1,
            type: client.OpeningType.single,
          ),
        ],
        windows: [
          const client.Window(
            id: 'win1',
            wallId: 'wB',
            position: 0.4,
            width: 1.4,
            height: 1.5,
            type: client.OpeningType.single,
          ),
        ],
      );

      final body = roomToRoomCreate(room);
      expect(body.name, 'Mehmonxona');
      expect(body.ceilingH, 2.8);
      expect(body.geometry.walls, hasLength(3)); // backend requires >= 3

      final wallA = body.geometry.walls.firstWhere((w) => w.id == 'A');
      expect(wallA.length, 4.5);
      expect(wallA.elements.single.type, WallElementType.eshik);
      expect(wallA.elements.single.sillHeight, 0.0);

      final wallB = body.geometry.walls.firstWhere((w) => w.id == 'B');
      expect(wallB.elements.single.type, WallElementType.deraza);
      expect(wallB.elements.single.sillHeight, 0.9);
      expect(wallB.elements.single.position, 0.4);
    });

    test('clamps out-of-range measurements into backend bounds', () {
      final room = client.Room(
        id: 'r2',
        name: '',
        createdAt: DateTime(2026, 1, 1),
        dimensions: const client.RoomDimensions(width: 3, height: 9, length: 3),
        walls: [
          const client.Wall(
            id: 'wA',
            type: client.WallType.wallA,
            measurements: client.WallMeasurements(height: 9, length: 40),
          ),
          const client.Wall(
            id: 'wB',
            type: client.WallType.wallB,
            measurements: client.WallMeasurements(height: 9, length: 3),
          ),
          const client.Wall(
            id: 'wC',
            type: client.WallType.wallC,
            measurements: client.WallMeasurements(height: 9, length: 3),
          ),
        ],
      );

      final body = roomToRoomCreate(room);
      expect(body.name, 'Xona'); // empty name gets a default
      expect(body.ceilingH, 6.0); // 9 clamped to max
      expect(body.geometry.walls.first.length, 24.9); // 40 clamped
    });

    test('clamps opening height under the ceiling so the POST cannot 422', () {
      // Ceiling 2.5m, a window whose raw height (2.4) + sill (0.9) = 3.3 > 2.5.
      // The backend rejects height + sill > ceiling; the mapper must clamp.
      final room = client.Room(
        id: 'r3',
        name: 'Kichik',
        createdAt: DateTime(2026, 1, 1),
        dimensions: const client.RoomDimensions(
          width: 3,
          height: 2.5,
          length: 4,
        ),
        walls: const [
          client.Wall(
            id: 'wA',
            type: client.WallType.wallA,
            measurements: client.WallMeasurements(height: 2.5, length: 4),
          ),
          client.Wall(
            id: 'wB',
            type: client.WallType.wallB,
            measurements: client.WallMeasurements(height: 2.5, length: 3),
          ),
          client.Wall(
            id: 'wC',
            type: client.WallType.wallC,
            measurements: client.WallMeasurements(height: 2.5, length: 4),
          ),
        ],
        windows: const [
          client.Window(
            id: 'win1',
            wallId: 'wA',
            position: 0.5,
            width: 1.4,
            height: 2.4, // too tall for a 2.5m ceiling with a 0.9 sill
            type: client.OpeningType.single,
          ),
        ],
      );

      final body = roomToRoomCreate(room);
      final win = body.geometry.walls
          .firstWhere((w) => w.id == 'A')
          .elements
          .single;
      // height + sill must not exceed ceiling (2.5).
      expect(win.sillHeight, 0.9);
      expect(win.height + win.sillHeight, lessThanOrEqualTo(2.5));
    });
  });

  group('roomPlanToPolygonRoomCreate mapper', () {
    test('carries each wall\'s door/window openings through (regression: '
        'these used to be silently dropped for non-rectangular scans)', () {
      // An L-shape (5 corners/walls) — a real RoomPlan-scan shape, not the
      // 4-wall rectangle that goes through roomToRoomCreate instead.
      final plan = RoomPlan(
        corners: const [
          Vec2(0, 0),
          Vec2(4, 0),
          Vec2(4, 2),
          Vec2(2, 2),
          Vec2(2, 4),
        ],
        walls: const [
          RoomWall(
            0,
            1,
            4.0,
            openings: [
              RoomOpening(type: 'door', width: 0.9, height: 2.1, position: 0.5),
            ],
          ),
          RoomWall(
            1,
            2,
            2.0,
            openings: [
              RoomOpening(
                type: 'window',
                width: 1.2,
                height: 1.4,
                position: 0.5,
                sillHeight: 0.9,
              ),
            ],
          ),
          RoomWall(2, 3, 2.0),
          RoomWall(3, 4, 2.0),
          RoomWall(4, 0, 4.0),
        ],
        ceilingHeightM: 2.8,
        source: RoomSource.lidar,
        name: 'L-xona',
      );

      final body = roomPlanToPolygonRoomCreate(plan);
      expect(body.geometry.walls, hasLength(5));

      final wall0 = body.geometry.walls.firstWhere((w) => w.id == '0');
      expect(wall0.elements.single.type, WallElementType.eshik);
      expect(wall0.elements.single.position, 0.5);

      final wall1 = body.geometry.walls.firstWhere((w) => w.id == '1');
      expect(wall1.elements.single.type, WallElementType.deraza);
      expect(wall1.elements.single.sillHeight, 0.9);

      // Walls with no scanned openings still get an (empty) elements list,
      // not the absence of one — this is what the bug looked like before
      // the fix, just for every wall instead of none.
      final wall2 = body.geometry.walls.firstWhere((w) => w.id == '2');
      expect(wall2.elements, isEmpty);
    });

    test('clamps a polygon opening height under the ceiling too', () {
      final plan = RoomPlan(
        corners: const [Vec2(0, 0), Vec2(4, 0), Vec2(4, 3)],
        walls: const [
          RoomWall(
            0,
            1,
            4.0,
            openings: [
              RoomOpening(
                type: 'window',
                width: 1.4,
                height: 2.4, // too tall for a 2.5m ceiling with a 0.9 sill
                position: 0.5,
                sillHeight: 0.9,
              ),
            ],
          ),
          RoomWall(1, 2, 3.0),
          RoomWall(2, 0, 3.0),
        ],
        ceilingHeightM: 2.5,
        source: RoomSource.lidar,
      );

      final body = roomPlanToPolygonRoomCreate(plan);
      final win = body.geometry.walls
          .firstWhere((w) => w.id == '0')
          .elements
          .single;
      expect(win.height + win.sillHeight, lessThanOrEqualTo(2.5));
    });

    test('a short jog wall keeps the length its vertices give (prod room '
        '9fda9652: walls of 0.25 m were sent as 0.51 m)', () {
      // A room with a 0.25 m and a 0.26 m jog, as the Android AR scan gives.
      final plan = RoomPlan.fromCorners(
        const [
          Vec2(0, 0),
          Vec2(4, 0),
          Vec2(4, 3),
          Vec2(2.5, 3),
          Vec2(2.5, 3.25),
          Vec2(2.24, 3.25),
          Vec2(2.24, 3),
          Vec2(0, 3),
        ],
        ceilingHeightM: 2.7,
        source: RoomSource.arcore,
      );

      final body = roomPlanToPolygonRoomCreate(plan);
      final vs = body.geometry.vertices!;
      for (var i = 0; i < body.geometry.walls.length; i++) {
        final a = vs[i];
        final b = vs[(i + 1) % vs.length];
        final fromVertices = Vec2(a[0], a[1]).distanceTo(Vec2(b[0], b[1]));
        expect(
          body.geometry.walls[i].length,
          closeTo(fromVertices, 1e-9),
          reason: 'wall $i',
        );
      }
      expect(body.geometry.walls[3].length, closeTo(0.25, 1e-9));
      expect(body.geometry.walls[4].length, closeTo(0.26, 1e-9));
    });

    test(
      'a wall shorter than the backend allows (> 0.05 m) is raised to it',
      () {
        final plan = RoomPlan.fromCorners(
          const [Vec2(0, 0), Vec2(4, 0), Vec2(4, 0.02), Vec2(0, 3)],
          ceilingHeightM: 2.7,
          source: RoomSource.arcore,
        );
        final body = roomPlanToPolygonRoomCreate(plan);
        expect(body.geometry.walls[1].length, greaterThan(0.05));
      },
    );
  });

  group('ARCore doors on the wire', () {
    RoomPlan rect({RoomSource source = RoomSource.arcore, List<RoomOpening> wall0 = const []}) => RoomPlan(
          corners: const [Vec2(0, 0), Vec2(4, 0), Vec2(4, 3), Vec2(0, 3)],
          walls: [
            RoomWall(0, 1, 4.0, openings: wall0),
            const RoomWall(1, 2, 3.0),
            const RoomWall(2, 3, 4.0),
            const RoomWall(3, 0, 3.0),
          ],
          ceilingHeightM: 2.7,
          source: source,
        );

    test('a scanned door sends its kind, hinge and swing; a window sends none', () {
      final body = roomPlanToPolygonRoomCreate(rect(wall0: const [
        RoomOpening(type: 'door', width: 0.9, height: 2.05, position: 0.3,
            doorKind: 'hinged', hinge: 'end', swing: 'out'),
        RoomOpening(type: 'window', width: 1.2, height: 1.4, position: 0.7, sillHeight: 0.85),
      ]));
      // Through JSON text, as the request body goes out.
      final json = jsonDecode(jsonEncode(body.toJson())) as Map<String, dynamic>;
      final elements = ((json['geometry'] as Map)['walls'] as List).first['elements'] as List;
      final door = Map<String, dynamic>.from(elements[0] as Map);
      final window = Map<String, dynamic>.from(elements[1] as Map);
      expect(door['type'], 'eshik');
      expect([door['door_kind'], door['hinge'], door['swing']], ['hinged', 'end', 'out']);
      expect(door['height'], 2.05);
      expect(window.containsKey('door_kind'), isFalse);
      expect(window.containsKey('hinge'), isFalse);
      expect(window.containsKey('swing'), isFalse);
      expect(window['sill_height'], 0.85);
    });

    test('an ARCore rectangle is persisted as a polygon so the measured sill and door details survive', () {
      expect(persistsAsPolygon(rect()), isTrue);
      // Other rectangles keep the legacy A-D body.
      expect(persistsAsPolygon(rect(source: RoomSource.lidar)), isFalse);
      expect(persistsAsPolygon(rect(source: RoomSource.sketch)), isFalse);
    });

    test('any non-rectangular plan is a polygon', () {
      final tri = RoomPlan.fromCorners(const [Vec2(0, 0), Vec2(4, 0), Vec2(4, 3)],
          ceilingHeightM: 2.7, source: RoomSource.lidar);
      expect(persistsAsPolygon(tri), isTrue);
    });
  });
}
