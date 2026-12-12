import XCTest
import simd
import UIKit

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
    let far = Self.camera(at: [0, 1.4, 5.3], lookingAt: [0, 1.4, 0])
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

  // MARK: - Relaxed limits (real scan 2026-12-10: only 3 walls got a photo)

  func testFortyDegreesOffSquareIsKept() {
    // From 2 m away, aimed 1.68 m along the wall: 40° off square.
    let cam = Self.camera(at: [-0.8, 1.4, 2], lookingAt: [0.878, 1.4, 0])
    guard case .keep = offerSteady(WallFrameSelector(), cam, walls: [wallA], at: 0) else {
      return XCTFail("40° off square should be kept")
    }
  }

  func testCloseAndFarWithinTheNewRangeAreKept() {
    let near = Self.camera(at: [0, 1.4, 0.8], lookingAt: [0, 1.4, 0])
    guard case .keep = offerSteady(WallFrameSelector(), near, walls: [wallA], at: 0) else {
      return XCTFail("0.8 m should be kept")
    }
    let far = Self.camera(at: [0, 1.4, 4.6], lookingAt: [0, 1.4, 0])
    guard case .keep = offerSteady(WallFrameSelector(), far, walls: [wallA], at: 0) else {
      return XCTFail("4.6 m should be kept")
    }
  }

  func testWallJustBehindAnotherIsAmbiguousAndSkipped() {
    // The Dart matcher drops a photo whose next wall along the ray is < 0.25 m
    // behind the first; such a photo must not count as the wall's colour here.
    let behind = LiveWall(id: UUID(), transform: Self.wallTransform(centre: [0, 1.35, -0.15], yaw: 0),
                          width: 4, height: 2.7)
    let cam = Self.camera(at: [0, 1.4, 2], lookingAt: [0, 1.4, 0])
    XCTAssertEqual(offerSteady(WallFrameSelector(), cam, walls: [wallA, behind], at: 0), .skip)
    let clear = LiveWall(id: UUID(), transform: Self.wallTransform(centre: [0, 1.35, -0.6], yaw: 0),
                         width: 4, height: 2.7)
    guard case .keep = offerSteady(WallFrameSelector(), cam, walls: [wallA, clear], at: 0) else {
      return XCTFail("a wall well behind is not ambiguous")
    }
  }

  // MARK: - Coverage of each wall (2026-12-12: a classroom scan missed the AC,
  // the projector and a mural because both photos showed the same part)

  // A 6 m × 2.7 m wall in the plane z = 0, centred at (0, 1.35, 0), facing +z.
  let longWall = LiveWall(
    id: UUID(), transform: WallFrameSelectorTests.wallTransform(centre: [0, 1.35, 0], yaw: 0),
    width: 6, height: 2.7)

  func testLongWallKeepsOnePhotoPerHalf() {
    let s = WallFrameSelector()
    // Two good shots of the left half, 1.2 m apart: both kept while the
    // right half has nothing.
    let left1 = Self.camera(at: [-1.2, 1.4, 2.6], lookingAt: [-1.2, 1.4, 0])
    let left2 = Self.camera(at: [-1.4, 1.4, 2.6], lookingAt: [-2.4, 1.4, 0])  // off square, nearer the end
    guard case .keep = offerSteady(s, left1, walls: [longWall], at: 0) else { return XCTFail() }
    guard case .keep = offerSteady(s, left2, walls: [longWall], at: 10) else { return XCTFail() }
    XCTAssertEqual(s.kept[longWall.id]?.count, 2)

    // A worse, oblique shot of the right half still wins a place: it shows
    // what neither left photo does.
    let right = Self.camera(at: [0.5, 1.4, 2.6], lookingAt: [2, 1.4, 0])
    guard case let .keep(_, _, evicted) = offerSteady(s, right, walls: [longWall], at: 20) else {
      return XCTFail("the right half should get a photo")
    }
    XCTAssertEqual(evicted.count, 1)
    let xs = (s.kept[longWall.id] ?? []).map(\.point.x).sorted()
    XCTAssertEqual(xs.count, 2)
    XCTAssertLessThan(xs[0], 0)
    XCTAssertGreaterThan(xs[1], 0)
    // The better left shot stayed.
    XCTAssertEqual(xs[0], -1.2, accuracy: 0.05)
  }

  func testOnALongWallABetterShotReplacesOnlyItsOwnHalf() {
    let s = WallFrameSelector()
    let left = Self.camera(at: [-1.5, 1.4, 2.6], lookingAt: [-1.5, 1.4, 0])
    let right = Self.camera(at: [0.5, 1.4, 2.6], lookingAt: [2, 1.4, 0])
    offerSteady(s, left, walls: [longWall], at: 0)
    offerSteady(s, right, walls: [longWall], at: 10)
    let leftId = s.kept[longWall.id]?.first { $0.point.x < 0 }?.frameId
    let rightId = s.kept[longWall.id]?.first { $0.point.x > 0 }?.frameId
    XCTAssertNotNil(leftId)
    XCTAssertNotNil(rightId)

    // A square-on shot of the right half: it replaces the right photo, even
    // if the left one scores lower.
    let betterRight = Self.camera(at: [1.5, 1.4, 2.6], lookingAt: [1.5, 1.4, 0])
    guard case let .keep(_, _, evicted) = offerSteady(s, betterRight, walls: [longWall], at: 20) else {
      return XCTFail()
    }
    XCTAssertEqual(evicted, [rightId!])
    XCTAssertTrue(s.kept[longWall.id]?.contains { $0.frameId == leftId } ?? false)
  }

  func testOnAShortWallAFarApartPairBeatsANearDuplicate() {
    // 4 m wall (≤ 4 m keeps the best two): the two kept photos stay apart.
    let s = WallFrameSelector()
    let a = Self.camera(at: [-1, 1.4, 2], lookingAt: [-1, 1.4, 0])
    let b = Self.camera(at: [-0.7, 1.4, 2.1], lookingAt: [-0.7, 1.4, 0])  // 0.3 m from a
    offerSteady(s, a, walls: [wallA], at: 0)
    offerSteady(s, b, walls: [wallA], at: 10)
    XCTAssertEqual(s.kept[wallA.id]?.count, 1, "0.3 m apart is the same spot")
    let c = Self.camera(at: [1.2, 1.4, 2.2], lookingAt: [1, 1.4, 0])
    guard case .keep = offerSteady(s, c, walls: [wallA], at: 20) else { return XCTFail() }
    XCTAssertEqual(s.kept[wallA.id]?.count, 2)
  }

  func testFloorToCeilingViewBeatsACloserCrop() {
    let s = WallFrameSelector()
    // 1.5 m away the 2.7 m wall does not fit: ceiling line and floor cut off.
    let close = Self.camera(at: [0, 1.4, 1.5], lookingAt: [0, 1.4, 0])
    // 2.9 m away it fits from floor to ceiling.
    let whole = Self.camera(at: [0.1, 1.4, 2.9], lookingAt: [0.1, 1.4, 0])
    guard case let .keep(closeId, _, _) = offerSteady(s, close, walls: [wallA], at: 0) else {
      return XCTFail()
    }
    guard case let .keep(_, _, evicted) = offerSteady(s, whole, walls: [wallA], at: 10) else {
      return XCTFail("the whole-height view should replace the crop of the same spot")
    }
    XCTAssertEqual(evicted, [closeId])
  }

  func testVerticalReachSeesTheCeilingLineFromFarEnough() {
    let far = Self.camera(at: [0, 1.4, 2.9], lookingAt: [0, 1.4, 0])
    let near = Self.camera(at: [0, 1.4, 1.5], lookingAt: [0, 1.4, 0])
    let hf: Float = 0.55
    let fFar = WallFrameGeometry.heightFit(camera: far, wall: wallA, halfFov: hf)
    let fNear = WallFrameGeometry.heightFit(camera: near, wall: wallA, halfFov: hf)
    XCTAssertEqual(fFar, 1, accuracy: 1e-4)
    XCTAssertLessThan(fNear, 0.8)
    // Tilted up a little toward the ceiling line, the near shot shows it.
    let tilted = Self.camera(at: [0, 1.4, 1.5], lookingAt: [0, 1.75, 0])
    XCTAssertGreaterThan(WallFrameGeometry.heightFit(camera: tilted, wall: wallA, halfFov: hf), fNear)
    // A wider lens (from the camera intrinsics) fits more.
    XCTAssertGreaterThan(WallFrameGeometry.heightFit(camera: near, wall: wallA, halfFov: 0.8), fNear)
  }

  func testATallWallWithNoWholeViewStillGetsItsBestPhoto() {
    // The owner's 4.4 m office: no shot fits floor to ceiling, keep one anyway.
    let tall = LiveWall(id: UUID(), transform: Self.wallTransform(centre: [0, 2.2, 0], yaw: 0),
                        width: 4, height: 4.4)
    let cam = Self.camera(at: [0, 1.4, 2], lookingAt: [0, 1.6, 0])
    guard case .keep = offerSteady(WallFrameSelector(), cam, walls: [tall], at: 0) else {
      return XCTFail("a wall with no whole view still gets a photo")
    }
  }

  func testAWallUnderHalfAMetreGetsNoPhoto() {
    // The backend drops walls under 0.5 m (andoza_ai#546).
    let stub = LiveWall(id: UUID(), transform: Self.wallTransform(centre: [0, 1.35, 0], yaw: 0),
                        width: 0.4, height: 2.7)
    let cam = Self.camera(at: [0, 1.4, 1.5], lookingAt: [0, 1.4, 0])
    XCTAssertEqual(offerSteady(WallFrameSelector(), cam, walls: [stub], at: 0), .skip)
  }

  // MARK: - Coverage

  func wall(width: Float, at centre: SIMD3<Float> = [0, 1.35, 0], yaw: Float = 0) -> LiveWall {
    LiveWall(id: UUID(), transform: Self.wallTransform(centre: centre, yaw: yaw), width: width, height: 2.7)
  }

  func testCoverageCountsOnlyWallsWorthAPhoto() {
    let long = wall(width: 4), mid = wall(width: 3), riser = wall(width: 0.5), short = wall(width: 2)
    let cov = WallCoverage(walls: [long, mid, riser, short], keptWallIds: [long.id, riser.id])
    XCTAssertEqual(cov.total, 3, "a riser under 0.8 m is not counted")
    XCTAssertEqual(cov.covered, 1)
    XCTAssertEqual(cov.missing.map(\.id), [mid.id, short.id])
    XCTAssertFalse(cov.isComplete)
    XCTAssertTrue(WallCoverage(walls: [riser], keptWallIds: []).isComplete, "nothing to photograph")
  }

  func testSelectorCoverageFollowsKeptPhotos() {
    let s = WallFrameSelector()
    let other = wall(width: 3, at: [2, 1.35, 1.5], yaw: .pi / 2)
    XCTAssertEqual(s.coverage(walls: [wallA, other]).covered, 0)
    offerSteady(s, Self.camera(at: [0, 1.4, 2], lookingAt: [0, 1.4, 0]), walls: [wallA, other], at: 0)
    let cov = s.coverage(walls: [wallA, other])
    XCTAssertEqual(cov.covered, 1)
    XCTAssertEqual(cov.total, 2)
    XCTAssertEqual(cov.missing.map(\.id), [other.id])
  }

  // MARK: - Turn hint

  func testTurnHintPointsToTheWall() {
    let cam = Self.camera(at: [0, 1.4, 0], lookingAt: [0, 1.4, -2])  // facing -z
    XCTAssertEqual(WallFrameGeometry.turnHint(camera: cam, toward: [0, 1.35, -3]), .ahead)
    XCTAssertEqual(WallFrameGeometry.turnHint(camera: cam, toward: [3, 1.35, -1]), .right)
    XCTAssertEqual(WallFrameGeometry.turnHint(camera: cam, toward: [-3, 1.35, -1]), .left)
    XCTAssertEqual(WallFrameGeometry.turnHint(camera: cam, toward: [0.5, 1.35, 3]), .behind)
  }

  func testGuideChoosesTheMissingWallClosestToTheView() {
    let cam = Self.camera(at: [0, 1.4, 1.5], lookingAt: [0, 1.4, 0])  // facing the front wall
    let right = wall(width: 3, at: [2, 1.35, 1.5], yaw: .pi / 2)
    let back = wall(width: 4, at: [0, 1.35, 3], yaw: .pi)
    let guide = WallFrameGeometry.guide(camera: cam, missing: [back, right])
    XCTAssertEqual(guide?.wallId, right.id)
    XCTAssertEqual(guide?.hint, .right)
    XCTAssertNil(WallFrameGeometry.guide(camera: cam, missing: []))
  }

  // MARK: - Effect of the relaxed limits

  /// A walk around a 5 × 4 m room with a 1.2 m jog, about 1 m from the walls,
  /// the phone swinging between 25° and 65° off the walking direction toward
  /// the wall (how people sweep a wall with RoomPlan). Not a real scan: it shows
  /// the direction of the change, the owner's iPhone test gives the number.
  func testRelaxedLimitsCoverMoreWallsOnADiagonalSweep() {
    // Corners of an L-ish room (counter-clockwise seen from above), y = floor.
    let corners: [SIMD2<Float>] = [[0, 0], [5, 0], [5, 2.8], [3.8, 2.8], [3.8, 4], [0, 4]]
    var walls: [LiveWall] = []
    for i in 0..<corners.count {
      let a = corners[i], b = corners[(i + 1) % corners.count]
      let mid = (a + b) / 2
      let len = simd_length(b - a)
      let dir = (b - a) / len
      // local x along the wall; yaw so that rotating +x gives dir.
      let yaw = atan2(-dir.y, dir.x)
      walls.append(LiveWall(id: UUID(), transform: Self.wallTransform(centre: [mid.x, 1.35, mid.y], yaw: yaw),
                            width: len, height: 2.7))
    }
    // The walking path, 1 m inside the walls.
    let path: [SIMD2<Float>] = [[1, 1], [4, 1], [4, 1.8], [2.8, 1.8], [2.8, 3], [1, 3]]
    func run(_ config: WallFrameSelector.Config) -> Int {
      let s = WallFrameSelector(config: config)
      var t: TimeInterval = 0
      for i in 0..<path.count {
        let a = path[i], b = path[(i + 1) % path.count]
        let len = simd_length(b - a)
        let dir = (b - a) / len
        // The wall is on the walker's right (path is counter-clockwise in x/z
        // with z down the page, so the outside is to the right of travel).
        let steps = Int(len / (0.3 * 0.35))
        for k in 0...steps {
          let p = a + dir * (Float(k) / Float(max(steps, 1))) * len
          let swing = (25 + 20 * (1 + sin(Float(t) * 1.2))) * .pi / 180
          let c = cos(-swing), sn = sin(-swing)
          let look = SIMD2<Float>(dir.x * c - dir.y * sn, dir.x * sn + dir.y * c)
          let cam = Self.camera(at: [p.x, 1.4, p.y], lookingAt: [p.x + look.x, 1.3, p.y + look.y])
          s.offer(sample(t, cam), walls: walls)
          t += 0.35
        }
      }
      return s.coverage(walls: walls).covered
    }
    var old = WallFrameSelector.Config()
    old.minFacing = 0.82
    old.minDistance = 1.0
    old.maxDistance = 4.0
    let before = run(old)
    let after = run(WallFrameSelector.Config())
    print("wall coverage on the synthetic sweep: before \(before)/\(walls.count), after \(after)/\(walls.count)")
    XCTAssertGreaterThan(after, before)  // 4/6 → 5/6 when written
  }
}

/// The floor and ceiling photos (2026-12-11: the owner's carpet was read as «tile» from wall
/// photos, and the ceiling was never photographed at all).
final class SurfaceFrameSelectorTests: XCTestCase {
  typealias W = WallFrameSelectorTests

  /// A 4 × 3 m room, 2.7 m high, floor at y = 0: walls on z = 0, x = 2, z = 3, x = -2.
  let room: [LiveWall] = [
    LiveWall(id: UUID(), transform: W.wallTransform(centre: [0, 1.35, 0], yaw: 0), width: 4, height: 2.7),
    LiveWall(id: UUID(), transform: W.wallTransform(centre: [2, 1.35, 1.5], yaw: .pi / 2), width: 3, height: 2.7),
    LiveWall(id: UUID(), transform: W.wallTransform(centre: [0, 1.35, 3], yaw: .pi), width: 4, height: 2.7),
    LiveWall(id: UUID(), transform: W.wallTransform(centre: [-2, 1.35, 1.5], yaw: -.pi / 2), width: 3, height: 2.7),
  ]

  @discardableResult
  func offerSteady(_ s: SurfaceFrameSelector, _ cam: simd_float4x4, at t: TimeInterval, walls: [LiveWall]? = nil)
    -> SurfaceFrameSelector.Decision
  {
    s.offer(FrameSample(time: t, camera: cam, trackingNormal: true), walls: walls ?? room)
    return s.offer(FrameSample(time: t + 0.35, camera: cam, trackingNormal: true), walls: walls ?? room)
  }

  func kind(_ d: SurfaceFrameSelector.Decision) -> SurfaceKind? {
    if case let .keep(_, kind, _) = d { return kind }
    return nil
  }

  func testRoomBoundsFromTheWalls() {
    let b = SurfaceGeometry.bounds(walls: room)
    XCTAssertEqual(b?.floorY ?? 9, 0, accuracy: 1e-4)
    XCTAssertEqual(b?.ceilingY ?? 0, 2.7, accuracy: 1e-4)
    XCTAssertEqual(b?.minX ?? 9, -2, accuracy: 1e-4)
    XCTAssertEqual(b?.maxX ?? 0, 2, accuracy: 1e-4)
    XCTAssertEqual(b?.minZ ?? 9, 0, accuracy: 1e-4)
    XCTAssertEqual(b?.maxZ ?? 0, 3, accuracy: 1e-4)
    XCTAssertNil(SurfaceGeometry.bounds(walls: []))
  }

  func testLookingDownKeepsAFloorPhoto() {
    let s = SurfaceFrameSelector()
    let cam = W.camera(at: [0, 1.4, 1.5], lookingAt: [0.2, 0, 1.0])
    XCTAssertEqual(kind(offerSteady(s, cam, at: 0)), .floor)
    XCTAssertEqual(s.keptFrameIds.count, 1)
  }

  func testLookingUpKeepsACeilingPhoto() {
    let s = SurfaceFrameSelector()
    let cam = W.camera(at: [0, 1.4, 1.5], lookingAt: [0.3, 2.7, 1.2])
    XCTAssertEqual(kind(offerSteady(s, cam, at: 0)), .ceiling)
  }

  func testAWallPhotoAngleIsNeverAFloorPhoto() {
    // 45° down at a wall: the hit is at the wall's foot (inside the 0.3 m margin), not floor.
    let s = SurfaceFrameSelector()
    let cam = W.camera(at: [0, 1.4, 1.5], lookingAt: [0, 0, 0.1])
    XCTAssertNil(kind(offerSteady(s, cam, at: 0)))
    let level = W.camera(at: [0, 1.4, 1.5], lookingAt: [0, 1.4, 0])
    XCTAssertNil(kind(offerSteady(s, level, at: 2)))
  }

  func testAHitOutsideTheRoomOrNearAWallIsSkipped() {
    let s = SurfaceFrameSelector()
    // Steeply down, but the hit is past the front wall (z < 0).
    let out = W.camera(at: [0, 1.4, 0.3], lookingAt: [0, 0, -0.6])
    XCTAssertNil(kind(offerSteady(s, out, at: 0)))
    // Right at the foot of a wall: the photo is mostly wall.
    let foot = W.camera(at: [1.5, 1.4, 1.5], lookingAt: [1.95, 0, 1.5])
    XCTAssertNil(kind(offerSteady(s, foot, at: 2)))
  }

  func testFastMotionOrLostTrackingIsSkipped() {
    let s = SurfaceFrameSelector()
    let a = W.camera(at: [0, 1.4, 1.5], lookingAt: [0.2, 0, 1.0])
    let b = W.camera(at: [0, 1.4, 1.5], lookingAt: [-1.5, 0, 2.5])
    s.offer(FrameSample(time: 0, camera: a, trackingNormal: true), walls: room)
    XCTAssertNil(kind(s.offer(FrameSample(time: 0.35, camera: b, trackingNormal: true), walls: room)))
    s.offer(FrameSample(time: 1, camera: a, trackingNormal: true), walls: room)
    XCTAssertNil(kind(s.offer(FrameSample(time: 1.35, camera: a, trackingNormal: false), walls: room)))
  }

  func testTwoPerKindFarApartAndABetterOneReplacesTheWorst() {
    let s = SurfaceFrameSelector()
    let p: SIMD3<Float> = [0, 1.4, 1.5]
    // Two floor spots more than 1 m apart.
    XCTAssertEqual(kind(offerSteady(s, W.camera(at: p, lookingAt: [-1, 0, 1.0]), at: 0)), .floor)
    XCTAssertEqual(kind(offerSteady(s, W.camera(at: p, lookingAt: [1, 0, 1.0]), at: 2)), .floor)
    // A third spot near the first, steeper (better): replaces that one.
    let better = W.camera(at: [-0.9, 1.4, 1.1], lookingAt: [-0.95, 0, 1.05])
    guard case let .keep(_, k, evicted) = offerSteady(s, better, at: 4) else { return XCTFail("not kept") }
    XCTAssertEqual(k, .floor)
    XCTAssertEqual(evicted.count, 1)
    XCTAssertEqual(s.kept[.floor]?.count, 2)
    // Ceiling photos are counted apart.
    XCTAssertEqual(kind(offerSteady(s, W.camera(at: p, lookingAt: [0, 2.7, 1.3]), at: 6)), .ceiling)
    XCTAssertEqual(s.keptFrameIds.count, 3)
  }

  func testRemoveAndReset() {
    let s = SurfaceFrameSelector()
    guard case let .keep(id, _, _) = offerSteady(s, W.camera(at: [0, 1.4, 1.5], lookingAt: [0.2, 0, 1.0]), at: 0)
    else { return XCTFail("not kept") }
    XCTAssertEqual(s.kind(of: id), .floor)
    s.remove(frameId: id)
    XCTAssertTrue(s.keptFrameIds.isEmpty)
    offerSteady(s, W.camera(at: [0, 1.4, 1.5], lookingAt: [0.2, 0, 1.0]), at: 2)
    s.reset()
    XCTAssertTrue(s.keptFrameIds.isEmpty)
  }

  func testNoWallsYetNoPhoto() {
    let s = SurfaceFrameSelector()
    XCTAssertNil(kind(offerSteady(s, W.camera(at: [0, 1.4, 1.5], lookingAt: [0.2, 0, 1.0]), at: 0, walls: [])))
  }

  // Office re-scan 2026-12-11: «Polga 2 soniya qarating» never finished. Standing and looking
  // at the floor 1.5 m ahead is ~43° down; the old 50° limit took no floor photo at all.
  func testANaturalLookAtTheFloorIsKept() {
    let s = SurfaceFrameSelector()
    let cam = W.camera(at: [0, 1.4, 2.6], lookingAt: [0, 0, 1.1])  // ~43° down
    XCTAssertEqual(kind(offerSteady(s, cam, at: 0)), .floor)
  }

  func testAWallBeforeTheFloorPointMakesItAWallPhoto() {
    // An L-shaped room: a jog wall at z = 1.5 (x -2…0) stands between the camera and a floor
    // point that is inside the room's box. The picture is of the jog, not the floor.
    let jog = LiveWall(id: UUID(), transform: W.wallTransform(centre: [-1, 1.35, 1.5], yaw: 0),
                       width: 2, height: 2.7)
    let s = SurfaceFrameSelector()
    let cam = W.camera(at: [-1, 1.4, 2.6], lookingAt: [-1, 0, 1.1])  // ~43° down
    XCTAssertNil(kind(offerSteady(s, cam, at: 0, walls: room + [jog])))
    // Without the jog the same look is a floor photo.
    XCTAssertEqual(kind(offerSteady(SurfaceFrameSelector(), cam, at: 2)), .floor)
  }

  func testForceKeepTakesTheFrameAsAPhotoOfThatKind() {
    let s = SurfaceFrameSelector()
    let id = UUID()
    let cam = W.camera(at: [0, 1.4, 1.5], lookingAt: [0.2, 0, 1.0])
    XCTAssertEqual(s.forceKeep(frameId: id, kind: .floor, camera: cam), [])
    XCTAssertEqual(s.kind(of: id), .floor)
    XCTAssertEqual(s.kept[.floor]?.count, 1)
  }

  func testHighCeilingOfTheOwnersOffice() {
    // 4.39 m ceiling, 11 × 5.5 m room: a ceiling photo from 1.4 m is ~3 m away.
    let walls = [
      LiveWall(id: UUID(), transform: W.wallTransform(centre: [0, 2.195, 0], yaw: 0), width: 11, height: 4.39),
      LiveWall(id: UUID(), transform: W.wallTransform(centre: [0, 2.195, 5.5], yaw: .pi), width: 11, height: 4.39),
      LiveWall(id: UUID(), transform: W.wallTransform(centre: [5.5, 2.195, 2.75], yaw: .pi / 2), width: 5.5, height: 4.39),
      LiveWall(id: UUID(), transform: W.wallTransform(centre: [-5.5, 2.195, 2.75], yaw: -.pi / 2), width: 5.5, height: 4.39),
    ]
    let s = SurfaceFrameSelector()
    let cam = W.camera(at: [0, 1.4, 2.75], lookingAt: [0.5, 4.39, 2.0])
    XCTAssertEqual(kind(offerSteady(s, cam, at: 0, walls: walls)), .ceiling)
    // ~41° up (the old 50° limit refused it): the ceiling is ~4.5 m along the ray.
    let shallow = W.camera(at: [0, 1.4, 2.75], lookingAt: [3.4, 4.39, 2.75])
    XCTAssertEqual(kind(offerSteady(SurfaceFrameSelector(), shallow, at: 2, walls: walls)), .ceiling)
  }
}

/// The guided floor/ceiling step: hold the phone toward the surface for 2 s
/// and the photo is taken, whatever the room box says (2026-12-11).
final class SurfaceHoldTests: XCTestCase {
  typealias W = WallFrameSelectorTests
  let down = W.camera(at: [0, 1.4, 1.5], lookingAt: [0.3, 0, 0.6])  // ~55° down
  let up = W.camera(at: [0, 1.4, 1.5], lookingAt: [0.3, 2.7, 0.6])
  let level = W.camera(at: [0, 1.4, 1.5], lookingAt: [0, 1.4, 0])

  func hold(_ h: inout SurfaceHold, _ cam: simd_float4x4, from t0: TimeInterval, to t1: TimeInterval,
            want: SurfaceKind) -> Bool {
    var done = false
    var t = t0
    while t <= t1 + 1e-6 {
      done = h.offer(FrameSample(time: t, camera: cam, trackingNormal: true), want: want)
      t += 0.35
    }
    return done
  }

  func testTwoSecondsTowardTheFloorCompletesWithProgress() {
    var h = SurfaceHold()
    XCTAssertFalse(hold(&h, down, from: 0, to: 1.05, want: .floor))
    XCTAssertEqual(h.progress, 0.525, accuracy: 0.01)
    XCTAssertTrue(hold(&h, down, from: 1.4, to: 2.1, want: .floor))
    XCTAssertEqual(h.progress, 1)
  }

  func testLookingAwayStartsOver() {
    var h = SurfaceHold()
    _ = hold(&h, down, from: 0, to: 1.4, want: .floor)
    XCTAssertFalse(h.offer(FrameSample(time: 1.75, camera: level, trackingNormal: true), want: .floor))
    XCTAssertEqual(h.progress, 0)
    XCTAssertFalse(hold(&h, down, from: 2.1, to: 3.5, want: .floor))
  }

  func testTheOtherSurfaceDoesNotCount() {
    var h = SurfaceHold()
    XCTAssertFalse(hold(&h, up, from: 0, to: 3, want: .floor))
    XCTAssertEqual(h.progress, 0)
    XCTAssertTrue(hold(&h, up, from: 4, to: 6.1, want: .ceiling))
  }

  func testShakingIsNotHolding() {
    var h = SurfaceHold()
    let other = W.camera(at: [0, 1.4, 1.5], lookingAt: [-1.2, 0, 1.4])
    var t: TimeInterval = 0
    for i in 0..<10 {
      _ = h.offer(FrameSample(time: t, camera: i % 2 == 0 ? down : other, trackingNormal: true), want: .floor)
      t += 0.35
    }
    XCTAssertLessThan(h.progress, 0.2)
  }

  func testLimitedTrackingStillCounts() {
    // A plain floor can drop ARKit to limited tracking; the picture is still fine.
    var h = SurfaceHold()
    var done = false
    for i in 0...6 {
      done = h.offer(FrameSample(time: Double(i) * 0.35, camera: down, trackingNormal: false), want: .floor)
    }
    XCTAssertTrue(done)
  }
}

/// The end-of-room guide's order: walls without a photo, then the floor, then
/// the ceiling (2026-12-11: a scan came back with no floor or ceiling photo,
/// because nothing asked the user to look 50° down or up).
final class ScanGuideStepTests: XCTestCase {
  let wall = LiveWall(id: UUID(), transform: matrix_identity_float4x4, width: 4, height: 2.7)

  func coverage(done: Bool) -> WallCoverage {
    WallCoverage(walls: [wall], keptWallIds: done ? [wall.id] : [])
  }

  func testWallsComeFirst() {
    XCTAssertEqual(ScanGuideStep.next(walls: coverage(done: false), floorPhotos: 0, ceilingPhotos: 0), .walls)
  }

  func testThenTheFloorThenTheCeiling() {
    XCTAssertEqual(ScanGuideStep.next(walls: coverage(done: true), floorPhotos: 0, ceilingPhotos: 0), .floor)
    XCTAssertEqual(ScanGuideStep.next(walls: coverage(done: true), floorPhotos: 1, ceilingPhotos: 0), .ceiling)
  }

  func testDoneWhenEverythingHasAPhoto() {
    XCTAssertNil(ScanGuideStep.next(walls: coverage(done: true), floorPhotos: 1, ceilingPhotos: 2))
  }

  func testNoWallsYetMeansNothingToGuide() {
    // Without walls there is no room box, so no floor or ceiling photo can be taken.
    let empty = WallCoverage(walls: [], keptWallIds: [])
    XCTAssertNil(ScanGuideStep.next(walls: empty, floorPhotos: 0, ceilingPhotos: 0))
  }
}

/// Window-aware wall photos: a photo aimed at a window is backlit and its
/// wall reads too dark (prod classroom 28b77c10, 2026-12-12: a yellow wall
/// with a 3.94 × 1.81 m window came back black).
final class WindowAwareFrameTests: XCTestCase {
  typealias T = WallFrameSelectorTests

  /// The classroom's wall 4: 4.9 m × 3 m on z = 0 facing +z, floor at y = 0,
  /// a 3.94 × 1.81 m window centred on it with its sill at 0.93 m.
  let classroomWall: LiveWall = {
    let wall = LiveWall(id: UUID(), transform: T.wallTransform(centre: [0, 1.5, 0], yaw: 0),
                        width: 4.9, height: 3)
    let window = LiveOpening(transform: T.wallTransform(centre: [0, 0.93 + 1.81 / 2, 0.02], yaw: 0),
                             width: 3.94, height: 1.81, parentId: nil)
    return WallFrameGeometry.attachWindows([wall], windows: [window])[0]
  }()

  /// A phone held upright: the camera's local x (the sensor's long side) is
  /// the picture's vertical, as on a real iPhone in portrait.
  static func portrait(at position: SIMD3<Float>, lookingAt target: SIMD3<Float>) -> simd_float4x4 {
    let m = T.camera(at: position, lookingAt: target)
    return simd_float4x4(columns: (m.columns.1, -m.columns.0, m.columns.2, m.columns.3))
  }

  func steady(_ s: WallFrameSelector, _ cam: simd_float4x4, walls: [LiveWall], at t: TimeInterval,
              blown: Float? = nil) -> WallFrameSelector.Decision {
    s.offer(FrameSample(time: t, camera: cam, trackingNormal: true, blownShare: blown), walls: walls)
    return s.offer(FrameSample(time: t + 0.35, camera: cam, trackingNormal: true, blownShare: blown),
                   walls: walls)
  }

  // MARK: - Windows in wall space

  func testAWindowIsPlacedOnItsWallInWallSpace() {
    let rects = classroomWall.windows
    XCTAssertEqual(rects.count, 1)
    XCTAssertEqual(rects[0].minX, -1.97, accuracy: 1e-3)
    XCTAssertEqual(rects[0].maxX, 1.97, accuracy: 1e-3)
    // Wall centre at 1.5 m: the sill (0.93) is 0.57 below it, the top 1.24 above.
    XCTAssertEqual(rects[0].minY, -0.57, accuracy: 1e-3)
    XCTAssertEqual(rects[0].maxY, 1.24, accuracy: 1e-3)
  }

  func testAWindowOnAnotherWallOrAnotherParentIsNotAttached() {
    let side = LiveWall(id: UUID(), transform: T.wallTransform(centre: [2.45, 1.5, 2], yaw: .pi / 2),
                        width: 4, height: 3)
    let front = LiveWall(id: UUID(), transform: T.wallTransform(centre: [0, 1.5, 0], yaw: 0),
                         width: 4.9, height: 3)
    let window = LiveOpening(transform: T.wallTransform(centre: [0, 1.8, 0], yaw: 0),
                             width: 1, height: 1, parentId: nil)
    let out = WallFrameGeometry.attachWindows([front, side], windows: [window])
    XCTAssertEqual(out[0].windows.count, 1)
    XCTAssertEqual(out[1].windows.count, 0)
    // RoomPlan (iOS 17) names the parent wall: that wins over the geometry.
    let other = LiveOpening(transform: window.transform, width: 1, height: 1, parentId: side.id)
    let named = WallFrameGeometry.attachWindows([front, side], windows: [other])
    XCTAssertEqual(named[0].windows.count, 0)
    XCTAssertEqual(named[1].windows.count, 1)
  }

  func testWindowShareOfAView() {
    let hf: Float = 0.58
    let atWindow = Self.portrait(at: [-1.2, 1.4, 2.5], lookingAt: [-1.2, 1.8, 0])
    let under = Self.portrait(at: [-1.9, 1.4, 1.4], lookingAt: [-1.9, 0.8, 0])
    let shareWindow = WallFrameGeometry.windowShare(camera: atWindow, wall: classroomWall, verticalHalfFov: hf)
    let shareUnder = WallFrameGeometry.windowShare(camera: under, wall: classroomWall, verticalHalfFov: hf)
    XCTAssertGreaterThan(shareWindow, 0.5)
    XCTAssertLessThan(shareUnder, 0.45)
    XCTAssertLessThan(shareUnder, shareWindow)
    XCTAssertTrue(WallFrameGeometry.inWindow(classroomWall, [-1.2, 1.8, 0]))
    XCTAssertFalse(WallFrameGeometry.inWindow(classroomWall, [-1.2, 0.5, 0]))
    // No window, no share.
    let plain = LiveWall(id: UUID(), transform: classroomWall.transform, width: 4.9, height: 3)
    XCTAssertEqual(WallFrameGeometry.windowShare(camera: atWindow, wall: plain, verticalHalfFov: hf), 0)
  }

  // MARK: - Choice

  func testOnTheClassroomWallTheSolidWallUnderTheWindowWinsEachHalf() {
    let s = WallFrameSelector()
    // The shots the prod scan kept: square on, aimed at the glass, one per half.
    let leftWindow = Self.portrait(at: [-1.2, 1.4, 2.5], lookingAt: [-1.2, 1.8, 0])
    let rightWindow = Self.portrait(at: [1.2, 1.4, 2.5], lookingAt: [1.2, 1.8, 0])
    XCTAssertNotEqual(steady(s, leftWindow, walls: [classroomWall], at: 0), .skip)
    XCTAssertNotEqual(steady(s, rightWindow, walls: [classroomWall], at: 10), .skip)
    // Closer, aimed at the solid wall under the sill, near the ends: the
    // picture still shows some glass, but less, and not in its centre.
    let leftUnder = Self.portrait(at: [-1.9, 1.4, 1.4], lookingAt: [-1.9, 0.8, 0])
    let rightUnder = Self.portrait(at: [1.9, 1.4, 1.4], lookingAt: [1.9, 0.8, 0])
    guard case .keep = steady(s, leftUnder, walls: [classroomWall], at: 20) else {
      return XCTFail("the solid wall under the window should replace the backlit left shot")
    }
    guard case .keep = steady(s, rightUnder, walls: [classroomWall], at: 30) else {
      return XCTFail("the solid wall under the window should replace the backlit right shot")
    }
    let kept = s.kept[classroomWall.id] ?? []
    XCTAssertEqual(kept.count, 2)
    XCTAssertTrue(kept.allSatisfy { $0.point.y < 0.93 }, "both photos aim under the sill")
    XCTAssertEqual(Set(kept.map { $0.point.x < 0 }), [true, false], "one per half")
    for k in kept {
      XCTAssertLessThan(k.windowShare, 0.45)
      XCTAssertEqual(s.windowShare(of: k.frameId), k.windowShare)
    }
  }

  func testABacklitShotIsKeptWhenTheWallHasNothingBetter() {
    let s = WallFrameSelector()
    let leftWindow = Self.portrait(at: [-1.2, 1.4, 2.5], lookingAt: [-1.2, 1.8, 0])
    let rightWindow = Self.portrait(at: [1.2, 1.4, 2.5], lookingAt: [1.2, 1.8, 0])
    guard case .keep = steady(s, leftWindow, walls: [classroomWall], at: 0) else { return XCTFail() }
    guard case .keep = steady(s, rightWindow, walls: [classroomWall], at: 10) else { return XCTFail() }
    let kept = s.kept[classroomWall.id] ?? []
    XCTAssertEqual(kept.count, 2)
    XCTAssertTrue(kept.allSatisfy { $0.windowShare > 0.5 })
  }

  func testTheWindowPenaltyLowersTheScore() {
    let s = WallFrameSelector()
    let hit = WallHit(wallId: UUID(), distance: 2, facing: 1, offCentre: 0, point: .zero)
    let plain = s.score(hit: hit, angularSpeed: 0, heightFit: 1)
    let glass = s.score(hit: hit, angularSpeed: 0, heightFit: 1, windowShare: 0.6, centreInWindow: true)
    let side = s.score(hit: hit, angularSpeed: 0, heightFit: 1, windowShare: 0.2, centreInWindow: false)
    XCTAssertLessThan(glass, side)
    XCTAssertLessThan(side, plain)
    // A frame aimed at glass loses even to a mediocre one of the solid wall.
    let mediocre = s.score(hit: WallHit(wallId: UUID(), distance: 1, facing: 0.8, offCentre: 0.6, point: .zero),
                           angularSpeed: 0.3, heightFit: 0.3)
    XCTAssertLessThan(glass, mediocre)
  }

  // MARK: - Overexposure

  func testBlownShareCountsClippedLuma() {
    // 8 × 4 picture, a quarter of it at 255, a few near-white pixels at 240.
    var luma = [UInt8](repeating: 120, count: 32)
    for i in 0..<8 { luma[i] = 255 }
    luma[10] = 240
    luma[11] = 249
    luma[12] = FrameExposure.blownLuma
    let share = luma.withUnsafeBytes {
      FrameExposure.blownShare(luma: $0, width: 8, height: 4, bytesPerRow: 8, step: 1)
    }
    XCTAssertEqual(share, 9 / 32, accuracy: 1e-6)
    // Sampled every 2nd pixel and row: rows 0 and 2, columns 0, 2, 4, 6.
    let sampled = luma.withUnsafeBytes {
      FrameExposure.blownShare(luma: $0, width: 8, height: 4, bytesPerRow: 8, step: 2)
    }
    XCTAssertEqual(sampled, 4 / 8, accuracy: 1e-6)
    // Row padding is skipped.
    var padded = [UInt8](repeating: 0, count: 2 * 6)
    padded[0] = 255; padded[1] = 255; padded[4] = 255  // [4] is padding
    let p = padded.withUnsafeBytes {
      FrameExposure.blownShare(luma: $0, width: 4, height: 2, bytesPerRow: 6, step: 1)
    }
    XCTAssertEqual(p, 2 / 8, accuracy: 1e-6)
  }

  let plainWall = LiveWall(
    id: UUID(), transform: WallFrameSelectorTests.wallTransform(centre: [0, 1.5, 0], yaw: 0),
    width: 5, height: 3)

  func testABlownShotLosesItsHalfToAnyOtherShot() {
    let s = WallFrameSelector()
    let left = T.camera(at: [-1.5, 1.4, 2.4], lookingAt: [-1.5, 1.4, 0])
    let right = T.camera(at: [1.5, 1.4, 2.6], lookingAt: [1.5, 1.4, 0])
    guard case .keep = steady(s, left, walls: [plainWall], at: 0, blown: 0.01) else { return XCTFail() }
    guard case .keep = steady(s, right, walls: [plainWall], at: 10, blown: 0) else { return XCTFail() }
    // Better aimed at the left half (whole height, square on) but a third blown out.
    let leftBlown = T.camera(at: [-1.2, 1.5, 3.2], lookingAt: [-1.2, 1.5, 0])
    XCTAssertEqual(steady(s, leftBlown, walls: [plainWall], at: 20, blown: 0.35), .skip)
    // Short of the drop limit it is only scored down.
    let a = s.score(hit: WallHit(wallId: UUID(), distance: 2, facing: 1, offCentre: 0, point: .zero),
                    angularSpeed: 0, heightFit: 1, blownShare: 0.15)
    let b = s.score(hit: WallHit(wallId: UUID(), distance: 2, facing: 1, offCentre: 0, point: .zero),
                    angularSpeed: 0, heightFit: 1, blownShare: 0.02)
    XCTAssertLessThan(a, b)
  }

  func testABlownShotIsKeptWhenItsHalfHasNothingElse() {
    let s = WallFrameSelector()
    let left = T.camera(at: [-1.5, 1.4, 2.4], lookingAt: [-1.5, 1.4, 0])
    guard case .keep = steady(s, left, walls: [plainWall], at: 0, blown: 0) else { return XCTFail() }
    let rightBlown = T.camera(at: [1.5, 1.4, 2.6], lookingAt: [1.5, 1.4, 0])
    guard case .keep = steady(s, rightBlown, walls: [plainWall], at: 10, blown: 0.5) else {
      return XCTFail("better a blown photo of the right half than none")
    }
    // A clean shot of that half then replaces it.
    let rightClean = T.camera(at: [1.0, 1.4, 1.5], lookingAt: [1.0, 1.4, 0])
    guard case let .keep(_, _, evicted) = steady(s, rightClean, walls: [plainWall], at: 20, blown: 0) else {
      return XCTFail()
    }
    XCTAssertEqual(evicted.count, 1)
    XCTAssertEqual(s.kept[plainWall.id]?.count, 2)
    XCTAssertTrue(s.kept[plainWall.id]?.allSatisfy { !$0.blown } ?? false)
  }

  func testOnAShortWallABlownShotIsDroppedForACleanOne() {
    let s = WallFrameSelector()
    let wall = WallFrameSelectorTests().wallA
    let clean = T.camera(at: [-1, 1.4, 2], lookingAt: [-1, 1.4, 0])
    let blown = T.camera(at: [1, 1.4, 2.6], lookingAt: [1, 1.4, 0])
    guard case .keep = steady(s, clean, walls: [wall], at: 0, blown: 0) else { return XCTFail() }
    XCTAssertEqual(steady(s, blown, walls: [wall], at: 10, blown: 0.4), .skip)
    XCTAssertEqual(s.kept[wall.id]?.count, 1)
  }
}

/// Apple's system-language coaching text inside RoomCaptureView is hidden
/// (mixed Russian and Uzbek at the start of the owner's scan, 2026-12-11).
final class AppleCoachingTextTests: XCTestCase {
  final class FakeCoachingOverlay: UIView {}

  func testHidesLabelsAndCoachingViewsButNothingElse() {
    let root = UIView()
    let label = UILabel()
    let nested = UIView()
    let deepLabel = UILabel()
    let coaching = FakeCoachingOverlay()
    let mesh = UIView()
    nested.addSubview(deepLabel)
    root.addSubview(label)
    root.addSubview(nested)
    root.addSubview(coaching)
    root.addSubview(mesh)

    XCTAssertEqual(AppleCoachingText.hide(in: root), 3)
    XCTAssertTrue(label.isHidden)
    XCTAssertTrue(deepLabel.isHidden)
    XCTAssertTrue(coaching.isHidden)
    XCTAssertFalse(nested.isHidden)
    XCTAssertFalse(mesh.isHidden)
    // Already hidden: nothing more to do on the next pass.
    XCTAssertEqual(AppleCoachingText.hide(in: root), 0)
  }
}
