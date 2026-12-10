package com.tamir_uy.tamir_uy_mobile_flutter

import androidx.webkit.WebViewCompat
import androidx.webkit.WebViewFeature
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugins.webviewflutter.WebViewFlutterAndroidExternalApi

/**
 * `andoza/studio_webview`: adds a document-start script to a Studio WebView,
 * so the page's `localStorage` auth flag is written before the web app reads
 * it and the Studio loads in one navigation (no bootstrap page first).
 *
 * Answers false when the WebView or the feature (WebView 87+) is missing; the
 * app then falls back to the bootstrap page.
 */
class StudioWebViewScriptChannel {
    fun setup(engine: FlutterEngine) {
        MethodChannel(engine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            if (call.method != "addDocumentStartScript") {
                result.notImplemented()
                return@setMethodCallHandler
            }
            val id = call.argument<Number>("webViewId")?.toLong()
            val source = call.argument<String>("source")
            val origin = call.argument<String>("origin")
            if (id == null || source == null || origin == null ||
                !WebViewFeature.isFeatureSupported(WebViewFeature.DOCUMENT_START_SCRIPT)
            ) {
                result.success(false)
                return@setMethodCallHandler
            }
            @Suppress("DEPRECATION")
            val webView = WebViewFlutterAndroidExternalApi.getWebView(engine, id)
            if (webView == null) {
                result.success(false)
                return@setMethodCallHandler
            }
            try {
                WebViewCompat.addDocumentStartJavaScript(webView, source, setOf(origin))
                result.success(true)
            } catch (e: Exception) {
                // An origin rule the WebView rejects: use the bootstrap page.
                result.success(false)
            }
        }
    }

    companion object {
        const val CHANNEL = "andoza/studio_webview"
    }
}
