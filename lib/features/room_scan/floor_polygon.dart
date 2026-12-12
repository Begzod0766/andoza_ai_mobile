import 'dart:math' as math;

import '../../geometry/room_geometry.dart';

/// RoomPlan's floor outline (iOS 17 `CapturedRoom.floors`) as a room's
/// optional `floor_polygon`: metres, room-local, in the frame of the walls'
/// corners. Kept only when it is a sane, simple outline that lines up with the
/// walls; otherwise the room is exactly as before (the walls are the floor).
/// Mirrors the backend's `app/services/floor_polygon.py`.

const int kMaxFloorCorners = 64;
const double kMinFloorAreaM2 = 1.0;
const double kMaxFloorAreaM2 = 400.0;
const double _maxCoordM = 60.0;

/// How far each side of the floor's bounding box may sit from the walls'.
const double kFloorLineUpToleranceM = 0.5;

/// Signed shoelace area (positive = counter-clockwise), m².
double signedPolygonArea(List<Vec2> poly) {
  var a = 0.0;
  for (var i = 0; i < poly.length; i++) {
    final p1 = poly[i];
    final p2 = poly[(i + 1) % poly.length];
    a += p1.x * p2.y - p2.x * p1.y;
  }
  return a / 2;
}

/// [points] as a counter-clockwise outline, or null when it is not one:
/// under 3 or over 64 corners, a bad number, a coordinate past 60 m, an area
/// outside 1..400 m², a repeated corner or edges that cross.
List<Vec2>? cleanFloorPolygon(List<Vec2>? points) {
  if (points == null || points.length < 3 || points.length > kMaxFloorCorners) {
    return null;
  }
  for (final p in points) {
    if (!p.x.isFinite || !p.y.isFinite || p.x.abs() > _maxCoordM || p.y.abs() > _maxCoordM) {
      return null;
    }
  }
  for (var i = 0; i < points.length; i++) {
    if (points[i].distanceTo(points[(i + 1) % points.length]) < 1e-6) return null;
  }
  final area = signedPolygonArea(points);
  if (area.abs() < kMinFloorAreaM2 || area.abs() > kMaxFloorAreaM2) return null;
  if (isSelfIntersecting(points)) return null;
  return area > 0 ? List.unmodifiable(points) : List.unmodifiable(points.reversed);
}

/// Whether [floor] sits where the walls ([corners]) are: every side of its
/// bounding box within [tolerance] of theirs.
bool linesUp(List<Vec2> floor, List<Vec2> corners,
    {double tolerance = kFloorLineUpToleranceM}) {
  if (floor.isEmpty || corners.length < 3) return false;
  final a = _bbox(floor), b = _bbox(corners);
  for (var i = 0; i < 4; i++) {
    if ((a[i] - b[i]).abs() > tolerance) return false;
  }
  return true;
}

List<double> _bbox(List<Vec2> p) => [
      p.map((v) => v.x).reduce(math.min),
      p.map((v) => v.y).reduce(math.min),
      p.map((v) => v.x).reduce(math.max),
      p.map((v) => v.y).reduce(math.max),
    ];
