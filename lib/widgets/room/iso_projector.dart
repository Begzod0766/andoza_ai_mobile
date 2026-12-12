import 'dart:math' as math;
import 'dart:ui' show Offset, Size;

/// Pure, widget-free isometric projector for an N-corner room prism.
///
/// Given a floor polygon (corners in METRES, `x = Offset.dx`, `y = Offset.dy`),
/// a room [heightM] and a target [canvasSize], it:
///   1. normalises so the largest floor extent is 1.0 (keeps aspect ratio),
///   2. rotates the floor by [orbitRad] around the floor centroid,
///   3. isometric-projects with `((x-y)cos30, (x+y)sin30 - z*heightScale)`,
///   4. auto-fits every floor (z=0) and top (z=height) corner into the canvas
///      with [padPx] padding, yielding a [scale] and screen [origin].
class IsoProjector {
  IsoProjector({
    required List<Offset> floorCornersM,
    required this.heightM,
    required Size canvasSize,
    this.orbitRad = 0,
    this.heightScale = 0.85,
    this.padPx = 24,
    this.zoom = 1.0,
  })  : _floorM = List<Offset>.unmodifiable(floorCornersM),
        _cosO = math.cos(orbitRad),
        _sinO = math.sin(orbitRad) {
    assert(floorCornersM.isNotEmpty, 'floorCornersM must not be empty');

    // Floor centroid (rotation pivot).
    var sx = 0.0, sy = 0.0;
    for (final c in _floorM) {
      sx += c.dx;
      sy += c.dy;
    }
    _cx = sx / _floorM.length;
    _cy = sy / _floorM.length;

    // Largest floor extent → normalisation so that extent maps to 1.0.
    var minX = double.infinity, maxX = -double.infinity;
    var minY = double.infinity, maxY = -double.infinity;
    for (final c in _floorM) {
      minX = math.min(minX, c.dx);
      maxX = math.max(maxX, c.dx);
      minY = math.min(minY, c.dy);
      maxY = math.max(maxY, c.dy);
    }
    final maxDim =
        math.max(maxX - minX, maxY - minY).clamp(0.1, double.infinity);
    _sNorm = 1.0 / maxDim;

    // Fit: project all floor+top corners (pre-scale) and find their bounds.
    final raw = <Offset>[
      for (final c in _floorM) _raw(c.dx, c.dy, 0),
      for (final c in _floorM) _raw(c.dx, c.dy, heightM),
    ];
    var rminX = double.infinity, rmaxX = -double.infinity;
    var rminY = double.infinity, rmaxY = -double.infinity;
    for (final p in raw) {
      rminX = math.min(rminX, p.dx);
      rmaxX = math.max(rmaxX, p.dx);
      rminY = math.min(rminY, p.dy);
      rmaxY = math.max(rmaxY, p.dy);
    }
    final spanX = (rmaxX - rminX).clamp(1e-6, double.infinity);
    final spanY = (rmaxY - rminY).clamp(1e-6, double.infinity);
    final fitScale = math.min(
      (canvasSize.width - 2 * padPx) / spanX,
      (canvasSize.height - 2 * padPx) / spanY,
    );
    final fitOrigin = Offset(
      padPx -
          rminX * fitScale +
          (canvasSize.width - 2 * padPx - spanX * fitScale) / 2,
      padPx -
          rminY * fitScale +
          (canvasSize.height - 2 * padPx - spanY * fitScale) / 2,
    );

    // Apply the user [zoom] about the canvas centre: multiply the auto-fit
    // scale, and remap the origin so the canvas-centre point stays fixed while
    // scaling. project(p) = origin + raw·scale, so with scale' = scale·zoom and
    // origin' = centre + (origin - centre)·zoom the whole map scales about the
    // centre. At zoom=1 both are unchanged, so handles/render are identical.
    final centre = Offset(canvasSize.width / 2, canvasSize.height / 2);
    scale = fitScale * zoom;
    origin = centre + (fitOrigin - centre) * zoom;
  }

  final double heightM;
  final double orbitRad;
  final double heightScale;
  final double padPx;

  /// User zoom multiplier applied to the auto-fit [scale], centred on the
  /// canvas. 1.0 = exact auto-fit (unchanged).
  final double zoom;

  final List<Offset> _floorM;
  final double _cosO;
  final double _sinO;

  late final double _cx;
  late final double _cy;
  late final double _sNorm;

  /// Screen-space scale factor (metres·normalised → pixels) after auto-fit.
  late final double scale;

  /// Screen-space translation applied after [scale].
  late final Offset origin;

  static const _cos30 = 0.8660254; // cos(30°)
  static const _sin30 = 0.5; // sin(30°)

  /// Pre-scale isometric position of a world point (metres).
  Offset _raw(double xM, double yM, double zM) {
    // Translate to centroid, rotate by orbit, normalise.
    final dx = xM - _cx;
    final dy = yM - _cy;
    final rx = dx * _cosO - dy * _sinO;
    final ry = dx * _sinO + dy * _cosO;
    final nx = rx * _sNorm;
    final ny = ry * _sNorm;
    final nz = zM * _sNorm;
    return Offset(
      (nx - ny) * _cos30,
      (nx + ny) * _sin30 - nz * heightScale,
    );
  }

  /// Full world (metres) → screen (pixels).
  Offset project(double xM, double yM, double zM) =>
      origin + _raw(xM, yM, zM) * scale;

  /// Floor corner [i] at z = 0.
  Offset floorScreen(int i) => project(_floorM[i].dx, _floorM[i].dy, 0);

  /// Floor corner [i] at z = [heightM] (the ceiling).
  Offset topScreen(int i) => project(_floorM[i].dx, _floorM[i].dy, heightM);

  /// All floor corners projected at z = 0.
  List<Offset> get floorScreenAll =>
      [for (var i = 0; i < _floorM.length; i++) floorScreen(i)];

  /// All floor corners projected at z = [heightM].
  List<Offset> get topScreenAll =>
      [for (var i = 0; i < _floorM.length; i++) topScreen(i)];

  /// Number of floor corners.
  int get cornerCount => _floorM.length;
}
