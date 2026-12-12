import '../../models/room_plan.dart';

/// Whether a scanned window is shaped like a TV or a monitor on the wall:
/// landscape (1.5–2.3 × as wide as tall, as 16:9 screens and a pair of them
/// side by side are), at most 1.4 m tall, its bottom edge 0.6–2.2 m up.
///
/// RoomPlan reported the two TVs on an office's back wall as windows with
/// medium/high confidence (prod room d92686db, 2026-12-11: 2.4 × 1.2–1.3 m,
/// sill 1.62–1.66 m), so confidence alone can't tell them apart. A wide, low
/// window above a kitchen counter can match too, so this only marks the
/// window: [setAsideScreens] keeps it out of the plan until the user says it
/// is a window.
bool mayBeScreen(RoomOpening o) {
  if (o.type != 'window' || o.height <= 0) return false;
  final aspect = o.width / o.height;
  return o.height <= 1.4 &&
      aspect >= 1.5 &&
      aspect <= 2.3 &&
      o.sillHeight >= 0.6 &&
      o.sillHeight <= 2.2;
}

/// A TV-shaped window taken out of a scanned plan: [opening] was on wall [wall].
class SetAsideScreen {
  const SetAsideScreen(this.wall, this.opening);

  final int wall;
  final RoomOpening opening;
}

/// [plan] without its TV-shaped windows ([mayBeScreen]), and those windows.
///
/// The review used to only flag them, and the office TVs were still saved as
/// windows (re-scan 2026-12-11, room 1687f83a): now they start out of the plan
/// and the user puts a real one back with «Bu deraza» ([keepScreenAsWindow]).
/// Only RoomPlan's own windows: one drawn by hand on Android is what was meant,
/// so a non-LiDAR [plan] comes back as it is.
({RoomPlan plan, List<SetAsideScreen> screens}) setAsideScreens(RoomPlan plan) {
  if (plan.source != RoomSource.lidar) return (plan: plan, screens: const []);
  final screens = <SetAsideScreen>[];
  final walls = <RoomWall>[];
  for (var i = 0; i < plan.walls.length; i++) {
    final w = plan.walls[i];
    final keep = <RoomOpening>[];
    for (final o in w.openings) {
      if (mayBeScreen(o)) {
        screens.add(SetAsideScreen(i, o));
      } else {
        keep.add(o);
      }
    }
    walls.add(keep.length == w.openings.length
        ? w
        : RoomWall(w.a, w.b, w.lengthM, openings: List.unmodifiable(keep)));
  }
  if (screens.isEmpty) return (plan: plan, screens: const []);
  return (plan: _withWalls(plan, walls), screens: List.unmodifiable(screens));
}

/// [plan] with the set-aside [screen] back on its wall, as a window.
RoomPlan keepScreenAsWindow(RoomPlan plan, SetAsideScreen screen) {
  final walls = [
    for (var i = 0; i < plan.walls.length; i++)
      i == screen.wall
          ? RoomWall(plan.walls[i].a, plan.walls[i].b, plan.walls[i].lengthM,
              openings: List.unmodifiable([...plan.walls[i].openings, screen.opening]))
          : plan.walls[i],
  ];
  return _withWalls(plan, walls);
}

RoomPlan _withWalls(RoomPlan plan, List<RoomWall> walls) => RoomPlan(
      corners: plan.corners,
      walls: List.unmodifiable(walls),
      ceilingHeightM: plan.ceilingHeightM,
      source: plan.source,
      name: plan.name,
      roomType: plan.roomType,
      floorPolygon: plan.floorPolygon,
    );
