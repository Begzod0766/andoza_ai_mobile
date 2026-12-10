import XCTest
import simd

@testable import Runner

/// The wall-photo choice during a LiDAR scan. The ARKit side
/// (`WallFrameRecorder`) needs a real iPhone; these cover the decisions.
final class WallFrameSelectorTests: XCTestCase {

  // A 4 m × 2.7 m wall in the plane z = 0, centred at (0, 1.35, 0), facing +z.
  let wallA = LiveWall(
    id: UUID(), transform: WallFrameSelectorTests.wallTransform(centre: [0, 1.35, 0], yaw: 0),
    width: 4, height: 2.7)

  /// A wall whose local x runs along the world direction at [yaw] (radians
  /// about +y), its normal (local z) perpendicular to that.
  static func wallTransform(centre: SIMD3<Float>, yaw: Float) -> simd_float4x4 {
    let rot = simd_float4x4(simd_quatf(angle: yaw, axis: [0, 1, 0]))
    var m = rot
    m.columns.3 = SIMD4<Float>(centre.x, centre.y, centre.z, 1)
    return m
  }

  /// A camera at [position] looking at [target] (ARKit: lens along local -Z).
  static func camera(at position: SIMD3<Float>, lookingAt target: SIMD3<Float>) -> simd_float4x4 {
    let back = simd_normalize(position - target)  // +Z points away from the view
    var right = simd_cross([0, 1, 0], back)
    if simd_length(right) < 1e-4 { right = [1, 0, 0] }
    right = simd_normalize(right)
    let up = simd_cross(back, right)
    return simd_float4x4(columns: (
      SIMD4<Float>(right, 0), SIMD4<Float>(up, 0), SIMD4<Float>(back, 0), SIMD4<Float>(position, 1)))
  }

  func sample(_ t: TimeInterval, _ cam: simd_float4x4, tracking: Bool = true) -> FrameSample {
    FrameSample(time: t, camera: cam, trackingNormal: tracking)
  }

  /// Offers the same pose twice (the first only primes the motion check).
  @discardableResult
  func offerSteady(_ s: WallFrameSelector, _ cam: simd_float4x4, walls: [LiveWall], at t: TimeInterval)
    -> WallFrameSelector.Decision
  {
    s.offer(sample(t, cam), walls: walls)
    return s.offer(sample(t + 0.35, cam), walls: walls)
  }

  // MARK: - Geometry

  func testCentreRayHitsTheWallInFront() {
    let cam = Self.camera(at: [0, 1.4, 2], lookingAt: [0, 1.4, 0])
    let hit = WallFrameGeometry.centreHit(camera: cam, walls: [wallA])
    XCTAssertEqual(hit?.wallId, wallA.id)
    XCTAssertEqual(hit?.distance ?? 0, 2, accuracy: 1e-4)
    XCTAssertEqual(hit?.facing ?? 0, 1, accuracy: 1e-4)
    XCTAssertEqual(hit?.offCentre ?? 1, 0.05 / 1.35, accuracy: 1e-3)
  }

  func testRayPastTheWallEdgeOrBehindMisses() {
    // Looking along the wall's plane direction beyond its end.
    let past = Self.camera(at: [3, 1.4, 2], lookingAt: [3, 1.4, 0])
    XCTAssertNil(WallFrameGeometry.centreHit(camera: past, walls: [wallA]))
    let away = Self.camera(at: [0, 1.4, 2], lookingAt: [0, 1.4, 4])
    XCTAssertNil(WallFrameGeometry.centreHit(camera: away, walls: [wallA]))
  }

  func testNearestWallWins() {
    let far = LiveWall(id: UUID(), transform: Self.wallTransform(centre: [0, 1.35, -2], yaw: 0),
                       width: 4, height: 2.7)
    let cam = Self.camera(at: [0, 1.4, 2], lookingAt: [0, 1.4, -5])
    XCTAssertEqual(WallFrameGeometry.centreHit(camera: cam, walls: [far, wallA])?.wallId, wallA.id)
  }

  func testRotatedWallIsHit() {
    // A side wall at x = 2 running along z (yaw 90°: local x = world -z).
    let side = LiveWall(id: UUID(), transform: Self.wallTransform(centre: [2, 1.35, 1], yaw: .pi / 2),
                        width: 3, height: 2.7)
    let cam = Self.camera(at: [0, 1.4, 1], lookingAt: [2, 1.4, 1])
    let hit = WallFrameGeometry.centreHit(camera: cam, walls: [wallA, side])
    XCTAssertEqual(hit?.wallId, side.id)
    XCTAssertEqual(hit?.distance ?? 0, 2, accuracy: 1e-4)
  }

  // MARK: - Selection

  func testGoodFrameIsKept() {
    let s = WallFrameSelector()
    let cam = Self.camera(at: [0, 1.4, 2], lookingAt: [0, 1.4, 0])
    XCTAssertEqual(s.offer(sample(0, cam), walls: [wallA]), .skip, "first sample only primes motion")
    guard case let .keep(_, wallId, evicted) = s.offer(sample(0.35, cam), walls: [wallA]) else {
      return XCTFail("expected keep")
    }
    XCTAssertEqual(wallId, wallA.id)
    XCTAssertEqual(evicted, [])
  }

  func testTooCloseOrTooFarIsSkipped() {
    let near = Self.camera(at: [0, 1.4, 0.6], lookingAt: [0, 1.4, 0])
    XCTAssertEqual(offerSteady(WallFrameSelector(), near, walls: [wallA], at: 0), .skip)
    let far = Self.camera(at: [0, 1.4, 4.6], lookingAt: [0, 1.4, 0])
    XCTAssertEqual(offerSteady(WallFrameSelector(), far, walls: [wallA], at: 0), .skip)
  }

  func testObliqueViewIsSkipped() {
    // 2.5 m along the wall from 1.5 m away: about 59° off square.
    let cam = Self.camera(at: [-1.5, 1.4, 1.5], lookingAt: [1.0, 1.4, 0])
    XCTAssertEqual(offerSteady(WallFrameSelector(), cam, walls: [wallA], at: 0), .skip)
  }

  func testWallNearFrameEdgeIsSkipped() {
    // Centre ray hits 1.9 m from the middle of a 4 m wall (95 % to its edge).
    let cam = Self.camera(at: [1.9, 1.4, 2], lookingAt: [1.9, 1.4, 0])
    XCTAssertEqual(offerSteady(WallFrameSelector(), cam, walls: [wallA], at: 0), .skip)
  }

  func testFastTurnIsBlurAndSkipped() {
    let s = WallFrameSelector()
    let a = Self.camera(at: [0, 1.4, 2], lookingAt: [-1, 1.4, 0])
    let b = Self.camera(at: [0, 1.4, 2], lookingAt: [0.3, 1.4, 0])
    s.offer(sample(0, a), walls: [wallA])
    // ~35° in 0.2 s ≈ 3 rad/s.
    XCTAssertEqual(s.offer(sample(0.2, b), walls: [wallA]), .skip)
  }

  func testFastWalkIsSkipped() {
    let s = WallFrameSelector()
    s.offer(sample(0, Self.camera(at: [0, 1.4, 2.5], lookingAt: [0, 1.4, 0])), walls: [wallA])
    let moved = Self.camera(at: [0, 1.4, 2.0], lookingAt: [0, 1.4, -0.5])
    XCTAssertEqual(s.offer(sample(0.35, moved), walls: [wallA]), .skip)  // 1.4 m/s
  }

  func testLostTrackingOrLongGapIsSkipped() {
    let cam = Self.camera(at: [0, 1.4, 2], lookingAt: [0, 1.4, 0])
    let s = WallFrameSelector()
    s.offer(sample(0, cam), walls: [wallA])
    XCTAssertEqual(s.offer(sample(0.35, cam, tracking: false), walls: [wallA]), .skip)
    let g = WallFrameSelector()
    g.offer(sample(0, cam), walls: [wallA])
    XCTAssertEqual(g.offer(sample(5, cam), walls: [wallA]), .skip)
  }

  func testAtMostTwoPerWallAndBetterReplacesWorse() {
    let s = WallFrameSelector()
    // Two different spots, both oblique-ish (lower scores).
    let left = Self.camera(at: [-1.5, 1.4, 2.6], lookingAt: [-1.0, 1.4, 0])
    let right = Self.camera(at: [1.5, 1.4, 2.6], lookingAt: [1.0, 1.4, 0])
    guard case .keep = offerSteady(s, left, walls: [wallA], at: 0) else { return XCTFail() }
    guard case .keep = offerSteady(s, right, walls: [wallA], at: 10) else { return XCTFail() }
    XCTAssertEqual(s.kept[wallA.id]?.count, 2)

    // A square-on shot of the middle beats the worse of the two.
    let middle = Self.camera(at: [0, 1.4, 2], lookingAt: [0, 1.4, 0])
    guard case let .keep(_, _, evicted) = offerSteady(s, middle, walls: [wallA], at: 20) else {
      return XCTFail("expected the better shot to be kept")
    }
    XCTAssertEqual(evicted.count, 1)
    XCTAssertEqual(s.kept[wallA.id]?.count, 2)
  }

  func testSameSpotCompetesWithItsTwin() {
    let s = WallFrameSelector()
    let good = Self.camera(at: [0, 1.4, 2], lookingAt: [0, 1.4, 0])
    guard case .keep = offerSteady(s, good, walls: [wallA], at: 0) else { return XCTFail() }
    // A slightly worse shot of the same spot is not a second photo.
    let worse = Self.camera(at: [0.2, 1.4, 3.6], lookingAt: [0.1, 1.4, 0])
    XCTAssertEqual(offerSteady(s, worse, walls: [wallA], at: 10), .skip)
    XCTAssertEqual(s.kept[wallA.id]?.count, 1)
  }

  func testRemoveAndReset() {
    let s = WallFrameSelector()
    let cam = Self.camera(at: [0, 1.4, 2], lookingAt: [0, 1.4, 0])
    guard case let .keep(id, _, _) = offerSteady(s, cam, walls: [wallA], at: 0) else { return XCTFail() }
    s.remove(frameId: id)
    XCTAssertTrue(s.keptFrameIds.isEmpty)
    offerSteady(s, cam, walls: [wallA], at: 10)
    s.reset()
    XCTAssertTrue(s.kept.isEmpty)
    // After a reset the first sample primes motion again.
    XCTAssertEqual(s.offer(sample(20, cam), walls: [wallA]), .skip)
  }
}
