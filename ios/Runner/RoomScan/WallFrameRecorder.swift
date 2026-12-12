import ARKit
import CoreImage
import UIKit
import os.log

#if canImport(RoomPlan)
import RoomPlan
#endif

/// Takes the wall photos during a RoomPlan scan, for the backend's "existing
/// finish" analysis (`POST /rooms/{id}/room-scan/frames`).
///
/// RoomPlan owns the ARSession's delegate, so this polls `currentFrame` a few
/// times a second. [WallFrameSelector] decides which samples to keep; a kept
/// one is saved at once as a JPEG of at most 1280 px in
/// `tmp/roomscan-frames/`, and its pixel buffer is let go. The camera pose
/// goes with each photo: Dart casts the ray against the final room to find the
/// wall's index in the uploaded list.
///
/// [SurfaceFrameSelector] keeps 1–2 photos of the floor and of the ceiling
/// the same way (since 2026-12-11); they carry `surface: "floor" | "ceiling"`.
///
/// A wall photo's score also weighs the room's windows (a picture of one is
/// backlit) and how much of the picture is blown out (since 2026-12-12).
///
/// Frames come back from [takeFrames] as `[{path, camera: [16 floats,
/// column-major], surface?, windowShare?}]`; `windowShare` (0…1, wall photos
/// only) is the share of the pictured wall that is window. Dart deletes the
/// files after the upload.
@available(iOS 16.0, *)
final class WallFrameRecorder {
  private static let log = OSLog(subsystem: "uz.andoza.roomscan", category: "wallframes")
  static let maxSide: CGFloat = 1280
  static let maxBytes = 3 * 1024 * 1024

  private let arSession: ARSession
  private let selector = WallFrameSelector()
  private let surfaceSelector = SurfaceFrameSelector()
  private var walls: [LiveWall] = []
  private var timer: Timer?
  /// Called on the main queue when the wall-colour coverage changes.
  var onCoverage: ((WallCoverage) -> Void)?
  /// Called on the main queue with the guided floor/ceiling hold, 0…1.
  var onSurfaceHold: ((Float) -> Void)?
  /// The end-of-room guide card is up ([WallGuide]): its floor/ceiling step
  /// takes a photo after a 2-second hold even when the checks say no.
  var guideActive = false {
    didSet { if !guideActive { resetHold() } }
  }
  private var hold = SurfaceHold()
  private var holdStep: ScanGuideStep?
  private var lastCoverage: WallCoverage?
  /// One picture is saved at a time; while it is, samples are skipped so no
  /// more than one camera buffer is held back from ARKit.
  private var encoding = false

  /// Saved photos, touched only on [ioQueue].
  private var saved: [UUID: (path: String, camera: [Float], surface: SurfaceKind?, windowShare: Float?)] = [:]
  private let ioQueue = DispatchQueue(label: "uz.andoza.roomscan.wallframes")
  private let ciContext = CIContext(options: [.cacheIntermediates: false])

  static var directory: URL {
    FileManager.default.temporaryDirectory.appendingPathComponent("roomscan-frames", isDirectory: true)
  }

  init(arSession: ARSession) {
    self.arSession = arSession
    // Photos of an earlier scan that never reached the upload.
    try? FileManager.default.removeItem(at: Self.directory)
    try? FileManager.default.createDirectory(at: Self.directory, withIntermediateDirectories: true)
  }

  deinit {
    timer?.invalidate()
  }

  func start() {
    guard timer == nil else { return }
    let t = Timer(timeInterval: 0.35, repeats: true) { [weak self] _ in self?.tick() }
    RunLoop.main.add(t, forMode: .common)
    timer = t
  }

  func stop() {
    timer?.invalidate()
    timer = nil
  }

  #if canImport(RoomPlan)
  /// The walls of the live room (`RoomCaptureSessionDelegate didUpdate`).
  func update(room: CapturedRoom) {
    let walls = room.walls.map {
      LiveWall(id: $0.identifier, transform: $0.transform,
               width: $0.dimensions.x, height: $0.dimensions.y)
    }
    // The windows, so a picture of one (backlit: the wall reads too dark)
    // scores lower; prod classroom 28b77c10, 2026-12-12.
    let windows = room.windows.map { w -> LiveOpening in
      var parent: UUID?
      if #available(iOS 17.0, *) { parent = w.parentIdentifier }
      return LiveOpening(transform: w.transform, width: w.dimensions.x, height: w.dimensions.y,
                         parentId: parent)
    }
    let live = WallFrameGeometry.attachWindows(walls, windows: windows)
    DispatchQueue.main.async { [weak self] in
      self?.walls = live
      self?.publishCoverage()
    }
  }
  #endif

  /// How many walls of the live room have a photo (main queue).
  var coverage: WallCoverage { selector.coverage(walls: walls) }

  /// What the end-of-room guide should ask for next (main queue).
  var guideStep: ScanGuideStep? {
    ScanGuideStep.next(walls: coverage,
                       floorPhotos: surfaceSelector.kept[.floor]?.count ?? 0,
                       ceilingPhotos: surfaceSelector.kept[.ceiling]?.count ?? 0)
  }

  /// The missing wall nearest to where the camera looks, and which way to
  /// turn to it (main queue).
  func guide() -> (wallId: UUID, hint: TurnHint)? {
    guard let camera = arSession.currentFrame?.camera.transform else { return nil }
    return WallFrameGeometry.guide(camera: camera, missing: coverage.missing)
  }

  private func publishCoverage() {
    let c = coverage
    guard c != lastCoverage else { return }
    lastCoverage = c
    onCoverage?(c)
  }

  private func tick() {
    guard !encoding, !walls.isEmpty, let frame = arSession.currentFrame else { return }
    var normal = false
    if case .normal = frame.camera.trackingState { normal = true }
    // The saved picture is the sensor image turned upright (see save): its
    // height is the sensor's width, so the vertical FOV comes from fx.
    let fx = frame.camera.intrinsics[0][0]
    let halfFov: Float? = fx > 0 ? atan(Float(frame.camera.imageResolution.width) / 2 / fx) : nil
    let sample = FrameSample(time: frame.timestamp, camera: frame.camera.transform,
                             trackingNormal: normal, verticalHalfFov: halfFov,
                             blownShare: Self.blownShare(frame.capturedImage))
    // Both see every sample (each judges motion from its own previous one); a
    // sample is never both a wall and a floor/ceiling photo (see SurfaceFrameSelector).
    let frameId = UUID()
    let wall = selector.offer(sample, walls: walls, frameId: frameId)
    let surface = surfaceSelector.offer(sample, walls: walls, frameId: frameId)
    let forced = guidedHold(sample)
    let kind: SurfaceKind?
    switch (wall, surface, forced) {
    case let (.keep(_, _, evicted), _, _):
      if !evicted.isEmpty { deleteSaved(evicted) }
      // Never both (see SurfaceFrameSelector); if it ever were, the wall wins.
      if case .keep = surface { surfaceSelector.remove(frameId: frameId) }
      kind = nil
      publishCoverage()
    case let (.skip, .keep(_, k, evicted), _):
      if !evicted.isEmpty { deleteSaved(evicted) }
      kind = k
      resetHold()
    case let (.skip, .skip, want?):
      // Held toward the floor/ceiling for 2 s: take it (office re-scan 2026-12-11).
      let evicted = surfaceSelector.forceKeep(frameId: frameId, kind: want, camera: frame.camera.transform)
      if !evicted.isEmpty { deleteSaved(evicted) }
      os_log("guided %{public}@ photo taken after the hold", log: Self.log, type: .info, want.rawValue)
      kind = want
      resetHold()
    default:
      return
    }

    encoding = true
    let pixelBuffer = frame.capturedImage
    let camera = Self.flatten(frame.camera.transform)
    let windowShare = kind == nil ? selector.windowShare(of: frameId) : nil
    ioQueue.async { [weak self] in
      guard let self = self else { return }
      let path = self.save(pixelBuffer, id: frameId)
      if let path = path { self.saved[frameId] = (path, camera, kind, windowShare) }
      DispatchQueue.main.async {
        self.encoding = false
        if path == nil {
          self.selector.remove(frameId: frameId)
          self.surfaceSelector.remove(frameId: frameId)
          self.publishCoverage()
        }
      }
    }
  }

  /// Feeds the guided floor/ceiling hold; the surface to take by force when
  /// the hold is complete, else nil.
  private func guidedHold(_ sample: FrameSample) -> SurfaceKind? {
    guard guideActive, let step = guideStep, step != .walls else {
      if holdStep != nil { resetHold() }
      return nil
    }
    if holdStep != step {
      hold.reset()
      holdStep = step
    }
    let done = hold.offer(sample, want: step == .floor ? .floor : .ceiling)
    onSurfaceHold?(hold.progress)
    return done ? (step == .floor ? .floor : .ceiling) : nil
  }

  private func resetHold() {
    hold.reset()
    holdStep = nil
    onSurfaceHold?(0)
  }

  /// The blown-out share of the camera picture ([FrameExposure]), read from
  /// the luma plane of ARKit's full-range YCbCr image; nil for another format.
  private static func blownShare(_ buffer: CVPixelBuffer) -> Float? {
    guard CVPixelBufferGetPlaneCount(buffer) >= 2,
      CVPixelBufferLockBaseAddress(buffer, .readOnly) == kCVReturnSuccess
    else { return nil }
    defer { CVPixelBufferUnlockBaseAddress(buffer, .readOnly) }
    guard let base = CVPixelBufferGetBaseAddressOfPlane(buffer, 0) else { return nil }
    let width = CVPixelBufferGetWidthOfPlane(buffer, 0)
    let height = CVPixelBufferGetHeightOfPlane(buffer, 0)
    let stride = CVPixelBufferGetBytesPerRowOfPlane(buffer, 0)
    return FrameExposure.blownShare(
      luma: UnsafeRawBufferPointer(start: base, count: stride * height),
      width: width, height: height, bytesPerRow: stride)
  }

  /// The camera picture (landscape sensor image) turned upright for a phone
  /// held in portrait, scaled to ≤ 1280 px and written as JPEG.
  private func save(_ buffer: CVPixelBuffer, id: UUID) -> String? {
    var image = CIImage(cvPixelBuffer: buffer).oriented(.right)
    let longest = max(image.extent.width, image.extent.height)
    if longest > Self.maxSide {
      let s = Self.maxSide / longest
      image = image.transformed(by: CGAffineTransform(scaleX: s, y: s))
    }
    let space = CGColorSpace(name: CGColorSpace.sRGB) ?? CGColorSpaceCreateDeviceRGB()
    for quality in [0.8, 0.6] as [CGFloat] {
      let key = CIImageRepresentationOption(rawValue: kCGImageDestinationLossyCompressionQuality as String)
      guard let data = ciContext.jpegRepresentation(of: image, colorSpace: space, options: [key: quality])
      else { return nil }
      if data.count > Self.maxBytes { continue }
      let url = Self.directory.appendingPathComponent("\(id.uuidString).jpg")
      do {
        try data.write(to: url, options: .atomic)
        return url.path
      } catch {
        os_log("wall photo not written: %{public}@", log: Self.log, type: .error, error.localizedDescription)
        return nil
      }
    }
    return nil
  }

  private func deleteSaved(_ ids: [UUID]) {
    ioQueue.async { [weak self] in
      for id in ids {
        if let entry = self?.saved.removeValue(forKey: id) {
          try? FileManager.default.removeItem(atPath: entry.path)
        }
      }
    }
  }

  /// The photos of the room just scanned; starts over for the next room.
  /// Waits for a picture still being saved.
  func takeFrames() -> [[String: Any]] {
    let keep = Set(selector.keptFrameIds + surfaceSelector.keptFrameIds)
    os_log("wall colour coverage: %{public}@", log: Self.log, type: .info,
           "\(coverage.covered)/\(coverage.total)")
    os_log("floor photos: %d, ceiling photos: %d", log: Self.log, type: .info,
           surfaceSelector.kept[.floor]?.count ?? 0, surfaceSelector.kept[.ceiling]?.count ?? 0)
    selector.reset()
    surfaceSelector.reset()
    resetHold()
    walls = []
    publishCoverage()
    var out: [[String: Any]] = []
    ioQueue.sync {
      for (id, entry) in saved {
        if keep.contains(id) {
          var f: [String: Any] = ["path": entry.path, "camera": entry.camera.map { Double($0) }]
          if let surface = entry.surface { f["surface"] = surface.rawValue }
          if let share = entry.windowShare { f["windowShare"] = Double(share) }
          out.append(f)
        } else {
          try? FileManager.default.removeItem(atPath: entry.path)
        }
      }
      saved = [:]
    }
    os_log("wall photos taken: %d", log: Self.log, type: .info, out.count)
    return out
  }

  /// Cancelled: no photo is kept.
  func discardAll() {
    stop()
    selector.reset()
    surfaceSelector.reset()
    ioQueue.sync {
      for entry in saved.values { try? FileManager.default.removeItem(atPath: entry.path) }
      saved = [:]
    }
  }

  static func flatten(_ m: simd_float4x4) -> [Float] {
    [m.columns.0, m.columns.1, m.columns.2, m.columns.3].flatMap { [$0.x, $0.y, $0.z, $0.w] }
  }

  /// Deletes photo files handed out earlier (a scan cancelled after rooms
  /// were done).
  static func delete(frames: [[String: Any]]) {
    for f in frames {
      if let p = f["path"] as? String { try? FileManager.default.removeItem(atPath: p) }
    }
  }
}
