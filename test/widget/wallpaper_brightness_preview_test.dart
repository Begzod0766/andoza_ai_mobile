import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tamir_uy_mobile_flutter/widgets/business/wallpaper_brightness_preview.dart';

/// A 4×4 grey PNG, every channel [v].
Future<Uint8List> _greyPng(int v) async {
  final px = Uint8List(4 * 4 * 4);
  for (var i = 0; i < px.length; i += 4) {
    px[i] = px[i + 1] = px[i + 2] = v;
    px[i + 3] = 255;
  }
  final done = Completer<ui.Image>();
  ui.decodeImageFromPixels(px, 4, 4, ui.PixelFormat.rgba8888, done.complete);
  final image = await done.future;
  final png = await image.toByteData(format: ui.ImageByteFormat.png);
  return png!.buffer.asUint8List();
}

Future<int> _firstRed(ui.Image image) async {
  final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
  return data!.getUint8(0);
}

void main() {
  testWidgets('the preview draws the server curve, not a plain multiply', (t) async {
    final provider = MemoryImage((await t.runAsync(() => _greyPng(163)))!);
    await t.pumpWidget(MaterialApp(
      home: WallpaperBrightnessPreview(image: provider, brightness: 1.55, fallback: const SizedBox()),
    ));
    final curve = find.byKey(const ValueKey('wallpaperBrightnessCurvePreview'));
    for (var i = 0; i < 50 && curve.evaluate().isEmpty; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await t.pump();
    }
    expect(curve, findsOneWidget);
    final red = await t.runAsync(() => _firstRed(t.widget<RawImage>(curve).image!));
    expect(red, 235); // ColorFilter.matrix gave 253
  });

  testWidgets('a new slider value is drawn again', (t) async {
    final provider = MemoryImage((await t.runAsync(() => _greyPng(200)))!);
    Widget app(double b) => MaterialApp(
          home: WallpaperBrightnessPreview(image: provider, brightness: b, fallback: const SizedBox()),
        );
    final curve = find.byKey(const ValueKey('wallpaperBrightnessCurvePreview'));
    Future<int> settledRed() async {
      for (var i = 0; i < 25; i++) {
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
        await t.pump();
      }
      return (await t.runAsync(() => _firstRed(t.widget<RawImage>(curve).image!)))!;
    }

    await t.pumpWidget(app(1.0));
    expect(await settledRed(), 200);
    await t.pumpWidget(app(0.6));
    expect(await settledRed(), 120);
  });
}
