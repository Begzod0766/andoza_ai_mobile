import Flutter
import UIKit
import WebKit
import webview_flutter_wkwebview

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
    // Document-start scripts for the Studio WebView (andoza/studio_webview).
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "StudioWebViewScript") {
      StudioWebViewScriptChannel.register(registrar: registrar)
    }
  }
}

/// `andoza/studio_webview`: adds a document-start user script to a Studio
/// WebView, so the page's `localStorage` auth flag is written before the web
/// app reads it and the Studio loads in one navigation (no bootstrap page
/// first). Answers false when the WebView is not found; the app then falls
/// back to the bootstrap page.
enum StudioWebViewScriptChannel {
  static func register(registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(
      name: "andoza/studio_webview", binaryMessenger: registrar.messenger())
    channel.setMethodCallHandler { call, result in
      guard call.method == "addDocumentStartScript" else {
        result(FlutterMethodNotImplemented)
        return
      }
      guard let args = call.arguments as? [String: Any],
        let id = (args["webViewId"] as? NSNumber)?.int64Value,
        let source = args["source"] as? String,
        let webView = FWFWebViewFlutterWKWebViewExternalAPI.webView(
          forIdentifier: id, withPluginRegistrar: registrar)
      else {
        result(false)
        return
      }
      webView.configuration.userContentController.addUserScript(
        WKUserScript(source: source, injectionTime: .atDocumentStart, forMainFrameOnly: true))
      result(true)
    }
  }
}
