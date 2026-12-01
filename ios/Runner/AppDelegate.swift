import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  // Kept for the app's lifetime, with the registrar wrapper it hands out.
  private var pluginRegistry: WebViewGesturePolicyRegistry?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    // The wrapper registers the WebView factory without gesture blocking, so a
    // quick second tap reaches the Studio page (see WebViewGesturePolicy.swift).
    let registry = WebViewGesturePolicyRegistry(base: engineBridge.pluginRegistry)
    pluginRegistry = registry
    GeneratedPluginRegistrant.register(with: registry)
    // Native RoomPlan scan channel (andoza/roomscan). Attached to the implicit
    // engine's messenger — this template has no window.rootViewController
    // FlutterViewController at launch to hang it off of.
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "RoomScanPlugin") {
      RoomScanPlugin.register(messenger: registrar.messenger())
    }
  }
}
