import 'package:flutter_test/flutter_test.dart';
import 'package:tamir_uy_mobile_flutter/features/room_scan/screen_window.dart';
import 'package:tamir_uy_mobile_flutter/geometry/room_geometry.dart';
import 'package:tamir_uy_mobile_flutter/models/room_plan.dart';

RoomOpening _window(double w, double h, double sill) =>
    RoomOpening(type: 'window', width: w, height: h, sillHeight: sill);

void main() {
  group('mayBeScreen', () {
    test('the office TVs RoomPlan saved as windows (prod d92686db, 2026-12-11)', () {
      // Back wall: 2.4 × 1.2–1.3 m, bottom edge at 1.62–1.66 m.
      expect(mayBeScreen(_window(2.4, 1.2, 1.62)), isTrue);
      expect(mayBeScreen(_window(2.4, 1.3, 1.66)), isTrue);
    });

    test('a 65" TV on a living-room wall', () {
      expect(mayBeScreen(_window(1.45, 0.83, 1.0)), isTrue);
    });

    test('the same office\'s real clerestory windows are not flagged', () {
      expect(mayBeScreen(_window(2.0, 0.6, 3.59)), isFalse);
    });

    test('ordinary windows are not flagged', () {
      expect(mayBeScreen(_window(1.2, 1.5, 0.9)), isFalse, reason: 'taller than wide');
      expect(mayBeScreen(_window(2.4, 1.5, 0.9)), isFalse, reason: 'a full-height window');
      expect(mayBeScreen(_window(1.5, 1.4, 0.85)), isFalse, reason: 'nearly square');
      expect(mayBeScreen(_window(2.0, 1.0, 0.3)), isFalse, reason: 'too low for a wall screen');
    });

    test('doors never', () {
      expect(mayBeScreen(const RoomOpening(type: 'door', width: 2.0, height: 1.1, sillHeight: 1.0)), isFalse);
    });
  });

  // Office re-scan 2026-12-11 (room 1687f83a): the review flagged both TVs, yet they were
  // saved as windows. A TV-shaped LiDAR window is now set aside before the user sees the plan.
  group('setAsideScreens', () {
    const tv = RoomOpening(type: 'window', width: 2.24, height: 1.18, position: 0.3, sillHeight: 1.62);
    const high = RoomOpening(type: 'window', width: 2.18, height: 0.68, position: 0.3, sillHeight: 3.4);
    const door = RoomOpening(type: 'door', width: 1.2, height: 2.01, position: 0.5, sillHeight: 0);
    RoomPlan plan(RoomSource source) => RoomPlan(
          corners: const [Vec2(0, 0), Vec2(5, 0), Vec2(5, 11), Vec2(0, 11)],
          walls: const [
            RoomWall(0, 1, 5, openings: [tv, door]),
            RoomWall(1, 2, 11, openings: [high]),
            RoomWall(2, 3, 5),
            RoomWall(3, 0, 11),
          ],
          ceilingHeightM: 4.4,
          source: source,
        );

    test('takes TV-shaped windows out of a LiDAR plan, keeps the rest', () {
      final r = setAsideScreens(plan(RoomSource.lidar));
      expect(r.plan.walls[0].openings, [door]);
      expect(r.plan.walls[1].openings, [high]);
      expect(r.screens.single.wall, 0);
      expect(r.screens.single.opening, tv);
    });

    test('leaves a hand-drawn (ARCore) plan alone', () {
      final p = plan(RoomSource.arcore);
      final r = setAsideScreens(p);
      expect(r.screens, isEmpty);
      expect(identical(r.plan, p), isTrue);
    });

    test('«Bu deraza» puts it back on its wall', () {
      final r = setAsideScreens(plan(RoomSource.lidar));
      final back = keepScreenAsWindow(r.plan, r.screens.single);
      expect(back.walls[0].openings, [door, tv]);
      expect(back.ceilingHeightM, 4.4);
    });
  });
}
