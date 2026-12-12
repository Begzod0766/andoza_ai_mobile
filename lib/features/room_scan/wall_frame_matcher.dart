import 'dart:math' as math;

import 'models/captured_room.dart';

/// What a floor or ceiling photo shows (`surface` in the native map; the
/// backend's `surfaces` value is the [name]).
enum ScanSurfaceKind { floor, ceiling }

/// A photo taken during the LiDAR scan: the JPEG on disk and the camera
/// pose it was taken from (ARKit camera transform, 16 floats column-major;
/// the lens looks along the camera's local -Z). A wall photo has no
/// [surface]; the native side marks floor and ceiling photos.
class ScanFrame {
  final String path;
  final List<double> camera;
  final ScanSurfaceKind? surface;

  /// For a wall photo, the share (0…1) of the pictured wall that is window,
  /// as the native selector measured it (`WallFrameGeometry.windowShare`);
  /// null when unknown. A picture of a window is backlit and reads the wall
  /// too dark (prod classroom 28b77c10, 2026-12-12).
  final double? windowShare;

  const ScanFrame({
    required this.path,
    required this.camera,
    this.surface,
    this.windowShare,
  });

  /// `{path, camera: [16 numbers], surface?: "floor" | "ceiling",
  /// windowShare?: 0…1}` from the native side; null when malformed (an
  /// unknown surface included). A bad `windowShare` is only left out.
  static ScanFrame? fromMap(Object? raw) {
    if (raw is! Map) return null;
    final path = raw['path'];
    final camera = raw['camera'];
    if (path is! String || path.isEmpty || camera is! List || camera.length != 16) {
      return null;
    }
    ScanSurfaceKind? surface;
    final s = raw['surface'];
    if (s != null) {
      surface = ScanSurfaceKind.values.where((k) => k.name == s).firstOrNull;
      if (surface == null) return null;
    }
    final values = <double>[];
    for (final v in camera) {
      if (v is! num) return null;
      values.add(v.toDouble());
    }
    final share = raw['windowShare'];
    return ScanFrame(
      path: path,
      camera: values,
      surface: surface,
      windowShare: share is num && share.isFinite ? share.toDouble().clamp(0.0, 1.0) : null,
    );
  }
}

/// How strict the ray-to-wall match is. A frame that does not pass is dropped
/// rather than sent with a guessed wall.
class WallMatchRules {
  /// Slack around the wall's rectangle: the final (post-processed) walls can
  /// sit a few centimetres off the live ones the photo was chosen against.
  final double margin;
  final double minDistance;
  final double maxDistance;

  /// |cos| of the ray to the wall normal: 0.5 = at most 60° off square.
  final double minFacing;

  /// When the next wall along the ray is this close behind the first, the hit
  /// is near a corner and the photo could show either: dropped.
  final double ambiguityGap;

  /// A hit on a wall narrower than this (a jog, a door return) is dropped:
  /// the backend ignores such walls (andoza_ai#546), as does the native
  /// selector (`WallFrameSelector.Config.minWallWidth`).
  final double minWallWidth;

  const WallMatchRules({
    this.margin = 0.15,
    this.minDistance = 0.5,
    // The native selector keeps photos up to 5 m from the live wall; the
    // final wall can sit a little further.
    this.maxDistance = 5.5,
    this.minFacing = 0.5,
    this.ambiguityGap = 0.25,
    this.minWallWidth = 0.5,
  });
}

/// The index, in [walls], of the wall hit by the ray through the centre of
/// the camera at [camera] (16 floats column-major), or null when no wall is
/// hit reliably.
///
/// [walls] must be the room's walls exactly as uploaded with `POST
/// /room-scan` and parsed by [parseCapturedRoom], which, like the backend,
/// skips a wall without `dimensions`; so the index is the one the backend's
/// `raw.captured.walls` uses.
int? wallIndexForCamera(
  List<ScanSurface> walls,
  List<double> camera, {
  WallMatchRules rules = const WallMatchRules(),
}) {
  if (camera.length != 16) return null;
  final origin = _V(camera[12], camera[13], camera[14]);
  final dir = _V(-camera[8], -camera[9], -camera[10]).normalized();
  if (dir == null) return null;

  final hits = <({int index, double distance, double facing, double width})>[];
  for (var i = 0; i < walls.length; i++) {
    final w = walls[i];
    final m = w.transform.m;
    final halfW = w.dimensions.x / 2;
    final halfH = w.dimensions.y / 2;
    if (m.length != 16 || halfW <= 0 || halfH <= 0) continue;
    final axisX = _V(m[0], m[1], m[2]).normalized();
    final axisY = _V(m[4], m[5], m[6]).normalized();
    final normal = _V(m[8], m[9], m[10]).normalized();
    if (axisX == null || axisY == null || normal == null) continue;
    final centre = _V(m[12], m[13], m[14]);
    final denom = dir.dot(normal);
    if (denom.abs() < 1e-4) continue;
    final t = (centre - origin).dot(normal) / denom;
    if (t <= 0) continue;
    final local = origin + dir * t - centre;
    if (local.dot(axisX).abs() > halfW + rules.margin) continue;
    if (local.dot(axisY).abs() > halfH + rules.margin) continue;
    hits.add((index: i, distance: t, facing: denom.abs(), width: w.dimensions.x));
  }
  if (hits.isEmpty) return null;
  hits.sort((a, b) => a.distance.compareTo(b.distance));
  final first = hits.first;
  if (first.distance < rules.minDistance || first.distance > rules.maxDistance) {
    return null;
  }
  if (first.facing < rules.minFacing) return null;
  if (first.width < rules.minWallWidth) return null;
  if (hits.length > 1 && hits[1].distance - first.distance < rules.ambiguityGap) {
    return null;
  }
  return first.index;
}

/// The frames that hit a wall, with that wall's index, within the backend's
/// limits: at most [perWall] per wall and [maxTotal] in all, in the order
/// taken. When more than [perWall] hit one wall (two live walls became one
/// final wall), the ones showing the least window are kept (unknown counts
/// as none; ties go to the first taken). The rest are left out (their files
/// are deleted by the caller).
List<({ScanFrame frame, int wallIndex})> matchFramesToWalls(
  List<ScanSurface> walls,
  List<ScanFrame> frames, {
  int perWall = 2,
  int maxTotal = 24,
  WallMatchRules rules = const WallMatchRules(),
}) {
  final hits = <({ScanFrame frame, int wallIndex, int order})>[];
  for (final f in frames) {
    if (f.surface != null) continue;
    final index = wallIndexForCamera(walls, f.camera, rules: rules);
    if (index == null) continue;
    hits.add((frame: f, wallIndex: index, order: hits.length));
  }
  final ranked = [...hits]..sort((a, b) {
      final c = (a.frame.windowShare ?? 0).compareTo(b.frame.windowShare ?? 0);
      return c != 0 ? c : a.order.compareTo(b.order);
    });
  final counts = <int, int>{};
  final keep = <int>{};
  for (final h in ranked) {
    final n = counts[h.wallIndex] ?? 0;
    if (n >= perWall) continue;
    counts[h.wallIndex] = n + 1;
    keep.add(h.order);
  }
  return [
    for (final h in hits)
      if (keep.contains(h.order)) (frame: h.frame, wallIndex: h.wallIndex),
  ].take(maxTotal).toList();
}

/// The floor and ceiling photos, at most [perKind] of each (the backend's
/// limit), in the order taken.
List<ScanFrame> pickSurfaceFrames(List<ScanFrame> frames, {int perKind = 2}) {
  final counts = <ScanSurfaceKind, int>{};
  final out = <ScanFrame>[];
  for (final f in frames) {
    final kind = f.surface;
    if (kind == null) continue;
    final n = counts[kind] ?? 0;
    if (n >= perKind) continue;
    counts[kind] = n + 1;
    out.add(f);
  }
  return out;
}

/// Walls narrower than this (risers, jogs) are not counted in [photoCoverage],
/// as on the native side (`WallCoverage.minWidth`).
const double minPhotoWallWidth = 0.8;

/// How many of the room's walls (at least [minPhotoWallWidth] wide) got a
/// photo, given the matched [wallIndexes]. For the log: it measures the scan's
/// wall-colour coverage in the field.
({int covered, int total}) photoCoverage(
  List<ScanSurface> walls,
  List<int> wallIndexes,
) {
  final hit = wallIndexes.toSet();
  var covered = 0, total = 0;
  for (var i = 0; i < walls.length; i++) {
    if (walls[i].dimensions.x < minPhotoWallWidth) continue;
    total++;
    if (hit.contains(i)) covered++;
  }
  return (covered: covered, total: total);
}

class _V {
  final double x, y, z;
  const _V(this.x, this.y, this.z);

  _V operator +(_V o) => _V(x + o.x, y + o.y, z + o.z);
  _V operator -(_V o) => _V(x - o.x, y - o.y, z - o.z);
  _V operator *(double s) => _V(x * s, y * s, z * s);
  double dot(_V o) => x * o.x + y * o.y + z * o.z;

  _V? normalized() {
    final l = math.sqrt(dot(this));
    return l < 1e-9 ? null : _V(x / l, y / l, z / l);
  }
}
