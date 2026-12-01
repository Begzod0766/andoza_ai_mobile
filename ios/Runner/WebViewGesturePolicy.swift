import Flutter
import UIKit

/// Plugin registry handed to `GeneratedPluginRegistrant`, so the WebView
/// factory is registered with the `doNotBlockGesture` policy.
///
/// webview_flutter_wkwebview registers its factory with the default (eager)
/// policy. Under it the engine puts a delaying gesture recognizer on the
/// platform view that every WKWebView recognizer must wait for. A second tap
/// that lands within ~0.3 s of the first never reaches that recognizer, so
/// WebKit kept waiting and the page got no pointerdown at all: in the Studio a
/// pipe tapped right after closing a card did not open. `doNotBlockGesture`
/// leaves the recognizer out; Flutter widgets drawn over the WebView still
/// take their touches through hit testing.
final class WebViewGesturePolicyRegistry: NSObject, FlutterPluginRegistry {
  static let webViewPluginKey = "WebViewFlutterPlugin"

  private let base: FlutterPluginRegistry
  // Plugins may hold their registrar weakly; keep the wrappers alive.
  private var wrappers: [String: WebViewGesturePolicyRegistrar] = [:]

  init(base: FlutterPluginRegistry) {
    self.base = base
  }

  func registrar(forPlugin pluginKey: String) -> FlutterPluginRegistrar? {
    guard let registrar = base.registrar(forPlugin: pluginKey) else { return nil }
    guard pluginKey == Self.webViewPluginKey else { return registrar }
    let wrapper = WebViewGesturePolicyRegistrar(base: registrar)
    wrappers[pluginKey] = wrapper
    return wrapper
  }

  func hasPlugin(_ pluginKey: String) -> Bool { base.hasPlugin(pluginKey) }

  func valuePublished(byPlugin pluginKey: String) -> NSObject? {
    base.valuePublished(byPlugin: pluginKey)
  }
}

/// Forwards everything to the real registrar; only the WebView factory's
/// registration changes (see `WebViewGesturePolicyRegistry`).
final class WebViewGesturePolicyRegistrar: NSObject, FlutterPluginRegistrar {
  static let webViewFactoryId = "plugins.flutter.io/webview"

  private let base: FlutterPluginRegistrar

  init(base: FlutterPluginRegistrar) {
    self.base = base
  }

  var viewController: UIViewController? { base.viewController }

  func messenger() -> FlutterBinaryMessenger { base.messenger() }

  func textures() -> FlutterTextureRegistry { base.textures() }

  func register(_ factory: FlutterPlatformViewFactory, withId factoryId: String) {
    guard factoryId == Self.webViewFactoryId else {
      base.register(factory, withId: factoryId)
      return
    }
    base.register(
      factory, withId: factoryId,
      gestureRecognizersBlockingPolicy:
        FlutterPlatformViewGestureRecognizersBlockingPolicyDoNotBlockGesture)
  }

  func register(
    _ factory: FlutterPlatformViewFactory, withId factoryId: String,
    gestureRecognizersBlockingPolicy: FlutterPlatformViewGestureRecognizersBlockingPolicy
  ) {
    base.register(
      factory, withId: factoryId, gestureRecognizersBlockingPolicy: gestureRecognizersBlockingPolicy)
  }

  func publish(_ value: NSObject) { base.publish(value) }

  func addMethodCallDelegate(_ delegate: FlutterPlugin, channel: FlutterMethodChannel) {
    base.addMethodCallDelegate(delegate, channel: channel)
  }

  func addApplicationDelegate(_ delegate: FlutterPlugin) { base.addApplicationDelegate(delegate) }

  func addSceneDelegate(_ delegate: FlutterSceneLifeCycleDelegate) {
    base.addSceneDelegate(delegate)
  }

  func lookupKey(forAsset asset: String) -> String { base.lookupKey(forAsset: asset) }

  func lookupKey(forAsset asset: String, fromPackage package: String) -> String {
    base.lookupKey(forAsset: asset, fromPackage: package)
  }

  func valuePublished(byPlugin pluginKey: String) -> NSObject? {
    base.valuePublished(byPlugin: pluginKey)
  }
}
