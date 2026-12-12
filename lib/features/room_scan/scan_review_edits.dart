import 'dart:convert';

import '../../models/room_plan.dart';
import '../../repositories/apartment_repository.dart';
import '../../utils/room_geometry_mapper.dart';

/// Keeping what the user fixed on the scan review screen.
///
/// `POST /rooms/{id}/room-scan` re-converts the raw RoomPlan JSON on the
/// server and OVERWRITES the room's geometry and ceiling with the result
/// (andoza_ai `upload_room_scan`). The JSON is RoomPlan's own, so a door the
/// user added on the review screen (a flush door RoomPlan missed, office scan
/// 2026-12-11), an edited or deleted opening, or a picked ceiling chip was
/// silently replaced by the scan's version. After the upload the reviewed
/// plan is written back with `PATCH /rooms/{id}`, only when something was
/// edited, so an untouched scan keeps the server's own conversion.

/// Whether [reviewed] differs from the [scanned] plan in what the server's
/// re-conversion would overwrite: the openings on each wall or the ceiling.
bool scanReviewEdited(RoomPlan scanned, RoomPlan reviewed) {
  if ((scanned.ceilingHeightM - reviewed.ceilingHeightM).abs() > 1e-6) return true;
  if (scanned.walls.length != reviewed.walls.length) return true;
  for (var i = 0; i < scanned.walls.length; i++) {
    final a = scanned.walls[i].openings;
    final b = reviewed.walls[i].openings;
    if (a.length != b.length) return true;
    for (var k = 0; k < a.length; k++) {
      if (!_sameOpening(a[k], b[k])) return true;
    }
  }
  return false;
}

bool _sameOpening(RoomOpening a, RoomOpening b) =>
    a.type == b.type &&
    _near(a.width, b.width) &&
    _near(a.height, b.height) &&
    _near(a.position, b.position) &&
    _near(a.sillHeight, b.sillHeight) &&
    a.doorKind == b.doorKind &&
    a.hinge == b.hinge &&
    a.swing == b.swing;

bool _near(double a, double b) => (a - b).abs() < 1e-6;

/// The `geometry` body for [plan]: the same polygon form the room was created
/// with and the server's scan conversion stores (vertices + walls `'0'..`),
/// as plain JSON.
Map<String, dynamic> scanReviewGeometry(RoomPlan plan) {
  final geometry = roomPlanToPolygonRoomCreate(plan).geometry;
  return (jsonDecode(jsonEncode(geometry.toJson())) as Map).cast<String, dynamic>();
}

/// Writes the reviewed [plan] back onto room [roomId] after the scan upload.
Future<void> restoreScanReviewEdits(
  ApartmentRepository repo,
  String roomId,
  RoomPlan plan,
) async {
  await repo.updateRoom(
    roomId,
    ceilingH: roomPlanToPolygonRoomCreate(plan).ceilingH,
    geometry: scanReviewGeometry(plan),
  );
}
