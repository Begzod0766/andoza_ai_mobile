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
/// `roomSections` at the top (what kind of room each part is) and
/// `attributeValues` on each object (e.g. `"TableShapeType.circularElliptic"`).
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
    return augment(data, sections: sections, objectAttributes: attributes)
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
                      objectAttributes: [ObjectAttributes]) -> Data {
    let anyAttributes = objectAttributes.contains { !$0.values.isEmpty }
    if sections.isEmpty && !anyAttributes { return data }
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
