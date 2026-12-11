import Foundation
import RoomPlan
import simd

/// One RoomPlan section as the app sends it: Apple's `Section.Label` raw
/// value, the centre in the scan's world frame, and the story.
struct RoomSectionInfo {
  let label: String
  let center: SIMD3<Float>
  let story: Int
}

/// One `CapturedRoom.Object`'s identifier and attribute values.
struct ObjectAttributes {
  let id: String
  let values: [String]
}

/// Adds the iOS 17 RoomPlan data the app uses to the JSON RoomPlan encodes:
/// `roomSections` at the top (what kind of room each part is),
/// `attributeValues` on each object (e.g. `"TableShapeType.circularElliptic"`)
/// and `floorPolygons` at the top (each floor's outline, world `[x, z]`
/// metres — the real shape of an L-shaped room's floor).
/// Apple's own keys are never changed, and on iOS 15–16 nothing is added, so
/// the backend and the Dart parser see the same JSON as before.
enum RoomScanExtras {

  /// [data] (RoomPlan's `JSONEncoder` output for [room]) with the extras.
  @available(iOS 16.0, *)
  static func augment(_ data: Data, room: CapturedRoom) -> Data {
    guard #available(iOS 17.0, *) else { return data }
    let sections = room.sections.map {
      RoomSectionInfo(label: $0.label.rawValue, center: $0.center, story: $0.story)
    }
    let attributes = room.objects.map {
      ObjectAttributes(id: $0.identifier.uuidString, values: $0.attributes.map { attributeValue($0) })
    }
    let floors = room.floors.map { worldFloorPolygon($0.polygonCorners, transform: $0.transform) }
    return augment(data, sections: sections, objectAttributes: attributes, floors: floors)
  }

  /// A floor's `polygonCorners` (local to its `transform`) on the world
  /// floor plane, `[x, z]` — the same mapping the walls get: world =
  /// transform × (corner, 1), then X and Z.
  static func worldFloorPolygon(_ corners: [SIMD3<Float>], transform: simd_float4x4) -> [SIMD2<Float>] {
    corners.map { c in
      let w = transform * SIMD4<Float>(c.x, c.y, c.z, 1)
      return SIMD2<Float>(w.x, w.z)
    }
  }

  /// `"<attribute type>.<case>"`, e.g. `"SofaType.lShaped"`: the case alone
  /// would not say which attribute it answers.
  @available(iOS 17.0, *)
  static func attributeValue(_ value: any CapturedRoomAttribute) -> String {
    "\(type(of: value)).\(value)"
  }

  /// The JSON step, testable without RoomPlan. [objectAttributes] follows
  /// `room.objects`; an encoded object is joined by its `identifier` (without
  /// case), or by its place in the list when it carries none. Bytes that are
  /// not a JSON object, or nothing to add, come back unchanged.
  static func augment(_ data: Data, sections: [RoomSectionInfo],
                      objectAttributes: [ObjectAttributes],
                      floors: [[SIMD2<Float>]] = []) -> Data {
    let anyAttributes = objectAttributes.contains { !$0.values.isEmpty }
    let outlines = floors.filter { $0.count >= 3 && $0.allSatisfy { $0.x.isFinite && $0.y.isFinite } }
    if sections.isEmpty && !anyAttributes && outlines.isEmpty { return data }
    guard var root = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any] else {
      return data
    }
    if !sections.isEmpty {
      root["roomSections"] = sections.map { s -> [String: Any] in
        ["label": s.label,
         "center": [Double(s.center.x), Double(s.center.y), Double(s.center.z)],
         "story": s.story]
      }
    }
    if !outlines.isEmpty {
      root["floorPolygons"] = outlines.map { poly in poly.map { [Double($0.x), Double($0.y)] } }
    }
    if anyAttributes, var objects = root["objects"] as? [[String: Any]] {
      let byId = Dictionary(objectAttributes.map { ($0.id.uppercased(), $0.values) },
                            uniquingKeysWith: { a, _ in a })
      for i in objects.indices {
        let values: [String]?
        if let id = objects[i]["identifier"] as? String {
          values = byId[id.uppercased()]
        } else {
          values = objects.count == objectAttributes.count ? objectAttributes[i].values : nil
        }
        if let values, !values.isEmpty { objects[i]["attributeValues"] = values }
      }
      root["objects"] = objects
    }
    return (try? JSONSerialization.data(withJSONObject: root)) ?? data
  }
}
