import Flutter
import XCTest

@testable import Runner

/// The WebView factory must be registered with the `doNotBlockGesture` policy:
/// under the default (eager) policy the engine's delaying gesture recognizer
/// swallowed a second tap that came within ~0.3 s of the first one.
final class WebViewGesturePolicyTests: XCTestCase {

  func testWebViewFactoryIsRegisteredWithoutGestureBlocking() {
    let base = FakeRegistrar()
    let registrar = WebViewGesturePolicyRegistrar(base: base)

    registrar.register(FakeFactory(), withId: "plugins.flutter.io/webview")

    XCTAssertEqual(base.registrations.count, 1)
    XCTAssertEqual(base.registrations.first?.id, "plugins.flutter.io/webview")
    XCTAssertEqual(
      base.registrations.first?.policy,
      FlutterPlatformViewGestureRecognizersBlockingPolicyDoNotBlockGesture)
  }

  func testOtherFactoriesKeepTheDefaultRegistration() {
    let base = FakeRegistrar()
    let registrar = WebViewGesturePolicyRegistrar(base: base)

    registrar.register(FakeFactory(), withId: "some.other/view")

    XCTAssertEqual(base.registrations.count, 1)
    XCTAssertEqual(base.registrations.first?.id, "some.other/view")
    XCTAssertNil(base.registrations.first?.policy)
  }

  func testExplicitPolicyIsPassedThroughForOtherFactories() {
    let base = FakeRegistrar()
    let registrar = WebViewGesturePolicyRegistrar(base: base)

    registrar.register(
      FakeFactory(), withId: "some.other/view",
      gestureRecognizersBlockingPolicy:
        FlutterPlatformViewGestureRecognizersBlockingPolicyWaitUntilTouchesEnded)

    XCTAssertEqual(
      base.registrations.first?.policy,
      FlutterPlatformViewGestureRecognizersBlockingPolicyWaitUntilTouchesEnded)
  }

  func testRegistryWrapsOnlyTheWebViewPlugin() {
    let baseRegistry = FakeRegistry()
    let registry = WebViewGesturePolicyRegistry(base: baseRegistry)

    XCTAssertTrue(registry.registrar(forPlugin: "WebViewFlutterPlugin") is WebViewGesturePolicyRegistrar)
    XCTAssertTrue(registry.registrar(forPlugin: "SharePlusPlugin") === baseRegistry.registrars["SharePlusPlugin"])
    XCTAssertEqual(baseRegistry.requestedKeys, ["WebViewFlutterPlugin", "SharePlusPlugin"])
  }

  func testRegistrarForwardsTheRest() {
    let base = FakeRegistrar()
    let registrar = WebViewGesturePolicyRegistrar(base: base)
    let value = NSObject()

    registrar.publish(value)

    XCTAssertTrue(base.published === value)
    XCTAssertTrue(registrar.messenger() === base.messenger())
    XCTAssertEqual(registrar.lookupKey(forAsset: "a.png"), "key:a.png")
  }
}

// MARK: - Fakes

private final class FakeFactory: NSObject, FlutterPlatformViewFactory {
  func create(withFrame frame: CGRect, viewIdentifier viewId: Int64, arguments args: Any?)
    -> FlutterPlatformView
  {
    fatalError("not used")
  }
}

private final class FakeMessenger: NSObject, FlutterBinaryMessenger {
  func send(onChannel channel: String, message: Data?) {}
  func send(onChannel channel: String, message: Data?, binaryReply callback: FlutterBinaryReply?) {}
  func setMessageHandlerOnChannel(
    _ channel: String, binaryMessageHandler handler: FlutterBinaryMessageHandler?
  ) -> FlutterBinaryMessengerConnection { 0 }
  func cleanUpConnection(_ connection: FlutterBinaryMessengerConnection) {}
}

private final class FakeTextures: NSObject, FlutterTextureRegistry {
  func register(_ texture: FlutterTexture) -> Int64 { 0 }
  func textureFrameAvailable(_ textureId: Int64) {}
  func unregisterTexture(_ textureId: Int64) {}
}

private final class FakeRegistrar: NSObject, FlutterPluginRegistrar {
  struct Registration {
    let id: String
    let policy: FlutterPlatformViewGestureRecognizersBlockingPolicy?
  }

  var registrations: [Registration] = []
  var published: NSObject?
  private let fakeMessenger = FakeMessenger()
  private let fakeTextures = FakeTextures()

  var viewController: UIViewController? { nil }
  func messenger() -> FlutterBinaryMessenger { fakeMessenger }
  func textures() -> FlutterTextureRegistry { fakeTextures }
  func register(_ factory: FlutterPlatformViewFactory, withId factoryId: String) {
    registrations.append(Registration(id: factoryId, policy: nil))
  }
  func register(
    _ factory: FlutterPlatformViewFactory, withId factoryId: String,
    gestureRecognizersBlockingPolicy: FlutterPlatformViewGestureRecognizersBlockingPolicy
  ) {
    registrations.append(Registration(id: factoryId, policy: gestureRecognizersBlockingPolicy))
  }
  func publish(_ value: NSObject) { published = value }
  func addMethodCallDelegate(_ delegate: FlutterPlugin, channel: FlutterMethodChannel) {}
  func addApplicationDelegate(_ delegate: FlutterPlugin) {}
  func addSceneDelegate(_ delegate: FlutterSceneLifeCycleDelegate) {}
  func lookupKey(forAsset asset: String) -> String { "key:\(asset)" }
  func lookupKey(forAsset asset: String, fromPackage package: String) -> String {
    "key:\(package)/\(asset)"
  }
  func valuePublished(byPlugin pluginKey: String) -> NSObject? { nil }
}

private final class FakeRegistry: NSObject, FlutterPluginRegistry {
  var registrars: [String: FakeRegistrar] = [:]
  var requestedKeys: [String] = []

  func registrar(forPlugin pluginKey: String) -> FlutterPluginRegistrar? {
    requestedKeys.append(pluginKey)
    let registrar = registrars[pluginKey] ?? FakeRegistrar()
    registrars[pluginKey] = registrar
    return registrar
  }
  func hasPlugin(_ pluginKey: String) -> Bool { registrars[pluginKey] != nil }
  func valuePublished(byPlugin pluginKey: String) -> NSObject? { nil }
}
