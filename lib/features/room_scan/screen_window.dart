import '../../models/room_plan.dart';

/// Whether a scanned window is shaped like a TV or a monitor on the wall:
/// landscape (1.5–2.3 × as wide as tall, as 16:9 screens and a pair of them
/// side by side are), at most 1.4 m tall, its bottom edge 0.6–2.2 m up.
///
/// RoomPlan reported the two TVs on an office's back wall as windows with
/// medium/high confidence (prod room d92686db, 2026-12-11: 2.4 × 1.2–1.3 m,
/// sill 1.62–1.66 m), so confidence alone can't tell them apart. A wide, low
/// window above a kitchen counter can match too, so this only marks the
/// window in the scan review; the user decides whether to delete it.
bool mayBeScreen(RoomOpening o) {
  if (o.type != 'window' || o.height <= 0) return false;
  final aspect = o.width / o.height;
  return o.height <= 1.4 &&
      aspect >= 1.5 &&
      aspect <= 2.3 &&
      o.sillHeight >= 0.6 &&
      o.sillHeight <= 2.2;
}
