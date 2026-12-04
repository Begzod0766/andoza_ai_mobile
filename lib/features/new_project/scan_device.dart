import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../room_scan/room_scan_service.dart';

/// What the camera card can promise on this phone, known before the tap.
enum ScanDevice {
  /// An iPhone/iPad whose RoomPlan probe says yes (LiDAR).
  lidar,

  /// An iPhone without LiDAR (or an iOS too old): the scanner screen offers
  /// drawing or photos instead.
  noLidar,

  /// Android measures with the camera (ARCore); the scanner checks support.
  android,
}

/// Probes the scanner once when the "Yangi loyiha" sheet opens (testers,
/// 2026-12-04: a phone without LiDAR learned it only after tapping).
final scanDeviceProvider = FutureProvider<ScanDevice>((ref) async {
  if (defaultTargetPlatform == TargetPlatform.android) {
    return ScanDevice.android;
  }
  final support = await ref.read(roomScanServiceProvider).checkSupport();
  return support.supported ? ScanDevice.lidar : ScanDevice.noLidar;
});
