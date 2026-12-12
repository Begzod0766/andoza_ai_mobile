import 'package:tamir_uy_mobile_flutter/models/room_plan.dart';

/// [plan] with a room type. The scan review asks for a type before it saves
/// (2026-12-12), so a test that only cares about saving starts typed.
RoomPlan typedPlan(RoomPlan plan, [String roomType = 'mehmonxona']) => RoomPlan(
      corners: plan.corners,
      walls: plan.walls,
      ceilingHeightM: plan.ceilingHeightM,
      source: plan.source,
      name: plan.name,
      roomType: roomType,
      floorPolygon: plan.floorPolygon,
    );
