/// The seller's «Yorqinlik» slider for a wallpaper photo (backend: the
/// `brightness` field of POST/PATCH `/seller/wallpapers`, andoza_ai#604).
///
/// A phone in a shop photographs a white wallpaper as grey; the seller, who
/// holds the real roll, sets how bright it really is. The server applies the
/// curve to the picture; the preview here uses the same curve
/// ([brightnessLut]), so what the seller sees is what gets saved.
library;

import 'dart:math' as math;
import 'dart:typed_data';

/// `brightness_mode` of POST/PATCH `/seller/wallpapers` (andoza_ai#621):
/// whether the value is the server's suggestion or the seller's own pick.
/// «manual» keeps a hand-picked value manual even when it equals the
/// suggestion.
enum WallpaperBrightnessMode {
  auto,
  manual;

  String get wire => name;
}

const double kBrightnessMin = 0.6;
const double kBrightnessMax = 1.8;
const double kBrightnessStep = 0.05;

/// Inside 0.6–1.8, on the 0.05 step the web form uses.
double snapBrightness(double v) {
  final clamped = v.clamp(kBrightnessMin, kBrightnessMax).toDouble();
  final steps = ((clamped - kBrightnessMin) / kBrightnessStep).round();
  return double.parse((kBrightnessMin + steps * kBrightnessStep).toStringAsFixed(2));
}

/// The multipart value the backend reads.
String brightnessField(double v) => snapBrightness(v).toStringAsFixed(2);

/// «160%» — what the slider shows.
String brightnessPercent(double v) => '${(snapBrightness(v) * 100).round()}%';

/// The server's per-channel curve for [b] (andoza_ai#604, wallpaper_tone):
/// x = v/255, t = x·b; up to 0.8 (or for b ≤ 1) y = t, above it the
/// highlights roll off softly: y = 0.8 + 0.2·(1 − e^(−(t−0.8)/0.2)).
/// Index = input channel value, entry = output.
Uint8List brightnessLut(double b) {
  final lut = Uint8List(256);
  for (var v = 0; v < 256; v++) {
    final t = v / 255 * b;
    final y = (b <= 1 || t <= 0.8) ? t : 0.8 + 0.2 * (1 - math.exp(-(t - 0.8) / 0.2));
    lut[v] = (255 * y).round().clamp(0, 255);
  }
  return lut;
}

/// [rgba] with [lut] applied to R, G and B; alpha is kept.
Uint8List applyBrightnessLut(Uint8List rgba, Uint8List lut) {
  final out = Uint8List(rgba.length);
  for (var i = 0; i + 3 < rgba.length; i += 4) {
    out[i] = lut[rgba[i]];
    out[i + 1] = lut[rgba[i + 1]];
    out[i + 2] = lut[rgba[i + 2]];
    out[i + 3] = rgba[i + 3];
  }
  return out;
}

/// A [ColorFilter.matrix] that scales R, G and B by [v]: only a stand-in
/// while the real preview ([brightnessLut]) is being prepared.
List<double> brightnessPreviewMatrix(double v) => <double>[
      v, 0, 0, 0, 0, //
      0, v, 0, 0, 0, //
      0, 0, v, 0, 0, //
      0, 0, 0, 1, 0, //
    ];

/// Same value, within float noise.
bool sameBrightness(double a, double b) => (a - b).abs() < 0.001;
