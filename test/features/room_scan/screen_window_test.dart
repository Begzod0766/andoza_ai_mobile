import 'package:flutter_test/flutter_test.dart';
import 'package:tamir_uy_mobile_flutter/features/room_scan/screen_window.dart';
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
}
