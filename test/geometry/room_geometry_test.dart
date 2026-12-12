import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:tamir_uy_mobile_flutter/geometry/room_geometry.dart';

/// Orientation of edge a→b in degrees (-180..180].
double _orientDeg(Vec2 a, Vec2 b) =>
    math.atan2(b.y - a.y, b.x - a.x) * 180 / math.pi;

/// Smallest angular distance (deg) from [deg] to the nearest multiple of 90°.
double _distTo90(double deg) {
  var d = (deg - (deg / 90).round() * 90).abs() % 360;
  if (d > 180) d = 360 - d;
  return d;
}

/// Sample points along edge a→b (excluding b), with small perpendicular noise.
void main() {
  group('measures', () {
    test('shoelace area + perimeter of a rectangle', () {
      final r = [const Vec2(0, 0), const Vec2(2, 0), const Vec2(2, 3), const Vec2(0, 3)];
      expect(shoelaceArea(r), closeTo(6.0, 1e-9));
      expect(perimeter(r), closeTo(10.0, 1e-9));
    });

    test('bounding size', () {
      final p = [const Vec2(1, 1), const Vec2(5, 1), const Vec2(5, 4), const Vec2(1, 4)];
      final b = boundingSize(p);
      expect(b.width, closeTo(4.0, 1e-9));
      expect(b.length, closeTo(3.0, 1e-9));
    });
  });

  group('snapAngle', () {
    test('snaps near-axis to 90°', () {
      final r = snapAngleRad(88 * math.pi / 180);
      expect(r * 180 / math.pi, closeTo(90, 1e-6));
    });
    test('keeps a free 30° angle (beyond tolerance of 0/45)', () {
      final r = snapAngleRad(30 * math.pi / 180);
      expect(r * 180 / math.pi, closeTo(30, 1e-6));
    });
  });

  group('regularize', () {
    test('an L-shape keeps its 6 corners and stays rectilinear', () {
      final l = [
        const Vec2(0, 0),
        const Vec2(4, 0),
        const Vec2(4, 2),
        const Vec2(2, 2),
        const Vec2(2, 4),
        const Vec2(0, 4),
      ];
      final poly = regularize(l);
      expect(poly.length, 6);
      for (var i = 0; i < poly.length; i++) {
        final o = _orientDeg(poly[i], poly[(i + 1) % poly.length]);
        expect(_distTo90(o), lessThan(2));
      }
      expect(shoelaceArea(poly), closeTo(12, 0.5));
    });

    test('a deliberately skewed room is NOT forced to 90°', () {
      final para = [
        const Vec2(0, 0),
        const Vec2(3, 0),
        const Vec2(4, 2),
        const Vec2(1, 2),
      ];
      final poly = regularize(para);
      // At least one edge must remain clearly off-axis (the slanted walls).
      final anySkew = [
        for (var i = 0; i < poly.length; i++)
          _distTo90(_orientDeg(poly[i], poly[(i + 1) % poly.length]))
      ].any((d) => d > 20);
      expect(anySkew, isTrue,
          reason: 'skewed walls were wrongly snapped to right angles');
    });
  });

  group('self-intersection', () {
    test('a simple square does not self-intersect', () {
      final sq = [const Vec2(0, 0), const Vec2(2, 0), const Vec2(2, 2), const Vec2(0, 2)];
      expect(isSelfIntersecting(sq), isFalse);
    });
    test('a bow-tie self-intersects', () {
      final bow = [const Vec2(0, 0), const Vec2(2, 2), const Vec2(2, 0), const Vec2(0, 2)];
      expect(isSelfIntersecting(bow), isTrue);
    });
  });
}
