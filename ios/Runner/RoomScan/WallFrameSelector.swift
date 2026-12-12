import Foundation
import simd

/// A wall as RoomPlan sees it during the scan (`CapturedRoom.Surface` of the
/// live room): its id, its 4×4 transform (local x along the wall, y up, z the
/// normal, origin at the centre) and its size.
struct LiveWall {
  let id: UUID
  let transform: simd_float4x4
  let width: Float
  let height: Float
  /// The wall's windows in its own space (see [WallFrameGeometry.attachWindows]).
  var windows: [WallRect] = []
}

/// A rectangle on a wall, in the wall's local x (along it) and y (up), metres
/// from its centre.
struct WallRect: Equatable {
  let minX: Float, maxX: Float, minY: Float, maxY: Float

  func contains(x: Float, y: Float) -> Bool {
    x >= minX && x <= maxX && y >= minY && y <= maxY
  }
}

/// A window of the live room (`CapturedRoom.windows`): its transform (local x
/// along the wall, y up, centre origin), its size and, on iOS 17+, the wall
/// RoomPlan put it in.
struct LiveOpening {
  let transform: simd_float4x4
  let width: Float
  let height: Float
  let parentId: UUID?
}

/// How much of a camera picture is blown out (sensor-clipped white).
///
/// ARKit's `capturedImage` is full-range YCbCr, so the luma plane is 0…255.
/// A pixel at [blownLuma] or above is clipped: a correctly exposed white wall
/// sits around 200–235, while a window or a sun patch that the camera could
/// not hold lands at 250–255. Sampling every [step]-th pixel of every
/// [step]-th row (16 on a 1920 × 1440 sensor image: 120 × 90 = 10 800 reads)
/// costs far less than a millisecond, so it runs on every sample.
enum FrameExposure {
  static let blownLuma: UInt8 = 250
  static let defaultStep = 16

  /// The share (0…1) of sampled pixels of an 8-bit luma plane at or above
  /// [blownLuma]. [bytesPerRow] may include padding past [width].
  static func blownShare(luma: UnsafeRawBufferPointer, width: Int, height: Int, bytesPerRow: Int,
                         step: Int = defaultStep) -> Float {
    guard width > 0, height > 0, step > 0, bytesPerRow >= width,
      luma.count >= (height - 1) * bytesPerRow + width
    else { return 0 }
    var blown = 0, total = 0
    var y = 0
    while y < height {
      let row = y * bytesPerRow
      var x = 0
      while x < width {
        if luma[row + x] >= blownLuma { blown += 1 }
        total += 1
        x += step
      }
      y += step
    }
    return total == 0 ? 0 : Float(blown) / Float(total)
  }
}

/// One camera sample: when, where the camera was (ARKit camera transform; the
/// lens looks along its local -Z) and whether tracking was normal.
struct FrameSample {
  let time: TimeInterval
  let camera: simd_float4x4
  let trackingNormal: Bool
  /// Half the picture's vertical field of view (radians) as saved, upright
  /// for a phone held in portrait; nil uses the selector's default.
  var verticalHalfFov: Float? = nil
  /// The share of the picture that is blown out ([FrameExposure]); nil when
  /// it could not be measured.
  var blownShare: Float? = nil
}

/// Where the camera's centre ray meets a wall.
struct WallHit: Equatable {
  let wallId: UUID
  /// Metres from the camera to the hit point along the ray.
  let distance: Float
  /// |cos| of the angle between the ray and the wall normal: 1 = square on.
  let facing: Float
  /// How far the hit is from the wall's centre: 0 = centre, 1 = its edge
  /// (the larger of the horizontal and vertical fractions).
  let offCentre: Float
  let point: SIMD3<Float>
}

/// Which way to turn the phone to face a wall that still has no photo.
enum TurnHint: Equatable {
  case ahead, left, right, behind
}

/// How many of the room's walls already have a photo. Walls narrower than
/// [minWidth] (risers, jogs, door returns) are not counted: the backend's
/// colour for them matters little and the guide should not chase them.
struct WallCoverage: Equatable {
  static let minWidth: Float = 0.8

  let covered: Int
  let total: Int
  /// The counted walls with no photo yet, in the order given.
  let missing: [LiveWall]

  var isComplete: Bool { missing.isEmpty }

  init(walls: [LiveWall], keptWallIds: Set<UUID>, minWidth: Float = WallCoverage.minWidth) {
    let counted = walls.filter { $0.width >= minWidth }
    missing = counted.filter { !keptWallIds.contains($0.id) }
    total = counted.count
    covered = total - missing.count
  }

  static func == (a: WallCoverage, b: WallCoverage) -> Bool {
    a.covered == b.covered && a.total == b.total && a.missing.map(\.id) == b.missing.map(\.id)
  }
}

/// Pure geometry for the wall photos: no ARKit, so it is unit tested
/// (`RunnerTests/WallFrameSelectorTests.swift`).
enum WallFrameGeometry {
  /// The nearest wall that the ray through the camera centre hits inside its
  /// rectangle (with [margin] metres of slack), or nil.
  static func centreHit(camera: simd_float4x4, walls: [LiveWall], margin: Float = 0) -> WallHit? {
    centreHits(camera: camera, walls: walls, margin: margin).first
  }

  /// Every wall the centre ray hits inside its rectangle (with [margin]
  /// metres of slack), nearest first.
  static func centreHits(camera: simd_float4x4, walls: [LiveWall], margin: Float = 0) -> [WallHit] {
    let origin = SIMD3<Float>(camera.columns.3.x, camera.columns.3.y, camera.columns.3.z)
    let forward = -SIMD3<Float>(camera.columns.2.x, camera.columns.2.y, camera.columns.2.z)
    let dir = simd_normalize(forward)
    var hits: [WallHit] = []
    for wall in walls where wall.width > 0 && wall.height > 0 {
      let t = wall.transform
      let centre = SIMD3<Float>(t.columns.3.x, t.columns.3.y, t.columns.3.z)
      let axisX = simd_normalize(SIMD3<Float>(t.columns.0.x, t.columns.0.y, t.columns.0.z))
      let axisY = simd_normalize(SIMD3<Float>(t.columns.1.x, t.columns.1.y, t.columns.1.z))
      let normal = simd_normalize(SIMD3<Float>(t.columns.2.x, t.columns.2.y, t.columns.2.z))
      let denom = simd_dot(dir, normal)
      if abs(denom) < 1e-4 { continue }  // ray parallel to the wall
      let dist = simd_dot(centre - origin, normal) / denom
      if dist <= 0 { continue }  // behind the camera
      let point = origin + dir * dist
      let local = point - centre
      let lx = abs(simd_dot(local, axisX))
      let ly = abs(simd_dot(local, axisY))
      let halfW = wall.width / 2
      let halfH = wall.height / 2
      if lx > halfW + margin || ly > halfH + margin { continue }
      hits.append(WallHit(
        wallId: wall.id,
        distance: dist,
        facing: abs(denom),
        offCentre: max(lx / halfW, ly / halfH),
        point: point))
    }
    return hits.sorted { $0.distance < $1.distance }
  }

  /// How much of [wall]'s height, floor to ceiling, the picture shows where
  /// the centre ray meets it, in 0…1: 0.6 for the top edge (the ceiling line,
  /// where ACs, projectors and the top of a mural sit) and 0.4 for the bottom
  /// edge. An edge is in the picture when its angle from the centre ray is at
  /// most [halfFov]; past that its share falls off linearly to 0 at twice
  /// [halfFov]. Judged in the vertical plane of the wall at the hit point, as
  /// for a phone held upright. 0 when the ray misses the wall.
  static func heightFit(camera: simd_float4x4, wall: LiveWall, halfFov: Float) -> Float {
    guard halfFov > 0,
      let hit = centreHits(camera: camera, walls: [wall], margin: 0.05).first
    else { return 0 }
    let origin = SIMD3<Float>(camera.columns.3.x, camera.columns.3.y, camera.columns.3.z)
    let t = wall.transform
    let centre = SIMD3<Float>(t.columns.3.x, t.columns.3.y, t.columns.3.z)
    let axisY = simd_normalize(SIMD3<Float>(t.columns.1.x, t.columns.1.y, t.columns.1.z))
    let ly = simd_dot(hit.point - centre, axisY)
    let toHit = simd_normalize(hit.point - origin)
    func fit(_ edge: SIMD3<Float>) -> Float {
      let angle = acos(max(-1, min(1, simd_dot(toHit, simd_normalize(edge - origin)))))
      if angle <= halfFov { return 1 }
      return max(0, 1 - (angle - halfFov) / halfFov)
    }
    let top = hit.point + axisY * (wall.height / 2 - ly)
    let bottom = hit.point - axisY * (wall.height / 2 + ly)
    return 0.6 * fit(top) + 0.4 * fit(bottom)
  }

  /// Signed distance of [point] along [wall] from its centre (local x).
  static func along(_ wall: LiveWall, _ point: SIMD3<Float>) -> Float {
    let t = wall.transform
    let centre = SIMD3<Float>(t.columns.3.x, t.columns.3.y, t.columns.3.z)
    let axisX = simd_normalize(SIMD3<Float>(t.columns.0.x, t.columns.0.y, t.columns.0.z))
    return simd_dot(point - centre, axisX)
  }

  /// Which way to turn so the camera faces [point]: ahead within 30°, behind
  /// past 135°, else left or right (judged level, ignoring pitch).
  static func turnHint(camera: simd_float4x4, toward point: SIMD3<Float>) -> TurnHint {
    let origin = SIMD3<Float>(camera.columns.3.x, camera.columns.3.y, camera.columns.3.z)
    let f = -SIMD2<Float>(camera.columns.2.x, camera.columns.2.z)
    let to = SIMD2<Float>(point.x - origin.x, point.z - origin.z)
    guard simd_length(f) > 1e-4, simd_length(to) > 1e-4 else { return .ahead }
    let a = simd_normalize(f), b = simd_normalize(to)
    let cross = a.y * b.x - a.x * b.y  // (f × to).y in x/z: < 0 means to the right
    let angle = atan2(abs(cross), simd_dot(a, b))
    if angle <= 30 * .pi / 180 { return .ahead }
    if angle >= 135 * .pi / 180 { return .behind }
    return cross < 0 ? .right : .left
  }

  /// The missing wall nearest to where the camera looks, and which way to
  /// turn to it; nil when nothing is missing.
  static func guide(camera: simd_float4x4, missing: [LiveWall]) -> (wallId: UUID, hint: TurnHint)? {
    let origin = SIMD3<Float>(camera.columns.3.x, camera.columns.3.y, camera.columns.3.z)
    let forward = -SIMD2<Float>(camera.columns.2.x, camera.columns.2.z)
    // Phone pointing straight down: no heading to compare with.
    let f = simd_length(forward) > 1e-4 ? simd_normalize(forward) : SIMD2<Float>(0, -1)
    func turn(_ w: LiveWall) -> Float {
      let c = w.transform.columns.3
      let to = SIMD2<Float>(c.x - origin.x, c.z - origin.z)
      guard simd_length(to) > 1e-4 else { return 0 }
      return acos(max(-1, min(1, simd_dot(f, simd_normalize(to)))))
    }
    guard let best = missing.min(by: { turn($0) < turn($1) }) else { return nil }
    let c = best.transform.columns.3
    return (best.id, turnHint(camera: camera, toward: SIMD3<Float>(c.x, c.y, c.z)))
  }

  /// [walls] with their windows attached in wall space. A window goes to the
  /// wall RoomPlan names as its parent; without one (iOS 16), to the wall
  /// whose plane it lies in (within 0.25 m, parallel within ~25°) and whose
  /// length its centre falls on. The rectangle is clipped to the wall.
  static func attachWindows(_ walls: [LiveWall], windows: [LiveOpening]) -> [LiveWall] {
    walls.map { wall in
      var out = wall
      out.windows = windows.compactMap { rect(of: $0, on: wall) }
      return out
    }
  }

  private static func rect(of window: LiveOpening, on wall: LiveWall) -> WallRect? {
    guard window.width > 0, window.height > 0, wall.width > 0, wall.height > 0 else { return nil }
    let t = wall.transform, w = window.transform
    let centre = SIMD3<Float>(t.columns.3.x, t.columns.3.y, t.columns.3.z)
    let axisX = simd_normalize(SIMD3<Float>(t.columns.0.x, t.columns.0.y, t.columns.0.z))
    let axisY = simd_normalize(SIMD3<Float>(t.columns.1.x, t.columns.1.y, t.columns.1.z))
    let normal = simd_normalize(SIMD3<Float>(t.columns.2.x, t.columns.2.y, t.columns.2.z))
    let local = SIMD3<Float>(w.columns.3.x, w.columns.3.y, w.columns.3.z) - centre
    let x = simd_dot(local, axisX), y = simd_dot(local, axisY)
    if let parent = window.parentId {
      guard parent == wall.id else { return nil }
    } else {
      let wNormal = simd_normalize(SIMD3<Float>(w.columns.2.x, w.columns.2.y, w.columns.2.z))
      guard abs(simd_dot(local, normal)) <= 0.25, abs(simd_dot(wNormal, normal)) >= 0.9,
        abs(x) <= wall.width / 2 + 0.05
      else { return nil }
    }
    let halfW = wall.width / 2, halfH = wall.height / 2
    let r = WallRect(minX: max(-halfW, x - window.width / 2), maxX: min(halfW, x + window.width / 2),
                     minY: max(-halfH, y - window.height / 2), maxY: min(halfH, y + window.height / 2))
    return r.minX < r.maxX && r.minY < r.maxY ? r : nil
  }

  /// Whether [point] (on [wall]) lies in one of its windows.
  static func inWindow(_ wall: LiveWall, _ point: SIMD3<Float>) -> Bool {
    guard !wall.windows.isEmpty else { return false }
    let t = wall.transform
    let local = point - SIMD3<Float>(t.columns.3.x, t.columns.3.y, t.columns.3.z)
    let x = simd_dot(local, simd_normalize(SIMD3<Float>(t.columns.0.x, t.columns.0.y, t.columns.0.z)))
    let y = simd_dot(local, simd_normalize(SIMD3<Float>(t.columns.1.x, t.columns.1.y, t.columns.1.z)))
    return wall.windows.contains { $0.contains(x: x, y: y) }
  }

  /// The share (0…1) of [wall], as the picture shows it, that is window: a
  /// 9 × 7 grid of rays across the picture is cast at the wall's plane, and of
  /// the rays that land on the wall, the share landing in a window. The
  /// picture is upright for a phone in portrait: its vertical is the camera's
  /// local x ([verticalHalfFov]) and its horizontal the local y, 3 : 4 to the
  /// vertical. 0 when the wall has no window or the picture misses it.
  static func windowShare(camera: simd_float4x4, wall: LiveWall, verticalHalfFov: Float) -> Float {
    guard !wall.windows.isEmpty, verticalHalfFov > 0 else { return 0 }
    let origin = SIMD3<Float>(camera.columns.3.x, camera.columns.3.y, camera.columns.3.z)
    let cx = SIMD3<Float>(camera.columns.0.x, camera.columns.0.y, camera.columns.0.z)
    let cy = SIMD3<Float>(camera.columns.1.x, camera.columns.1.y, camera.columns.1.z)
    let cz = SIMD3<Float>(camera.columns.2.x, camera.columns.2.y, camera.columns.2.z)
    let t = wall.transform
    let centre = SIMD3<Float>(t.columns.3.x, t.columns.3.y, t.columns.3.z)
    let axisX = simd_normalize(SIMD3<Float>(t.columns.0.x, t.columns.0.y, t.columns.0.z))
    let axisY = simd_normalize(SIMD3<Float>(t.columns.1.x, t.columns.1.y, t.columns.1.z))
    let normal = simd_normalize(SIMD3<Float>(t.columns.2.x, t.columns.2.y, t.columns.2.z))
    let tanV = tan(verticalHalfFov), tanH = tanV * 0.75
    let halfW = wall.width / 2, halfH = wall.height / 2
    var onWall = 0, onWindow = 0
    for i in 0..<9 {
      let a = Float(i) / 4 - 1
      for j in 0..<7 {
        let b = Float(j) / 3 - 1
        let dir = simd_normalize(cx * (tanV * a) + cy * (tanH * b) - cz)
        let denom = simd_dot(dir, normal)
        if abs(denom) < 1e-4 { continue }
        let dist = simd_dot(centre - origin, normal) / denom
        if dist <= 0 { continue }
        let local = origin + dir * dist - centre
        let x = simd_dot(local, axisX), y = simd_dot(local, axisY)
        guard abs(x) <= halfW, abs(y) <= halfH else { continue }
        onWall += 1
        if wall.windows.contains(where: { $0.contains(x: x, y: y) }) { onWindow += 1 }
      }
    }
    return onWall == 0 ? 0 : Float(onWindow) / Float(onWall)
  }

  /// Rotation angle (radians) between two camera orientations.
  static func rotationAngle(_ a: simd_float4x4, _ b: simd_float4x4) -> Float {
    let ra = simd_quatf(a)
    let rb = simd_quatf(b)
    let rel = rb * ra.inverse
    return 2 * acos(min(1, abs(rel.real)))
  }
}

/// Picks the best 1–2 photos of each wall while the room is scanned.
///
/// A photo is good when the wall is in the middle of the picture, the camera
/// roughly faces it (≤ 45° off square), it is 0.7–5 m away, no other wall is
/// right behind the hit (the Dart matcher would drop it as a corner shot) and
/// the phone is not moving fast (motion between two samples stands in for
/// blur). The limits were 35° and 1–4 m until a real scan on 2026-12-10 gave
/// photos for only 3 walls; the matcher (`wall_frame_matcher.dart`) accepts
/// 60° and 0.5–5.5 m, so every photo kept here still matches.
///
/// Per wall it keeps two photos at most (the backend's limit), chosen for
/// coverage (prod scan of a classroom, 2026-12-12: both photos showed the same
/// part of a wall and the AC, the projector and a mural were missed):
/// - a wall longer than [Config.halfSplitWidth] gets one photo per half (left
///   and right of its centre, by where the centre ray meets it), each the best
///   of its half; until both halves have one, two of the same half are kept;
/// - on a shorter wall, the best two that are at least [Config.minSeparation]
///   apart, a little in favour of pairs further apart;
/// - the score favours a picture that shows the wall from floor to ceiling,
///   ceiling line first ([WallFrameGeometry.heightFit]); a wall that never
///   fits still gets its best photo;
/// - the score drops for a picture of a window ([WallFrameGeometry.windowShare],
///   more when the centre ray is on the glass) and for a blown-out picture
///   ([FrameExposure]): backlit, the wall reads too dark (prod classroom
///   28b77c10, 2026-12-12: a yellow wall half window came back black). A wall
///   or half with nothing better still keeps its best such photo, but a
///   badly blown one gives way to any other of its wall or half;
/// - walls narrower than [Config.minWallWidth] get none (the backend drops them).
///
/// Not thread safe: call it from one queue (the scanners use the main queue).
final class WallFrameSelector {
  struct Config {
    var minDistance: Float = 0.7
    var maxDistance: Float = 5.0
    /// cos(45°): the camera at most 45° off square to the wall.
    var minFacing: Float = 0.707
    /// The hit within the middle 80 % of the wall.
    var maxOffCentre: Float = 0.8
    /// Faster than this between two samples blurs the picture.
    var maxAngularSpeed: Float = 0.6  // rad/s
    var maxLinearSpeed: Float = 0.5  // m/s
    /// Samples further apart than this cannot judge the motion.
    var maxSampleGap: TimeInterval = 1.5
    var perWall = 2
    /// Two photos of one wall must look at points at least this far apart.
    var minSeparation: Float = 0.6
    /// Walls longer than this get one photo per half.
    var halfSplitWidth: Float = 4.0
    /// Walls narrower than this get no photo (the backend drops them).
    var minWallWidth: Float = 0.5
    /// Half the vertical field of view of a saved picture when the sample
    /// does not say (iPhone wide camera in portrait, about 67° in all).
    var verticalHalfFov: Float = 0.58
    /// Pair bonus for spread: added in full for photos half the wall apart.
    var spreadBonus: Float = 0.1
    /// Another wall this close behind the hit (with [ambiguityMargin] of slack
    /// around its rectangle) makes it a corner shot: as `WallMatchRules`.
    var ambiguityGap: Float = 0.25
    var ambiguityMargin: Float = 0.15
    /// Taken off the score in full for a picture that is all window
    /// ([WallFrameGeometry.windowShare]), and again when the centre ray
    /// meets a window: a backlit picture reads the wall too dark.
    var windowSharePenalty: Float = 1.0
    var windowCentrePenalty: Float = 0.3
    /// Blown-out share ([FrameExposure]) at which the score starts to drop,
    /// and at which the photo is dropped whenever its wall (or, on a long
    /// wall, its half) has another one. A lamp or a reflection clips a few
    /// per cent of a picture; a quarter clipped means a window or sun patch
    /// fills it and the auto-exposure has darkened the wall around it.
    var blownStart: Float = 0.05
    var blownDrop: Float = 0.25
    /// Taken off the score in full at [blownDrop].
    var blownPenalty: Float = 0.5
  }

  enum Decision: Equatable {
    case skip
    /// Keep this sample as photo [frameId] of [wallId]; the photos in
    /// [evicted] lost their place and their files can go.
    case keep(frameId: UUID, wallId: UUID, evicted: [UUID])
  }

  struct Kept: Equatable {
    let frameId: UUID
    let wallId: UUID
    let score: Float
    let point: SIMD3<Float>
    /// The share of the picture's wall that is window (sent to the backend).
    var windowShare: Float = 0
    /// At least [Config.blownDrop] of the picture is blown out.
    var blown = false
  }

  let config: Config
  private var previous: FrameSample?
  private(set) var kept: [UUID: [Kept]] = [:]

  init(config: Config = Config()) {
    self.config = config
  }

  var keptFrameIds: [UUID] { kept.values.flatMap { $0.map(\.frameId) } }

  /// The window share of the kept photo [frameId], nil when it is not one.
  func windowShare(of frameId: UUID) -> Float? {
    for list in kept.values {
      if let k = list.first(where: { $0.frameId == frameId }) { return k.windowShare }
    }
    return nil
  }

  /// How many of [walls] have a kept photo.
  func coverage(walls: [LiveWall]) -> WallCoverage {
    WallCoverage(walls: walls, keptWallIds: Set(kept.keys))
  }

  /// Quality of a sample that passed every check: facing the wall, centred,
  /// about 2 m away, steady, and showing it floor to ceiling ([heightFit],
  /// 0…1) make up 0…1; a picture of a window ([windowShare], the centre ray
  /// on glass) or a blown-out one ([blownShare]) loses some of it, and may go
  /// below 0: it is still kept when its wall or half has nothing better.
  func score(hit: WallHit, angularSpeed: Float, heightFit: Float,
             windowShare: Float = 0, centreInWindow: Bool = false, blownShare: Float = 0) -> Float {
    let facing = (hit.facing - config.minFacing) / (1 - config.minFacing)
    let centred = 1 - hit.offCentre
    let distance = max(0, 1 - abs(hit.distance - 2.0) / 2.0)
    let steady = max(0, 1 - angularSpeed / config.maxAngularSpeed)
    let base = 0.3 * facing + 0.2 * centred + 0.15 * distance + 0.05 * steady + 0.3 * heightFit
    let window = config.windowSharePenalty * min(1, max(0, windowShare))
      + (centreInWindow ? config.windowCentrePenalty : 0)
    let blown = config.blownPenalty
      * min(1, max(0, (blownShare - config.blownStart) / max(0.01, config.blownDrop - config.blownStart)))
    return base - window - blown
  }

  /// The photos of [wall] to keep out of [items]: the best-ranked pair that
  /// is [Config.minSeparation] apart, else the single best. On a wall longer
  /// than [Config.halfSplitWidth] a pair across the two halves outranks any
  /// pair within one half. Rank is the sum of scores plus [Config.spreadBonus]
  /// scaled by how far apart the two are (full at half the wall).
  ///
  /// A blown-out photo ([Kept.blown]) takes part only when its wall (on a
  /// long wall, its half) has no other photo.
  func choose(_ items: [Kept], wall: LiveWall) -> [Kept] {
    guard items.count > 1 else { return items }
    let split = wall.width > config.halfSplitWidth
    let items = items.filter { k in
      guard k.blown else { return true }
      let left = WallFrameGeometry.along(wall, k.point) < 0
      return !items.contains {
        !$0.blown && (!split || (WallFrameGeometry.along(wall, $0.point) < 0) == left)
      }
    }
    guard items.count > 1 else { return items }
    var best: (cross: Bool, rank: Float, pair: [Kept])?
    for i in 0..<items.count {
      for j in (i + 1)..<items.count {
        let a = items[i], b = items[j]
        let gap = simd_distance(a.point, b.point)
        guard gap >= config.minSeparation else { continue }
        let xa = WallFrameGeometry.along(wall, a.point), xb = WallFrameGeometry.along(wall, b.point)
        let cross = split && (xa < 0) != (xb < 0)
        let spread = min(1, abs(xa - xb) / max(0.01, wall.width / 2))
        let rank = a.score + b.score + config.spreadBonus * spread
        if let b0 = best, b0.cross && !cross || (b0.cross == cross && b0.rank >= rank) { continue }
        best = (cross, rank, [a, b])
      }
    }
    if let pair = best?.pair { return pair }
    return [items.max { $0.score < $1.score }!]
  }

  /// Judges one sample against the walls seen so far.
  func offer(_ sample: FrameSample, walls: [LiveWall], frameId: UUID = UUID()) -> Decision {
    let prev = previous
    previous = sample
    guard sample.trackingNormal, let prev = prev else { return .skip }
    let dt = sample.time - prev.time
    guard dt > 0, dt <= config.maxSampleGap else { return .skip }
    let angular = WallFrameGeometry.rotationAngle(prev.camera, sample.camera) / Float(dt)
    let moved = simd_distance(
      SIMD3<Float>(prev.camera.columns.3.x, prev.camera.columns.3.y, prev.camera.columns.3.z),
      SIMD3<Float>(sample.camera.columns.3.x, sample.camera.columns.3.y, sample.camera.columns.3.z))
    let linear = moved / Float(dt)
    guard angular <= config.maxAngularSpeed, linear <= config.maxLinearSpeed else { return .skip }

    guard let hit = WallFrameGeometry.centreHit(camera: sample.camera, walls: walls),
      let wall = walls.first(where: { $0.id == hit.wallId }), wall.width >= config.minWallWidth,
      hit.distance >= config.minDistance, hit.distance <= config.maxDistance,
      hit.facing >= config.minFacing, hit.offCentre <= config.maxOffCentre
    else { return .skip }
    let behind = WallFrameGeometry.centreHits(
      camera: sample.camera, walls: walls, margin: config.ambiguityMargin)
    if behind.contains(where: { $0.wallId != hit.wallId && $0.distance - hit.distance < config.ambiguityGap }) {
      return .skip
    }

    let halfFov = sample.verticalHalfFov ?? config.verticalHalfFov
    let fit = WallFrameGeometry.heightFit(camera: sample.camera, wall: wall, halfFov: halfFov)
    let share = WallFrameGeometry.windowShare(camera: sample.camera, wall: wall, verticalHalfFov: halfFov)
    let blownShare = sample.blownShare ?? 0
    let candidate = Kept(
      frameId: frameId, wallId: hit.wallId,
      score: score(hit: hit, angularSpeed: angular, heightFit: fit, windowShare: share,
                   centreInWindow: WallFrameGeometry.inWindow(wall, hit.point), blownShare: blownShare),
      point: hit.point, windowShare: share, blown: blownShare >= config.blownDrop)
    let list = kept[hit.wallId] ?? []

    // The halves are judged against the wall as it is now: RoomPlan grows a
    // wall during the scan, so a 3.5 m wall can become a long one.
    let chosen = config.perWall >= 2
      ? choose(list + [candidate], wall: wall)
      : [(list + [candidate]).max { $0.score < $1.score }!]
    guard chosen.contains(where: { $0.frameId == frameId }) else { return .skip }
    let keptIds = Set(chosen.map(\.frameId))
    kept[hit.wallId] = chosen
    return .keep(frameId: frameId, wallId: hit.wallId,
                 evicted: list.map(\.frameId).filter { !keptIds.contains($0) })
  }

  /// Forgets a kept photo (its picture could not be saved).
  func remove(frameId: UUID) {
    for (wall, list) in kept {
      let rest = list.filter { $0.frameId != frameId }
      if rest.count != list.count { kept[wall] = rest.isEmpty ? nil : rest }
    }
  }

  /// Starts over for the next room.
  func reset() {
    kept = [:]
    previous = nil
  }
}

// MARK: - Floor and ceiling photos

/// What a floor or ceiling photo shows; the raw value goes to Dart as `surface`.
enum SurfaceKind: String {
  case floor, ceiling
}

/// The live room's box: the walls' outer ends in x/z, the lowest wall bottom
/// (the floor) and the highest wall top (the ceiling).
struct RoomBounds: Equatable {
  let minX: Float, maxX: Float, minZ: Float, maxZ: Float
  let floorY: Float, ceilingY: Float
}

/// Pure geometry for the floor and ceiling photos (tested in
/// `SurfaceFrameSelectorTests`).
enum SurfaceGeometry {
  static func bounds(walls: [LiveWall]) -> RoomBounds? {
    let usable = walls.filter { $0.width > 0 && $0.height > 0 }
    guard !usable.isEmpty else { return nil }
    var minX = Float.infinity, maxX = -Float.infinity, minZ = Float.infinity, maxZ = -Float.infinity
    var floorY = Float.infinity, ceilingY = -Float.infinity
    for w in usable {
      let t = w.transform
      let c = SIMD3<Float>(t.columns.3.x, t.columns.3.y, t.columns.3.z)
      let ax = simd_normalize(SIMD3<Float>(t.columns.0.x, t.columns.0.y, t.columns.0.z)) * (w.width / 2)
      for end in [c - ax, c + ax] {
        minX = min(minX, end.x); maxX = max(maxX, end.x)
        minZ = min(minZ, end.z); maxZ = max(maxZ, end.z)
      }
      floorY = min(floorY, c.y - w.height / 2)
      ceilingY = max(ceilingY, c.y + w.height / 2)
    }
    return RoomBounds(minX: minX, maxX: maxX, minZ: minZ, maxZ: maxZ, floorY: floorY, ceilingY: ceilingY)
  }
}

/// Picks 1–2 photos of the floor and 1–2 of the ceiling while the room is
/// scanned, for the backend's floor type (carpet vs tile) and ceiling kind.
///
/// A photo is good when the camera looks at least 40° down (floor) or up
/// (ceiling), the centre ray meets that plane 0.7–5 m away (the ceiling up to
/// 6.5 m: the owner's office is 4.4 m high), inside the room and at least
/// 0.3 m from its walls (so the picture is mostly floor or ceiling), no wall
/// is hit on the way (a jog of an L-shaped room), and the phone is steady.
/// Per kind it keeps the two best, at least 1 m apart.
///
/// The limit was 50° until the office re-scan of 2026-12-11: standing and
/// looking at the floor 1.5 m ahead is ~43°, so the guided floor step never
/// got a photo. A sample is still never both a wall and a floor photo: if
/// the ray meets a wall first it is skipped here, and a wall met beyond the
/// floor point lies below the floor, outside the wall's rectangle. The guided
/// step also has [SurfaceHold] and [forceKeep], so it always ends.
///
/// Not thread safe: call it from one queue (the main queue).
final class SurfaceFrameSelector {
  struct Config {
    /// sin(40°): the camera at least 40° off level.
    var minPitchSin: Float = 0.643
    var minDistance: Float = 0.7
    var maxDistance: Float = 5.0
    var maxCeilingDistance: Float = 6.5
    /// The hit at least this far inside the walls' box.
    var wallMargin: Float = 0.3
    var maxAngularSpeed: Float = 0.6
    var maxLinearSpeed: Float = 0.5
    var maxSampleGap: TimeInterval = 1.5
    var perKind = 2
    var minSeparation: Float = 1.0
  }

  enum Decision: Equatable {
    case skip
    case keep(frameId: UUID, kind: SurfaceKind, evicted: [UUID])
  }

  struct Kept: Equatable {
    let frameId: UUID
    let score: Float
    let point: SIMD3<Float>
  }

  let config: Config
  private var previous: FrameSample?
  private(set) var kept: [SurfaceKind: [Kept]] = [:]

  init(config: Config = Config()) {
    self.config = config
  }

  var keptFrameIds: [UUID] { kept.values.flatMap { $0.map(\.frameId) } }

  func kind(of frameId: UUID) -> SurfaceKind? {
    kept.first { $0.value.contains { $0.frameId == frameId } }?.key
  }

  func offer(_ sample: FrameSample, walls: [LiveWall], frameId: UUID = UUID()) -> Decision {
    let prev = previous
    previous = sample
    guard sample.trackingNormal, let prev = prev else { return .skip }
    let dt = sample.time - prev.time
    guard dt > 0, dt <= config.maxSampleGap else { return .skip }
    let angular = WallFrameGeometry.rotationAngle(prev.camera, sample.camera) / Float(dt)
    let origin = SIMD3<Float>(sample.camera.columns.3.x, sample.camera.columns.3.y, sample.camera.columns.3.z)
    let moved = simd_distance(
      SIMD3<Float>(prev.camera.columns.3.x, prev.camera.columns.3.y, prev.camera.columns.3.z), origin)
    guard angular <= config.maxAngularSpeed, moved / Float(dt) <= config.maxLinearSpeed else { return .skip }
    guard let box = SurfaceGeometry.bounds(walls: walls) else { return .skip }

    let dir = simd_normalize(-SIMD3<Float>(sample.camera.columns.2.x, sample.camera.columns.2.y, sample.camera.columns.2.z))
    let kind: SurfaceKind
    let planeY: Float
    if dir.y <= -config.minPitchSin {
      kind = .floor
      planeY = box.floorY
    } else if dir.y >= config.minPitchSin {
      kind = .ceiling
      planeY = box.ceilingY
    } else {
      return .skip
    }
    let distance = (planeY - origin.y) / dir.y
    let maxDistance = kind == .ceiling ? config.maxCeilingDistance : config.maxDistance
    guard distance >= config.minDistance, distance <= maxDistance else { return .skip }
    // A wall on the way (the jog of an L-shaped room): the picture is of it.
    if let wall = WallFrameGeometry.centreHit(camera: sample.camera, walls: walls), wall.distance < distance - 0.05 {
      return .skip
    }
    let point = origin + dir * distance
    let m = config.wallMargin
    guard point.x >= box.minX + m, point.x <= box.maxX - m,
      point.z >= box.minZ + m, point.z <= box.maxZ - m
    else { return .skip }

    let steep = (abs(dir.y) - config.minPitchSin) / (1 - config.minPitchSin)
    let ideal: Float = kind == .floor ? 1.5 : 2.5
    let near = max(0, 1 - abs(distance - ideal) / ideal)
    let steady = max(0, 1 - angular / config.maxAngularSpeed)
    let candidate = Kept(frameId: frameId, score: 0.6 * steep + 0.25 * near + 0.15 * steady, point: point)

    var list = kept[kind] ?? []
    if let i = list.firstIndex(where: { simd_distance($0.point, point) < config.minSeparation }) {
      guard candidate.score > list[i].score else { return .skip }
      let evicted = list[i].frameId
      list[i] = candidate
      kept[kind] = list
      return .keep(frameId: frameId, kind: kind, evicted: [evicted])
    }
    if list.count < config.perKind {
      list.append(candidate)
      kept[kind] = list
      return .keep(frameId: frameId, kind: kind, evicted: [])
    }
    guard let worst = list.indices.min(by: { list[$0].score < list[$1].score }),
      candidate.score > list[worst].score
    else { return .skip }
    let evicted = list[worst].frameId
    list[worst] = candidate
    kept[kind] = list
    return .keep(frameId: frameId, kind: kind, evicted: [evicted])
  }

  /// Keeps the sample [frameId] as a photo of [kind] whatever the checks say:
  /// the guided step's 2-second hold ([SurfaceHold]) is proof enough that the
  /// phone looked at that surface. It scores 0, so any photo the checks
  /// accept later replaces it. Returns the photos it pushed out.
  @discardableResult
  func forceKeep(frameId: UUID, kind: SurfaceKind, camera: simd_float4x4) -> [UUID] {
    let origin = SIMD3<Float>(camera.columns.3.x, camera.columns.3.y, camera.columns.3.z)
    let dir = simd_normalize(-SIMD3<Float>(camera.columns.2.x, camera.columns.2.y, camera.columns.2.z))
    let candidate = Kept(frameId: frameId, score: 0, point: origin + dir * 1.5)
    var list = kept[kind] ?? []
    var evicted: [UUID] = []
    if list.count >= config.perKind, let worst = list.indices.min(by: { list[$0].score < list[$1].score }) {
      evicted = [list[worst].frameId]
      list.remove(at: worst)
    }
    list.append(candidate)
    kept[kind] = list
    return evicted
  }

  func remove(frameId: UUID) {
    for (k, list) in kept {
      let rest = list.filter { $0.frameId != frameId }
      if rest.count != list.count { kept[k] = rest.isEmpty ? nil : rest }
    }
  }

  func reset() {
    kept = [:]
    previous = nil
  }
}

/// The guided floor/ceiling step's hold: the phone pointed toward the wanted
/// surface (≥ 30° down or up) and steady for [duration] seconds fills
/// [progress] to 1 (the ring on the card) and [offer] returns true; looking
/// away or moving fast starts over. Tracking quality is not checked: a plain
/// floor can drop ARKit to limited tracking and the picture is still fine.
/// Tested in `SurfaceHoldTests`.
struct SurfaceHold {
  static let duration: TimeInterval = 2.0
  var minPitchSin: Float = 0.5
  var maxAngularSpeed: Float = 0.8
  var maxSampleGap: TimeInterval = 1.5

  private(set) var progress: Float = 0
  private var start: TimeInterval?
  private var previous: FrameSample?

  mutating func offer(_ sample: FrameSample, want: SurfaceKind) -> Bool {
    let prev = previous
    previous = sample
    let c = sample.camera.columns.2
    let dirY = -c.y / max(1e-6, simd_length(SIMD3<Float>(c.x, c.y, c.z)))
    let aimed = want == .floor ? dirY <= -minPitchSin : dirY >= minPitchSin
    var steady = true
    if let prev = prev {
      let dt = sample.time - prev.time
      steady = dt > 0 && dt <= maxSampleGap
        && WallFrameGeometry.rotationAngle(prev.camera, sample.camera) / Float(dt) <= maxAngularSpeed
    }
    guard aimed, steady else {
      start = nil
      progress = 0
      return false
    }
    let began = start ?? sample.time
    start = began
    progress = Float(min(1, (sample.time - began) / Self.duration))
    return progress >= 1
  }

  mutating func reset() {
    start = nil
    previous = nil
    progress = 0
  }
}

/// What the end-of-room guide asks for next: the walls still without a photo,
/// then a floor photo, then a ceiling photo. `nil` when there is nothing left
/// (or no walls yet, so no room box to aim at). Tested in `ScanGuideStepTests`.
enum ScanGuideStep: Equatable {
  case walls, floor, ceiling

  static func next(walls: WallCoverage, floorPhotos: Int, ceilingPhotos: Int) -> ScanGuideStep? {
    guard walls.total > 0 else { return nil }
    if !walls.isComplete { return .walls }
    if floorPhotos == 0 { return .floor }
    if ceilingPhotos == 0 { return .ceiling }
    return nil
  }
}
