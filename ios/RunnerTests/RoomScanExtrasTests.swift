import RoomPlan
import XCTest

@testable import Runner

/// What the app adds to RoomPlan's own JSON (iOS 17+): the room kind per
/// section and each object's attributes. RoomPlan's types have no public
/// initialisers, so these cover the JSON step with plain values.
final class RoomScanExtrasTests: XCTestCase {

  private func object(_ data: Data) throws -> [String: Any] {
    try XCTUnwrap(JSONSerialization.jsonObject(with: data) as? [String: Any])
  }

  private let apple = """
    {"walls":[{"dimensions":[4,2.7,0.1]}],
     "objects":[{"identifier":"AAAA-1","category":{"table":{}}},
                {"identifier":"BBBB-2","category":{"sofa":{}}}]}
    """.data(using: .utf8)!

  func testAddsSectionsAtTheTop() throws {
    let out = try object(RoomScanExtras.augment(
      apple,
      sections: [RoomSectionInfo(label: "kitchen", center: [1, -0.4, 2], story: 0)],
      objectAttributes: []))
    let sections = try XCTUnwrap(out["roomSections"] as? [[String: Any]])
    XCTAssertEqual(sections.count, 1)
    XCTAssertEqual(sections[0]["label"] as? String, "kitchen")
    XCTAssertEqual((sections[0]["center"] as? [Double])?.count, 3)
    XCTAssertEqual((sections[0]["center"] as? [Double])?[2] ?? 0, 2, accuracy: 1e-6)
    XCTAssertEqual(sections[0]["story"] as? Int, 0)
    XCTAssertNotNil(out["walls"], "RoomPlan's own keys stay")
  }

  func testAttributesJoinTheirObjectByIdentifier() throws {
    let out = try object(RoomScanExtras.augment(
      apple, sections: [],
      objectAttributes: [ObjectAttributes(id: "aaaa-1", values: ["TableShapeType.circularElliptic", "TableType.coffee"]),
                         ObjectAttributes(id: "BBBB-2", values: ["SofaType.lShaped"])].reversed()))
    let objects = try XCTUnwrap(out["objects"] as? [[String: Any]])
    XCTAssertEqual(objects[0]["attributeValues"] as? [String],
                   ["TableShapeType.circularElliptic", "TableType.coffee"])
    XCTAssertEqual(objects[1]["attributeValues"] as? [String], ["SofaType.lShaped"])
    XCTAssertNotNil(objects[0]["category"])
  }

  func testWithoutIdentifiersObjectsJoinByPlace() throws {
    let plain = Data(#"{"objects":[{"category":"table"},{"category":"chair"}]}"#.utf8)
    let out = try object(RoomScanExtras.augment(
      plain, sections: [],
      objectAttributes: [ObjectAttributes(id: "x", values: ["TableType.dining"]),
                         ObjectAttributes(id: "y", values: [])]))
    let objects = try XCTUnwrap(out["objects"] as? [[String: Any]])
    XCTAssertEqual(objects[0]["attributeValues"] as? [String], ["TableType.dining"])
    XCTAssertNil(objects[1]["attributeValues"])
  }

  func testNothingToAddKeepsTheBytes() {
    XCTAssertEqual(RoomScanExtras.augment(apple, sections: [], objectAttributes: []), apple)
    XCTAssertEqual(
      RoomScanExtras.augment(apple, sections: [], objectAttributes: [ObjectAttributes(id: "AAAA-1", values: [])]),
      apple)
  }

  func testNotJsonKeepsTheBytes() {
    let junk = Data("nope".utf8)
    XCTAssertEqual(
      RoomScanExtras.augment(junk, sections: [RoomSectionInfo(label: "kitchen", center: [0, 0, 0], story: 0)],
                             objectAttributes: []),
      junk)
  }

  /// RoomPlan's real attribute enums (the simulator SDK has them).
  func testAttributeValueIsTypeDotCase() throws {
    guard #available(iOS 17.0, *) else { throw XCTSkip("RoomPlan attributes are iOS 17+") }
    let values: [any CapturedRoomAttribute] = [
      TableShapeType.circularElliptic, SofaType.lShaped, ChairType.swivel, StorageType.shelf, TableType.coffee,
    ]
    XCTAssertEqual(values.map { RoomScanExtras.attributeValue($0) }, [
      "TableShapeType.circularElliptic", "SofaType.lShaped", "ChairType.swivel", "StorageType.shelf",
      "TableType.coffee",
    ])
  }
}
