import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../utils/wallpaper_brightness.dart';

/// The wallpaper picture with the seller's «Yorqinlik» on it, drawn with the
/// server's own curve ([brightnessLut]) so the preview matches the saved
/// picture (a plain colour matrix made the highlights too white: 163 → 253
/// where the server gives 235 at 155%).
///
/// The picture is decoded once, at most [maxWidth] pixels wide; each slider
/// value maps its pixels through the curve. Until that is ready (and if
/// anything fails) [fallback] is shown under a plain colour matrix.
class WallpaperBrightnessPreview extends StatefulWidget {
  const WallpaperBrightnessPreview({
    super.key,
    required this.image,
    required this.brightness,
    required this.fallback,
    this.maxWidth = 720,
  });

  /// Keep the same instance between builds: a new one decodes again.
  final ImageProvider image;
  final double brightness;
  final Widget fallback;
  final int maxWidth;

  @override
  State<WallpaperBrightnessPreview> createState() => _WallpaperBrightnessPreviewState();
}

class _WallpaperBrightnessPreviewState extends State<WallpaperBrightnessPreview> {
  ImageStream? _stream;
  ImageStreamListener? _listener;
  Uint8List? _pixels; // the decoded picture, RGBA
  int _w = 0, _h = 0;
  ui.Image? _shown;
  double? _shownFor;
  bool _working = false;
  int _source = 0; // a new picture makes older work stale

  @override
  void initState() {
    super.initState();
    _resolve();
  }

  @override
  void didUpdateWidget(WallpaperBrightnessPreview old) {
    super.didUpdateWidget(old);
    if (old.image != widget.image) {
      _resolve();
    } else if (!sameBrightness(old.brightness, widget.brightness)) {
      _render();
    }
  }

  void _resolve() {
    _source++;
    _unlisten();
    _pixels = null;
    // No setState: this runs from initState / didUpdateWidget, which build anyway.
    _shown?.dispose();
    _shown = null;
    _shownFor = null;
    final stream = ResizeImage(widget.image, width: widget.maxWidth, policy: ResizeImagePolicy.fit)
        .resolve(const ImageConfiguration());
    final source = _source;
    _listener = ImageStreamListener((info, _) async {
      final data = await info.image.toByteData(format: ui.ImageByteFormat.rawRgba);
      final w = info.image.width, h = info.image.height;
      info.dispose();
      if (!mounted || source != _source || data == null) return;
      _pixels = data.buffer.asUint8List();
      _w = w;
      _h = h;
      _render();
    }, onError: (_, _) {});
    _stream = stream..addListener(_listener!);
  }

  /// Draws the current value; a value that changes meanwhile is drawn next.
  Future<void> _render() async {
    if (_working || _pixels == null) return;
    _working = true;
    try {
      while (mounted && _pixels != null) {
        final b = widget.brightness;
        final source = _source;
        final out = applyBrightnessLut(_pixels!, brightnessLut(b));
        final image = await _decode(out, _w, _h);
        if (!mounted || source != _source) {
          image.dispose();
          return;
        }
        _setShown(image, b);
        if (sameBrightness(b, widget.brightness)) return;
      }
    } catch (_) {
      // The fallback stays.
    } finally {
      _working = false;
    }
  }

  static Future<ui.Image> _decode(Uint8List rgba, int w, int h) {
    final done = Completer<ui.Image>();
    ui.decodeImageFromPixels(rgba, w, h, ui.PixelFormat.rgba8888, done.complete);
    return done.future;
  }

  void _setShown(ui.Image? image, double? b) {
    final old = _shown;
    if (mounted) {
      setState(() {
        _shown = image;
        _shownFor = b;
      });
    } else {
      _shown = image;
      _shownFor = b;
    }
    old?.dispose();
  }

  void _unlisten() {
    if (_listener != null) _stream?.removeListener(_listener!);
    _stream = null;
    _listener = null;
  }

  @override
  void dispose() {
    _source++;
    _unlisten();
    _shown?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final shown = _shown;
    if (shown != null && _shownFor != null) {
      return RawImage(key: const ValueKey('wallpaperBrightnessCurvePreview'), image: shown, fit: BoxFit.contain);
    }
    if (sameBrightness(widget.brightness, 1.0)) return widget.fallback;
    return ColorFiltered(
      colorFilter: ColorFilter.matrix(brightnessPreviewMatrix(widget.brightness)),
      child: widget.fallback,
    );
  }
}
