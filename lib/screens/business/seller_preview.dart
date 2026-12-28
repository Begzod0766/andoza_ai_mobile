import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../l10n/app_localizations.dart';
import '../../utils/seller_model.dart';

/// Each file owns a separate local document. Rebuilding the form does not
/// retransmit the model or reset the camera.
class SellerPreview extends StatefulWidget {
  const SellerPreview({required super.key, required this.bytes, required this.yaw, required this.onMeasured});
  final Uint8List bytes;
  final int yaw;
  final ValueChanged<ModelSize> onMeasured;
  @override
  State<SellerPreview> createState() => _SellerPreviewState();
}

class _SellerPreviewState extends State<SellerPreview> with AutomaticKeepAliveClientMixin {
  WebViewController? _controller;
  Timer? _timeout;
  bool _started = false;
  bool _ready = false;
  bool _failed = false;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    if (WebViewPlatform.instance == null) {
      _failed = true;
    } else {
      unawaited(_open());
    }
  }

  Future<void> _open() async {
    _timeout = Timer(const Duration(seconds: 60), _fail);
    try {
      final c = WebViewController();
      await c.setJavaScriptMode(JavaScriptMode.unrestricted);
      await c.addJavaScriptChannel('SellerPreview', onMessageReceived: _message);
      await c.setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (_) => _transfer(c),
          onNavigationRequest: (nav) =>
              nav.url == 'about:blank' ? NavigationDecision.navigate : NavigationDecision.prevent,
        ),
      );
      final vendor = await rootBundle.loadString('assets/seller_preview/vendor.js');
      final view = await rootBundle.loadString('assets/seller_preview/view.js');
      if (!mounted || _failed) return;
      setState(() => _controller = c);
      await c.loadHtmlString('''<!doctype html><html><head>
<meta name="viewport" content="width=device-width, initial-scale=1, maximum-scale=1, user-scalable=no">
<meta http-equiv="Content-Security-Policy" content="default-src 'none'; script-src 'unsafe-inline' 'wasm-unsafe-eval' blob:; worker-src blob:; img-src data: blob:; connect-src blob: data:; style-src 'unsafe-inline'">
<style>body{margin:0;overflow:hidden;background:radial-gradient(#fff,#e6ebf1)}canvas{display:block;touch-action:none}</style>
</head><body><script>$vendor</script><script>$view</script></body></html>''');
    } catch (_) {
      _fail();
    }
  }

  Future<void> _transfer(WebViewController c) async {
    if (!mounted || _started || _failed) return;
    _started = true;
    try {
      final data = widget.bytes;
      await c.runJavaScript('beginModel(${data.length})');
      // Keep platform messages bounded even at the 50 MiB limit.
      const chunk = 192 * 1024;
      for (var offset = 0; offset < data.length; offset += chunk) {
        if (!mounted || _failed) return;
        final encoded = base64Encode(Uint8List.sublistView(data, offset, (offset + chunk).clamp(0, data.length)));
        await c.runJavaScript("appendModel('$encoded')");
      }
      if (mounted && !_failed) await c.runJavaScript('void showModel()');
    } catch (_) {
      _fail();
    }
  }

  void _message(JavaScriptMessage message) {
    if (!mounted || _failed) return;
    try {
      final m = jsonDecode(message.message) as Map;
      if (m['error'] == true) {
        _fail();
        return;
      }
      if (m['ready'] == true) {
        _timeout?.cancel();
        setState(() => _ready = true);
        _turn();
      }
      if (m['size'] is List) {
        final axes = (m['size'] as List).cast<num>();
        final size = modelSize(axes[0].toString(), axes[1].toString(), axes[2].toString());
        if (size != null) widget.onMeasured(size);
      }
    } catch (_) {
      _fail();
    }
  }

  void _fail() {
    _timeout?.cancel();
    if (mounted && !_failed) setState(() => _failed = true);
  }

  void _turn() {
    if (_ready && !_failed) _controller?.runJavaScript('turnModel(${widget.yaw})').catchError((Object _) => _fail());
  }

  @override
  void didUpdateWidget(SellerPreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.yaw != widget.yaw) _turn();
  }

  @override
  void dispose() {
    _timeout?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final l = AppLocalizations.of(context)!;
    if (_failed) return Text(l.modelPreviewFailed);
    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: SizedBox(
            height: 260,
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (_controller != null)
                  WebViewWidget(
                    controller: _controller!,
                    gestureRecognizers: {Factory<EagerGestureRecognizer>(() => EagerGestureRecognizer())},
                  ),
                if (!_ready) const Center(child: CircularProgressIndicator()),
                if (_ready)
                  Positioned(
                    top: 6,
                    right: 6,
                    child: IconButton.filledTonal(
                      tooltip: l.modelCameraReset,
                      icon: const Icon(Icons.center_focus_strong),
                      onPressed: () => _controller?.runJavaScript('resetCamera()').catchError((Object _) => _fail()),
                    ),
                  ),
              ],
            ),
          ),
        ),
        Text(l.modelPreviewHint, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}
