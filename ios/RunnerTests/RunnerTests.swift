import Flutter
import UIKit
import XCTest

@testable import Runner

class RunnerTests: XCTestCase {

  /// «Oddiy» scan (2026-12-12): Dart sends `captureFrames: false`; anything
  /// else (an older Dart side, a missing key) keeps the photos.
  func testCaptureFramesDefaultsToTrue() {
    XCTAssertTrue(RoomScanPlugin.captureFrames(nil))
    XCTAssertTrue(RoomScanPlugin.captureFrames(["labels": [:] as [String: Any]]))
    XCTAssertTrue(RoomScanPlugin.captureFrames(["captureFrames": true]))
    XCTAssertTrue(RoomScanPlugin.captureFrames(["captureFrames": "no"]))
  }

  func testSimpleScanTakesNoFrames() {
    XCTAssertFalse(RoomScanPlugin.captureFrames(["captureFrames": false]))
  }

}
