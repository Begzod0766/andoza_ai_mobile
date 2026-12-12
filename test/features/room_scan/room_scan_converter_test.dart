import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:tamir_uy_mobile_flutter/features/room_scan/models/captured_room.dart';
import 'package:tamir_uy_mobile_flutter/features/room_scan/room_scan_converter.dart';
import 'package:tamir_uy_mobile_flutter/geometry/room_geometry.dart';
import 'package:tamir_uy_mobile_flutter/models/room_plan.dart';

CapturedRoom _fixtureRoom() {
  final raw = File('test/features/room_scan/fixtures/captured_room_sample.json')
      .readAsStringSync();
  return parseCapturedRoom(jsonDecode(raw) as Map<String, dynamic>);
}

/// Build a wall surface running along [angleDeg] on the app floor plane, centred
/// at world `(cx, _, cz)`. Only column 0 (direction) + column 3 (translation) of
/// the transform are consumed by the converter, but we emit a proper Y-rotation
/// so the matrix is realistic.
ScanSurface _wall({
  required double cx,
  required double cz,
  required double angleDeg,
  required double length,
  double height = 2.7,
}) {
  final a = angleDeg * math.pi / 180;
  final c = math.cos(a), s = math.sin(a);
  return ScanSurface(
    dimensions: Vec3(length, height, 0.1),
    transform: ScanTransform(<double>[
      c, 0, s, 0, //
      0, 1, 0, 0, //
      -s, 0, c, 0, //
      cx, height / 2, cz, 1, //
    ]),
  );
}

/// Four walls of an axis-aligned [w]×[l] room centred on the origin, the whole
/// room rotated by [rotDeg] about the vertical axis.
CapturedRoom _rect({
  required double w,
  required double l,
  double rotDeg = 0,
  double height = 2.7,
}) {
  final r = rotDeg * math.pi / 180;
  final cr = math.cos(r), sr = math.sin(r);
  Vec3Point rot(double x, double z) => Vec3Point(x * cr - z * sr, x * sr + z * cr);
  final centres = <(Vec3Point, double, double)>[
    (rot(0, -l / 2), 0 + rotDeg, w), // bottom, along X
    (rot(w / 2, 0), 90 + rotDeg, l), // right, along Z
    (rot(0, l / 2), 0 + rotDeg, w), // top
    (rot(-w / 2, 0), 90 + rotDeg, l), // left
  ];
  return CapturedRoom(
    walls: [
      for (final (c, ang, len) in centres)
        _wall(cx: c.x, cz: c.z, angleDeg: ang, length: len, height: height),
    ],
  );
}

class Vec3Point {
  final double x;
  final double z;
  const Vec3Point(this.x, this.z);
}

/// A wall whose *base* sits at [baseY] (RoomPlan gives a surface's **centre**,
/// so the transform's Y is `baseY + height/2`). Real scans have a negative
/// base: the world origin is at device height, not on the floor.
ScanSurface _wallWithBase({
  required double cx,
  required double cz,
  required double angleDeg,
  required double length,
  required double height,
  required double baseY,
}) {
  final a = angleDeg * math.pi / 180;
  final c = math.cos(a), s = math.sin(a);
  return ScanSurface(
    dimensions: Vec3(length, height, 0.1),
    transform: ScanTransform(<double>[
      c, 0, s, 0, //
      0, 1, 0, 0, //
      -s, 0, c, 0, //
      cx, baseY + height / 2, cz, 1, //
    ]),
  );
}

/// An opening (window/door) spanning [yMin]..[yMax] in world Y, on the wall at
/// `z = cz`.
ScanSurface _opening({
  required double cx,
  required double cz,
  required double width,
  required double yMin,
  required double yMax,
}) =>
    ScanSurface(
      dimensions: Vec3(width, yMax - yMin, 0.05),
      transform: ScanTransform(<double>[
        1, 0, 0, 0, //
        0, 1, 0, 0, //
        0, 0, 1, 0, //
        cx, (yMin + yMax) / 2, cz, 1, //
      ]),
    );

/// A 4x3 room whose walls' bases sit at [floorY], optionally with openings.
CapturedRoom _roomWithFloor({
  required double floorY,
  double wallHeight = 2.7,
  List<ScanSurface> windows = const <ScanSurface>[],
  List<ScanSurface> doors = const <ScanSurface>[],
}) =>
    CapturedRoom(
      walls: <ScanSurface>[
        _wallWithBase(
            cx: 0, cz: -1.5, angleDeg: 0, length: 4, height: wallHeight, baseY: floorY),
        _wallWithBase(
            cx: 2, cz: 0, angleDeg: 90, length: 3, height: wallHeight, baseY: floorY),
        _wallWithBase(
            cx: 0, cz: 1.5, angleDeg: 0, length: 4, height: wallHeight, baseY: floorY),
        _wallWithBase(
            cx: -2, cz: 0, angleDeg: 90, length: 3, height: wallHeight, baseY: floorY),
      ],
      windows: windows,
      doors: doors,
    );

List<RoomOpening> _openingsOf(RoomScanDraft d) =>
    [for (final w in d.plan.walls) ...w.openings];

double _sillOfOnly(CapturedRoom room, String type) => _openingsOf(
      RoomScanConverter.toRoomDraft(room),
    ).firstWhere((o) => o.type == type).sillHeight;

double _minX(List<Vec2> p) => p.map((v) => v.x).reduce(math.min);
double _minY(List<Vec2> p) => p.map((v) => v.y).reduce(math.min);

void main() {
  group('RoomScanConverter — fixture (4×3 room, 1 door, 1 window, 2 objects)', () {
    late RoomScanDraft draft;

    setUp(() => draft = RoomScanConverter.toRoomDraft(_fixtureRoom()));

    test('produces a 4-corner axis-aligned rectangle', () {
      expect(draft.plan.corners, hasLength(4));
      expect(draft.plan.isAxisAlignedRect, isTrue);
      expect(draft.plan.source, RoomSource.lidar);
    });

    test('normalises the origin to the bounding-box min corner', () {
      expect(_minX(draft.plan.corners), closeTo(0, 1e-6));
      expect(_minY(draft.plan.corners), closeTo(0, 1e-6));
    });

    test('bounding size is 4 m × 3 m', () {
      final b = draft.plan.boundingSize;
      expect(b.width, closeTo(4, 0.05));
      expect(b.length, closeTo(3, 0.05));
    });

    test('wall lengths are {3, 3, 4, 4}', () {
      final lens = draft.plan.walls.map((w) => w.lengthM).toList()..sort();
      expect(lens[0], closeTo(3, 0.05));
      expect(lens[1], closeTo(3, 0.05));
      expect(lens[2], closeTo(4, 0.05));
      expect(lens[3], closeTo(4, 0.05));
    });

    test('ceiling height = median wall height (2.5 m), kept raw', () {
      expect(draft.plan.ceilingHeightM, closeTo(2.5, 1e-6));
    });

    test('door + window land on walls with correct type/size/sill', () {
      final openings = [for (final w in draft.plan.walls) ...w.openings];
      expect(openings, hasLength(2));

      final door = openings.firstWhere((o) => o.type == 'door');
      expect(door.width, closeTo(0.9, 0.01));
      expect(door.height, closeTo(2.1, 0.01));
      expect(door.sillHeight, 0.0);
      expect(door.position, inInclusiveRange(0.0, 1.0));

      final window = openings.firstWhere((o) => o.type == 'window');
      expect(window.width, closeTo(1.5, 0.01));
      expect(window.height, closeTo(1.2, 0.01));
      // sill = centre.y (1.4) - height/2 (0.6) = 0.8
      expect(window.sillHeight, closeTo(0.8, 0.01));
    });

    test('a "door" under 1.5 m tall (a vent, radiator, niche) is not planted', () {
      final room = _roomWithFloor(floorY: 0, doors: [
        _opening(cx: 0, cz: -1.5, width: 0.7, yMin: 0, yMax: 0.83), // the stray square
        _opening(cx: 1, cz: -1.5, width: 0.9, yMin: 0, yMax: 2.1), // a real door
      ]);
      final doors = _openingsOf(RoomScanConverter.toRoomDraft(room)).where((o) => o.type == 'door');
      expect(doors, hasLength(1));
      expect(doors.single.height, closeTo(2.1, 0.01));
    });

    test('furniture detection is dropped — objects is always empty', () {
      // A LiDAR scan covers the room's own shape; furniture guesses from
      // RoomPlan are deliberately not carried into the draft. The fixture
      // still has 2 objects in its raw CapturedRoom (checked below, to prove
      // this is a deliberate drop and not an accident of empty test data).
      expect(_fixtureRoom().objects, hasLength(2));
      expect(draft.objects, isEmpty);
    });
  });

  group('RoomScanConverter — parity with the manual rectangle flow', () {
    test('a scanned 4×3 yields the same rectangle DTO the manual flow would', () {
      final scanned = RoomScanConverter.toRoomDraft(
        _rect(w: 4, l: 3, height: 2.5),
      ).plan;
      final manual = RoomPlan.rectangle(
        width: 4,
        length: 3,
        ceilingHeightM: 2.5,
        source: RoomSource.lidar,
      );

      // Same rectangle family → both take the manual (roomToRoomCreate) path.
      expect(scanned.isAxisAlignedRect, isTrue);
      expect(manual.isAxisAlignedRect, isTrue);
      expect(scanned.boundingSize.width, closeTo(manual.boundingSize.width, 0.05));
      expect(scanned.boundingSize.length, closeTo(manual.boundingSize.length, 0.05));
      expect(scanned.ceilingHeightM, closeTo(manual.ceilingHeightM, 1e-6));

      final sLens = scanned.walls.map((w) => w.lengthM).toList()..sort();
      final mLens = manual.walls.map((w) => w.lengthM).toList()..sort();
      for (var i = 0; i < 4; i++) {
        expect(sLens[i], closeTo(mLens[i], 0.05));
      }
    });
  });

  group('RoomScanConverter — straightening (±3°)', () {
    test('a room rotated 2° snaps square (within tolerance)', () {
      final plan = RoomScanConverter.toRoomDraft(_rect(w: 4, l: 3, rotDeg: 2)).plan;
      expect(plan.corners, hasLength(4));
      expect(plan.isAxisAlignedRect, isTrue,
          reason: 'a 2° tilt is within ±3° and should snap to axis');
      expect(plan.boundingSize.width, closeTo(4, 0.1));
      expect(plan.boundingSize.length, closeTo(3, 0.1));
    });

    test('a room rotated 15° keeps its free angle (not over-straightened)', () {
      final plan = RoomScanConverter.toRoomDraft(_rect(w: 4, l: 3, rotDeg: 15)).plan;
      expect(plan.corners, hasLength(4));
      expect(plan.isAxisAlignedRect, isFalse,
          reason: '15° is well outside ±3° and must not be forced square');
    });
  });

  // ── floor-relative window sills ────────────────────────────────────────
  // RoomPlan's world origin sits at roughly *device* height, not on the floor,
  // so floor-level geometry has a negative world Y. The converter used to read
  // a window's absolute world Y as its sill, which on every real scan went
  // negative, tripped the `< 0.05` guard and stored the 0.9 m fallback.
  // Mirrors `backend/tests/test_room_scan_converter.py`.
  group('RoomScanConverter — window sills are measured from the floor plane', () {
    // Transcribed from a real iPhone RoomPlan scan of the user's room
    // (USDZ Parametric_grp/Arch_grp): all six walls' base y = -1.6224, which
    // is the floor; Window0 spans -0.5414..1.2258, Door0 -1.6224..0.5820.
    const floorY = -1.6224;
    const winYMin = -0.5414, winYMax = 1.2258;
    const doorYMin = -1.6224, doorYMax = 0.5820;

    CapturedRoom realScan() => _roomWithFloor(
          floorY: floorY,
          wallHeight: 2.6,
          windows: <ScanSurface>[
            _opening(cx: 0.5, cz: 1.5, width: 1.5, yMin: winYMin, yMax: winYMax),
          ],
          doors: <ScanSurface>[
            _opening(cx: -0.8, cz: -1.5, width: 0.9, yMin: doorYMin, yMax: doorYMax),
          ],
        );

    test('a real negative-origin scan gives the true sill, not the fallback', () {
      final sill = _sillOfOnly(realScan(), 'window');
      // y_min - floor = -0.5414 - (-1.6224) = 1.0810
      expect(sill, closeTo(1.081, 0.005));
      expect((sill - 0.9).abs(), greaterThan(0.1),
          reason: 'must not be the 0.9 m fallback any more');
    });

    test('a door in the same scan still sits on the floor', () {
      final draft = RoomScanConverter.toRoomDraft(realScan());
      final door = _openingsOf(draft).firstWhere((o) => o.type == 'door');
      expect(door.sillHeight, 0.0);
      expect(door.height, closeTo(2.204, 0.01));
    });

    test('an already-floor-relative scan (floor at y=0) gives the same sill', () {
      final shifted = _roomWithFloor(
        floorY: 0,
        wallHeight: 2.6,
        windows: <ScanSurface>[
          _opening(
            cx: 0.5,
            cz: 1.5,
            width: 1.5,
            yMin: winYMin - floorY,
            yMax: winYMax - floorY,
          ),
        ],
      );
      expect(_sillOfOnly(shifted, 'window'), closeTo(1.081, 0.005));
    });

    test('a NaN transform still falls back to 0.9 m', () {
      final room = _roomWithFloor(
        floorY: floorY,
        windows: <ScanSurface>[
          _opening(cx: 0.5, cz: 1.5, width: 1.5, yMin: double.nan, yMax: double.nan)
              .copyWith(dimensions: const Vec3(1.5, 1.2, 0.05)),
        ],
      );
      expect(_sillOfOnly(room, 'window'), 0.9);
    });

    test('no usable wall (all slivers) falls back to 0.9 m', () {
      final room = _roomWithFloor(
        floorY: floorY,
        wallHeight: 0.05, // below the 0.1 m wall filter → no floor derivable
        windows: <ScanSurface>[
          _opening(cx: 0.5, cz: 1.5, width: 1.5, yMin: winYMin, yMax: winYMax),
        ],
      );
      expect(_sillOfOnly(room, 'window'), 0.9);
    });

    test('a sill above the ceiling is bad data and falls back to 0.9 m', () {
      final room = _roomWithFloor(
        floorY: floorY,
        wallHeight: 2.6,
        windows: <ScanSurface>[
          _opening(cx: 0.5, cz: 1.5, width: 1.5, yMin: 4.0, yMax: 5.2),
        ],
      );
      expect(_sillOfOnly(room, 'window'), 0.9);
    });

    test('well below the floor falls back, slight sub-floor noise clamps to 0', () {
      final deep = _roomWithFloor(
        floorY: floorY,
        wallHeight: 2.6,
        windows: <ScanSurface>[
          _opening(cx: 0.5, cz: 1.5, width: 1.5, yMin: -2.5, yMax: -1.3),
        ],
      );
      expect(_sillOfOnly(deep, 'window'), 0.9);

      final noisy = _roomWithFloor(
        floorY: floorY,
        wallHeight: 2.6,
        windows: <ScanSurface>[
          // 5 cm under the derived floor — measurement noise, not bad data.
          _opening(cx: 0.5, cz: 1.5, width: 1.5, yMin: floorY - 0.05, yMax: floorY + 1.15),
        ],
      );
      expect(_sillOfOnly(noisy, 'window'), 0.0);
    });
  });

  group('RoomScanConverter — defensive', () {
    test('empty room yields an invalid plan (no crash)', () {
      final draft = RoomScanConverter.toRoomDraft(const CapturedRoom());
      expect(draft.objects, isEmpty);
      expect(draft.plan.isValid, isFalse);
    });
  });
  // 2026-12-10: a real scan (App Store 1.0.7) could not be saved — the backend
  // refused the whole room (422) when an opening reached above the ceiling.
  // The ceiling is the MEDIAN wall height, so a pass-through RoomPlan reports a
  // few cm taller than that, or a window high on the wall, did not fit.
  group('RoomScanConverter — every opening fits under the ceiling', () {
    const floorY = -1.6;

    void expectFits(RoomScanDraft d) {
      for (final o in _openingsOf(d)) {
        expect(
          o.height + o.sillHeight,
          lessThanOrEqualTo(d.plan.ceilingHeightM + 1e-9),
          reason:
              '${o.type} ${o.height}+${o.sillHeight} > ${d.plan.ceilingHeightM}',
        );
        expect(o.height, greaterThanOrEqualTo(0.3));
      }
    }

    test(
      'a pass-through taller than the median wall is cut to the ceiling',
      () {
        final room = _roomWithFloor(floorY: floorY, wallHeight: 2.5);
        final scan = CapturedRoom(
          walls: room.walls,
          openings: <ScanSurface>[
            _opening(
              cx: 0.5,
              cz: -1.5,
              width: 1.2,
              yMin: floorY,
              yMax: floorY + 2.62,
            ),
          ],
        );
        final d = RoomScanConverter.toRoomDraft(scan);
        expect(d.plan.ceilingHeightM, closeTo(2.5, 1e-9));
        final o = _openingsOf(d).single;
        expect(o.height, closeTo(2.5, 1e-9));
        expect(o.sillHeight, 0.0);
        expectFits(d);
      },
    );

    test('a door taller than the median wall is cut to the ceiling', () {
      final d = RoomScanConverter.toRoomDraft(
        _roomWithFloor(
          floorY: floorY,
          wallHeight: 2.4,
          doors: <ScanSurface>[
            _opening(
              cx: -0.8,
              cz: -1.5,
              width: 0.9,
              yMin: floorY,
              yMax: floorY + 2.45,
            ),
          ],
        ),
      );
      expectFits(d);
    });

    test(
      'a window high on the wall keeps the minimum opening under the ceiling',
      () {
        // Sill 2.3 m, 0.6 m tall, ceiling 2.5 m: top at 2.9 m.
        final d = RoomScanConverter.toRoomDraft(
          _roomWithFloor(
            floorY: floorY,
            wallHeight: 2.5,
            windows: <ScanSurface>[
              _opening(
                cx: 0.5,
                cz: 1.5,
                width: 1.0,
                yMin: floorY + 2.3,
                yMax: floorY + 2.9,
              ),
            ],
          ),
        );
        final w = _openingsOf(d).single;
        expect(w.height, closeTo(0.3, 1e-9));
        expect(w.sillHeight, closeTo(2.2, 1e-9));
        expectFits(d);
      },
    );

    test('an opening that already fits is untouched', () {
      final d = RoomScanConverter.toRoomDraft(
        _roomWithFloor(
          floorY: floorY,
          wallHeight: 2.7,
          windows: <ScanSurface>[
            _opening(
              cx: 0.5,
              cz: 1.5,
              width: 1.2,
              yMin: floorY + 0.9,
              yMax: floorY + 2.3,
            ),
          ],
        ),
      );
      final w = _openingsOf(d).single;
      expect(w.height, closeTo(1.4, 1e-9));
      expect(w.sillHeight, closeTo(0.9, 1e-9));
    });
  });

  // Prod room d69defc2 (2026-12-11), the owner's office: 4.39 m high, two
  // clerestory windows just under the ceiling. RoomPlan's own numbers: walls
  // centre Y 0.8256, height 4.393 (floor at -1.371); windows centre Y 2.621 /
  // 2.581, heights 0.703 / 0.723 — real sills ~3.64 / 3.59 m. Both were saved
  // at 0.9 m because anything above 2.5 m fell back.
  group('RoomScanConverter — clerestory windows keep their real sill', () {
    const wallCentreY = 0.8256, wallH = 4.393;
    const floorY = wallCentreY - wallH / 2;

    ScanSurface window(double cx, double centreY, double h) => _opening(
          cx: cx,
          cz: 1.5,
          width: 1.2,
          yMin: centreY - h / 2,
          yMax: centreY + h / 2,
        );

    test('the office windows come out at ~3.64 m and ~3.59 m', () {
      final d = RoomScanConverter.toRoomDraft(
        _roomWithFloor(
          floorY: floorY,
          wallHeight: wallH,
          windows: <ScanSurface>[
            window(-1.0, 2.621, 0.703),
            window(1.0, 2.581, 0.723),
          ],
        ),
      );
      expect(d.plan.ceilingHeightM, closeTo(4.393, 1e-9));
      final sills = [for (final o in _openingsOf(d)) o.sillHeight]..sort();
      expect(sills[0], closeTo(3.590, 0.002));
      expect(sills[1], closeTo(3.640, 0.002));
      for (final o in _openingsOf(d)) {
        expect(o.height + o.sillHeight, lessThanOrEqualTo(4.393 + 1e-9));
        expect(o.height, greaterThan(0.7)); // not trimmed: they fit
      }
    });

    test('a bottom edge just under the ceiling keeps a minimum opening', () {
      final d = RoomScanConverter.toRoomDraft(
        _roomWithFloor(
          floorY: floorY,
          wallHeight: wallH,
          windows: <ScanSurface>[
            _opening(
              cx: 0.5,
              cz: 1.5,
              width: 1.0,
              yMin: floorY + 4.25,
              yMax: floorY + 4.65,
            ),
          ],
        ),
      );
      final w = _openingsOf(d).single;
      expect(w.sillHeight, closeTo(4.393 - 0.3, 1e-9));
      expect(w.height, closeTo(0.3, 1e-9));
    });
  });
}
